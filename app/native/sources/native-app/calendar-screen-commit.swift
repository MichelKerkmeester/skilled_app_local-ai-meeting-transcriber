// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Commit
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What the page shows of the commit gate: the lines under the head, the question over the page,
// the notice after a write, taken or refused, and the right click menu of an event.
import AppKit
import SwiftUI
import TranscriberCore

// MARK: - 1. NOTICES
/// Lines under the head that say what cannot be read or written.
struct CalendarScreenNoticeView: View {
    let context: CalendarScreenContext

    @Environment(\.calendarPageRenderInput) private var renderInput

    var body: some View {
        let access = renderInput.map(\.accessNotice) ?? context.appState.calendarAccessNotice
        // A failure the column already names in a group note is not repeated here: a calendar
        // that cannot be read names itself once.
        let named = CalendarScreenColumnModel.namedFailures(
            accounts: context.appState.calendarAccounts,
            accountCalendars: context.controller.calendarAccountCalendars,
            failures: context.data.inputs.failures,
            isReading: context.appState.calendarProviderRequests > 0 || context.data.isLoading)
        let readFailure = context.data.inputs.failures.first { !named.contains($0) }
        if access != nil || readFailure != nil {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                if let access {
                    TranscriberNotice(
                        presentation: .bar, message: access.message, symbol: "calendar", actionTitle: access.action,
                        action: { Task { await context.controller.grantCalendarAccess() } },
                        dismissHelp: CalendarCopy.Page.hideCalendarAccessHelp,
                        onDismiss: { context.controller.updateConfig { $0.showCalendarAccessRow = false } })
                }
                if let readFailure { readFailureLine(readFailure) }
            }
            .padding(.horizontal, TranscriberTheme.spacing20)
            .padding(.vertical, TranscriberTheme.spacing8)
        }
    }

    /// Recorded meetings still show while a calendar cannot be read.
    private func readFailureLine(_ failure: String) -> some View {
        let words = CalendarCopy.Page.failureLine(failure)
        return HStack(spacing: TranscriberTheme.spacing6) {
            TranscriberIcon(.warning, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textTertiary)
                .accessibilityHidden(true)
            Text(words)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textRow)
                .fixedSize(horizontal: false, vertical: true)
        }
        .transcriberHelp(failure)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(words)
    }
}

// MARK: - 2. QUESTION AND OUTCOME
/// The questions and what became of a write, drawn over the whole page: a line above the grid
/// would move the hours under a pointer that has just let go of a block.
struct CalendarScreenQuestionView: View {
    let context: CalendarScreenContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var gate: CalendarScreenCommit? { context.gate as? CalendarScreenCommit }

    /// True when the open form carries this failure in its own footer, so the page does not
    /// draw it a second time.
    private func formShowsFailure(_ failure: CalendarCommitFailure, model: CalendarScreenModel) -> Bool {
        guard let proposalID = failure.proposalID, case .draft(let draft) = model.panelContent else { return false }
        return draft.saving == proposalID
    }

    var body: some View {
        if let gate {
            GeometryReader { proxy in
                let questionStands = context.model.discardQuestion != nil || gate.question != nil
                ZStack(alignment: .bottom) {
                    if let ask = context.model.discardQuestion {
                        // A press beside the card does nothing: an answer is always a choice.
                        TranscriberTheme.scrim
                            .contentShape(Rectangle())
                            .onTapGesture {}
                            .accessibilityHidden(true)
                            .transition(.opacity)
                        TranscriberDialogCentered {
                            CalendarScreenQuestionCard(
                                question: ask,
                                width: min(rem(CalendarScreenQuestionCard.widthPoints),
                                           max(0, proxy.size.width - TranscriberTheme.spacing32)),
                                onSpan: { _ in },
                                onAnswer: { answerDiscard($0, model: context.model) })
                                .transcriberElevation(.floating)
                        }
                            .transition(.opacity.combined(with: .scale(scale: TranscriberMotion.pressedScale)))
                    } else if let question = gate.question {
                        // A press beside the card does nothing: an answer is always a choice.
                        TranscriberTheme.scrim
                            .contentShape(Rectangle())
                            .onTapGesture {}
                            .accessibilityHidden(true)
                            .transition(.opacity)
                        TranscriberDialogCentered {
                            CalendarScreenQuestionCard(
                                question: question,
                                width: min(rem(CalendarScreenQuestionCard.widthPoints),
                                           max(0, proxy.size.width - TranscriberTheme.spacing32)),
                                onSpan: { gate.choose(span: $0) },
                                onAnswer: { gate.answer($0) })
                                .transcriberElevation(.floating)
                        }
                            .transition(.opacity.combined(with: .scale(scale: TranscriberMotion.pressedScale)))
                    } else if let failure = gate.failure, !formShowsFailure(failure, model: context.model) {
                        // The form footer shows a failure of its own draft, with Try again; the
                        // page overlay shows only what no form carries.
                        refusal(failure, gate: gate, width: proxy.size.width)
                    } else if let notice = gate.notice {
                        outcome(notice, gate: gate)
                    }
                }
                .frame(width: proxy.size.width, height: proxy.size.height, alignment: .bottom)
                .animation(TranscriberMotion.animation(TranscriberMotion.reveal, reduceMotion: reduceMotion),
                           value: gate.question != nil || context.model.discardQuestion != nil)
                // The one key monitor for both questions stands on the stack that stays, not on
                // a card inside its transition: a card fading out after its answer would still
                // own the window's keys, and the next Escape would reach a card that has no
                // question any more. It is active and owns the keys only while a question stands.
                .transcriberKeyMonitor(isActive: questionStands, ownsKeys: questionStands) { command, _ in
                    questionKey(command, gate: gate, model: context.model)
                }
            }
            .background(CalendarUndoKey(canUndo: { gate.canUndo }, undo: { gate.undo() })
                .frame(width: 0, height: 0)
                .accessibilityHidden(true))
            .onChange(of: context.data.inputs.events + context.data.allDayEvents) { _, events in
                gate.eventsChanged(events)
            }
        }
    }

