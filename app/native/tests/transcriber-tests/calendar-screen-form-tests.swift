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

@Suite("CalendarForm guests")
@MainActor
struct CalendarFormGuestTests {
    @Test("an address typed twice stands once, and a word without an address is none")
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

    @Test("people are suggested only with an address and only once")
    func suggestions() {
        var draft = FormFixture.draft()
        CalendarScreenGuestModel.add([CalendarDraftGuest(email: "jordan@example.com")], to: &draft)
        let people = [
            MeetingParticipantDraft(participantIdentifier: "1", displayName: "Jordan", emailAddress: "jordan@example.com"),
            MeetingParticipantDraft(participantIdentifier: "2", displayName: "Nameless"),
            MeetingParticipantDraft(participantIdentifier: "3", displayName: "Avery", emailAddresses: ["avery@example.com"]),
        ]
        #expect(CalendarScreenGuestModel.suggestions(people, draft: draft).map(\.email) == ["avery@example.com"])
    }
}

@Suite("CalendarForm gate")
@MainActor
struct CalendarFormGateTests {
    @Test("Edit opens the form, and its saved change closes it after the mail question")
    func editOpensAndSaves() async throws {
        let fixture = try Fixture.make()
        fixture.controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: [WriteFixture.google])
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil, initialConsent: [WriteFixture.google.id: true])
        fixture.controller.refreshCalendarAccounts()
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
        let save = CalendarEditProposal(kind: .edit, event: event, draft: draft.event)
        draft.saving = save.id
        model.updateDraft(draft)
        gate.submit(save)
        #expect(gate.question?.title == "Send the update to 1 guest?")
        #expect(model.holdsDraft)
        gate.answer(.cancel)
        #expect(model.holdsDraft)
        #expect(provider.writes.isEmpty)

        gate.submit(save)
        gate.answer(.quiet)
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
        provider.refusesNext = 500
        let save = CalendarEditProposal(kind: .edit, event: event, draft: draft.event)
        draft.saving = save.id
        model.updateDraft(draft)
        gate.submit(save)
        #expect(gate.question?.title == "Send the update to 1 guest?")
        gate.answer(.quiet)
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
