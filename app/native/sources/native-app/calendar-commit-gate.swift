// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Commit Gate
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The one way from a proposal of the page to a write. It asks which events of a series are
// meant, then whether guests get mail, and only then hands the change to the write layer. No
// answer is remembered, so nothing that concerns a guest or a whole series leaves unasked.
//
// An area calls `submit` with what was asked for and does nothing else. While the gate holds a
// proposal it stands in the model's `pending`, so a block is drawn where it was asked to go and
// goes back when the proposal is dropped.
import Foundation
import Observation
import TranscriberCore

// MARK: - 1. QUESTION
/// One card: what is asked, what the choices are and which of them Return takes.
struct CalendarQuestion: Equatable {
    enum Answer: Equatable { case cancel, proceed, delete, quiet, send }
    enum Role: Equatable { case cancel, secondary, primary, destructive }

    struct Choice: Equatable, Identifiable {
        let answer: Answer
        let title: String
        var role: Role = .secondary
        var isEnabled = true
        var isDefault = false
        var id: String { title }
    }

    /// Which events of a series. A choice that is off says why under its name.
    struct Scope: Equatable, Identifiable {
        let span: CalendarWriteSpan
        let title: String
        var reason: String? = nil
        var isEnabled: Bool { reason == nil }
        var id: String { title }
    }

    var title: String
    var message = ""
    var scopes: [Scope] = []
    var span: CalendarWriteSpan? = nil
    var warnings: [String] = []
    var choices: [Choice]

    /// What Return takes: the named choice, never one that is off.
    var defaultAnswer: Answer? { choices.first { $0.isDefault && $0.isEnabled }?.answer }
}

/// A write that did not succeed, or a change the page could not take.
struct CalendarCommitFailure: Equatable {
    var message: String
    var canRetry = false
    /// The proposal it belongs to, so a form can show it beside its fields.
    var proposalID: UUID? = nil
    /// True when the first try may have landed, so its id stays until a later write has looked
    /// for the event under it.
    var mayHaveLanded = false
}

/// What the page says after a write.
struct CalendarCommitNotice: Equatable, Identifiable {
    var id = UUID()
    var message: String
    var canUndo = false
}

// MARK: - 2. GATE
@MainActor
@Observable
final class CalendarScreenCommit: CalendarCommitGate {
    @ObservationIgnored let appState: AppState
    @ObservationIgnored let controller: TranscriberController
    @ObservationIgnored let model: CalendarScreenModel

    private(set) var question: CalendarQuestion?
    private(set) var failure: CalendarCommitFailure?
    private(set) var notice: CalendarCommitNotice?
    /// True while a write is on its way.
    private(set) var isWriting = false

    /// The running write, which a test awaits.
    @ObservationIgnored private(set) var work: Task<Void, Never>?
    /// Told what a write did, so the lists beside this page need not wait for the next read.
    @ObservationIgnored var announce: (CalendarEventChange) -> Void

    @ObservationIgnored private let injectedWriter: CalendarWriter?
    @ObservationIgnored private let store: UserDefaults?
    @ObservationIgnored private var held: Plan?
    @ObservationIgnored private var queue: [CalendarEditProposal] = []
    /// Written already and drawn in its new place until the calendar is read again.
    @ObservationIgnored private var settled: [CalendarEditProposal] = []
    @ObservationIgnored private var stage = Stage.none
    @ObservationIgnored private var retryWork: (() -> Void)?
    /// The id of a create whose answer was lost and that no later write has resolved. A new
    /// proposal of the same draft carries this id, so the writer looks for the event the first
    /// try may have made before making anything.
    @ObservationIgnored private var unsettledCreate: UUID? = nil
    /// The chosen event, day or page that waits for this proposal's write. A failure keeps it
    /// for Try again; Keep editing removes it.
    @ObservationIgnored private var destinations: [UUID: CalendarScreenDestination] = [:]
    @ObservationIgnored var requestTermination: () -> Void = { ApplicationTermination.request() }

    private enum Stage { case none, scope, mail, delete, undo, leave }

    /// A nil writer is the app's own, made at the first write and kept by the controller so the
    /// way back outlives this page. A nil store keeps the default calendar out of the person's.
    init(
        appState: AppState, controller: TranscriberController, model: CalendarScreenModel,
        writer: CalendarWriter? = nil, store: UserDefaults? = .standard
    ) {
        self.appState = appState
        self.controller = controller
        self.model = model
        injectedWriter = writer
        self.store = store
        announce = { [weak controller] in controller?.calendarEventChanged($0) }
        model.attach(self)
        appState.calendarSaveGuard = { [weak self] trigger, destination in
            guard let self else { return true }
            let decision = self.model.trigger(
                trigger, destination: destination, performsDestination: false)
            return decision == .drop || decision == .close
        }
    }

    var writer: CalendarWriter {
        if let injectedWriter { return injectedWriter }
        if let kept = controller.calendarScreenWriter { return kept }
        let made = controller.makeCalendarWriter()
        controller.calendarScreenWriter = made
        return made
    }

    var canUndo: Bool {
        guard question == nil, !isWriting else { return false }
        let writer = injectedWriter ?? controller.calendarScreenWriter
        return writer?.journal.last != nil
    }

    // MARK: - 3. SAVE TRIGGERS
    /// Executes the one decision the model made. This is the only form path to `submit`, and a
    /// destination never runs before its write has landed.
    func trigger(
        _ trigger: CalendarSaveTrigger, decision: CalendarSaveDecision, draft: CalendarScreenDraft,
        destination: CalendarScreenDestination?, performsDestination: Bool
    ) {
        // The key the Try again button shows retries the failed proposal itself, also for a
        // draft with guests, where the rule keeps every key but the foot button: the same
        // change runs again with the mail answer it carried.
        if trigger == .commandReturn, let saving = draft.saving, failure?.proposalID == saving, retryWork != nil {
            hold(destination, for: saving)
            retry()
            return
        }
        switch decision {
        case .wait:
            if let destination, let id = draft.saving ?? held?.proposal.id {
                destinations[id] = destination
            }
        case .stay:
            break
        case .askDiscard:
            model.askDiscard(destination: destination)
        case .askLeave:
            guard let proposal = prepareProposal(from: draft, mailChoice: nil) else { return }
            hold(destination, for: proposal.id)
            switch makePlan(proposal) {
            case .success(let plan):
                held = plan
                ask(.leave, leaveQuestion(plan))
                showPending()
            case .failure(let reason):
                refuse(reason.sentence, proposal)
            }
        case .save, .send:
            let mail = decision == .send
            // An unchanged draft after a failed write is tried again under the same id, by every
            // trigger: the gate retries the change that failed instead of proposing a new one.
            if let saving = draft.saving, failure?.proposalID == saving, retryWork != nil {
                hold(destination, for: saving)
                retry()
                return
            }
            guard let proposal = prepareProposal(from: draft, mailChoice: mail) else { return }
            hold(destination, for: proposal.id)
            submit(proposal)
        case .drop, .close, .revert:
            closeWithoutWrite(
                decision, draft: draft, destination: destination,
                performsDestination: performsDestination)
        }
    }

