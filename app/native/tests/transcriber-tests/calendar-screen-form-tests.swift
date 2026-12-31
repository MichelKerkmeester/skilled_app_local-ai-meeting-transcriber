// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Form Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Which fields each calendar takes, how typed words become a draft, the guest list and how a
// form reaches the gate. Every account, person and event is invented.
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
private enum FormFixture {
    static func calendar(_ meeting: String? = nil) -> CalendarAccountCalendar {
        CalendarAccountCalendar(
            id: "primary", accountID: "a", name: "Sample", isPrimary: true, colorHex: nil, accessRole: "writer",
            onlineMeetingProvider: meeting)
    }

    static func date(_ day: Int, _ hour: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: day, hour: hour))!
    }

    static func event(recurring: Bool = false, meetingURL: URL? = nil) -> UnifiedCalendarEvent {
        var event = UnifiedCalendarEvent(
            id: "e1", title: "Sample review", startDate: date(11, 10), endDate: date(11, 11), isAllDay: false,
            source: .googleCalendar, calendarID: "primary")
        event.isRecurring = recurring
        event.meetingURL = meetingURL
        event.guests = [
            CalendarEventGuest(email: "me@example.com", name: "Me", response: .accepted, isSelf: true,
                               isOrganizer: true, isOptional: false),
            CalendarEventGuest(email: "jordan@example.com", name: "Jordan Vale", response: .accepted,
                               isSelf: false, isOrganizer: false, isOptional: false),
        ]
        return event
    }

    static func draft() -> CalendarScreenDraft {
        CalendarScreenDraft(slot: CalendarEditSlot(start: date(11, 10), end: date(11, 11)))
    }
}

@Suite("CalendarForm fields")
@MainActor
struct CalendarFormFieldTests {
    @Test("each provider shows only what the capability table gives it")
    func perProvider() {
        let google = CalendarFormFields.make(provider: .google, calendar: FormFixture.calendar("hangoutsMeet"))
        #expect(google.guests && google.visibility && google.reminderLimit?.count == 5)
        #expect(google.meetingLink == .offer(CalendarCopy.EventEditor.addGoogleMeet))

        let outlook = CalendarFormFields.make(provider: .microsoft, calendar: FormFixture.calendar("teamsForBusiness"))
        #expect(outlook.guests && outlook.visibility && outlook.reminderLimit?.count == 1)
        #expect(outlook.meetingLink == .offer(CalendarCopy.EventEditor.addTeamsMeeting))

        let mac = CalendarFormFields.make(provider: .apple, calendar: FormFixture.calendar())
        #expect(!mac.guests && !mac.visibility && mac.reminderLimit == nil)
        #expect(mac.meetingLink == .hidden)
    }

    @Test("a link that is there stays, and an Outlook event keeps its calendar")
    func existing() {
        let event = FormFixture.event(meetingURL: URL(string: "https://meet.google.com/a")!)
        let google = CalendarFormFields.make(
            provider: .google, calendar: FormFixture.calendar("hangoutsMeet"), original: event)
        #expect(google.meetingLink == .fixed(CalendarCopy.Write.linkStays))
        #expect(google.choosesCalendar)
        let outlook = CalendarFormFields.make(
            provider: .microsoft, calendar: FormFixture.calendar("teamsForBusiness"), original: event)
        #expect(outlook.meetingLink == .fixed(CalendarCopy.Write.meetingLinkStays))
        #expect(!outlook.choosesCalendar)
    }

    @Test("what the calendar cannot hold is not sent")
    func stripped() throws {
        var draft = FormFixture.draft()
        draft.event.guests = [CalendarDraftGuest(email: "guest@example.com")]
        draft.event.isPrivate = true
        draft.event.addMeet = true
        draft.event.reminders = [CalendarReminder(minutesBefore: 5), CalendarReminder(minutesBefore: 10)]
        let sent = try CalendarScreenFormModel.submission(
            draft, typed: CalendarTypedDates(),
            fields: CalendarFormFields.make(provider: .apple, calendar: FormFixture.calendar())).get()
        #expect(sent.event.guests == nil && sent.event.isPrivate == nil && !sent.event.addMeet)
        #expect(sent.event.reminders?.count == 2)
        let outlook = try CalendarScreenFormModel.submission(
            draft, typed: CalendarTypedDates(),
            fields: CalendarFormFields.make(provider: .microsoft, calendar: FormFixture.calendar())).get()
        #expect(outlook.event.reminders?.count == 1)
    }

