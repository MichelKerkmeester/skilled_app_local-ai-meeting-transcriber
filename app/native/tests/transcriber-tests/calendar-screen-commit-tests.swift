// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Commit Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The questions before a write, counted at the fake provider: nothing that mails a guest or
// reaches a series leaves before it was answered. Every account, event and address is invented.
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
private final class GateRig {
    let fixture: Fixture
    let provider = FakeCalendarProvider()
    let mac = FakeMacStore()
    let model = CalendarScreenModel(store: nil)
    let gate: CalendarScreenCommit
    var announced: [CalendarEventChange] = []

    init(consented: Bool = true) throws {
        fixture = try .make()
        let accounts = [WriteFixture.google, WriteFixture.outlook]
        fixture.controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: accounts)
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil, initialConsent: consented ? [WriteFixture.google.id: true, WriteFixture.outlook.id: true] : [:])
        fixture.controller.refreshCalendarAccounts()
        gate = CalendarScreenCommit(
            appState: fixture.appState, controller: fixture.controller, model: model,
            writer: WriteFixture.writer(provider, mac: mac), store: nil)
        gate.announce = { [weak self] in self?.announced.append($0) }
    }

    var writes: [FakeCalendarProvider.Request] { provider.writes }

    func google(guests: Bool = false, extra: CalendarFields = [:]) -> UnifiedCalendarEvent {
        provider.events["evt1"] = WriteFixture.googleEvent(guests: guests, extra: extra)
        return WriteFixture.unified(google: provider.events["evt1"]!)
    }

    func outlook(guests: Bool = false, extra: CalendarFields = [:]) -> UnifiedCalendarEvent {
        provider.events["evt1"] = WriteFixture.outlookEvent(guests: guests, extra: extra)
        return WriteFixture.unified(outlook: provider.events["evt1"]!)
    }

    /// One occurrence of a weekly Google series, with the series held beside it.
    func series(guests: Bool = false) -> UnifiedCalendarEvent {
        provider.events["series1"] = WriteFixture.googleEvent(
            guests: guests, extra: ["id": "series1", "recurrence": ["RRULE:FREQ=WEEKLY"]])
        provider.events["evt1"] = WriteFixture.googleEvent(guests: guests, extra: [
            "recurringEventId": "series1", "originalStartTime": ["dateTime": "2027-01-11T10:00:00Z"],
        ])
        return WriteFixture.unified(google: provider.events["evt1"]!)
    }

    func move(_ event: UnifiedCalendarEvent, by seconds: TimeInterval = 3600) -> CalendarEditProposal {
        CalendarEditProposal(
            kind: .move, event: event,
            old: CalendarEditSlot(start: event.startDate, end: event.endDate),
            new: CalendarEditSlot(
                start: event.startDate.addingTimeInterval(seconds), end: event.endDate.addingTimeInterval(seconds)))
    }

    func answer(_ answer: CalendarQuestion.Answer) async {
        gate.answer(answer)
        await gate.work?.value
    }

    func submit(_ proposal: CalendarEditProposal) async {
        gate.submit(proposal)
        await gate.work?.value
    }

    func undo() async {
        gate.undo()
        await gate.work?.value
    }

    func choice(_ answer: CalendarQuestion.Answer) -> CalendarQuestion.Choice? {
        gate.question?.choices.first { $0.answer == answer }
    }
}

@Suite("CalendarCommit mail")
@MainActor
struct CalendarCommitMailTests {
    @Test("a change to an event with guests reaches no provider before the answer, and asks every time")
    func asksEveryTime() async throws {
        let rig = try GateRig()
        let event = rig.google(guests: true)
        await rig.submit(rig.move(event))
        #expect(rig.provider.requests.isEmpty)
        #expect(rig.gate.question?.title == "Send the update to 1 guest?")
        #expect(rig.gate.question?.defaultAnswer == .send)
        #expect(rig.gate.question?.warnings == [CalendarCopy.Write.quietLimit])
        #expect(rig.model.pending.count == 1)

        await rig.answer(.quiet)
        #expect(rig.writes.map(\.query) == ["sendUpdates=none"])

        let now = rig.google(guests: true)
        await rig.submit(rig.move(now))
        #expect(rig.writes.count == 1)
        #expect(rig.gate.question != nil)
        await rig.answer(.send)
        #expect(rig.writes.map(\.query) == ["sendUpdates=none", "sendUpdates=all"])
    }