    private func hold(_ destination: CalendarScreenDestination?, for id: UUID) {
        if let destination {
            destinations[id] = destination
        } else {
            destinations[id] = nil
        }
    }

    private func closeWithoutWrite(
        _ decision: CalendarSaveDecision, draft: CalendarScreenDraft,
        destination: CalendarScreenDestination?, performsDestination: Bool
    ) {
        unsettledCreate = nil
        if let destination {
            model.closeForm(onto: .idle)
            if performsDestination { perform(destination) }
        } else if decision != .drop, let original = draft.original {
            model.closeForm(onto: .block(.event(CalendarAnswers.key(original))))
        } else {
            model.closeForm(onto: .idle)
        }
    }

    /// Runs a destination after its write or discard. AppState applies day and page changes with
    /// its guard suspended for this one assignment.
    func perform(_ destination: CalendarScreenDestination) {
        switch destination {
        case .choose, .dismiss, .clear, .hidePanel, .mode:
            model.performLocally(destination)
        case .day, .page:
            appState.applyCalendarSaveDestination(destination)
        case .today:
            appState.applyCalendarSaveDestination(destination)
            model.askForToday()
        case .openDay(let day):
            appState.applyCalendarSaveDestination(.day(day))
            model.performLocally(destination)
        case .chooseDay(let day):
            appState.applyCalendarSaveDestination(.day(day))
            model.performLocally(destination)
        case .quit:
            requestTermination()
        }
    }

    private func writeTarget(for draft: CalendarScreenDraft) -> CalendarEventWriteTarget? {
        let all = CalendarScreenTargets.all(appState: appState, controller: controller)
        let allowed: [CalendarEventWriteTarget]
        if let original = draft.original {
            let account = original.source == .eventKit ? CalendarScreenTargets.macAccount.id : original.accountID
            allowed = all.filter { $0.account.id == account }
        } else {
            allowed = all
        }
        if let chosen = draft.target { return chosen }
        if let original = draft.original {
            return allowed.first { $0.calendar.id == original.calendarID }
        }
        let sources = CalendarScreenTargets.sources(appState: appState, controller: controller, store: store)
        return CalendarScreenColumnModel.defaultTarget(among: allowed, sources: sources)
    }

    /// Reads the field text into a proposal and marks its id on the standing draft before the
    /// gate can ask or write. The explicit mail answer travels with this proposal only.
    private func prepareProposal(
        from draft: CalendarScreenDraft, mailChoice: Bool?
    ) -> CalendarEditProposal? {
        guard let target = writeTarget(for: draft) else {
            failure = CalendarCommitFailure(
                message: CalendarQuestionCopy.noCalendar, proposalID: draft.saving)
            return nil
        }
        let resolved = CalendarScreenModel.resolved(draft).draft
        let fields = CalendarFormFields.make(
            provider: target.account.provider, calendar: target.calendar, original: resolved.original)
        switch CalendarScreenFormModel.submission(
            resolved, typed: CalendarTypedDates(), fields: fields,
            calendar: CalendarScreenFormModel.calendar(for: resolved.event)
        ) {
        case .failure(let problem):
            failure = CalendarCommitFailure(message: problem.sentence, proposalID: draft.saving)
            return nil
        case .success(var sent):
            sent.typedDates = CalendarTypedDates()
            sent.lengthEdit = nil
            sent.guestText = ""
            let moves = sent.original == nil || target.calendar.id != sent.original?.calendarID
            let proposal = CalendarEditProposal(
                kind: sent.original == nil ? .create : .edit, event: sent.original, draft: sent.event,
                target: moves ? target : nil, folderID: sent.folderID,
                setsFolder: sent.original == nil ? sent.folderID != nil : sent.setsFolder,
                mailChoice: mailChoice, id: reuseID(for: draft) ?? UUID())
            sent.saving = proposal.id
            model.updateDraft(sent)
            return proposal
        }
    }

    /// The id a new proposal of this draft carries: a fresh one, except while an earlier try of
    /// this draft may have landed. Then the old id comes first, so the writer looks for the event
    /// that try may have made before making anything.
    private func reuseID(for draft: CalendarScreenDraft) -> UUID? {
        guard let saving = draft.saving else { return nil }
        if failure?.proposalID == saving { return saving }
        if unsettledCreate == saving { return saving }
        return nil
    }

    /// Whether the provider refuses a quiet write of this draft, as the writer computes it for
    /// the change the draft stands for. The foot reads this to offer no arrow where quiet is
    /// refused, and the leave question no such button.
    func quietRefused(for draft: CalendarScreenDraft) -> Bool {
        guard let target = writeTarget(for: draft) else { return false }
        let resolved = CalendarScreenModel.resolved(draft).draft
        let proposal = CalendarEditProposal(
            kind: resolved.original == nil ? .create : .edit,
            event: resolved.original, draft: resolved.event,
            target: resolved.original == nil ? target : nil)
        guard let change = CalendarWriteChange(
            proposal: proposal,
            account: target.account.provider == .apple ? nil : target.account,
            calendar: target.calendar
        ) else { return false }
        return writer.quietRefusal(for: change) != nil
    }

    private func sendTitle(_ plan: Plan) -> String {
        plan.proposal.kind == .create ? CalendarQuestionCopy.sendInvite : CalendarQuestionCopy.sendUpdate
    }