    @Test("unreadable words and an end before the start are refused")
    func refused() {
        let draft = FormFixture.draft().event
        var typed = CalendarTypedDates()
        typed.startTime = .unreadable
        #expect(CalendarScreenFormModel.typedIn(draft, typed) == .failure(.unreadable))
        typed = CalendarTypedDates()
        typed.endTime = .readable(FormFixture.date(11, 9))
        #expect(CalendarScreenFormModel.typedIn(draft, typed) == .failure(.endsTooEarly))
    }

    @Test("the typed length reads minutes, hours and clock words, and refuses the rest")
    func typedLengthWords() {
        let accepted: [(String, TimeInterval)] = [
            ("45m", 2700), ("1h", 3600), ("90", 5400), ("1:30", 5400), ("1h 30m", 5400),
            ("1h30m", 5400), ("2h", 7200), ("0:45", 2700), ("90m", 5400), (" 1h ", 3600),
        ]
        for (text, seconds) in accepted {
            #expect(CalendarScreenFormModel.parseLength(text) == seconds, "\(text)")
        }
        for text in ["", "abc", "1:75", "1h30", "0m", "0", "-5", "1.5h", "h", "1:2:3", "30x", "1 h 30"] {
            #expect(CalendarScreenFormModel.parseLength(text) == nil, "\(text)")
        }
    }

    @Test("an all day draft ends at the midnight after its last day, typed or not")
    func allDay() throws {
        var draft = FormFixture.draft().event
        CalendarScreenFormModel.setAllDay(true, in: &draft)
        #expect(draft.start == FormFixture.date(11))
        #expect(draft.end == FormFixture.date(12))
        #expect(try CalendarScreenFormModel.typedIn(draft, CalendarTypedDates()).get().end == FormFixture.date(12))
        var typed = CalendarTypedDates()
        typed.endDay = .readable(FormFixture.date(13))
        let read = try CalendarScreenFormModel.typedIn(draft, typed).get()
        #expect(read.start == FormFixture.date(11) && read.end == FormFixture.date(14))
        #expect(CalendarScreenFormModel.lastDay(of: read) == FormFixture.date(13))
    }

    @Test("a repeating event keeps its rule unless another is picked")
    func repeats() {
        var draft = FormFixture.draft()
        #expect(CalendarScreenFormModel.repeatChoices(for: draft).first?.value == .unchanged)
        draft.original = FormFixture.event(recurring: true)
        let choices = CalendarScreenFormModel.repeatChoices(for: draft)
        #expect(choices.prefix(2).map(\.value) == [.unchanged, .never])
        #expect(choices.contains { $0.title == "Every week on Monday" })
    }
}

@Suite("CalendarForm dropping a draft")
@MainActor
struct CalendarFormDropTests {
    private static let slot = CalendarEditSlot(start: FormFixture.date(11, 10), end: FormFixture.date(11, 11))

    /// A new draft on the slot with a typed title, as the form leaves it.
    private static func filled(_ model: CalendarScreenModel) {
        model.startDraft(in: slot)
        guard case .draft(var draft) = model.panelContent else {
            Issue.record("no draft")
            return
        }
        draft.event.title = "Typed title"
        model.updateDraft(draft)
    }

    @Test("a filled new draft is not dropped without a word, and an empty one goes quietly")
    func filledDraftStays() {
        // An empty new draft goes away without a word.
        let empty = CalendarScreenModel(store: nil)
        empty.startDraft(in: Self.slot)
        empty.clearChoice()
        #expect(!empty.holdsDraft, "an empty draft did not go away")
        // A new draft with anything typed asks before it is dropped.
        let filled = CalendarScreenModel(store: nil)
        Self.filled(filled)
        filled.clearChoice()
        #expect(filled.holdsDraft, "a filled draft was dropped without a question")
        // The same when another item is chosen beside it.
        let clicked = CalendarScreenModel(store: nil)
        Self.filled(clicked)
        clicked.choose(.block(.event("someone-else")))
        #expect(clicked.holdsDraft, "a click elsewhere dropped the filled draft without a question")
        // And when another draft would take its place.
        let replaced = CalendarScreenModel(store: nil)
        Self.filled(replaced)
        replaced.startDraft(in: CalendarEditSlot(start: FormFixture.date(11, 12), end: FormFixture.date(11, 13)))
        #expect(replaced.holdsDraft, "a new draft replaced the filled one without a question")
        guard case .draft(let standing) = replaced.panelContent else {
            Issue.record("the filled draft is gone")
            return
        }
        #expect(standing.event.title == "Typed title", "the standing draft is not the filled one")
    }