    @Test("cancel writes nothing and puts the block back")
    func cancel() async throws {
        let rig = try GateRig()
        await rig.submit(rig.move(rig.google(guests: true)))
        await rig.answer(.cancel)
        #expect(rig.provider.requests.isEmpty)
        #expect(rig.gate.question == nil)
        #expect(rig.model.pending.isEmpty)
    }

    @Test("a guest list of only oneself asks nothing")
    func onlyOneself() async throws {
        let rig = try GateRig()
        let event = rig.google(extra: ["attendees": [["email": "me@example.com", "self": true]]])
        await rig.submit(rig.move(event))
        #expect(rig.gate.question == nil)
        #expect(rig.writes.map(\.query) == ["sendUpdates=none"])
    }

    @Test("a new event with guests asks to send the invitations")
    func invitations() async throws {
        let rig = try GateRig()
        let target = CalendarEventWriteTarget(
            account: WriteFixture.google, calendar: WriteFixture.calendar(WriteFixture.google.id))
        let draft = WriteFixture.newDraft(guests: ["guest@example.com"])
        await rig.submit(CalendarEditProposal(kind: .create, draft: draft, target: target))
        #expect(rig.writes.isEmpty)
        #expect(rig.gate.question?.title == "Send invitations to 1 guest?")
        #expect(rig.choice(.send)?.title == CalendarQuestionCopy.sendInvite)
        await rig.answer(.send)
        #expect(rig.writes.map(\.query) == ["conferenceDataVersion=1&sendUpdates=all"])
    }

    @Test("an answer to an invitation is asked about before it is sent")
    func answers() async throws {
        let rig = try GateRig()
        let event = rig.google(guests: true)
        await rig.submit(CalendarEditProposal(kind: .answer, event: event, response: .declined))
        #expect(rig.writes.isEmpty)
        #expect(rig.gate.question?.title == CalendarQuestionCopy.answerTitle)
        await rig.answer(.quiet)
        #expect(rig.writes.map(\.query) == ["sendUpdates=none"])
    }

    @Test("a cancel with guests reaches no provider before the answer, and asks every time")
    func cancelWithGuests() async throws {
        let rig = try GateRig()
        let event = rig.google(guests: true)
        let proposal = CalendarEditProposal(kind: .delete, event: event)
        await rig.submit(proposal)
        #expect(rig.provider.requests.isEmpty, "nothing reaches the provider before the answer")
        #expect(rig.gate.question?.title == "Delete and tell 1 guest?")
        await rig.answer(.cancel)
        #expect(rig.provider.requests.isEmpty, "a cancel writes nothing")
        // No answer is remembered: a second cancel asks again.
        await rig.submit(proposal)
        #expect(rig.gate.question?.title == "Delete and tell 1 guest?")
        await rig.answer(.send)
        #expect(rig.writes.map(\.query) == ["sendUpdates=all"])
    }
}

@Suite("CalendarCommit limits")
@MainActor
struct CalendarCommitLimitTests {
    @Test("a copy without a writable source asks for the destination in the form")
    func copyDestination() async throws {
        let rig = try GateRig()
        let event = rig.google(extra: ["visibility": "private"])
        let slot = CalendarEditSlot(start: event.startDate, end: event.endDate)
        await rig.submit(CalendarEditProposal(
            kind: .create, event: event, new: slot, isCopy: true, draft: CalendarEventDraft(event)))
        guard case .draft(let draft) = rig.model.panelContent else {
            Issue.record("The destination needs a choice")
            return
        }
        #expect(draft.event.isPrivate == true)
        #expect(draft.event.guests == nil)
        #expect(rig.writes.isEmpty)
    }

    @Test("Outlook always mails a moved series of guests, so the quiet button is off and says why")
    func outlookQuietIsOff() async throws {
        let rig = try GateRig()
        let event = rig.outlook(guests: true)
        await rig.submit(rig.move(event))
        #expect(rig.choice(.quiet)?.isEnabled == false)
        #expect(rig.gate.question?.warnings.contains(CalendarCopy.Write.mayMail) == true)
        await rig.answer(.quiet)
        #expect(rig.writes.isEmpty)
        #expect(rig.gate.question != nil)
    }

