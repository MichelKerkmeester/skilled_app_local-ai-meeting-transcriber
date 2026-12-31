// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Event Details Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import EventKit
import Foundation
import Testing
@testable import TranscriberApp

/// Every answer and event here is invented. No provider is called and no calendar is read.
@MainActor
@Suite("Calendar event details")
struct CalendarEventDetailsTests {
    private func google(_ extra: [String: Any]) throws -> UnifiedCalendarEvent {
        var item: [String: Any] = [
            "id": "g1", "summary": "Fixture review",
            "start": ["dateTime": "2026-12-10T10:00:00Z"], "end": ["dateTime": "2026-12-10T10:30:00Z"],
        ]
        item.merge(extra) { $1 }
        return try #require(GoogleCalendarClient().parseEvent(item, calendarID: "work"))
    }

    private func microsoft(_ extra: String) throws -> UnifiedCalendarEvent {
        let json = """
        {"id":"m1","subject":"Fixture review",
         "start":{"dateTime":"2026-12-10T10:00:00.0000000"},"end":{"dateTime":"2026-12-10T10:30:00.0000000"}\(extra)}
        """
        let decoded = try JSONDecoder().decode(MicrosoftGraphEvent.self, from: Data(json.utf8))
        let calendar = CalendarAccountCalendar(
            id: "work", accountID: "ms:alex@example.com", name: "Work", isPrimary: true,
            colorHex: nil, accessRole: "writer", onlineMeetingProvider: nil)
        return try #require(UnifiedCalendarEvent(msEvent: decoded, calendar: calendar, accountEmail: "alex@example.com"))
    }

