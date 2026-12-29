// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Strip Layout Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

@Suite("Calendar strip layout")
struct CalendarStripLayoutTests {
    private let calendar = CalendarTestClock.calendar

    private func day(_ day: Int) -> Date { CalendarTestClock.date(2026, 12, day) }

    private var week: [Date] { (7...13).map(day) }

    /// An all day span from `first` to `last`, with the exclusive end the providers give.
    private func span(_ id: String, _ first: Int, _ last: Int) -> CalendarInterval<String> {
        CalendarInterval(id: id, start: day(first), end: day(last + 1))
    }

    private func layout(_ spans: [CalendarInterval<String>]) -> CalendarStripLayout<String> {
        CalendarStripLayout.layout(spans, days: week, calendar: calendar)
    }

    @Test("bars that share no day share a row, longer ones stand first")
    func rows() {
        let strip = layout([span("short", 9, 9), span("long", 7, 11), span("after", 12, 13), span("next", 10, 11)])
        let byID = Dictionary(uniqueKeysWithValues: strip.bars.map { ($0.id, $0) })
        #expect(byID["long"]?.row == 0)
        #expect(byID["after"]?.row == 0)
        #expect(byID["short"]?.row == 1)
        #expect(byID["next"]?.row == 1)
        #expect(byID["long"]?.firstColumn == 0)
        #expect(byID["long"]?.lastColumn == 4)
        #expect(strip.rowCount == 2)
    }

    @Test("a bar over the edge of the week is cut and says so")
    func edges() {
        let strip = layout([span("over", 5, 20), span("before", 1, 6), span("later", 14, 15)])
        #expect(strip.bars.map(\.id) == ["over"])
        #expect(strip.bars.first?.firstColumn == 0)
        #expect(strip.bars.first?.lastColumn == 6)
        #expect(strip.bars.first?.startsEarlier == true)
        #expect(strip.bars.first?.endsLater == true)
    }

    @Test("rows past the limit are counted as rows and per day")
    func more() {
        let strip = layout([span("a", 7, 9), span("b", 8, 8), span("c", 8, 10), span("d", 13, 13)])
        #expect(strip.rowCount == 3)
        #expect(strip.rowsBelow(2) == 1)
        #expect(strip.rowsBelow(5) == 0)
        #expect(strip.hiddenCounts(keeping: 2) == [0, 1, 0, 0, 0, 0, 0])
        #expect(strip.hiddenCounts(keeping: 0) == [1, 3, 2, 1, 0, 0, 1])
    }

    @Test("a timed span over several days covers each day it touches")
    func timed() {
        let trip = CalendarInterval(
            id: "trip", start: CalendarTestClock.date(2026, 12, 8, 15), end: CalendarTestClock.date(2026, 12, 10, 9))
        let strip = layout([trip])
        #expect(strip.bars.first?.firstColumn == 1)
        #expect(strip.bars.first?.lastColumn == 3)
        let events = [(true, 1.0), (false, 24.0), (false, 23.0)].map { allDay, hours in
            UnifiedCalendarEvent(
                id: "e", title: "Fixture", startDate: day(8), endDate: day(8).addingTimeInterval(hours * 3600),
                isAllDay: allDay, source: .eventKit)
        }
        #expect(events.map(\.belongsInAllDayStrip) == [true, true, false])
    }

    @Test("days fit at a least column of 88 points, and one always shows")
    func dayCount() {
        #expect(CalendarDayColumns.count(width: 64 + 7 * 88, gutter: 64, wanted: 7) == 7)
        #expect(CalendarDayColumns.count(width: 64 + 7 * 88 - 1, gutter: 64, wanted: 7) == 6)
        #expect(CalendarDayColumns.count(width: 2000, gutter: 64, wanted: 5) == 5)
        #expect(CalendarDayColumns.count(width: 320, gutter: 48, wanted: 7) == 3)
        #expect(CalendarDayColumns.count(width: 40, gutter: 64, wanted: 7) == 1)
    }
}