    @Test("an organizer's Outlook delete with guests is never quiet, and Return keeps the event")
    func outlookDelete() async throws {
        let rig = try GateRig()
        let event = rig.outlook(guests: true)
        await rig.submit(CalendarEditProposal(kind: .delete, event: event))
        #expect(rig.choice(.quiet)?.isEnabled == false)
        #expect(rig.gate.question?.warnings == [CalendarCopy.Write.outlookMails, CalendarQuestionCopy.noQuietWayBack])
        #expect(rig.gate.question?.defaultAnswer == .cancel)
        #expect(rig.writes.isEmpty)
        await rig.answer(.send)
        // Outlook's cancel, which mails the guests, as the card said it would.
        #expect(rig.writes.map(\.path.localizedLowercase).map { $0.hasSuffix("/cancel") } == [true])
    }

    @Test("the Settings popover says Outlook mails the guests before an organizer deletes")
    func outlookDeleteInPopover() throws {
        let rig = try GateRig()
        func notice(_ event: UnifiedCalendarEvent) throws -> String? {
            try #require(rig.fixture.controller.makeCalendarEventEditorModel(for: event)).deleteNotice
        }
        #expect(try notice(rig.outlook(guests: true)) == CalendarCopy.Write.outlookMails)
        #expect(try notice(rig.outlook()) == nil)
        #expect(try notice(rig.google(guests: true)) == nil)
    }

    @Test("Return takes a choice that is on, on every card")
    func returnTakesAChoiceThatIsOn() async throws {
        let rig = try GateRig()
        let proposals = [
            rig.move(rig.google(guests: true)), rig.move(rig.outlook(guests: true)), rig.move(rig.series(guests: true)),
            CalendarEditProposal(kind: .delete, event: rig.outlook(guests: true)),
            CalendarEditProposal(kind: .delete, event: rig.google()),
        ]
        for proposal in proposals {
            await rig.submit(proposal)
            let card = try #require(rig.gate.question)
            let taken = card.choices.filter { $0.answer == card.defaultAnswer }
            #expect(taken.map(\.isEnabled) == [true], "\(card.title)")
            await rig.answer(.cancel)
        }
        #expect(rig.writes.isEmpty)
    }

    @Test("the line of a calendar that cannot be read has one full stop after the reason")
    func readFailureLine() {
        for reason in ["The service did not answer", "The service did not answer."] {
            #expect(CalendarCopy.Page.failureLine(reason) == "The service did not answer. Recorded meetings still show.")
        }
    }

    @Test("Outlook refusing to move an occurrence past its neighbour is said in plain words")
    func occurrenceOrder() async throws {
        let rig = try GateRig()
        let event = rig.outlook()
        rig.provider.refusesNext = 400
        rig.provider.refusalCode = "ErrorOccurrenceCrossingBoundary"
        await rig.submit(rig.move(event))
        #expect(rig.gate.failure?.message.contains(CalendarCopy.Write.occurrenceOrder) == true)
    }