    // MARK: - 4. PROPOSALS
    func submit(_ proposal: CalendarEditProposal) {
        // Two presses can produce different UUIDs before the first save finishes.
        func repeats(_ other: CalendarEditProposal) -> Bool {
            other.id == proposal.id || (other.kind == proposal.kind && other.event == proposal.event &&
                other.new == proposal.new && other.target == proposal.target && other.draft == proposal.draft &&
                other.response == proposal.response && other.isCopy == proposal.isCopy &&
                other.folderID == proposal.folderID && other.setsFolder == proposal.setsFolder &&
                other.mailChoice == proposal.mailChoice)
        }
        if held.map({ repeats($0.proposal) }) == true || queue.contains(where: repeats) { return }
        notice = nil
        if isDrag(proposal) {
            // A second drag of an event still waiting takes the place of the first.
            queue.removeAll { isDrag($0) && sameEvent($0, proposal) }
            if !isWriting, let waiting = held, isDrag(waiting.proposal), sameEvent(waiting.proposal, proposal) {
                drop()
            }
        }
        queue.append(proposal)
        advance()
    }

    private func isDrag(_ proposal: CalendarEditProposal) -> Bool {
        [.move, .resize].contains(proposal.kind) && !proposal.isCopy
    }

    private func sameEvent(_ a: CalendarEditProposal, _ b: CalendarEditProposal) -> Bool {
        guard let first = a.event, let second = b.event else { return false }
        return CalendarAnswers.key(first) == CalendarAnswers.key(second)
    }

    /// Takes the next proposal once nothing is asked or written.
    private func advance() {
        while held == nil, stage == .none, !isWriting, !queue.isEmpty {
            start(queue.removeFirst())
        }
        showPending()
    }

    private func showPending() {
        model.pending = settled + (held.map { [$0.proposal] } ?? []) + queue
    }

    private func drop() {
        if let id = held?.proposal.id { destinations[id] = nil }
        held = nil
        stage = .none
        question = nil
    }

    private func refuse(_ sentence: String, _ proposal: CalendarEditProposal) {
        failure = CalendarCommitFailure(message: sentence, proposalID: proposal.id)
        drop()
    }

    private func start(_ proposal: CalendarEditProposal) {
        failure = nil
        retryWork = nil
        // A copy must never silently put private notes on a different calendar.
        if proposal.isCopy, proposal.target == nil, let event = proposal.event,
           writeHome(for: event) == nil {
            let slot = proposal.new ?? CalendarEditSlot(
                start: event.startDate, end: event.endDate, isAllDay: event.isAllDay)
            var draft = CalendarScreenDraft(slot: slot)
            draft.event = CalendarEventDraft(event)
            draft.event.start = slot.start
            draft.event.end = slot.end
            draft.event.isAllDay = slot.isAllDay
            draft.event.isPrivate = event.isPrivate
            model.choose(.draft(draft))
            return
        }
        let plan: Plan
        switch makePlan(proposal) {
        case .success(let made): plan = made
        case .failure(let reason): return refuse(reason.sentence, proposal)
        }
        // An edit that names no change asks for the form. The form's own save carries its id.
        if plan.writesNothing, !proposal.setsFolder, proposal.kind == .edit, proposal.target == nil,
           !cameFromForm(proposal), let event = plan.event {
            drop()
            return openForm(event)
        }
        held = plan
        proceed(plan)
    }

    /// Continues after the leave answer or the first proposal check. Scope still comes first;
    /// the form's explicit mail answer suppresses only the later mail question.
    private func proceed(_ plan: Plan) {
        if plan.writesNothing {
            guard plan.proposal.setsFolder else { return finishUnchanged(plan) }
            if plan.event?.isRecurring == true {
                return ask(.scope, folderQuestion(plan))
            }
            return fileFolder(plan)
        }
        if plan.event?.isRecurring == true {
            return ask(.scope, scopeQuestion(plan))
        }
        askMail(plan)
    }

    private func ask(_ next: Stage, _ card: CalendarQuestion) {
        stage = next
        question = card
    }

    private func askMail(_ plan: Plan) {
        if let choice = plan.proposal.mailChoice {
            // The foot or leave dialog already asked. Other proposals carry nil and keep every
            // question they had before.
            write(plan, sendsMail: choice)
        } else if plan.concernsGuests {
            ask(.mail, mailQuestion(plan))
        } else if plan.proposal.kind == .delete, plan.event?.isRecurring != true {
            ask(.delete, deleteQuestion(plan))
        } else {
            write(plan, sendsMail: false)
        }
    }

    // MARK: - 4. ANSWERS
    /// The scope row the person stands on.
    func choose(span: CalendarWriteSpan) {
        guard question?.scopes.contains(where: { $0.span == span && $0.isEnabled }) == true else { return }
        question?.span = span
    }

    /// Moves the chosen scope row by one, over the rows that are off.
    func stepSpan(_ direction: Int) {
        guard let card = question else { return }
        let open = card.scopes.filter(\.isEnabled).map(\.span)
        guard let at = open.firstIndex(where: { $0 == card.span }) else { return }
        choose(span: open[min(max(at + direction, 0), open.count - 1)])
    }

    func answer(_ answer: CalendarQuestion.Answer) {
        guard let card = question, card.choices.contains(where: { $0.answer == answer && $0.isEnabled }) else { return }
        let asked = stage
        if answer == .cancel {
            drop()
            return advance()
        }
        if asked == .undo {
            drop()
            return runUndo(sendsMail: answer == .send)
        }
        guard var plan = held else { return drop() }
        switch asked {
        case .scope:
            plan.span = card.span ?? .occurrence
            held = plan
            stage = .none
            question = nil
            if plan.writesNothing { fileFolder(plan) } else { askMail(plan) }
        case .mail:
            write(plan, sendsMail: answer == .send)
        case .delete:
            write(plan, sendsMail: false)
        case .leave:
            if answer == .delete {
                let destination = destinations[plan.proposal.id]
                drop()
                unsettledCreate = nil
                model.closeForm(onto: .idle)
                if let destination { perform(destination) }
                return advance()
            }
            // Send and Save without mail were answered here, so the mail card does not repeat.
            plan.proposal.mailChoice = answer == .send
            held = plan
            stage = .none
            question = nil
            proceed(plan)
        case .none, .undo:
            break
        }
        showPending()
    }

