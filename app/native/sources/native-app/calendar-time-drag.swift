// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Time Drag
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// A block on the hour grid: a day column and wall clock minutes from that day's midnight.
/// An end past 1440 is on a later day.
struct CalendarSlot: Equatable {
    var day: Int
    var start: Int
    var end: Int
}

/// The time under the pointer and the 15 minute steps it snaps to.
enum CalendarPointer {
    static let step = 15

    static func minute(atY y: Double, hourHeight: Double, firstMinute: Int = 0) -> Double {
        guard hourHeight > 0 else { return Double(firstMinute) }
        return min(max(Double(firstMinute) + y / hourHeight * 60, 0), Double(CalendarDayLayout.minutesPerDay))
    }

    static func nearestStep(_ minute: Double) -> Int { Int((minute / Double(step)).rounded()) * step }
    static func stepBelow(_ minute: Double) -> Int { Int((minute / Double(step)).rounded(.down)) * step }
    static func stepAbove(_ minute: Double) -> Int { Int((minute / Double(step)).rounded(.up)) * step }
}

/// One drag that makes, moves or resizes a block. It only holds values. Whoever draws the grid
/// feeds it the pointer and writes nothing until the drag ends.
struct CalendarDrag: Equatable {
    enum Kind: Equatable {
        case make, move, resize
    }

    /// The length of a block made by a press that does not drag.
    static let pressLength = 30

    let kind: Kind
    /// The block the drag began with. A drag that makes a block has none.
    let original: CalendarSlot?
    let dayCount: Int
    private let grabbedMinute: Double
    private(set) var current: CalendarSlot
    private(set) var isCancelled = false
    /// The column a block being made began in. Dragged to the left, the block starts earlier than that.
    private var anchorDay = 0

    /// The block the drag ends with. Escape on a block being made leaves nothing.
    var result: CalendarSlot? { isCancelled ? original : current }

    static func make(day: Int, minute: Double, dayCount: Int) -> CalendarDrag {
        let last = CalendarDayLayout.minutesPerDay
        let start = min(max(CalendarPointer.stepBelow(minute), 0), last - CalendarPointer.step)
        var drag = CalendarDrag(
            kind: .make, original: nil, dayCount: dayCount, grabbedMinute: Double(start),
            current: CalendarSlot(day: day, start: start, end: min(start + pressLength, last)))
        drag.anchorDay = day
        return drag
    }

    static func move(_ slot: CalendarSlot, grabbedAt minute: Double, dayCount: Int) -> CalendarDrag {
        CalendarDrag(kind: .move, original: slot, dayCount: dayCount, grabbedMinute: minute, current: slot)
    }

    static func resize(_ slot: CalendarSlot, dayCount: Int) -> CalendarDrag {
        CalendarDrag(kind: .resize, original: slot, dayCount: dayCount, grabbedMinute: Double(slot.end), current: slot)
    }

    /// Takes the pointer's place. After Escape the drag holds still.
    mutating func drag(toDay day: Int, minute: Double) {
        guard !isCancelled else { return }
        let lastDay = CalendarDayLayout.minutesPerDay
        let step = CalendarPointer.step
        let column = min(max(day, 0), max(dayCount - 1, 0))
        switch kind {
        case .make:
            // Over several columns it becomes one long block, from the earlier point to the later.
            let anchor = Int(grabbedMinute)
            let offset = column - anchorDay
            if Double(offset * lastDay) + minute >= grabbedMinute {
                current.day = anchorDay
                current.start = anchor
                let end = offset * lastDay + CalendarPointer.stepAbove(minute)
                current.end = min(max(end, anchor + step), max(offset + 1, 1) * lastDay)
            } else {
                current.day = anchorDay + min(offset, 0)
                current.start = max(CalendarPointer.stepBelow(minute), 0)
                current.end = -min(offset, 0) * lastDay + anchor + step
            }
        case .move:
            guard let original else { return }
            let length = original.end - original.start
            let delta = minute - grabbedMinute
            // Less than half a step is a shaky hand: a block off the grid stays where it is.
            let wanted = abs(delta) < Double(step) / 2
                ? original.start : CalendarPointer.nearestStep(Double(original.start) + delta)
            // A block within one day stays within it. One over midnight only keeps its start in the day.
            let latest = original.end <= lastDay ? lastDay - length : lastDay - step
            current.start = wanted == original.start ? original.start : min(max(wanted, 0), max(latest, 0))
            current.end = current.start + length
            current.day = column
        case .resize:
            guard let original else { return }
            let pointed = Double((column - original.day) * lastDay) + minute
            let limit = max(lastDay, (original.end + lastDay - 1) / lastDay * lastDay)
            current.end = abs(pointed - Double(original.end)) < Double(step) / 2
                ? original.end
                : min(max(CalendarPointer.nearestStep(pointed), original.start + step), limit)
        }
    }

    /// Escape: the first state comes back.
    mutating func cancel() {
        isCancelled = true
        if let original { current = original }
    }

    /// The dates of the block the drag ends with, over the shown `days`. `held` are the dates of
    /// the block the drag began with: an unchanged block keeps them, and a moved one keeps its
    /// real length across the change to or from summer time.
    func dates(days: [Date], held: DateInterval? = nil, calendar: Calendar) -> DateInterval? {
        guard let slot = result else { return nil }
        if slot == original, let held { return held }
        guard days.indices.contains(slot.day),
              let start = Self.date(minute: slot.start, after: days[slot.day], calendar: calendar) else { return nil }
        if kind == .move, let held { return DateInterval(start: start, duration: held.duration) }
        let from = kind == .resize ? held?.start ?? start : start
        guard let end = Self.date(minute: slot.end, after: days[slot.day], calendar: calendar) else { return nil }
        // Clock times that fall in the hour skipped or repeated must not turn the block around.
        return DateInterval(start: from, end: max(end, from.addingTimeInterval(Double(CalendarPointer.step) * 60)))
    }

    private static func date(minute: Int, after day: Date, calendar: Calendar) -> Date? {
        let perDay = CalendarDayLayout.minutesPerDay
        guard let target = calendar.date(byAdding: .day, value: minute / perDay, to: calendar.startOfDay(for: day)) else {
            return nil
        }
        var parts = calendar.dateComponents([.year, .month, .day], from: target)
        parts.hour = minute % perDay / 60
        parts.minute = minute % 60
        return calendar.date(from: parts)
    }
}