    @Test("Google refusing the calendar list is told apart from another refusal")
    func calendarListRefused() {
        let scope = Data(#"{"error":{"status":"PERMISSION_DENIED","details":[{"reason":"ACCESS_TOKEN_SCOPE_INSUFFICIENT"}]}}"#.utf8)
        let limit = Data(#"{"error":{"errors":[{"reason":"rateLimitExceeded"}]}}"#.utf8)
        #expect(GoogleCalendarClientError.refusesCalendarList(status: 403, body: scope))
        #expect(!GoogleCalendarClientError.refusesCalendarList(status: 403, body: limit))
        #expect(!GoogleCalendarClientError.refusesCalendarList(status: 401, body: scope))
        #expect(GoogleCalendarClientError.calendarListRefused.errorDescription
            == "Google did not allow reading your calendar list.")
    }

    @Test("a delete without guests asks once, and Return never deletes")
    func deleteQuestion() async throws {
        let rig = try GateRig()
        await rig.submit(CalendarEditProposal(kind: .delete, event: rig.google()))
        #expect(rig.gate.question?.title == "Delete Sample review?")
        #expect(rig.gate.question?.defaultAnswer == .cancel)
        #expect(rig.writes.isEmpty)
        await rig.answer(.delete)
        #expect(rig.writes.map(\.method) == ["DELETE"])
    }

    @Test("a view only account and another person's event are turned away with a sentence")
    func refusals() async throws {
        let readOnly = try GateRig(consented: false)
        await readOnly.submit(readOnly.move(readOnly.google(guests: true)))
        #expect(readOnly.gate.question == nil)
        #expect(readOnly.gate.failure?.message == CalendarClientError.writeNotConsented.localizedDescription)
        #expect(readOnly.provider.requests.isEmpty)

        let rig = try GateRig()
        var theirs = rig.google(guests: true)
        theirs.canModify = false
        await rig.submit(rig.move(theirs))
        #expect(rig.gate.failure?.message == CalendarCopy.Write.notYours)
        #expect(rig.model.pending.isEmpty)
        #expect(rig.provider.requests.isEmpty)
    }
}

@Suite("CalendarCommit series")
@MainActor
struct CalendarCommitSeriesTests {
    @Test("an edit of all events keeps the chosen folder on the series")
    func seriesFolder() async throws {
        let rig = try GateRig()
        let store = rig.fixture.controller.dictationStore
        let folder = try store.createFolder(name: "Sample")
        let event = rig.series()
        var draft = CalendarEventDraft(event)
        draft.title = "Updated"
        await rig.submit(CalendarEditProposal(
            kind: .edit, event: event, draft: draft, folderID: folder, setsFolder: true))
        rig.gate.choose(span: .series)
        await rig.answer(.proceed)
        let next = CalendarOccurrenceReference(
            provider: .googleCalendar, calendarID: "primary", eventID: "other", seriesID: "series1",
            originalStartTime: event.startDate.addingTimeInterval(604800))
        #expect(CalendarEventFolder.folderID(for: next, store: store) == folder)
    }

    @Test("a repeating event asks its scope, and the form's send choice names the button")
    func asksSpanFirst() async throws {
        let rig = try GateRig()
        let event = rig.series(guests: true)
        await rig.submit(rig.move(event))
        #expect(rig.gate.question?.title == CalendarQuestionCopy.changeSeries)
        #expect(rig.gate.question?.span == .occurrence)
        #expect(rig.gate.question?.scopes.map(\.isEnabled) == [true, false, true])
        #expect(rig.gate.question?.scopes[1].reason == CalendarCopy.Write.noFollowing)
        #expect(rig.choice(.proceed)?.title == CalendarQuestionCopy.proceed)
        rig.gate.choose(span: .following)
        #expect(rig.gate.question?.span == .occurrence)
        rig.gate.stepSpan(1)
        #expect(rig.gate.question?.span == .series)
        await rig.answer(.proceed)
        // The mail question still stands before the write.
        #expect(rig.writes.isEmpty)
        await rig.answer(.quiet)
        #expect(rig.writes.map(\.path) == ["/calendar/v3/calendars/primary/events/series1"])

        let form = try GateRig()
        var proposal = form.move(form.series(guests: true))
        proposal.mailChoice = true
        await form.submit(proposal)
        #expect(form.gate.question?.title == CalendarQuestionCopy.changeSeries)
        #expect(form.choice(.proceed)?.title == CalendarQuestionCopy.sendUpdate)
        await form.answer(.proceed)
        #expect(form.writes.map(\.query) == ["sendUpdates=all"])
    }

    @Test("deleting one occurrence without guests takes one card")
    func deleteOccurrence() async throws {
        let rig = try GateRig()
        await rig.submit(CalendarEditProposal(kind: .delete, event: rig.series()))
        #expect(rig.gate.question?.title == CalendarQuestionCopy.deleteSeries)
        #expect(rig.gate.question?.defaultAnswer == nil)
        await rig.answer(.delete)
        #expect(rig.writes.map(\.path) == ["/calendar/v3/calendars/primary/events/evt1"])
    }
}

@Suite("CalendarCommit undo and failures")
@MainActor
struct CalendarCommitUndoTests {
    @Test("two presses on Duplicate make only one copy while saving")
    func duplicatePress() async throws {
        let rig = try GateRig()
        let event = rig.google()
        let target = CalendarEventWriteTarget(
            account: WriteFixture.google, calendar: WriteFixture.calendar(WriteFixture.google.id))
        for _ in 0..<2 {
            rig.gate.submit(CalendarEditProposal(
                kind: .create, event: event, isCopy: true, draft: CalendarEventDraft(event), target: target))
        }
        #expect(rig.model.pending.count == 1)
        await rig.gate.work?.value
        #expect(rig.writes.count == 1)
    }

