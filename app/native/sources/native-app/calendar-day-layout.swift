// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Day Layout
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// A time span to place, under the caller's own identifier.
struct CalendarInterval<ID: Hashable> {
    let id: ID
    let start: Date
    let end: Date
}

/// Where one block stands in one day. The minutes are wall clock minutes from midnight, so they
/// line up with the hour labels. `leading` and `width` are shares of the day column.
struct CalendarBlockPlacement<ID: Hashable>: Equatable {
    let id: ID
    let topMinute: Int
    let bottomMinute: Int
    /// The span began before this day, or goes on after it.
    let startsEarlier: Bool
    let endsLater: Bool
    /// How many runs of blocks lie under this one.
    let level: Int
    let slot: Int
    let slots: Int

    var leading: Double { shift + Double(slot) * width }
    var width: Double { (1 - shift) / Double(slots) }

    private var shift: Double {
        min(Double(level) * CalendarDayLayout.levelShare, CalendarDayLayout.mostShift)
    }
}

/// Places the blocks of one day. Blocks that run at the same time and start close together share
/// the width. A block that starts later lies over the right part of what still runs. Only the
/// real times count: a short meeting drawn taller than it lasts takes no width from the next.
enum CalendarDayLayout {
    static let minutesPerDay = 24 * 60
    /// Starts closer than this many minutes share the width.
    static let closeStartMinutes = 36
    static let levelShare = 0.34
    static let mostShift = 0.66

    /// The blocks of the day that starts at `day`, in the order they are drawn. A block never
    /// gets shorter than `leastMinutes`, and the overlap rule reads its real length.
    static func place<ID: Hashable>(
        _ intervals: [CalendarInterval<ID>], on day: Date, leastMinutes: Int, calendar: Calendar
    ) -> [CalendarBlockPlacement<ID>] {
        let dayStart = calendar.startOfDay(for: day)
        guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else { return [] }
        let least = min(max(leastMinutes, 1), minutesPerDay)
        let spans = intervals.enumerated().compactMap { index, interval -> Span<ID>? in
            let isInstant = interval.end <= interval.start
            guard interval.start < dayEnd,
                  isInstant ? interval.start >= dayStart : interval.end > dayStart else { return nil }
            let top = min(minute(of: interval.start, from: dayStart, to: dayEnd, calendar: calendar),
                          minutesPerDay - least)
            // The hour that runs twice in autumn can end a block at an earlier clock time.
            let end = minute(of: max(interval.end, interval.start), from: dayStart, to: dayEnd, calendar: calendar)
            return Span(id: interval.id, order: index, top: top,
                        bottom: min(max(end, top + least), minutesPerDay), end: end,
                        startsEarlier: interval.start < dayStart, endsLater: interval.end > dayEnd)
        }
        .sorted { ($0.top, -$0.bottom, $0.order) < ($1.top, -$1.bottom, $1.order) }

        var groups: [[Span<ID>]] = []
        for span in spans {
            if let group = groups.last, let first = group.first, span.top - first.top < closeStartMinutes,
               span.top < group.map(\.end).max() ?? 0 {
                groups[groups.count - 1].append(span)
            } else {
                groups.append([span])
            }
        }

        var placed: [CalendarBlockPlacement<ID>] = []
        var ends: [Int] = []
        for group in groups {
            let running = zip(placed, ends).filter { $0.1 > group[0].top }.map(\.0.level)
            let level = running.max().map { $0 + 1 } ?? 0
            placed += group.enumerated().map { slot, span in
                CalendarBlockPlacement(
                    id: span.id, topMinute: span.top, bottomMinute: span.bottom,
                    startsEarlier: span.startsEarlier, endsLater: span.endsLater,
                    level: level, slot: slot, slots: group.count)
            }
            ends += group.map(\.end)
        }
        return placed
    }

    /// The wall clock minute of a moment within the day, held to the day's own ends.
    static func minute(of date: Date, from dayStart: Date, to dayEnd: Date, calendar: Calendar) -> Int {
        if date <= dayStart { return 0 }
        if date >= dayEnd { return minutesPerDay }
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    private struct Span<ID> {
        let id: ID
        let order: Int
        let top: Int
        let bottom: Int
        let end: Int
        let startsEarlier: Bool
        let endsLater: Bool
    }
}