    /// Drops an open question whose event was changed elsewhere, and lets go of blocks drawn in
    /// their new place once the calendar was read again.
    func eventsChanged(_ events: [UnifiedCalendarEvent]) {
        settled = []
        if let plan = held, question != nil, let asked = plan.event,
           let now = events.first(where: { CalendarAnswers.key($0) == CalendarAnswers.key(asked) }),
           now.googleETag != asked.googleETag || now.startDate != asked.startDate || now.endDate != asked.endDate || now.title != asked.title
            || now.guests.map(\.email) != asked.guests.map(\.email) {
            drop()
            failure = CalendarCommitFailure(message: CalendarQuestionCopy.changedWhileAsked, proposalID: plan.proposal.id)
        }
        advance()
    }

    // MARK: - 5. WRITE
    private func write(_ plan: Plan, sendsMail: Bool) {
        guard let change = CalendarWriteChange(
            proposal: plan.proposal, account: plan.account, calendar: plan.calendar, moveTo: plan.moveTo,
            span: plan.span, sendsMail: sendsMail) else { return refuse(CalendarQuestionCopy.notSaved, plan.proposal) }
        perform(change, plan)
    }

    private func perform(_ change: CalendarWriteChange, _ plan: Plan) {
        held = plan
        stage = .none
        question = nil
        failure = nil
        isWriting = true
        showPending()
        let writer = writer
        work = Task { @MainActor [weak self] in
            do {
                let receipt = try await writer.perform(change)
                self?.succeeded(plan, change, receipt)
            } catch {
                self?.failed(plan, change, error)
            }
        }
    }

    private func succeeded(_ plan: Plan, _ change: CalendarWriteChange, _ receipt: CalendarWriteReceipt) {
        isWriting = false
        held = nil
        retryWork = nil
        if plan.proposal.id == unsettledCreate { unsettledCreate = nil }
        if plan.proposal.new != nil { settled.append(plan.proposal) }
        fileFolder(plan, change: change, receipt: receipt)
        let destination = destinations[plan.proposal.id]
        destinations[plan.proposal.id] = nil
        if let destination {
            // The chosen thing opens only now, after the provider accepted the write.
            closeForm(plan.proposal)
            perform(destination)
        } else {
            closeForm(plan.proposal, receipt: receipt)
        }
        if plan.proposal.kind == .delete, let event = plan.event,
           model.chosenBlockID == .event(CalendarAnswers.key(event)) {
            model.clearChoice()
        }
        announce(receipt.removed.map { .deleted($0) } ?? .saved(receipt.event))
        model.reload()
        let words: String
        switch plan.proposal.kind {
        case .delete: words = CalendarQuestionCopy.deleted
        case .answer: words = CalendarQuestionCopy.answered
        case .create: words = CalendarQuestionCopy.added
        case .move, .resize, .edit: words = CalendarQuestionCopy.saved
        }
        notice = CalendarCommitNotice(
            message: [words, receipt.note].compactMap { $0 }.joined(separator: " "),
            canUndo: writer.journal.last?.changeID == change.id)
        advance()
    }

    private func failed(_ plan: Plan, _ change: CalendarWriteChange, _ error: Error) {
        isWriting = false
        held = nil
        let sentence = error.localizedDescription
        let writeError = error as? CalendarWriteError
        // A create whose first try landed and whose draft was edited since hands over the event
        // it made: the standing draft becomes an edit of it, and the next proposal writes the
        // difference under a new id. No second event is made, and the edit keeps its own version
        // check, so an event somebody else changed in between is still refused.
        if case .alreadyMade(let found?)? = writeError, plan.proposal.kind == .create,
           adoptFoundEvent(found, for: plan.proposal) {
            unsettledCreate = nil
            destinations[plan.proposal.id] = nil
            failure = CalendarCommitFailure(message: CalendarCopy.Write.foundToEdit)
            model.reload()
            advance()
            return
        }
        let refused = if case .refused? = writeError { true } else { false }
        let alreadyMade = if case .alreadyMade? = writeError { true } else { false }
        let unclear = if case .unclear? = writeError { true } else { false }
        // A refusal sent nothing and would be refused again. A lost answer, or an event found
        // under the old id, may have landed, so that id stays until a write resolves it.
        let mayHaveLanded = unclear || alreadyMade
        retryWork = (refused || alreadyMade) ? nil : { [weak self] in self?.perform(change, plan) }
        if mayHaveLanded, plan.proposal.kind == .create { unsettledCreate = plan.proposal.id }
        failure = CalendarCommitFailure(
            message: "\(CalendarQuestionCopy.notSaved) \(sentence)", canRetry: !refused && !alreadyMade,
            proposalID: plan.proposal.id, mayHaveLanded: mayHaveLanded)
        // A part that was made shows as the calendar has it now.
        model.reload()
        advance()
    }

    /// Makes the failed write again as the same change, so it lands once.
    func retry() {
        guard let again = retryWork, !isWriting, question == nil else { return }
        retryWork = nil
        again()
    }

    /// Turns the standing draft into an edit of the event a lost create made, keeping the
    /// drafted fields, so the next proposal writes the difference under a new id. True when the
    /// form the proposal came from still stands.
    private func adoptFoundEvent(_ found: UnifiedCalendarEvent, for proposal: CalendarEditProposal) -> Bool {
        guard case .draft(var draft) = model.panelContent, draft.saving == proposal.id else { return false }
        draft.original = found
        draft.saving = nil
        model.updateDraft(draft)
        return true
    }

    /// True while a create of this draft may have landed and no later write has resolved it, so
    /// a discard question says the event may already stand in the calendar.
    func createMayHaveLanded(for draft: CalendarScreenDraft) -> Bool {
        guard let saving = draft.saving else { return false }
        if unsettledCreate == saving { return true }
        return failure?.proposalID == saving && failure?.mayHaveLanded == true
    }

    func dismissFailure() {
        if let id = failure?.proposalID { destinations[id] = nil }
        failure = nil
        retryWork = nil
    }

    func dismissNotice() {
        notice = nil
    }