    @Test("Google says busy, private, reminders and the rule")
    func googleValues() throws {
        let plain = try google([:])
        #expect(plain.availability == .busy)
        #expect(plain.isPrivate == nil)
        #expect(plain.reminders == nil)
        #expect(plain.repeatRule == nil)

        let full = try google([
            "transparency": "transparent", "visibility": "private",
            "reminders": ["useDefault": false, "overrides": [
                ["method": "popup", "minutes": 10], ["method": "email", "minutes": 60]]],
            "recurrence": ["EXDATE:20261217T100000Z", "RRULE:FREQ=WEEKLY;INTERVAL=2;BYDAY=TU,TH;COUNT=8"],
        ])
        #expect(full.availability == .free)
        #expect(full.isPrivate == true)
        #expect(full.reminders == [CalendarReminder(minutesBefore: 10), CalendarReminder(minutesBefore: 60, byEmail: true)])
        #expect(full.repeatRule == CalendarRepeatRule(
            frequency: .weekly, interval: 2, weekdays: [.init(day: 3), .init(day: 5)], count: 8))
        #expect(try google(["visibility": "public"]).isPrivate == false)
        #expect(try google(["reminders": ["useDefault": true]]).reminders == nil)
        #expect(try google(["reminders": ["useDefault": false]]).reminders == [])
    }

    @Test("an RRULE with a part the fields cannot hold reads as no rule")
    func ruleLines() {
        let last = CalendarRepeatRule(recurrence: ["RRULE:FREQ=MONTHLY;BYDAY=-1FR;UNTIL=20270331T220000Z"])
        #expect(last?.weekdays == [.init(day: 6, ordinal: -1)])
        #expect(last?.until == ISO8601DateFormatter().date(from: "2027-03-31T22:00:00Z"))
        #expect(CalendarRepeatRule(recurrence: ["RRULE:FREQ=MONTHLY;BYDAY=MO;BYSETPOS=1"]) == nil)
        #expect(CalendarRepeatRule(recurrence: ["RRULE:FREQ=HOURLY"]) == nil)
        #expect(CalendarRepeatRule(recurrence: ["RRULE:FREQ=WEEKLY;BYDAY=XX"]) == nil)
        #expect(CalendarRepeatRule(recurrence: nil) == nil)
    }

    @Test("Microsoft says busy, private, reminders and the rule")
    func microsoftValues() throws {
        let plain = try microsoft("")
        #expect(plain.availability == nil)
        #expect(plain.isPrivate == nil)
        #expect(plain.reminders == nil)
        #expect(plain.repeatRule == nil)

        let full = try microsoft("""
        ,"showAs":"oof","sensitivity":"confidential","isReminderOn":true,"reminderMinutesBeforeStart":15,
         "recurrence":{"pattern":{"type":"relativeMonthly","interval":1,"daysOfWeek":["monday"],"index":"second"},
                       "range":{"type":"numbered","numberOfOccurrences":6}}
        """)
        #expect(full.availability == .away)
        #expect(full.isPrivate == true)
        #expect(full.reminders == [CalendarReminder(minutesBefore: 15)])
        #expect(full.repeatRule == CalendarRepeatRule(
            frequency: .monthly, weekdays: [.init(day: 2, ordinal: 2)], count: 6))

        let off = try microsoft(#","showAs":"free","sensitivity":"normal","isReminderOn":false"#)
        #expect(off.availability == .free)
        #expect(off.isPrivate == false)
        #expect(off.reminders == [])

        let severalDays = try microsoft("""
        ,"recurrence":{"pattern":{"type":"relativeMonthly","daysOfWeek":["monday","friday"],"index":"first"}}
        """)
        #expect(severalDays.repeatRule == nil)
    }

    private func macEvent(allDay: Bool) -> EKEvent {
        let event = EKEvent(eventStore: EKEventStore())
        event.title = "Fixture day"
        event.isAllDay = allDay
        event.startDate = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 0))!
        event.endDate = event.startDate.addingTimeInterval(allDay ? 2 * 86_400 - 1 : 3600)
        return event
    }

    @Test("the Mac's all day events come only to a caller that asks, and end at midnight")
    func macAllDay() throws {
        let event = macEvent(allDay: true)
        #expect(CalendarMonitor.unified(event) == nil)
        let read = try #require(CalendarMonitor.unified(event, includingAllDay: true))
        #expect(read.isAllDay)
        #expect(read.endDate == Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 12))!)
        #expect(CalendarMonitor.unified(macEvent(allDay: false))?.isAllDay == false)
    }

    @Test("the Mac says reminders and the rule")
    func macValues() throws {
        let event = macEvent(allDay: false)
        event.addAlarm(EKAlarm(relativeOffset: -600))
        event.addRecurrenceRule(EKRecurrenceRule(
            recurrenceWith: .weekly, interval: 2, end: EKRecurrenceEnd(occurrenceCount: 4)))
        let read = try #require(CalendarMonitor.unified(event))
        #expect(read.reminders == [CalendarReminder(minutesBefore: 10)])
        #expect(read.repeatRule?.frequency == .weekly)
        #expect(read.repeatRule?.interval == 2)
        #expect(read.repeatRule?.count == 4)
        #expect(read.isPrivate == nil)
        #expect(CalendarAvailability(EKEventAvailability.notSupported) == nil)
        #expect(CalendarAvailability(EKEventAvailability.unavailable) == .away)
    }

    @Test("a range read that may take no calendar reads nothing")
    func allowedCalendars() {
        // EventKit reads every calendar for a nil or empty list, so the read returns early.
        #expect(CalendarMonitor.allowedCalendarIDs(available: ["a", "b"], disabled: ["a"]) == ["b"])
        #expect(CalendarMonitor.allowedCalendarIDs(available: ["a"], disabled: []) == ["a"])
        #expect(CalendarMonitor.allowedCalendarIDs(available: ["a", "b"], disabled: ["a", "b"]) == nil)
        #expect(CalendarMonitor.allowedCalendarIDs(available: [], disabled: []) == nil)
    }

    @Test("the Mac read names the event's calendar with its colour")
    func macCalendarName() throws {
        // One store for the event and its calendar: EventKit refuses a calendar of another store.
        let store = EKEventStore()
        let event = EKEvent(eventStore: store)
        event.title = "Fixture day"
        event.startDate = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 0))!
        event.endDate = event.startDate.addingTimeInterval(3_600)
        let calendar = EKCalendar(for: .event, eventStore: store)
        calendar.title = "Invented home"
        calendar.cgColor = CGColor(red: 0.2, green: 0.7, blue: 0.7, alpha: 1)
        event.calendar = calendar
        let read = try #require(CalendarMonitor.unified(event))
        #expect(read.calendarName == "Invented home")
        #expect(read.calendarColorHex != nil)
        // An event with no calendar carries no name, as before.
        #expect(CalendarMonitor.unified(macEvent(allDay: false))?.calendarName == nil)
    }

    @Test("the page's list still holds no all day event, which comes apart")
    func allDayStaysApart() {
        func event(_ id: String, _ allDay: Bool, url: URL?) -> UnifiedCalendarEvent {
            UnifiedCalendarEvent(
                id: id, title: id, startDate: Date(timeIntervalSince1970: 1_800_000_000),
                endDate: Date(timeIntervalSince1970: 1_800_086_400), isAllDay: allDay,
                source: .googleCalendar, calendarID: "work", meetingURL: url)
        }
        let groups = [[event("day", true, url: nil), event("timed", false, url: URL(string: "https://meet.example.com/x"))]]
        #expect(CalendarRangeMerger.merge(groups).map(\.id) == ["timed"])
        #expect(CalendarRangeMerger.merge(groups, linksOnly: true).map(\.id) == ["timed"])
        #expect(CalendarRangeMerger.merge(groups, allDay: true).map(\.id) == ["day"])
        #expect(CalendarRangeMerger.merge(groups, hiddenIDs: ["day"], allDay: true).isEmpty)
    }

    @Test("a merged meeting keeps what either copy knows, and private wins")
    func merged() throws {
        var mac = UnifiedCalendarEvent(
            id: "mac", title: "Fixture review", startDate: Date(timeIntervalSince1970: 1_800_000_000),
            endDate: Date(timeIntervalSince1970: 1_800_001_800), isAllDay: false, source: .eventKit, calendarID: "home")
        mac.isPrivate = false
        var account = UnifiedCalendarEvent(
            id: "google", title: mac.title, startDate: mac.startDate, endDate: mac.endDate, isAllDay: false,
            source: .googleCalendar, calendarID: "work")
        account.isPrivate = true
        account.availability = .free
        let one = try #require(CalendarRangeMerger.merge([[mac], [account]]).first)
        #expect(one.isPrivate == true)
        #expect(one.availability == .free)
    }
}