    @Test("an unchanged edit draft returns to its event, and a changed one asks")
    func editDraftAsks() {
        let event = FormFixture.event()
        // An unchanged edit draft goes back to its event without a word.
        let unchanged = CalendarScreenModel(store: nil)
        unchanged.choose(.draft(CalendarScreenFormModel.editing(event, folderID: nil)))
        unchanged.dismissChoice()
        #expect(!unchanged.holdsDraft, "an unchanged edit draft did not return to its event")
        guard case .block = unchanged.panelContent else {
            Issue.record("the unchanged edit draft did not return to its event")
            return
        }
        // A changed one asks before it is dropped.
        let changed = CalendarScreenModel(store: nil)
        changed.choose(.draft(CalendarScreenFormModel.editing(event, folderID: nil)))
        guard case .draft(var draft) = changed.panelContent else {
            Issue.record("no draft")
            return
        }
        draft.event.title = "Changed title"
        changed.updateDraft(draft)
        changed.dismissChoice()
        #expect(changed.holdsDraft, "a changed event was dropped without a question")
    }

    @Test("the question stands once, Keep editing keeps the draft and Discard runs the drop")
    func questionFlow() {
        let model = CalendarScreenModel(store: nil)
        Self.filled(model)
        model.clearChoice()
        #expect(model.discardQuestion?.title == "Discard this event?")
        #expect(model.discardQuestion?.choices.map(\.title) == ["Keep editing", "Discard"])
        #expect(model.holdsDraft)
        // A second drop while the question stands asks nothing new.
        model.clearChoice()
        #expect(model.discardQuestion != nil)
        #expect(model.holdsDraft)
        // Keep editing: the question goes and the draft stays as it was.
        model.keepEditing()
        #expect(model.discardQuestion == nil)
        guard case .draft(let kept) = model.panelContent else {
            Issue.record("Keep editing dropped the draft")
            return
        }
        #expect(kept.event.title == "Typed title")
        // Discard: the question goes and the drop that waited runs.
        model.clearChoice()
        #expect(model.discardQuestion != nil)
        model.discardDraft()
        #expect(model.discardQuestion == nil)
        #expect(!model.holdsDraft, "Discard did not run the drop")
    }

    @Test("what counts as work in a draft")
    func holdsWorkRule() {
        // An untouched new draft holds no work.
        var draft = CalendarScreenDraft(slot: Self.slot)
        #expect(!CalendarScreenDraftRule.holdsWork(draft))
        draft.event.title = "T"
        #expect(CalendarScreenDraftRule.holdsWork(draft))
        draft = CalendarScreenDraft(slot: Self.slot)
        draft.event.notes = "N"
        #expect(CalendarScreenDraftRule.holdsWork(draft))
        draft = CalendarScreenDraft(slot: Self.slot)
        draft.event.guests = [CalendarDraftGuest(email: "g@example.com")]
        #expect(CalendarScreenDraftRule.holdsWork(draft))
        draft = CalendarScreenDraft(slot: Self.slot)
        draft.target = CalendarEventWriteTarget(
            account: CalendarAccount(id: "a", email: "a@example.com", provider: .google),
            calendar: FormFixture.calendar())
        #expect(!CalendarScreenDraftRule.holdsWork(draft),
                "a target set at creation is the default, not work")
        draft.choosesTarget = true
        #expect(CalendarScreenDraftRule.holdsWork(draft), "a calendar chosen in the form is work")
        draft = CalendarScreenDraft(slot: Self.slot)
        draft.setsFolder = true
        #expect(CalendarScreenDraftRule.holdsWork(draft))
        draft = CalendarScreenDraft(slot: Self.slot)
        draft.event.end = draft.event.start.addingTimeInterval(7200)
        #expect(CalendarScreenDraftRule.holdsWork(draft), "changed times count as typed")
        // An untouched edit draft holds no work; a changed one does.
        let event = FormFixture.event()
        var edit = CalendarScreenFormModel.editing(event, folderID: nil)
        #expect(!CalendarScreenDraftRule.holdsWork(edit))
        edit.event.location = "Room 2"
        #expect(CalendarScreenDraftRule.holdsWork(edit))
        edit = CalendarScreenFormModel.editing(event, folderID: nil)
        edit.setsFolder = true
        #expect(CalendarScreenDraftRule.holdsWork(edit))
    }
}