    /// The standing question answers the key, the discard question first as the stack draws it
    /// first; with no question standing the key goes on to the window unchanged.
    private func questionKey(_ command: TranscriberListCommand, gate: CalendarScreenCommit,
                             model: CalendarScreenModel) -> Bool {
        if model.discardQuestion != nil {
            switch command {
            case .escape: answerDiscard(.cancel, model: model)
            case .activate:
                guard let answer = model.discardQuestion?.defaultAnswer else { return true }
                answerDiscard(answer, model: model)
            default: return false
            }
            return true
        }
        if gate.question != nil { return key(command, gate: gate) }
        return false
    }

    private func key(_ command: TranscriberListCommand, gate: CalendarScreenCommit) -> Bool {
        switch command {
        case .escape: gate.answer(.cancel)
        case .activate:
            guard let answer = gate.question?.defaultAnswer else { return true }
            gate.answer(answer)
        case .moveUp: gate.stepSpan(-1)
        case .moveDown: gate.stepSpan(1)
        case .itemMenu, .shortcut: return false
        }
        return true
    }

    /// Keep editing takes the cancel answer; anything else discards the draft and runs the drop
    /// that waited.
    private func answerDiscard(_ answer: CalendarQuestion.Answer, model: CalendarScreenModel) {
        if answer == .cancel { model.keepEditing() } else { model.discardDraft() }
    }

    private func refusal(_ failure: CalendarCommitFailure, gate: CalendarScreenCommit, width: CGFloat) -> some View {
        TranscriberNotice(
            style: .failure, presentation: .outcome, message: failure.message,
            actionTitle: failure.canRetry ? CalendarQuestionCopy.tryAgain : nil,
            action: failure.canRetry ? { gate.retry() } : nil,
            onDismiss: { gate.dismissFailure() })
            .frame(width: min(rem(CalendarScreenQuestionCard.widthPoints),
                              max(0, width - TranscriberTheme.spacing32)))
            .padding(TranscriberTheme.spacing16)
    }

    private func outcome(_ notice: CalendarCommitNotice, gate: CalendarScreenCommit) -> some View {
        TranscriberNotice(
            style: .success, presentation: .outcome, message: notice.message,
            actionTitle: notice.canUndo ? CalendarQuestionCopy.undo : nil,
            action: notice.canUndo ? { gate.undo() } : nil,
            onDismiss: { gate.dismissNotice() })
            .fixedSize()
            .padding(TranscriberTheme.spacing16)
            .task(id: notice.id) {
                try? await Task.sleep(for: .seconds(8))
                if !Task.isCancelled { gate.dismissNotice() }
            }
    }
}

// MARK: - 3. COMMAND-Z
/// Command-Z while the caret is in no text. The Edit menu owns the key, so the page's key
/// monitor never sees it, and a field keeps its own undo.
private struct CalendarUndoKey: NSViewRepresentable {
    let canUndo: () -> Bool
    let undo: () -> Void

    func makeNSView(context: Context) -> Monitor { Monitor() }

    func updateNSView(_ view: Monitor, context: Context) {
        view.canUndo = canUndo
        view.undo = undo
    }

    static func dismantleNSView(_ view: Monitor, coordinator: ()) { view.stop() }

