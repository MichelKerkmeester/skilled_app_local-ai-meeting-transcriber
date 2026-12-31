// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Day Layout Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

@Suite("Calendar day layout")
struct CalendarDayLayoutTests {
    private let calendar = CalendarTestClock.calendar

    private func at(_ day: Int, _ hour: Int, _ minute: Int = 0, month: Int = 12, year: Int = 2026) -> Date {
        CalendarTestClock.date(year, month, day, hour, minute)
    }

    private func span(_ id: String, _ start: Date, _ end: Date) -> CalendarInterval<String> {
        CalendarInterval(id: id, start: start, end: end)
    }

    private func place(
        _ spans: [CalendarInterval<String>], on day: Date, least: Int = 24
    ) -> [String: CalendarBlockPlacement<String>] {
        let placed = CalendarDayLayout.place(spans, on: day, leastMinutes: least, calendar: calendar)
        return Dictionary(uniqueKeysWithValues: placed.map { ($0.id, $0) })
    }

    @Test("close starts share the width")
    func closeStarts() throws {
        let placed = place([span("a", at(10, 10), at(10, 11)), span("b", at(10, 10, 15), at(10, 11))], on: at(10, 0))
        let first = try #require(placed["a"])
        let second = try #require(placed["b"])
        #expect((first.level, first.slot, first.slots) == (0, 0, 2))
        #expect((second.level, second.slot, second.slots) == (0, 1, 2))
        #expect(first.width == 0.5)
        #expect(second.leading == 0.5)
    }

    @Test("a later start lies over the right part of what still runs, and never past two thirds")
    func laterStarts() throws {
        let placed = place(
            [span("a", at(10, 9), at(10, 13)), span("b", at(10, 10), at(10, 13)),
             span("c", at(10, 11), at(10, 13)), span("d", at(10, 12), at(10, 13))],
            on: at(10, 0))
        #expect(["a", "b", "c", "d"].map { placed[$0]?.level } == [0, 1, 2, 3])
        #expect(placed["b"]?.leading == 0.34)
        #expect(placed["d"]?.leading == 0.66)
        #expect(placed["b"]?.width == 1 - 0.34)
    }

    @Test("a meeting that starts when another ends stands on the whole width")
    func backToBack() {
        let placed = place([span("a", at(10, 10), at(10, 10, 30)), span("b", at(10, 10, 30), at(10, 11))], on: at(10, 0))
        #expect(placed["b"]?.level == 0)
        #expect(placed["b"]?.width == 1)
    }

    @Test("a very short block keeps the least height and takes no width from the next one")
    func veryShort() {
        let placed = place([span("a", at(10, 10), at(10, 10, 5)), span("b", at(10, 10, 10), at(10, 10, 15))], on: at(10, 0))
        #expect(placed["a"]?.bottomMinute == 10 * 60 + 24)
        #expect(placed["b"]?.width == 1)
        let late = place([span("late", at(10, 23, 55), at(10, 23, 58))], on: at(10, 0))
        #expect(late["late"]?.topMinute == 1440 - 24)
        #expect(late["late"]?.bottomMinute == 1440)
        let instant = place([span("now", at(10, 12), at(10, 12))], on: at(10, 0))
        #expect(instant["now"]?.bottomMinute == 12 * 60 + 24)
    }

    @Test("a block over midnight is cut at both days and says which way it goes on")
    func overMidnight() {
        let night = [span("night", at(10, 23), at(11, 1))]
        let first = place(night, on: at(10, 0))["night"]
        #expect(first?.topMinute == 1380)
        #expect(first?.bottomMinute == 1440)
        #expect(first?.endsLater == true)
        #expect(first?.startsEarlier == false)
        let second = place(night, on: at(11, 0))["night"]
        #expect(second?.topMinute == 0)
        #expect(second?.bottomMinute == 60)
        #expect(second?.startsEarlier == true)
        #expect(place(night, on: at(12, 0)).isEmpty)
        #expect(place([span("ends", at(9, 23), at(10, 0))], on: at(10, 0)).isEmpty)
    }

    @Test("an event of several days fills the days between")
    func severalDays() {
        let block = place([span("trip", at(10, 15), at(13, 9))], on: at(11, 0))["trip"]
        #expect(block?.topMinute == 0)
        #expect(block?.bottomMinute == 1440)
        #expect(block?.startsEarlier == true)
        #expect(block?.endsLater == true)
    }

    @Test("blocks stand by the clock on the days summer time begins and ends")
    func summerTime() {
        // 28 March 2027 has no 02:00 to 03:00 in this zone, 25 October 2026 has it twice.
        let spring = at(28, 0, month: 3, year: 2027)
        let early = at(28, 1, 30, month: 3, year: 2027)
        let skipped = place([span("a", early, early.addingTimeInterval(3600))], on: spring)["a"]
        #expect(skipped?.topMinute == 90)
        #expect(skipped?.bottomMinute == 210)

        let autumn = at(25, 0, month: 10)
        let across = at(25, 2, 40, month: 10)
        // The block ends at an earlier clock time than it starts.
        let turned = place([span("c", across, across.addingTimeInterval(1800))], on: autumn)["c"]
        #expect((turned?.bottomMinute ?? 0) - (turned?.topMinute ?? 0) == 24)
        let evening = place([span("d", at(25, 18, month: 10), at(25, 19, month: 10))], on: autumn)["d"]
        #expect(evening?.topMinute == 18 * 60)
    }
}

/// One zone with summer time for the calendar value tests.
enum CalendarTestClock {
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Amsterdam")!
        return calendar
    }()

    static func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }
}