    @Test("undoing a mailed change asks again before it mails anyone")
    func undoAsks() async throws {
        let rig = try GateRig()
        await rig.submit(rig.move(rig.google(guests: true)))
        await rig.answer(.send)
        #expect(rig.gate.notice?.canUndo == true)
        await rig.undo()
        #expect(rig.writes.count == 1)
        #expect(rig.gate.question?.title == CalendarQuestionCopy.undoTitle)
        await rig.answer(.cancel)
        #expect(rig.writes.count == 1)
        await rig.undo()
        await rig.answer(.send)
        #expect(rig.writes.count == 2)
        #expect(rig.writes.last?.query == "sendUpdates=all")
    }

    @Test("undoing a quiet change writes it back without mail and without a question")
    func undoQuietly() async throws {
        let rig = try GateRig()
        await rig.submit(rig.move(rig.google()))
        await rig.undo()
        #expect(rig.gate.question == nil)
        #expect(rig.writes.count == 2)
        #expect(rig.writes.last?.query == "sendUpdates=none")
    }

    @Test("a refused write puts the block back and Try again makes it once")
    func tryAgain() async throws {
        let rig = try GateRig()
        let proposal = rig.move(rig.google())
        rig.provider.refusesNext = 500
        await rig.submit(proposal)
        #expect(rig.gate.failure?.canRetry == true)
        #expect(rig.model.pending.isEmpty)
        #expect(rig.announced.isEmpty)
        rig.gate.retry()
        await rig.gate.work?.value
        #expect(rig.gate.failure == nil)
        #expect(rig.writes.count == 2)
        #expect(rig.announced.count == 1)
    }

    @Test("a second drag of a waiting event takes the place of the first")
    func secondDrag() async throws {
        let rig = try GateRig()
        let event = rig.google(guests: true)
        await rig.submit(rig.move(event, by: 3600))
        await rig.submit(rig.move(event, by: 7200))
        #expect(rig.model.pending.map(\.new?.start) == [event.startDate.addingTimeInterval(7200)])
        await rig.answer(.quiet)
        #expect(rig.writes.count == 1)
        #expect(rig.gate.question == nil)
    }

    @Test("a second proposal waits for the card of the first")
    func queue() async throws {
        let rig = try GateRig()
        let event = rig.google(guests: true)
        await rig.submit(rig.move(event))
        let draft = WriteFixture.newDraft()
        let target = CalendarEventWriteTarget(
            account: WriteFixture.google, calendar: WriteFixture.calendar(WriteFixture.google.id))
        await rig.submit(CalendarEditProposal(kind: .create, draft: draft, target: target))
        #expect(rig.writes.isEmpty)
        #expect(rig.model.pending.count == 2)
        await rig.answer(.cancel)
        await rig.gate.work?.value
        #expect(rig.writes.map(\.method) == ["POST"])
    }

    @Test("an event changed while the card is open drops the question")
    func changedWhileAsked() async throws {
        let rig = try GateRig()
        let event = rig.google(guests: true)
        await rig.submit(rig.move(event))
        var changed = WriteFixture.googleEvent(guests: true)
        changed["summary"] = "Renamed elsewhere"
        rig.gate.eventsChanged([WriteFixture.unified(google: changed)])
        #expect(rig.gate.question == nil)
        #expect(rig.gate.failure?.message == CalendarQuestionCopy.changedWhileAsked)
        #expect(rig.writes.isEmpty)
    }
}

@Suite("CalendarCommit leaving card")
@MainActor
struct CalendarCommitLeaveCardTests {
    /// A changed new draft with guests in the panel, on a calendar that may write.
    private func openDraft(_ rig: GateRig, guests: [CalendarDraftGuest], target: CalendarEventWriteTarget? = nil) {
        let start = WriteFixture.date("2027-01-11T16:00:00Z")
        rig.model.startDraft(in: CalendarEditSlot(start: start, end: start.addingTimeInterval(1800)))
        rig.model.editDraft {
            $0.event.title = "Lantern planning"
            $0.event.guests = guests.isEmpty ? nil : guests
            $0.target = target
        }
    }