    /// Only pictures set these, which have no write to report.
    func show(notice: CalendarCommitNotice?, failure: CalendarCommitFailure?) {
        self.notice = notice
        self.failure = failure
    }

    private func openForm(_ event: UnifiedCalendarEvent) {
        let folder = CalendarEventFolder.folderID(
            for: event.resolvedCalendarOccurrence, store: controller.dictationStore)
        model.choose(.draft(CalendarScreenFormModel.editing(event, folderID: folder)))
    }

    private func cameFromForm(_ proposal: CalendarEditProposal) -> Bool {
        if case .draft(let draft) = model.panelContent { return draft.saving == proposal.id }
        return false
    }

    /// Closes the form a proposal came from. After a saved change or a new event the panel shows
    /// that event, not the idle panel; a delete or an unchanged edit clears to idle.
    private func closeForm(_ proposal: CalendarEditProposal, receipt: CalendarWriteReceipt? = nil) {
        guard case .draft(let draft) = model.panelContent else { return }
        // The form a proposal came from closes by its marked id; a delete of the event whose
        // form stands closes that form too, whatever sent it, so no form of a gone event stays open.
        let marksItsForm = draft.saving == proposal.id
        let deletesItsEvent = proposal.kind == .delete
            && proposal.event.map({ CalendarAnswers.key($0) }) == draft.original.map({ CalendarAnswers.key($0) })
        guard marksItsForm || deletesItsEvent else { return }
        if let saved = receipt?.event, proposal.kind != .delete {
            model.closeForm(onto: .block(.event(CalendarAnswers.key(saved))))
        } else {
            model.closeForm(onto: .idle)
        }
    }

    private func finishUnchanged(_ plan: Plan) {
        drop()
        // An unchanged edit goes back to its event, which was never left.
        if let event = plan.event {
            closeForm(plan.proposal, receipt: CalendarWriteReceipt(event: event))
        } else {
            closeForm(plan.proposal)
        }
    }

    // MARK: - 6. UNDO
    func undo() {
        guard canUndo else { return }
        notice = nil
        switch writer.undoNeed {
        case .nothing:
            break
        case .unavailable(let reason):
            failure = CalendarCommitFailure(message: reason)
        case .ready:
            runUndo(sendsMail: false)
        case .mail(let sentence):
            ask(.undo, CalendarQuestion(
                title: CalendarQuestionCopy.undoTitle, message: sentence,
                choices: [cancelChoice,
                          .init(answer: .send, title: CalendarQuestionCopy.undoSend, role: .primary, isDefault: true)]))
        case .newEvent(let sentence):
            ask(.undo, CalendarQuestion(
                title: CalendarQuestionCopy.undoNewTitle, message: sentence,
                choices: [cancelChoice,
                          .init(answer: .proceed, title: CalendarQuestionCopy.undoNew, role: .primary, isDefault: true)]))
        }
    }

    private func runUndo(sendsMail: Bool) {
        isWriting = true
        failure = nil
        let writer = writer
        let removed = writer.journal.last?.removed
        work = Task { @MainActor [weak self] in
            do {
                let receipt = try await writer.undo(sendsMail: sendsMail)
                self?.undid(receipt, removed: removed)
            } catch {
                self?.undoFailed(error, sendsMail: sendsMail)
            }
        }
    }

    private func undid(_ receipt: CalendarWriteReceipt, removed: UnifiedCalendarEvent?) {
        isWriting = false
        retryWork = nil
        // An event that came back under a new id keeps its folder.
        if let removed, let event = receipt.event, receipt.replacedEventID != nil {
            CalendarEventFolder.follow(
                from: removed.resolvedCalendarOccurrence, to: event.resolvedCalendarOccurrence,
                store: controller.dictationStore)
        }
        announce(receipt.removed.map { .deleted($0) } ?? .saved(receipt.event))
        model.reload()
        notice = CalendarCommitNotice(
            message: [CalendarQuestionCopy.undone, receipt.note].compactMap { $0 }.joined(separator: " "))
        advance()
    }

    private func undoFailed(_ error: Error, sendsMail: Bool) {
        isWriting = false
        let refused = if case .refused? = error as? CalendarWriteError { true } else { false }
        retryWork = refused ? nil : { [weak self] in self?.runUndo(sendsMail: sendsMail) }
        failure = CalendarCommitFailure(
            message: "\(CalendarQuestionCopy.notUndone) \(error.localizedDescription)", canRetry: !refused)
        model.reload()
        advance()
    }

    // MARK: - 7. PLAN
    /// A proposal with everything the questions and the write need.
    private struct Plan {
        var proposal: CalendarEditProposal
        var event: UnifiedCalendarEvent?
        var account: CalendarAccount?
        var calendar: CalendarAccountCalendar
        var moveTo: CalendarAccountCalendar?
        var fields: Set<CalendarWriteField> = []
        var span = CalendarWriteSpan.occurrence
        var hasGuests = false
        /// The write makes or changes the guest list.
        var changesGuests = false
        /// The draft as the write will send it.
        var draft: CalendarEventDraft?

        var provider: CalendarProvider { account?.provider ?? .apple }

        /// An edit that leaves the calendar as it is.
        var writesNothing: Bool { proposal.kind == .edit && fields.isEmpty && moveTo == nil }

        var concernsGuests: Bool {
            if proposal.kind == .answer { return true }
            return hasGuests || changesGuests
        }
    }

    private struct Refusal: Error {
        let sentence: String
    }

