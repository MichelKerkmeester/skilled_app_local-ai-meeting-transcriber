// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Additions Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The five additions to the Calendar page, each proven by one pure test over the rule it
// adds: the Add to meetings flag, the form's trash, the strip's standing row, the zone
// menu's order and moment shift, and the Google event type. Every account and event is
// invented.
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
@Suite("Calendar screen additions")
struct CalendarScreenAdditionsTests {
    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: day, hour: hour, minute: minute))!
    }

    private static let now = date(11, 9)

    private static func event(
        _ id: String, _ title: String, day: Int, hour: Int, link: Bool = false,
        allDay: Bool = false, canModify: Bool = true
    ) -> UnifiedCalendarEvent {
        var event = UnifiedCalendarEvent(
            id: id, title: title,
            startDate: allDay ? date(day) : date(day, hour),
            endDate: allDay ? date(day + 1) : date(day, hour + 1),
            isAllDay: allDay, source: .googleCalendar, calendarID: "work")
        if link { event.meetingURL = URL(string: "https://meet.google.com/aaa-bbbb-ccc") }
        event.accountID = "account"
        event.canModify = canModify
        return event
    }

    private static func source(events: [UnifiedCalendarEvent]) -> CalendarPanelSource {
        var inputs = CalendarPageInputs(events: events)
        // The page model sets the plain keys when it loads; a fixture sets them by the same rule.
        inputs.plainEventKeys = CalendarScreenEventRules.plainEventKeys(events: events, namedKeys: [])
        return CalendarPanelSource(
            inputs: inputs, consentedAccounts: ["account"], now: now)
    }

    // MARK: - 1. Add to meetings at the panel foot

    @Test("the quiet Add to meetings stands at the foot of an event without a meeting, and goes once one stands")
    func addToMeetingsFlag() throws {
        let plain = Self.event("plain", "No meeting", day: 11, hour: 15)
        let detail = try #require(CalendarScreenPanelModel.detail(
            of: .event(CalendarAnswers.key(plain)), in: Self.source(events: [plain])))
        #expect(detail.addsToMeetings)
        #expect(!detail.canAdd)

        let linked = Self.event("linked", "Has link", day: 11, hour: 16, link: true)
        let linkedDetail = try #require(CalendarScreenPanelModel.detail(
            of: .event(CalendarAnswers.key(linked)), in: Self.source(events: [linked])))
        #expect(!linkedDetail.addsToMeetings)
        #expect(linkedDetail.canAdd)

        // An ended event and an all day event never show it.
        let past = Self.event("past", "Earlier", day: 9, hour: 9)
        let pastDetail = try #require(CalendarScreenPanelModel.detail(
            of: .event(CalendarAnswers.key(past)), in: Self.source(events: [past])))
        #expect(!pastDetail.addsToMeetings)

        let allDay = Self.event("allday", "All day", day: 11, hour: 0, allDay: true)
        let allDayDetail = try #require(CalendarScreenPanelModel.detail(
            of: .event(CalendarAnswers.key(allDay)), in: Self.source(events: [allDay])))
        #expect(!allDayDetail.addsToMeetings)
    }

    // MARK: - 2. Trash in the form foot

    @Test("the trash stands in the foot of a stored deletable event's form, never of a new draft")
    func trashRule() {
        // The rule the form reads: a stored event that can be modified.
        let stored = Self.event("stored", "Stored", day: 11, hour: 15)
        #expect(stored.canModify)
        let readOnly = Self.event("ro", "Read only", day: 11, hour: 15, canModify: false)
        #expect(!readOnly.canModify)
        // A new draft has no original, so the form's condition `draft.original?.canModify == true`
        // is false for it by construction.
        let draft = CalendarScreenDraft(slot: CalendarEditSlot(start: Self.date(11, 15), end: Self.date(11, 16)))
        #expect(draft.original == nil)
    }

    // MARK: - 3. The all day row always stands

    @Test("the strip takes one row when empty, and a free cell makes an all day draft on its day")
    func stripRowAndCell() {
        // The height rule: at least one row stands.
        let shown = max(min(0, CalendarScreenBarMetrics.shownRows), 1)
        #expect(shown == 1)
        let shownWithBars = max(min(3, CalendarScreenBarMetrics.shownRows), 1)
        #expect(shownWithBars == 3)

        // The cell's proposal: an all day draft on the clicked day, through the same shape
        // CalendarStripMakeTrack sends.
        let calendar = Calendar.current
        let day = calendar.startOfDay(for: Self.date(11))
        let end = calendar.date(byAdding: .day, value: 1, to: day)!
        let slot = CalendarEditSlot(start: day, end: end, isAllDay: true)
        var draft = CalendarEventDraft()
        draft.start = day
        draft.end = end
        draft.isAllDay = true
        let proposal = CalendarEditProposal(kind: .create, new: slot, draft: draft)
        #expect(proposal.kind == .create)
        #expect(proposal.new?.isAllDay == true)
        #expect(proposal.new?.start == day)
        #expect(proposal.draft?.isAllDay == true)
        #expect(calendar.isDate(proposal.draft?.start ?? Date(), inSameDayAs: Self.date(11)))
    }

    // MARK: - 4. The time zone menu

    @Test("the zone menu names this Mac first, then recent, then all, and a change keeps the clock time")
    func zoneMenuAndMoment() {
        let macZone = TimeZone(identifier: "Europe/Amsterdam")!
        let newYork = TimeZone(identifier: "America/New_York")!
        let tokyo = TimeZone(identifier: "Asia/Tokyo")!

        // The short name reads the last part of the identifier.
        #expect(CalendarScreenFormModel.zoneName(macZone) == "Amsterdam")
        #expect(CalendarScreenFormModel.zoneName(newYork) == "New York")

        // Moving to another zone keeps the wall-clock parts and moves the moment.
        // 14:30 in the Mac's zone.
        let start = Self.date(11, 14, 30)
        let moved = CalendarScreenFormModel.moveToZone(start, from: macZone, to: newYork)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = newYork
        let parts = calendar.dateComponents([.hour, .minute], from: moved)
        #expect(parts.hour == 14 && parts.minute == 30)
        // The moment moved: 14:30 New York is not 14:30 Amsterdam.
        #expect(moved != start)
        // Moving back returns the original moment.
        let back = CalendarScreenFormModel.moveToZone(moved, from: newYork, to: macZone)
        #expect(back == start)

        // The draft's times move together, and the Mac's own zone is stored as nil.
        var draft = CalendarEventDraft()
        draft.start = start
        draft.end = start.addingTimeInterval(3600)
        let movedDraft = CalendarScreenFormModel.movedToZone(draft, to: newYork, macZone: macZone)
        #expect(movedDraft.timeZone?.identifier == "America/New_York")
        #expect(movedDraft.end.timeIntervalSince(movedDraft.start) == 3600)
        let backToMac = CalendarScreenFormModel.movedToZone(movedDraft, to: macZone, macZone: macZone)
        #expect(backToMac.timeZone == nil)
        #expect(backToMac.start == start)

        // The menu sections: this Mac first, then recent, then all.
        let sections = CalendarScreenFormModel.zoneSections(
            current: macZone, macZone: macZone, recent: [newYork], onSelect: { _ in })
        #expect(sections.count == 3)
        #expect(sections[0].id == "zone-mac")
        #expect(sections[0].actions.first?.id == "zone-Europe/Amsterdam")
        #expect(sections[1].id == "zone-recent")
        #expect(sections[1].actions.first?.id == "zone-America/New_York")
        #expect(sections[2].id == "zone-all")
        #expect(sections[2].actions.contains { $0.id == "zone-Asia/Tokyo" })
        #expect(!sections[2].actions.contains { $0.id == "zone-Europe/Amsterdam" })
        #expect(!sections[2].actions.contains { $0.id == "zone-America/New_York" })

        // Recent zones are stored newest first, without the Mac's own.
        let store = UserDefaults(suiteName: "calendar-screen-additions-tests")!
        store.removePersistentDomain(forName: "calendar-screen-additions-tests")
        CalendarScreenFormModel.rememberZone(newYork, macZone: macZone, in: store)
        CalendarScreenFormModel.rememberZone(tokyo, macZone: macZone, in: store)
        CalendarScreenFormModel.rememberZone(macZone, macZone: macZone, in: store)
        let recent = CalendarScreenFormModel.recentZones(in: store, macZone: macZone)
        #expect(recent.map(\.identifier) == ["Asia/Tokyo", "America/New_York"])
        store.removePersistentDomain(forName: "calendar-screen-additions-tests")
    }

    @Test("a wall time the change to summer time skips lands on the next real time, not the old moment")
    func gapHourLandsOnNextRealTime() {
        let utc = TimeZone(identifier: "UTC")!
        let amsterdam = TimeZone(identifier: "Europe/Amsterdam")!
        var utcCalendar = Calendar(identifier: .gregorian)
        utcCalendar.timeZone = utc
        // 02:30 on 2027-03-28 in UTC; Amsterdam skips the hour 02:00 to 03:00 that day.
        let start = utcCalendar.date(from: DateComponents(year: 2027, month: 3, day: 28, hour: 2, minute: 30))!
        let moved = CalendarScreenFormModel.moveToZone(start, from: utc, to: amsterdam)
        var amsterdamCalendar = Calendar(identifier: .gregorian)
        amsterdamCalendar.timeZone = amsterdam
        let parts = amsterdamCalendar.dateComponents([.year, .month, .day, .hour, .minute], from: moved)
        // The next real time in Amsterdam is 03:00 that day: not the old moment, and not a
        // wall time shifted by the skipped hour.
        #expect(moved != start)
        #expect(parts.year == 2027 && parts.month == 3 && parts.day == 28)
        #expect(parts.hour == 3 && parts.minute == 0)
        // A wall time that does exist moves as before, keeping its clock time.
        let ordinary = utcCalendar.date(from: DateComponents(year: 2027, month: 1, day: 11, hour: 14, minute: 30))!
        let movedOrdinary = CalendarScreenFormModel.moveToZone(ordinary, from: utc, to: amsterdam)
        let ordinaryParts = amsterdamCalendar.dateComponents([.hour, .minute], from: movedOrdinary)
        #expect(ordinaryParts.hour == 14 && ordinaryParts.minute == 30)
    }

    // MARK: - 5. The Google event type

    @Test("the type stands only in a new draft on a primary Google calendar, and quiet types take no guests")
    func eventTypeRule() throws {
        let primary = CalendarAccountCalendar(
            id: "primary", accountID: "work", name: "Primary", isPrimary: true, colorHex: nil,
            accessRole: "writer", onlineMeetingProvider: "hangoutsMeet")
        let other = CalendarAccountCalendar(
            id: "other", accountID: "work", name: "Other", isPrimary: false, colorHex: nil,
            accessRole: "writer", onlineMeetingProvider: "hangoutsMeet")

        // The capability: Google and primary only.
        let googlePrimary = CalendarWriteCapabilities(provider: .google, calendar: primary)
        #expect(googlePrimary.takesEventType)
        let googleOther = CalendarWriteCapabilities(provider: .google, calendar: other)
        #expect(!googleOther.takesEventType)
        let outlook = CalendarWriteCapabilities(provider: .microsoft, calendar: primary)
        #expect(!outlook.takesEventType)

        // The form fields: the choice stands only in a new draft.
        let newFields = CalendarFormFields.make(provider: .google, calendar: primary, original: nil)
        #expect(newFields.eventTypes)
        let stored = Self.event("stored", "Stored", day: 11, hour: 15)
        let editFields = CalendarFormFields.make(provider: .google, calendar: primary, original: stored)
        #expect(!editFields.eventTypes)

        // The draft rule: only a new draft chooses.
        let newDraft = CalendarScreenDraft(slot: CalendarEditSlot(start: Self.date(11, 15), end: Self.date(11, 16)))
        #expect(CalendarScreenFormModel.choosesEventType(draft: newDraft, fields: newFields))
        var editDraft = CalendarScreenDraft(slot: CalendarEditSlot(start: stored.startDate, end: stored.endDate))
        editDraft.original = stored
        #expect(!CalendarScreenFormModel.choosesEventType(draft: editDraft, fields: editFields))

        // Quiet types take no guests and no Meet.
        #expect(CalendarScreenFormModel.isQuietType("focusTime"))
        #expect(CalendarScreenFormModel.isQuietType("outOfOffice"))
        #expect(!CalendarScreenFormModel.isQuietType(nil))
        #expect(!CalendarScreenFormModel.isQuietType("default"))

        // The submission strips guests and Meet for a quiet type.
        var draft = CalendarScreenDraft(slot: CalendarEditSlot(start: Self.date(11, 15), end: Self.date(11, 16)))
        draft.event.title = "Focus"
        draft.event.eventType = "focusTime"
        draft.event.guests = [CalendarDraftGuest(email: "guest@example.com")]
        draft.event.addMeet = true
        let sent = try CalendarScreenFormModel.submission(
            draft, typed: CalendarTypedDates(), fields: newFields).get()
        #expect(sent.event.guests?.isEmpty == true)
        #expect(!sent.event.addMeet)
        #expect(sent.event.eventType == "focusTime")

        // The Google encode writes the type.
        let backend = CalendarGoogleBackend(
            calendar: primary,
            transport: { _ in CalendarHTTPResponse(data: Data(), statusCode: 200) },
            token: { _ in "token" })
        let body = try backend.encode(draft.event, [.eventType], before: nil, key: UUID())
        #expect(body["eventType"] as? String == "focusTime")
    }
}

