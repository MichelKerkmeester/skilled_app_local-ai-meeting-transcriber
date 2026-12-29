// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Strip Layout
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// One bar of the all day strip, over the shown day columns it covers.
struct CalendarStripBar<ID: Hashable>: Equatable {
    let id: ID
    let row: Int
    let firstColumn: Int
    let lastColumn: Int
    /// The bar goes on past the left or right edge of the shown days.
    let startsEarlier: Bool
    let endsLater: Bool
}

/// The rows of the all day strip. The bars of one row never share a day.
struct CalendarStripLayout<ID: Hashable>: Equatable {
    var bars: [CalendarStripBar<ID>] = []
    var columnCount = 0

    var rowCount: Int { bars.map { $0.row + 1 }.max() ?? 0 }

    /// How many rows lie below the first `limit` rows.
    func rowsBelow(_ limit: Int) -> Int { max(0, rowCount - limit) }

    /// Per column, how many bars a strip of `limit` rows leaves out: the "N more" of each day.
    func hiddenCounts(keeping limit: Int) -> [Int] {
        (0..<columnCount).map { column in
            bars.filter { $0.row >= limit && $0.firstColumn <= column && column <= $0.lastColumn }.count
        }
    }

    /// Lays `intervals` over `days`, which follow one another. The end of a span is exclusive,
    /// so one that ends at midnight does not reach the next day.
    static func layout(
        _ intervals: [CalendarInterval<ID>], days: [Date], calendar: Calendar
    ) -> CalendarStripLayout {
        guard let first = days.first.map({ calendar.startOfDay(for: $0) }) else { return CalendarStripLayout() }
        func column(of date: Date) -> Int {
            calendar.dateComponents([.day], from: first, to: calendar.startOfDay(for: date)).day ?? 0
        }
        let spans = intervals.enumerated().compactMap { index, interval -> (id: ID, order: Int, from: Int, to: Int)? in
            let from = column(of: interval.start)
            let to = max(from, column(of: max(interval.start, interval.end.addingTimeInterval(-1))))
            guard from < days.count, to >= 0 else { return nil }
            return (interval.id, index, from, to)
        }
        // Earlier bars first and longer ones above shorter ones, so long bars stay in one place.
        .sorted { ($0.from, -$0.to, $0.order) < ($1.from, -$1.to, $1.order) }

        var rowEnds: [Int] = []
        let bars = spans.map { span -> CalendarStripBar<ID> in
            let from = max(span.from, 0)
            let to = min(span.to, days.count - 1)
            let row = rowEnds.firstIndex { $0 < from } ?? rowEnds.count
            if row == rowEnds.count { rowEnds.append(to) } else { rowEnds[row] = to }
            return CalendarStripBar(id: span.id, row: row, firstColumn: from, lastColumn: to,
                                    startsEarlier: span.from < 0, endsLater: span.to >= days.count)
        }
        return CalendarStripLayout(bars: bars, columnCount: days.count)
    }
}

extension UnifiedCalendarEvent {
    /// Whether the event belongs in the strip and not in the hour grid: an all day event, or
    /// one that lasts a whole day or more.
    var belongsInAllDayStrip: Bool { isAllDay || endDate.timeIntervalSince(startDate) >= 86_400 }
}