    final class Monitor: NSView {
        var canUndo: (() -> Bool)?
        var undo: (() -> Void)?
        private var monitor: Any?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            stop()
            guard window != nil else { return }
            monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                guard let self else { return event }
                return MainActor.assumeIsolated { self.takes(event) ? nil : event }
            }
        }

        func stop() {
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
        }

        private func takes(_ event: NSEvent) -> Bool {
            guard let window, event.window === window, window.attachedSheet == nil,
                  event.modifierFlags.intersection(.deviceIndependentFlagsMask) == .command,
                  event.charactersIgnoringModifiers == "z", !(window.firstResponder is NSTextView),
                  canUndo?() == true else { return false }
            undo?()
            return true
        }
    }
}

// MARK: - 4. RIGHT CLICK MENU
/// The rows of the right click menu of one event, for the grid and the month to hang on their
/// blocks: answer, calendar, copy and delete, each only where the account allows it.
@MainActor
enum CalendarScreenBlockMenu {
    static func sections(for event: UnifiedCalendarEvent, context: CalendarScreenContext) -> [TranscriberActionSection] {
        let isMac = event.source == .eventKit
        let consented = isMac || (event.accountID.map {
            context.appState.calendarAccountWriteConsent[$0] == true
        } ?? false)
        var sections: [TranscriberActionSection] = []
        // Add to meetings stays in the menu of an event no meeting stands behind; it writes the
        // library, not the provider, so no consent guards it. It is never the main action.
        if !event.isAllDay, event.endDate > context.now,
           CalendarScreenEventRules.isPlain(event, plainKeys: context.data.inputs.plainEventKeys) {
            sections.append(TranscriberActionSection(
                id: "meeting",
                actions: [TranscriberAction(
                    id: "add-to-meetings", title: CalendarCopy.DetailPane.addToMeetings, symbol: "plus") {
                        context.controller.createMeetingFromCalendarEvent(event, folderID: nil)
                        context.model.reload()
                    }]))
        }
        guard consented else { return sections }
        let gate = context.gate
        let slot = CalendarEditSlot(start: event.startDate, end: event.endDate, isAllDay: event.isAllDay)
        if !isMac, event.myResponse != nil, event.endDate > context.now {
            let answers: [(CalendarEventResponse, String)] = [
                (.accepted, CalendarCopy.EventEditor.yes), (.tentative, CalendarCopy.EventEditor.maybe),
                (.declined, CalendarCopy.EventEditor.no),
            ]
            sections.append(TranscriberActionSection(
                id: "answer", title: CalendarCopy.EventEditor.going,
                actions: answers.map { response, label in
                    var action = TranscriberAction(id: "answer-\(label)", title: label, symbol: "") {
                        gate.submit(CalendarEditProposal(kind: .answer, event: event, response: response))
                    }
                    action.isChosen = event.myResponse == response
                    action.symbol = action.isChosen ? "checkmark" : ""
                    return action
                }))
        }
        var actions: [TranscriberAction] = []
        if event.canModify, let move = moveAction(event, context: context) { actions.append(move) }
        if event.canModify {
            actions.append(TranscriberAction(
                id: "edit", title: CalendarScreenPanelCopy.editEvent, symbol: "pencil"
            ) { gate.submit(CalendarEditProposal(kind: .edit, event: event, old: slot, draft: CalendarEventDraft(event))) })
        }
        actions.append(TranscriberAction(id: "duplicate", title: CalendarScreenPanelCopy.duplicate, symbol: "doc.on.doc") {
            gate.submit(CalendarEditProposal(
                kind: .create, event: event, old: slot, new: slot, isCopy: true, draft: CalendarEventDraft(event)))
        })
        if event.canModify {
            actions.append(TranscriberAction(
                id: "delete", title: CalendarScreenPanelCopy.removeWord(for: event), symbol: "trash", role: .destructive
            ) { gate.submit(CalendarEditProposal(kind: .delete, event: event, old: slot)) })
        }
        sections.append(TranscriberActionSection(id: "event", actions: actions))
        return sections
    }

    /// The other calendars of the same account. Outlook moves no event, so it has no row.
    private static func moveAction(_ event: UnifiedCalendarEvent, context: CalendarScreenContext) -> TranscriberAction? {
        guard event.source != .microsoftCalendar else { return nil }
        let account = event.source == .eventKit ? CalendarScreenTargets.macAccount.id : event.accountID
        let others = CalendarScreenTargets.all(appState: context.appState, controller: context.controller)
            .filter { $0.account.id == account && $0.calendar.id != event.calendarID }
        guard !others.isEmpty else { return nil }
        var action = TranscriberAction(id: "calendar", title: CalendarCopy.Shared.calendar, symbol: "calendar") {}
        action.children = [TranscriberActionSection(id: "calendars", actions: others.map { target in
            TranscriberAction(id: "move-\(target.calendar.id)", title: target.calendar.displayName, symbol: "") {
                context.gate.submit(CalendarEditProposal(
                    kind: .edit, event: event, draft: CalendarEventDraft(event), target: target))
            }
        })]
        return action
    }
}