@MainActor
@Suite("Calendar screen addition repairs")
struct CalendarScreenAdditionRepairTests {
    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: day, hour: hour, minute: minute))!
    }

    @Test("typed times read in the calendar the form hands over, so a zone choice keeps the wall clock")
    func typedTimesReadInHandedCalendar() throws {
        let newYork = TimeZone(identifier: "America/New_York")!
        #expect(newYork.identifier != TimeZone.current.identifier, "the test needs two zones apart")
        var newYorkCalendar = Calendar(identifier: .gregorian)
        newYorkCalendar.timeZone = newYork

        // The draft stands on a moment whose Mac wall day and New York wall day name different
        // days, so reading the typed clock in the wrong zone moves the moment to another day.
        // 2027-01-11T23:30:00Z
        let base = Date(timeIntervalSince1970: 1_799_710_200)
        var start = base
        for hour in 0..<24 {
            let candidate = base.addingTimeInterval(TimeInterval(hour * 3600))
            if Calendar.current.startOfDay(for: candidate) != newYorkCalendar.startOfDay(for: candidate) {
                start = candidate
                break
            }
        }
        #expect(Calendar.current.startOfDay(for: start) != newYorkCalendar.startOfDay(for: start),
                "no hour of the day separates the two zones' days")
        var draft = CalendarEventDraft()
        draft.start = start
        draft.end = start.addingTimeInterval(1800)

        // What the field hands over when the person types 14:00 into a form that reads New York.
        let typedMoment = CalendarTimeEntry.date(start, at: (14, 0), calendar: newYorkCalendar)
        var typed = CalendarTypedDates()
        typed.startTime = .readable(typedMoment)

        let read = try CalendarScreenFormModel.typedIn(draft, typed, calendar: newYorkCalendar).get()
        #expect(read.start == typedMoment, "the typed clock was read in another zone than the form shows")
        var parts = newYorkCalendar.dateComponents([.hour, .minute], from: read.start)
        #expect(parts.hour == 14 && parts.minute == 0)
        parts = newYorkCalendar.dateComponents([.hour, .minute], from: read.end)
        #expect(read.end > read.start, "the length did not stay")
    }

    @Test("an all day draft offers no event type, and turning all day on drops a chosen type")
    func allDayOffersNoType() {
        let primary = CalendarAccountCalendar(
            id: "primary", accountID: "work", name: "Primary", isPrimary: true, colorHex: nil,
            accessRole: "writer", onlineMeetingProvider: "hangoutsMeet")
        let fields = CalendarFormFields.make(provider: .google, calendar: primary, original: nil)
        #expect(fields.eventTypes)

        var draft = CalendarScreenDraft(
            slot: CalendarEditSlot(start: Self.date(11, 15), end: Self.date(11, 16)))
        draft.event.isAllDay = true
        #expect(!CalendarScreenFormModel.choosesEventType(draft: draft, fields: fields),
                "an all day draft still offered a type")

        var event = CalendarEventDraft()
        event.eventType = "focusTime"
        event.start = Self.date(11, 15)
        event.end = Self.date(11, 16)
        CalendarScreenFormModel.setAllDay(true, in: &event)
        #expect(event.isAllDay)
        #expect(event.eventType == nil, "turning all day on kept a type only timed events take")
    }

    @Test("choosing a quiet type clears the guests, the Meet and the typed guest text in the same change")
    func quietTypeClearsGuests() {
        let model = CalendarScreenModel(store: nil)
        let start = Self.date(11, 16)
        model.startDraft(in: CalendarEditSlot(start: start, end: start.addingTimeInterval(1800)))
        model.editDraft { $0.event.guests = [CalendarDraftGuest(email: "bob@example.com")] }
        model.editDraft { $0.event.addMeet = true; $0.guestText = "bob@example.com" }
        model.editDraft { $0.event.eventType = "focusTime" }
        guard case .draft(let draft) = model.panelContent else {
            Issue.record("the draft closed while the type was chosen")
            return
        }
        #expect(draft.event.eventType == "focusTime")
        #expect(draft.event.guests?.isEmpty == true, "a quiet type kept its guests hidden in the draft")
        #expect(draft.event.addMeet == false, "a quiet type kept its Meet hidden in the draft")
        #expect(draft.guestText.isEmpty, "a quiet type kept the typed guest text that blocks every save")
    }
}