    private func makePlan(_ proposal: CalendarEditProposal) -> Result<Plan, Refusal> {
        func refused(_ sentence: String) -> Result<Plan, Refusal> { .failure(Refusal(sentence: sentence)) }
        let event = proposal.event
        let account: CalendarAccount?
        let calendar: CalendarAccountCalendar
        var moveTo: CalendarAccountCalendar?
        // A copy is a new event, and a new event goes where the form or the default says.
        if proposal.kind == .create {
            if let target = proposal.target {
                account = target.account.provider == .apple ? nil : target.account
                calendar = target.calendar
            } else if let found = writeHome(for: proposal.isCopy ? event : nil) {
                (account, calendar) = found
            } else {
                return refused(CalendarQuestionCopy.noCalendar)
            }
        } else {
            guard let event else { return refused(CalendarCopy.Write.gone) }
            if event.source == .eventKit {
                account = nil
            } else {
                guard let found = appState.calendarAccounts.first(where: { $0.id == event.accountID })
                        ?? controller.calendarAccountStore.load().first(where: { $0.id == event.accountID }) else {
                    return refused(CalendarCopy.Write.notConfigured)
                }
                account = found
            }
            calendar = home(of: event, account: account)
            if let target = proposal.target, target.calendar.id != calendar.id {
                guard target.account.id == (account?.id ?? CalendarScreenTargets.macAccount.id) else {
                    return refused(CalendarCopy.Write.notConfigured)
                }
                moveTo = target.calendar
            }
        }
        if let account, !controller.calendarWriteConsentStore.isConsented(account.id) {
            return refused(CalendarClientError.writeNotConsented.localizedDescription)
        }
        if proposal.kind != .answer {
            if !calendar.canWrite { return refused(CalendarCopy.Write.readOnly) }
            if proposal.kind != .create, event?.canModify != true { return refused(CalendarCopy.Write.notYours) }
        }
        var plan = Plan(proposal: proposal, event: event, account: account, calendar: calendar, moveTo: moveTo)
        guard let change = CalendarWriteChange(proposal: proposal, account: account, calendar: calendar) else {
            return refused(CalendarQuestionCopy.notSaved)
        }
        switch change.action {
        case .create(let draft):
            plan.draft = draft
            plan.event = proposal.isCopy ? nil : event
            plan.fields = CalendarWriter.changedFields(draft, from: nil)
            plan.changesGuests = !(draft.guests ?? []).isEmpty
        case .change(let event, let draft):
            plan.draft = draft
            plan.fields = CalendarWriter.changedFields(draft, from: event)
            plan.changesGuests = plan.fields.contains(.guests)
            plan.hasGuests = Self.hasGuests(event)
        case .delete(let event):
            plan.hasGuests = Self.hasGuests(event)
        case .answer:
            break
        }
        return .success(plan)
    }

    static func hasGuests(_ event: UnifiedCalendarEvent) -> Bool {
        event.source == .eventKit ? !event.attendees.isEmpty : event.hasOtherGuests
    }

    private func home(of event: UnifiedCalendarEvent, account: CalendarAccount?) -> CalendarAccountCalendar {
        if let account, let cached = controller.calendarAccountCalendars.first(where: {
            $0.accountID == account.id && $0.id == event.calendarID
        }) {
            return cached
        }
        let id = event.calendarID ?? (account == nil ? "" : "primary")
        let mac = appState.availableEventKitCalendars.first { $0.id == id }
        return CalendarAccountCalendar(
            id: id, accountID: account?.id ?? CalendarScreenTargets.macAccount.id,
            name: event.calendarName ?? mac?.title ?? CalendarCopy.Shared.calendar, isPrimary: false,
            colorHex: event.calendarColorHex ?? mac?.colorHex, accessRole: "writer", onlineMeetingProvider: nil)
    }

    /// Where a new event goes when nothing names a calendar: a copy stays with its original, and
    /// everything else goes to the default the column marks.
    private func writeHome(for original: UnifiedCalendarEvent?) -> (CalendarAccount?, CalendarAccountCalendar)? {
        let targets = CalendarScreenTargets.all(appState: appState, controller: controller)
        let sources = CalendarScreenTargets.sources(appState: appState, controller: controller, store: store)
        if let original {
            let owner = original.source == .eventKit ? CalendarScreenTargets.macAccount.id : original.accountID
            guard let target = targets.first(where: { $0.account.id == owner && $0.calendar.id == original.calendarID })
            else { return nil }
            return (target.account.provider == .apple ? nil : target.account, target.calendar)
        }
        guard let id = CalendarScreenColumnModel.defaultCalendarID(sources),
              let target = targets.first(where: { $0.calendar.id == id }) else { return nil }
        return (target.account.provider == .apple ? nil : target.account, target.calendar)
    }

    // MARK: - 8. QUESTIONS
    private var cancelChoice: CalendarQuestion.Choice {
        .init(answer: .cancel, title: CalendarQuestionCopy.cancel, role: .cancel)
    }

    private func title(_ plan: Plan) -> String {
        let raw = plan.draft?.title ?? plan.event?.title ?? ""
        let title = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return title.isEmpty ? CalendarScreenGridCopy.newEvent : title
    }

    private func capabilities(_ plan: Plan) -> CalendarWriteCapabilities {
        writer.capabilities(provider: plan.provider, calendar: plan.calendar)
    }

    private func repeatsLine(_ plan: Plan) -> String {
        guard let event = plan.event,
              let words = CalendarScreenPanelModel.repeatWords(event, calendar: .current),
              words != CalendarCopy.EventEditor.repeats else { return CalendarQuestionCopy.repeatsPlain(title(plan)) }
        return CalendarQuestionCopy.repeats(title(plan), words)
    }

    /// The shared card for leaving a changed draft with guests. The choices stand in row order,
    /// left to right: Discard, Keep editing, Save without mail where the provider allows it, and
    /// Send; a stack takes them the other way round, Send first. Keep editing is the default for
    /// Return and Escape, neither key can send, and only it carries the default look.
    private func leaveQuestion(_ plan: Plan) -> CalendarQuestion {
        let mail = mailQuestion(plan)
        var choices: [CalendarQuestion.Choice] = [
            .init(answer: .delete, title: CalendarQuestionCopy.discard, role: .destructive),
            .init(
                answer: .cancel, title: CalendarQuestionCopy.keepEditing,
                role: .primary, isDefault: true),
        ]
        if let quiet = mail.choices.first(where: { $0.answer == .quiet }), quiet.isEnabled {
            choices.append(quiet)
        }
        choices.append(.init(answer: .send, title: sendTitle(plan), role: .secondary))
        return CalendarQuestion(
            title: mail.title, message: mail.message, warnings: mail.warnings, choices: choices)
    }