    private func googleCalendar(_ rig: GateRig) {
        rig.fixture.controller.calendarAnswers.setCalendars(
            [WriteFixture.calendar(WriteFixture.google.id)], for: WriteFixture.google.id)
    }

    @Test("the leave card stands in row order, and only Keep editing carries the default look")
    func leaveCardOrderAndFaces() async throws {
        let rig = try GateRig()
        googleCalendar(rig)
        openDraft(rig, guests: [CalendarDraftGuest(email: "jordan@example.com", name: "Jordan Vale")])
        rig.model.clearChoice()
        let card = try #require(rig.gate.question)
        // Row order, left to right: Discard, Keep editing, Save without mail, Send invite.
        #expect(card.choices.map(\.title) == [
            CalendarQuestionCopy.discard, CalendarQuestionCopy.keepEditing,
            CalendarQuestionCopy.saveWithoutMail, CalendarQuestionCopy.sendInvite,
        ])
        #expect(card.choices.map(\.role) == [.destructive, .primary, .secondary, .secondary])
        #expect(card.defaultAnswer == .cancel)
        #expect(card.choices.filter(\.isDefault).map(\.title) == [CalendarQuestionCopy.keepEditing])
        #expect(rig.provider.writes.isEmpty)
    }

    @Test("where the provider refuses a quiet write, the leave card has no such button")
    func outlookLeaveHasNoQuietButton() async throws {
        let rig = try GateRig()
        let calendar = WriteFixture.calendar(WriteFixture.outlook.id)
        rig.fixture.controller.calendarAnswers.setCalendars([calendar], for: WriteFixture.outlook.id)
        let target = CalendarEventWriteTarget(account: WriteFixture.outlook, calendar: calendar)
        openDraft(rig, guests: [CalendarDraftGuest(email: "jordan@example.com")], target: target)
        guard case .draft(let draft) = rig.model.panelContent else {
            Issue.record("no draft")
            return
        }
        #expect(rig.gate.quietRefused(for: draft) == true)
        rig.model.clearChoice()
        let card = try #require(rig.gate.question)
        #expect(card.choices.map(\.answer) == [.delete, .cancel, .send])
        #expect(card.choices.allSatisfy { $0.answer != .quiet })
        #expect(rig.provider.writes.isEmpty)
        // Google allows the quiet way, so its card keeps the button.
        let google = try GateRig()
        googleCalendar(google)
        openDraft(google, guests: [CalendarDraftGuest(email: "jordan@example.com")])
        guard case .draft(let googleDraft) = google.model.panelContent else {
            Issue.record("no draft")
            return
        }
        #expect(google.gate.quietRefused(for: googleDraft) == false)
        google.model.clearChoice()
        #expect(google.gate.question?.choices.contains { $0.answer == .quiet } == true)
    }

    @Test("the leave card tells updated guests and warns only about the quiet way")
    func leaveCardWords() async throws {
        let rig = try GateRig()
        googleCalendar(rig)
        let event = rig.google(guests: true)
        rig.model.choose(.draft(CalendarScreenFormModel.editing(event, folderID: nil)))
        rig.model.editDraft { $0.event.title = "Other words" }
        rig.model.clearChoice()
        let card = try #require(rig.gate.question)
        // An update tells the guests who stand; it does not invite them.
        #expect(card.message.contains("will be told") == true)
        #expect(card.message.contains("is invited") == false)
        #expect(card.warnings == [CalendarCopy.Write.quietLimit])
        #expect(CalendarCopy.Write.quietLimit == "Without mail, guests outside Google may not see this.")
        // A new invitation still invites.
        let new = try GateRig()
        googleCalendar(new)
        openDraft(new, guests: [CalendarDraftGuest(email: "jordan@example.com", name: "Jordan Vale")])
        new.model.clearChoice()
        let invite = try #require(new.gate.question)
        #expect(invite.message.contains("Jordan is invited.") == true)
    }
}