@Suite("CalendarForm guests")
@MainActor
struct CalendarFormGuestTests {    @Test("an address typed twice stands once, and a word without an address is none")
    func addresses() {
        var draft = FormFixture.draft()
        CalendarScreenGuestModel.add([CalendarDraftGuest(email: "avery@example.com")], to: &draft)
        CalendarScreenGuestModel.add([CalendarDraftGuest(email: "Avery@Example.com")], to: &draft)
        #expect(draft.event.guests?.count == 1)
        #expect(!CalendarScreenGuestModel.isAddress("Avery Cole"))
        #expect(!CalendarScreenGuestModel.isAddress("avery@"))
        #expect(CalendarScreenGuestModel.isAddress("avery@example.com"))
    }

    @Test("an edited list keeps the organizer it does not show, so only a real change is one")
    func keptOrganizer() {
        var draft = CalendarScreenFormModel.editing(FormFixture.event(), folderID: nil)
        #expect(draft.event.guests == nil)
        #expect(CalendarScreenGuestModel.shown(draft).map(\.email) == ["jordan@example.com"])
        CalendarScreenGuestModel.toggleOptional("jordan@example.com", in: &draft)
        CalendarScreenGuestModel.toggleOptional("jordan@example.com", in: &draft)
        #expect(CalendarWriter.changedFields(draft.event, from: draft.original).isEmpty)
        CalendarScreenGuestModel.remove("jordan@example.com", from: &draft)
        #expect(draft.event.guests?.map(\.email) == ["me@example.com"])
    }

    @Test("people are suggested only with an address, only once, and only for the text standing")
    func suggestions() {
        var draft = FormFixture.draft()
        CalendarScreenGuestModel.add([CalendarDraftGuest(email: "jordan@example.com")], to: &draft)
        let people = [
            MeetingParticipantDraft(participantIdentifier: "1", displayName: "Jordan", emailAddress: "jordan@example.com"),
            MeetingParticipantDraft(participantIdentifier: "2", displayName: "Nameless"),
            MeetingParticipantDraft(participantIdentifier: "3", displayName: "Avery", emailAddresses: ["avery@example.com"]),
            MeetingParticipantDraft(participantIdentifier: "4", displayName: "Avery Stone", emailAddress: "stone@example.com"),
        ]
        // No query filters nothing out; a query keeps only the people it names.
        #expect(CalendarScreenGuestModel.suggestions(people, draft: draft, query: "").map(\.email)
            == ["avery@example.com", "stone@example.com"])
        #expect(CalendarScreenGuestModel.suggestions(people, draft: draft, query: "avery").map(\.email)
            == ["avery@example.com", "stone@example.com"])
        #expect(CalendarScreenGuestModel.suggestions(people, draft: draft, query: "stone@").map(\.email)
            == ["stone@example.com"])
        #expect(CalendarScreenGuestModel.suggestions(people, draft: draft, query: "nobody").isEmpty)
        // A row from an older query never answers for the text that stands now.
        #expect(CalendarScreenGuestModel.suggestions(people, draft: draft, query: "jordan").isEmpty)
    }

    @Test("Return adds the chosen row, else a full typed address, else the first suggestion")
    func returnAdds() {
        let avery = CalendarDraftGuest(email: "avery@example.com", name: "Avery")
        let stone = CalendarDraftGuest(email: "stone@example.com", name: "Avery Stone")
        let suggestions = [avery, stone]
        // A row chosen with an arrow key or the pointer wins over the typed text.
        #expect(CalendarScreenGuestModel.onReturn(
            typed: "avery@example.com", suggestions: suggestions, chosenEmail: "stone@example.com"
        )?.email == "stone@example.com")
        // A full typed address wins over a suggestion that was never chosen.
        #expect(CalendarScreenGuestModel.onReturn(
            typed: "new@example.com", suggestions: suggestions, chosenEmail: nil
        )?.email == "new@example.com")
        #expect(CalendarScreenGuestModel.onReturn(
            typed: "  avery@example.com  ", suggestions: suggestions, chosenEmail: nil
        )?.email == "avery@example.com")
        // A word that is no address takes the first suggestion that belongs to the text.
        #expect(CalendarScreenGuestModel.onReturn(
            typed: "Avery", suggestions: suggestions, chosenEmail: nil
        )?.email == "avery@example.com")
        // A chosen row that the text no longer lists is not added.
        #expect(CalendarScreenGuestModel.onReturn(
            typed: "nobody", suggestions: [], chosenEmail: "stone@example.com"
        ) == nil)
        #expect(CalendarScreenGuestModel.onReturn(typed: "nobody", suggestions: [], chosenEmail: nil) == nil)
    }
}