    private func scopeQuestion(_ plan: Plan) -> CalendarQuestion {
        let kind = plan.proposal.kind
        var this = CalendarQuestion.Scope(span: .occurrence, title: CalendarQuestionCopy.thisEvent)
        var following = CalendarQuestion.Scope(span: .following, title: CalendarQuestionCopy.following)
        let all = CalendarQuestion.Scope(span: .series, title: CalendarQuestionCopy.allEvents)
        if !capabilities(plan).takesFollowing { following.reason = CalendarCopy.Write.noFollowing }
        if plan.fields.contains(.repeats) { this.reason = CalendarCopy.Write.repeatsNeedSeries }
        if plan.moveTo != nil {
            this.reason = CalendarQuestionCopy.seriesMoves
            following.reason = CalendarQuestionCopy.seriesMoves
        }
        // An answer goes to one event or to the series.
        let scopes = kind == .answer ? [this, all] : [this, following, all]
        var warnings: [String] = []
        if plan.provider == .google, plan.fields.contains(.visibility) {
            warnings.append(CalendarQuestionCopy.privateSeries)
        }
        // A delete with no guests has nothing more to ask, so this card deletes.
        let deletes = kind == .delete && !plan.hasGuests
        let formMail = plan.proposal.mailChoice
        let next: CalendarQuestion.Choice
        if deletes {
            next = .init(answer: .delete, title: CalendarQuestionCopy.delete, role: .destructive)
        } else if let formMail, plan.concernsGuests {
            // The form already chose mail or quiet. The series card names that same action;
            // every other proposal keeps its old Continue button.
            next = .init(
                answer: .proceed,
                title: formMail ? sendTitle(plan) : CalendarQuestionCopy.saveWithoutMail,
                role: .primary, isDefault: true)
        } else {
            next = .init(
                answer: .proceed, title: CalendarQuestionCopy.proceed,
                role: .primary, isDefault: true)
        }
        let heading: String
        switch kind {
        case .delete: heading = CalendarQuestionCopy.deleteSeries
        case .answer: heading = CalendarQuestionCopy.answerSeries
        default: heading = CalendarQuestionCopy.changeSeries
        }
        var message = repeatsLine(plan)
        if let formMail, plan.concernsGuests {
            // Name the people and what this answer does with their mail before the scope write.
            if formMail {
                message = mailQuestion(plan).message + " " + message
            } else {
                let change = kind == .create
                    ? CalendarQuestionCopy.starts(title(plan), when(plan))
                    : plan.fields.contains(.time)
                        ? CalendarQuestionCopy.moves(title(plan), when(plan))
                        : CalendarQuestionCopy.changes(title(plan))
                message = change + " " + CalendarQuestionCopy.noMail + " " + message
            }
        }
        return CalendarQuestion(
            title: heading, message: message, scopes: scopes,
            span: scopes.first(where: \.isEnabled)?.span, warnings: warnings, choices: [cancelChoice, next])
    }

    private func folderQuestion(_ plan: Plan) -> CalendarQuestion {
        CalendarQuestion(
            title: CalendarQuestionCopy.fileSeries, message: repeatsLine(plan),
            scopes: [.init(span: .series, title: CalendarQuestionCopy.allEvents),
                     .init(span: .occurrence, title: CalendarQuestionCopy.thisEvent)],
            span: .series,
            choices: [cancelChoice,
                      .init(answer: .proceed, title: CalendarQuestionCopy.proceed, role: .primary, isDefault: true)])
    }

    private func deleteQuestion(_ plan: Plan) -> CalendarQuestion {
        // Return keeps the event, as before every delete of the app.
        var cancel = cancelChoice
        cancel.isDefault = true
        return CalendarQuestion(
            title: CalendarQuestionCopy.deleteTitle(title(plan)),
            message: CalendarQuestionCopy.deleteMessage(plan.calendar.name),
            choices: [cancel, .init(answer: .delete, title: CalendarQuestionCopy.delete, role: .destructive)])
    }

    private func guestNames(_ plan: Plan) -> [String] {
        let held = plan.event.map { event in
            event.source == .eventKit
                ? event.attendees.map(\.displayName)
                : event.guests.filter { !$0.isSelf }.map(\.displayName)
        } ?? []
        guard let drafted = plan.draft?.guests, plan.changesGuests else { return held }
        let known = Dictionary(
            (plan.event?.guests ?? []).map { ($0.email.lowercased(), $0.displayName) }, uniquingKeysWith: { first, _ in first })
        let mine = Set((plan.event?.guests ?? []).filter(\.isSelf).map { $0.email.lowercased() })
        var names = drafted.filter { !mine.contains($0.email.lowercased()) }.map {
            $0.name ?? known[$0.email.lowercased()] ?? String($0.email.split(separator: "@").first ?? "")
        }
        // A guest who is taken off is told as well.
        let kept = Set(drafted.map { $0.email.lowercased() })
        names += (plan.event?.guests ?? []).filter { !$0.isSelf && !kept.contains($0.email.lowercased()) }.map(\.displayName)
        return names
    }

