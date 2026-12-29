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