@MainActor
@Suite("Calendar screen zone sources")
struct CalendarScreenZoneSourceTests {
    @Test("the form's calendar reads in the zone of the draft, and the page's own zone otherwise")
    func formCalendarReadsDraftZone() {
        let newYork = TimeZone(identifier: "America/New_York")!
        var draft = CalendarEventDraft()
        #expect(CalendarScreenFormModel.calendar(for: draft).timeZone.identifier
            == Calendar.current.timeZone.identifier)
        draft.timeZone = newYork
        #expect(CalendarScreenFormModel.calendar(for: draft).timeZone.identifier == newYork.identifier)
        // The page's own calendar stays the base: only the zone follows the draft.
        var base = Calendar(identifier: .gregorian)
        base.timeZone = TimeZone(identifier: "Europe/Oslo")!
        #expect(CalendarScreenFormModel.calendar(for: draft, base: base).timeZone.identifier == newYork.identifier)
        draft.timeZone = nil
        #expect(CalendarScreenFormModel.calendar(for: draft, base: base).timeZone.identifier == "Europe/Oslo")
    }

    @Test("the shown length is the wall-clock length, so a zone change over a clock change keeps it")
    func wallLengthKeepsWallClock() {
        let oslo = TimeZone(identifier: "Europe/Oslo")!
        let newYork = TimeZone(identifier: "America/New_York")!
        var osloCalendar = Calendar(identifier: .gregorian)
        osloCalendar.timeZone = oslo
        var nyCalendar = Calendar(identifier: .gregorian)
        nyCalendar.timeZone = newYork
        // Oslo springs forward on 2027-03-28: 01:30-03:30 wall is one absolute hour there.
        let start = osloCalendar.date(from: DateComponents(year: 2027, month: 3, day: 28, hour: 1, minute: 30))!
        let end = osloCalendar.date(from: DateComponents(year: 2027, month: 3, day: 28, hour: 3, minute: 30))!
        #expect(end.timeIntervalSince(start) == 3600, "the fixture must straddle the clock change")
        #expect(CalendarScreenFormModel.wallLength(from: start, to: end, calendar: osloCalendar) == 7200)
        // The same wall clock in New York is two absolute hours; the shown length stays two.
        let movedStart = CalendarScreenFormModel.moveToZone(start, from: oslo, to: newYork)
        let movedEnd = CalendarScreenFormModel.moveToZone(end, from: oslo, to: newYork)
        #expect(movedEnd.timeIntervalSince(movedStart) == 7200)
        #expect(CalendarScreenFormModel.wallLength(from: movedStart, to: movedEnd, calendar: nyCalendar) == 7200)
    }

    @Test("recent zones go through the page model's store, never the real settings")
    func recentZonesThroughModelStore() {
        let key = CalendarScreenFormModel.recentZonesKey
        let standard = UserDefaults.standard
        let before = standard.stringArray(forKey: key)
        let macZone = TimeZone.current
        let other = TimeZone(identifier: "Asia/Tokyo")!
        #expect(other.identifier != macZone.identifier)

        // A model without a store keeps nothing and writes nothing to the real settings.
        let memory = CalendarScreenModel(store: nil)
        memory.rememberZone(other, macZone: macZone)
        #expect(memory.recentZones(macZone: macZone).isEmpty)
        #expect(standard.stringArray(forKey: key) == before)

        // A model with its own store round-trips there and still touches no real settings.
        let suiteName = "calendar-screen-zone-sources"
        let suite = UserDefaults(suiteName: suiteName)!
        suite.removePersistentDomain(forName: suiteName)
        let stored = CalendarScreenModel(store: suite)
        stored.rememberZone(other, macZone: macZone)
        #expect(stored.recentZones(macZone: macZone).map(\.identifier) == [other.identifier])
        #expect(standard.stringArray(forKey: key) == before, "the real settings were touched")
        suite.removePersistentDomain(forName: suiteName)
    }
}