    private func mailQuestion(_ plan: Plan) -> CalendarQuestion {
        let kind = plan.proposal.kind
        let name = title(plan)
        let names = guestNames(plan).map { String($0.split(separator: " ").first ?? "") }
        let action = CalendarWriteChange(
            proposal: plan.proposal, account: plan.account, calendar: plan.calendar)?.action
        let table = capabilities(plan)
        let rule = action.map {
            table.mailRule(
                for: $0, hasGuests: plan.hasGuests, changesGuests: plan.changesGuests,
                wholeSeries: plan.event?.isRecurring == true && plan.span != .occurrence,
                isOrganizer: plan.event?.isOrganizer ?? true)
        } ?? .chosen
        let canBeQuiet = rule.sentence == nil
        var warnings: [String] = []
        if let sentence = rule.sentence { warnings.append(sentence) }
        if canBeQuiet, let limit = table.quietLimit { warnings.append(limit) }
        if plan.provider == .microsoft, plan.event?.isRecurring == true, plan.span == .series, kind != .answer {
            warnings.append(CalendarQuestionCopy.changedOneByOne)
        }
        var cancel = cancelChoice
        var quiet = CalendarQuestion.Choice(answer: .quiet, title: CalendarQuestionCopy.saveWithoutMail)
        quiet.isEnabled = canBeQuiet
        var send = CalendarQuestion.Choice(answer: .send, title: CalendarQuestionCopy.sendUpdate, role: .primary, isDefault: true)
        let heading: String
        var message: String
        switch kind {
        case .create:
            heading = CalendarQuestionCopy.invitations(max(names.count, 1))
            message = CalendarQuestionCopy.starts(name, when(plan))
            send = .init(answer: .send, title: CalendarQuestionCopy.sendInvite, role: .primary, isDefault: true)
        case .delete:
            heading = CalendarQuestionCopy.tellDelete(max(names.count, 1))
            message = CalendarQuestionCopy.goes(name)
            warnings.append(CalendarQuestionCopy.noQuietWayBack)
            quiet = .init(answer: .quiet, title: CalendarQuestionCopy.deleteWithoutMail, isEnabled: canBeQuiet)
            send = .init(answer: .send, title: CalendarQuestionCopy.deleteAndMail, role: .destructive)
            cancel.isDefault = true
        case .answer:
            heading = CalendarQuestionCopy.answerTitle
            message = CalendarQuestionCopy.answers(
                name, plan.proposal.response.map(CalendarScreenPanelCopy.answered) ?? "")
            quiet.isEnabled = canBeQuiet
            quiet = .init(answer: .quiet, title: CalendarQuestionCopy.answerWithoutMail, isEnabled: canBeQuiet)
            send = .init(answer: .send, title: CalendarQuestionCopy.sendAnswer, role: .primary, isDefault: true)
        case .move, .resize, .edit:
            heading = CalendarQuestionCopy.update(max(names.count, 1))
            message = plan.fields.contains(.time)
                ? CalendarQuestionCopy.moves(name, when(plan)) : CalendarQuestionCopy.changes(name)
        }
        if kind != .answer {
            // An invitation invites; an update, a removal or a delete tells the guests who stand.
            let line = kind == .create
                ? CalendarQuestionCopy.invited(names) : CalendarQuestionCopy.told(names)
            if !line.isEmpty { message += " " + line }
        }
        return CalendarQuestion(title: heading, message: message, warnings: warnings, choices: [cancel, quiet, send])
    }

    private func when(_ plan: Plan) -> String {
        guard let draft = plan.draft else { return "" }
        let calendar = Calendar.current
        let day = CalendarScreenPanelModel.words(draft.start, format: "EEE d MMM", calendar: calendar)
        guard !draft.isAllDay else { return day }
        return "\(day), \(CalendarPageModel.clockLabel(draft.start, calendar: calendar))–"
            + CalendarPageModel.clockLabel(draft.end, calendar: calendar)
    }

    // MARK: - 9. FOLDER
    /// A choice of folder alone writes nothing to a provider.
    private func fileFolder(_ plan: Plan) {
        if let event = plan.event {
            CalendarEventFolder.choose(
                plan.proposal.folderID, for: event.resolvedCalendarOccurrence,
                wholeSeries: plan.span != .occurrence, store: controller.dictationStore)
        }
        finishUnchanged(plan)
        notice = CalendarCommitNotice(message: CalendarQuestionCopy.saved)
        model.reload()
        advance()
    }

    private func fileFolder(_ plan: Plan, change: CalendarWriteChange, receipt: CalendarWriteReceipt) {
        let store = controller.dictationStore
        let destination = change.moveTo ?? change.calendar
        let old = plan.proposal.kind == .create ? nil : plan.event?.resolvedCalendarOccurrence
        let repeatsNow = if case .rule? = plan.draft?.repeats { true } else { false }
        let keepsSeries = change.provider == .google && plan.span == .series && plan.draft?.repeats != .never && plan.event?.isRecurring == true
        let new = receipt.eventID.map { id -> CalendarOccurrenceReference in
            let read = receipt.event?.resolvedCalendarOccurrence
            let provider: CalendarOccurrenceReference.Provider =
                change.provider == .google ? .googleCalendar
                : change.provider == .microsoft ? .microsoftCalendar : .eventKit
            return CalendarOccurrenceReference(
                provider: provider, calendarID: destination.id, eventID: id,
                // A new series is named by the id its first write gave back.
                seriesID: read?.seriesID ?? (repeatsNow || keepsSeries ? id : nil),
                originalStartTime: read?.originalStartTime ?? plan.draft?.start ?? old?.originalStartTime ?? Date())
        }
        guard plan.proposal.kind != .delete, plan.proposal.kind != .answer else { return }
        if let old, let new, old.identityKey != new.identityKey || old.seriesID != new.seriesID {
            CalendarEventFolder.follow(from: old, to: new, store: store)
        }
        if plan.proposal.setsFolder, let occurrence = new ?? old {
            CalendarEventFolder.choose(
                plan.proposal.folderID, for: occurrence,
                wholeSeries: repeatsNow || plan.span != .occurrence, store: store)
        }
    }
}

// MARK: - 10. CALENDARS
/// The calendars a new event can go to: every account calendar that may be written, then the
/// Mac's. A Mac calendar carries a stand-in account, which the writer never sees.
@MainActor
enum CalendarScreenTargets {
    static let macAccount = CalendarAccount(id: "mac", email: "", provider: .apple)

    static func all(appState: AppState, controller: TranscriberController) -> [CalendarEventWriteTarget] {
        let sources = sources(appState: appState, controller: controller, store: nil)
        let mac = CalendarScreenColumnModel.writableMac(sources).map { calendar in
            CalendarEventWriteTarget(account: macAccount, calendar: CalendarAccountCalendar(
                id: calendar.id, accountID: macAccount.id, name: calendar.title, isPrimary: false,
                colorHex: calendar.colorHex, accessRole: "writer", onlineMeetingProvider: nil))
        }
        let accounts = controller.calendarWriteTargets().filter { !sources.disabledIDs.contains($0.calendar.id) }
        return accounts + mac
    }

    static func sources(appState: AppState, controller: TranscriberController, store: UserDefaults?) -> CalendarColumnSources {
        CalendarColumnSources(
            accounts: appState.calendarAccounts, accountCalendars: controller.calendarAccountCalendars,
            macCalendars: appState.availableEventKitCalendars,
            disabledIDs: Set(appState.config.disabledCalendarIDs),
            storedDefaultID: CalendarScreenDefaultCalendar.stored(store))
    }
}