@Suite("CalendarForm gate")
@MainActor
struct CalendarFormGateTests {
    @Test("Edit opens the form, and its saved change closes after the explicit quiet choice")
    func editOpensAndSaves() async throws {
        let fixture = try Fixture.make()
        fixture.controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: [WriteFixture.google])
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil, initialConsent: [WriteFixture.google.id: true])
        fixture.controller.refreshCalendarAccounts()
        fixture.controller.calendarAnswers.setCalendars(
            [WriteFixture.calendar(WriteFixture.google.id)], for: WriteFixture.google.id)
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.googleEvent(guests: true)
        let event = WriteFixture.unified(google: provider.events["evt1"]!)
        let model = CalendarScreenModel(store: nil)
        let gate = CalendarScreenCommit(
            appState: fixture.appState, controller: fixture.controller, model: model,
            writer: WriteFixture.writer(provider), store: nil)
        gate.announce = { _ in }

        gate.submit(CalendarEditProposal(kind: .edit, event: event, draft: CalendarEventDraft(event)))
        guard case .draft(var draft) = model.panelContent else {
            Issue.record("Edit opened no form")
            return
        }
        #expect(draft.original == event)
        #expect(provider.requests.isEmpty)

        draft.event.title = "Sample review, moved room"
        model.updateDraft(draft)
        // Leaving with guests asks once. Keep editing holds both the draft and the destination.
        model.clearChoice()
        #expect(gate.question?.defaultAnswer == .cancel)
        #expect(model.holdsDraft)
        gate.answer(.cancel)
        #expect(model.holdsDraft)
        #expect(provider.writes.isEmpty)

        // The foot's quiet choice is now the yes and does not open the mail card a second time.
        model.trigger(.saveQuietButton)
        #expect(gate.question == nil)
        await gate.work?.value
        #expect(provider.writes.count == 1)
        #expect(!model.holdsDraft)
    }

    @Test("an error on an edit keeps what was typed and offers Try again")
    func editErrorKeepsTyped() async throws {
        let fixture = try Fixture.make()
        fixture.controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: [WriteFixture.google])
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil, initialConsent: [WriteFixture.google.id: true])
        fixture.controller.refreshCalendarAccounts()
        fixture.controller.calendarAnswers.setCalendars(
            [WriteFixture.calendar(WriteFixture.google.id)], for: WriteFixture.google.id)
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.googleEvent(guests: true)
        let event = WriteFixture.unified(google: provider.events["evt1"]!)
        let model = CalendarScreenModel(store: nil)
        let gate = CalendarScreenCommit(
            appState: fixture.appState, controller: fixture.controller, model: model,
            writer: WriteFixture.writer(provider), store: nil)
        gate.announce = { _ in }

        gate.submit(CalendarEditProposal(kind: .edit, event: event, draft: CalendarEventDraft(event)))
        guard case .draft(var draft) = model.panelContent else {
            Issue.record("Edit opened no form")
            return
        }
        draft.event.title = "Sample review, moved room"
        model.updateDraft(draft)
        provider.refusesNext = 500
        model.trigger(.saveQuietButton)
        #expect(gate.question == nil)
        await gate.work?.value
        #expect(model.holdsDraft, "the form stays open after a failure")
        guard case .draft(let kept) = model.panelContent else {
            Issue.record("the draft is gone")
            return
        }
        #expect(kept.event.title == "Sample review, moved room", "the typed title is kept")
        #expect(gate.failure?.canRetry == true, "the failure offers Try again")
    }
}
