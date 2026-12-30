// ───────────────────────────────────────────────────────────────
// MODULE: Google Calendar Reading Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

@Suite("Google Calendar reading of days and titles", .serialized)
@MainActor
struct GoogleCalendarReadingTests {
    // The app runs for weeks, so the Mac can change its time zone while it does.
    @Test("an all day event starts at midnight of the zone the Mac is in now")
    func allDayFollowsTheZone() throws {
        let earlier = getenv("TZ").map { String(cString: $0) }
        defer {
            if let earlier { setenv("TZ", earlier, 1) } else { unsetenv("TZ") }
            NSTimeZone.resetSystemTimeZone()
        }
        let item: [String: Any] = ["id": "day", "summary": "Offsite",
                                   "start": ["date": "2026-12-24"], "end": ["date": "2026-12-25"]]
        for zone in ["Asia/Tokyo", "America/Los_Angeles"] {
            setenv("TZ", zone, 1)
            NSTimeZone.resetSystemTimeZone()
            let event = try #require(GoogleCalendarClient().parseEvent(item, calendarID: "primary"))
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = try #require(TimeZone(identifier: zone))
            #expect(event.startDate == calendar.date(from: DateComponents(year: 2026, month: 12, day: 24)))
            #expect(event.endDate == calendar.date(from: DateComponents(year: 2026, month: 12, day: 25)))
        }
    }

    // A Mac can show the Buddhist or the Japanese calendar, and the service still sends Gregorian days.
    @Test("a day is read as a Gregorian one whatever calendar the Mac shows")
    func dayIsGregorian() {
        let formatter = GoogleCalendarClient.dateOnlyFormatter
        #expect(formatter.calendar.identifier == .gregorian)
        #expect(formatter.locale.identifier == "en_US_POSIX")
    }

    // The editor writes all day dates of its own, so the same change of zone is held against it.
    @Test("an all day draft names the days of the zone the Mac is in now")
    func allDayDraftFollowsTheZone() throws {
        let earlier = getenv("TZ").map { String(cString: $0) }
        defer {
            if let earlier { setenv("TZ", earlier, 1) } else { unsetenv("TZ") }
            NSTimeZone.resetSystemTimeZone()
        }
        for zone in ["Asia/Tokyo", "America/Los_Angeles"] {
            setenv("TZ", zone, 1)
            NSTimeZone.resetSystemTimeZone()
            var draft = CalendarEventDraft()
            draft.isAllDay = true
            draft.start = try #require(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 24)))
            draft.end = draft.start
            let body = draft.googleBody
            #expect((body["start"] as? [String: Any])?["date"] as? String == "2026-12-24")
            #expect((body["end"] as? [String: Any])?["date"] as? String == "2026-12-25")
        }
    }

    @Test("an own event without a title is read")
    func untitledEventIsRead() throws {
        let item: [String: Any] = ["id": "untitled",
                                   "start": ["dateTime": "2026-12-29T10:00:00+01:00"],
                                   "end": ["dateTime": "2026-12-29T11:00:00+01:00"]]
        let event = try #require(GoogleCalendarClient().parseEvent(item, calendarID: "primary"))
        #expect(event.title == "(No title)")
        // A calendar that only shows busy times sends no titles, and those are not this person's events.
        #expect(GoogleCalendarClient().parseEvent(item, calendarID: "colleague", canWrite: false) == nil)
    }
}