@Suite("CalendarCommit free cell")
@MainActor
struct CalendarCommitFreeCellTests {
    /// The proposal the free cell of the all day row hands over, as CalendarScreenStripCell
    /// builds it: an all day draft on the clicked day, through the drag receiver.
    private func cellProposal(day: Date) -> CalendarEditProposal {
        let start = Calendar.current.startOfDay(for: day)
        let end = Calendar.current.date(byAdding: .day, value: 1, to: start)!
        let slot = CalendarEditSlot(start: start, end: end, isAllDay: true)
        var draft = CalendarEventDraft()
        draft.start = start
        draft.end = end
        draft.isAllDay = true
        return CalendarEditProposal(kind: .create, new: slot, draft: draft)
    }

    private func openChangedDraft(_ rig: GateRig, guests: [CalendarDraftGuest]) {
        rig.fixture.controller.calendarAnswers.setCalendars(
            [WriteFixture.calendar(WriteFixture.google.id)], for: WriteFixture.google.id)
        let start = WriteFixture.date("2027-01-11T16:00:00Z")
        rig.model.startDraft(in: CalendarEditSlot(start: start, end: start.addingTimeInterval(1800)))
        rig.model.editDraft {
            $0.event.title = "Lantern planning"
            $0.event.guests = guests.isEmpty ? nil : guests
        }
    }

    @Test("a click on the free all day cell saves a changed draft without guests, then opens the all day draft")
    func freeCellSavesChangedDraft() async throws {
        let rig = try GateRig()
        openChangedDraft(rig, guests: [])
        CalendarDragPageReceiver(model: rig.model, gate: rig.gate)
            .take(cellProposal(day: WriteFixture.date("2027-01-12T12:00:00Z")))
        await rig.gate.work?.value
        #expect(rig.writes.count == 1, "the standing draft did not save on the click")
        guard case .draft(let next) = rig.model.panelContent else {
            Issue.record("the all day draft did not open: \(rig.model.panelContent)")
            return
        }
        #expect(next.event.isAllDay == true)
        #expect(next.event.title.isEmpty, "the new draft carries over the old draft's words")
    }

    @Test("a click on the free all day cell asks before a changed draft with guests, and nothing is lost")
    func freeCellAsksWithGuests() async throws {
        let rig = try GateRig()
        openChangedDraft(rig, guests: [CalendarDraftGuest(email: "jordan@example.com")])
        CalendarDragPageReceiver(model: rig.model, gate: rig.gate)
            .take(cellProposal(day: WriteFixture.date("2027-01-12T12:00:00Z")))
        #expect(rig.gate.question != nil, "no question stood before the draft with guests")
        #expect(rig.writes.isEmpty, "a write ran before the question was answered")
        rig.gate.answer(.cancel)
        guard case .draft(let kept) = rig.model.panelContent else {
            Issue.record("the draft was lost: \(rig.model.panelContent)")
            return
        }
        #expect(kept.event.title == "Lantern planning")
        #expect(kept.event.guests?.map(\.email) == ["jordan@example.com"])
    }
}

@Suite("CalendarCommit form trash")
@MainActor
struct CalendarCommitFormTrashTests {
    @Test("a delete of the event whose form stands closes the form when it lands")
    func deleteClosesOpenForm() async throws {
        let rig = try GateRig()
        let event = rig.google()
        rig.model.choose(.draft(CalendarScreenFormModel.editing(event, folderID: nil)))
        // The trash sends the same delete the panel foot sends, with no id marked on the draft.
        await rig.submit(CalendarEditProposal(
            kind: .delete, event: event,
            old: CalendarEditSlot(start: event.startDate, end: event.endDate, isAllDay: event.isAllDay)))
        #expect(rig.gate.question != nil, "the delete asked no question")
        await rig.answer(.delete)
        #expect(rig.writes.map(\.method) == ["DELETE"])
        guard case .idle = rig.model.panelContent else {
            Issue.record("the form of the deleted event stayed open: \(rig.model.panelContent)")
            return
        }
    }
}
