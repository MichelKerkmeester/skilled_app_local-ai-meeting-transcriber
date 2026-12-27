// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Today Timeline Layout
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pure rules of a timeline strip with named stops: an hour axis, one card standing at its
// start time in a lane, a bar with its true length, and the meetings a lane cannot hold behind
// a "+N" control at their time. The generic strip rules know hours and widths only, so any page
// that draws a day on an axis can lay its events out with them. The Today adapter below turns a
// day overview into strip items and names the three stops of the Today edge.
import Foundation
import SwiftUI

// MARK: - 1. GENERIC STRIP
/// One event of a timeline strip, in hours from the start of the drawn window. `idealWidth` is
/// the width its words want, measured by the host in points as drawn.
struct TimelineStripItem<ID: Hashable> {
    let id: ID
    var startHour: Double
    var endHour: Double
    var idealWidth: CGFloat
    /// Whether the card carries its trailing action, which lets it grow past the usual maximum.
    var hasAction = false
}

/// Where one event stands on a timeline strip.
struct TimelineStripFrame<ID: Hashable>: Equatable {
    let id: ID
    var x: CGFloat
    var width: CGFloat
    var lane = 0
    /// The length bar's width as drawn, at the card's foot.
    var barWidth: CGFloat = 0
}

/// The events a strip could not draw standing at their time, grouped at the time they hide.
struct TimelineStripOverflow<ID: Hashable>: Equatable {
    var x: CGFloat
    var ids: [ID] = []
}

/// The laid-out strip: the frames that stand, the overflow controls, and the width the whole
/// day takes, which is wider than the viewport while the day scrolls sideways.
struct TimelineStripLayout<ID: Hashable>: Equatable {
    var frames: [TimelineStripFrame<ID>] = []
    var overflows: [TimelineStripOverflow<ID>] = []
    var contentWidth: CGFloat = 0
    var hourWidth: CGFloat = 0
}

enum TimelineStripLogic {
    /// The width of one hour: the viewport shared by the hours, and never below the least hour
    /// width, which is what makes a long day scroll sideways instead of squeezing its cards.
    static func hourWidth(viewport: CGFloat, hours: Int, least: CGFloat) -> CGFloat {
        guard hours > 0 else { return least }
        return max(least, viewport / CGFloat(hours))
    }

    static func contentWidth(hours: Int, hourWidth: CGFloat) -> CGFloat {
        CGFloat(max(0, hours)) * hourWidth
    }

    /// The length bar of one event: its true length on the axis, at least `least` wide while it
    /// has a length, and none at all while it has none.
    static func barWidth(startHour: Double, endHour: Double, hourWidth: CGFloat, least: CGFloat) -> CGFloat {
        let length = (endHour - startHour) * hourWidth
        guard length > 0 else { return 0 }
        return max(least, length)
    }

    /// Lays the items out in one or two lanes. In two lanes each card takes the first lane that
    /// is free at its start. In one lane each card ends a gap before the next start and gives up
    /// the end of its title, and a card with too little room for any title joins the overflow at
    /// its time instead. A start never moves in either form. With an overflow control width, the
    /// hidden times that stand closer than that width become one control holding them all, and a
    /// card of the first lane that would start under it joins it instead, so no card starts under
    /// a control.
    static func layout<ID: Hashable>(
        items: [TimelineStripItem<ID>],
        rows: Int,
        viewport: CGFloat,
        hours: Int,
        leastHourWidth: CGFloat,
        gap: CGFloat,
        minimumWidth: CGFloat,
        maximumWidth: CGFloat,
        actionMaximumWidth: CGFloat,
        oneRowMinimumWidth: CGFloat,
        barLeastWidth: CGFloat,
        overflowWidth: CGFloat = 0
    ) -> TimelineStripLayout<ID> {
        let width = hourWidth(viewport: viewport, hours: hours, least: leastHourWidth)
        let content = contentWidth(hours: hours, hourWidth: width)
        var result = TimelineStripLayout<ID>(contentWidth: content, hourWidth: width)
        let twoRows = rows >= 2
        var laneEnds: [CGFloat] = twoRows ? [0, 0] : [0]
        for item in items {
            let x = item.startHour * width
            let preferred = preferredWidth(item,
                                           minimum: twoRows ? minimumWidth : 0,
                                           maximum: item.hasAction ? actionMaximumWidth : maximumWidth)
            if twoRows {
                let cardWidth = min(preferred, max(0, content - x))
                if cardWidth < oneRowMinimumWidth {
                    addOverflow(id: item.id, at: x, to: &result)
                    continue
                }
                var lane = laneEnds.firstIndex(where: { $0 <= x - gap }) ?? -1
                if lane < 0 {
                    addOverflow(id: item.id, at: x, to: &result)
                    continue
                }
                laneEnds[lane] = x + cardWidth
                result.frames.append(frame(item, x: x, width: cardWidth, lane: lane, hourWidth: width,
                                           barLeast: barLeastWidth))
            } else {
                let next = items.first(where: { $0.startHour > item.startHour })
                let roomEnd = next.map { $0.startHour * width - gap } ?? content
                let cardWidth = min(preferred, max(0, roomEnd - x))
                if cardWidth < oneRowMinimumWidth {
                    addOverflow(id: item.id, at: x, to: &result)
                    continue
                }
                result.frames.append(frame(item, x: x, width: cardWidth, lane: 0, hourWidth: width,
                                           barLeast: barLeastWidth))
            }
        }
        if overflowWidth > 0 { mergeOverflows(&result, items: items, controlWidth: overflowWidth) }
        return result
    }

    /// One control for the hidden times closer than a control width, standing at the first of
    /// them. A card of the first lane that starts inside its span joins it, because the control
    /// stands in that lane. The ids keep the order the items were laid out in.
    private static func mergeOverflows<ID: Hashable>(_ result: inout TimelineStripLayout<ID>,
                                                     items: [TimelineStripItem<ID>],
                                                     controlWidth: CGFloat) {
        var order: [ID: Int] = [:]
        for (index, item) in items.enumerated() where order[item.id] == nil { order[item.id] = index }
        var merged: [TimelineStripOverflow<ID>] = []
        for overflow in result.overflows.sorted(by: { $0.x < $1.x }) {
            if let last = merged.indices.last, overflow.x - merged[last].x < controlWidth {
                merged[last].ids.append(contentsOf: overflow.ids)
            } else {
                merged.append(overflow)
            }
        }
        var frames: [TimelineStripFrame<ID>] = []
        for frame in result.frames {
            if frame.lane == 0, let index = merged.firstIndex(where: {
                $0.x <= frame.x && frame.x < $0.x + controlWidth
            }) {
                merged[index].ids.append(frame.id)
            } else {
                frames.append(frame)
            }
        }
        result.frames = frames
        result.overflows = merged.map { overflow in
            TimelineStripOverflow(x: overflow.x,
                                  ids: overflow.ids.sorted { (order[$0] ?? 0) < (order[$1] ?? 0) })
        }
    }

    /// The scroll offset an arrow moves the strip to: one page of the viewport further or back,
    /// held where the day ends.
    static func scrollTarget(offset: CGFloat, viewport: CGFloat, content: CGFloat, forward: Bool) -> CGFloat {
        let last = max(0, content - viewport)
        let step = forward ? viewport : -viewport
        return min(last, max(0, offset + step))
    }

    private static func preferredWidth<ID: Hashable>(_ item: TimelineStripItem<ID>,
                                                     minimum: CGFloat, maximum: CGFloat) -> CGFloat {
        min(max(minimum, item.idealWidth), maximum)
    }

    private static func frame<ID: Hashable>(_ item: TimelineStripItem<ID>, x: CGFloat, width: CGFloat,
                                            lane: Int, hourWidth: CGFloat, barLeast: CGFloat) -> TimelineStripFrame<ID> {
        TimelineStripFrame(id: item.id, x: x, width: width, lane: lane,
                           barWidth: barWidth(startHour: item.startHour, endHour: item.endHour,
                                              hourWidth: hourWidth, least: barLeast))
    }

    private static func addOverflow<ID: Hashable>(id: ID, at x: CGFloat,
                                                  to result: inout TimelineStripLayout<ID>) {
        if let index = result.overflows.firstIndex(where: { abs($0.x - x) < 1 }) {
            result.overflows[index].ids.append(id)
        } else {
            result.overflows.append(TimelineStripOverflow(x: x, ids: [id]))
        }
    }
}

// MARK: - 2. TODAY STOPS
/// The three heights of the Today strip. The stored row count holds one or two rows, and the
/// fold stands apart from it, so unfolding returns to the stored rows.
enum TodayTimelineStop: Int, CaseIterable, Equatable {
    case twoRows = 2
    case oneRow = 1
    case folded = 0

    var label: String {
        switch self {
        case .twoRows: return "2 rows"
        case .oneRow: return "1 row"
        case .folded: return "Folded"
        }
    }

    /// The stored row count of this stop, or nil while folded, which keeps the stored count.
    var storedRows: Int? {
        switch self {
        case .twoRows: return 2
        case .oneRow: return 1
        case .folded: return nil
        }
    }

    /// The stop a stored row count and fold stand at. A count that is not one or two reads two.
    static func resolved(storedRows: Int, isFolded: Bool) -> TodayTimelineStop {
        if isFolded { return .folded }
        return storedRows == 1 ? .oneRow : .twoRows
    }

    /// The stops of the Today edge for the pane divider, largest pane first. The offsets are the
    /// heights the edge travels between stops: one row gives up a lane, and folding gives up the
    /// axis and the strip as well.
    static func dividerStops() -> [TranscriberPaneDividerStop] {
        let oneRowTravel = TodayTimelineMetrics.twoRowStripHeight - TodayTimelineMetrics.cardHeight
        let foldedTravel = oneRowTravel + TodayTimelineMetrics.axisHeight
            + TodayTimelineMetrics.stopAxisGap + TodayTimelineMetrics.headerStripSpacing
        return [
            TranscriberPaneDividerStop(id: "today-two-rows", label: TodayTimelineStop.twoRows.label, offset: 0),
            TranscriberPaneDividerStop(id: "today-one-row", label: TodayTimelineStop.oneRow.label,
                                       offset: -oneRowTravel),
            TranscriberPaneDividerStop(id: "today-folded", label: TodayTimelineStop.folded.label,
                                       offset: -foldedTravel),
        ]
    }

    static func stop(forDividerIndex index: Int) -> TodayTimelineStop {
        allCases.indices.contains(index) ? allCases[index] : .twoRows
    }

    func dividerIndex() -> Int { Self.allCases.firstIndex(of: self) ?? 0 }
}

/// The numbers of the Today timeline in unzoomed points.
enum TodayTimelineMetrics {
    /// The least width of one hour before the day scrolls sideways.
    static let leastHourWidth: CGFloat = 72
    /// The gap between two lanes, and before the next start in one row.
    static let laneGap: CGFloat = TranscriberStep.space4
    /// One card lane, the two-line row height.
    static let cardHeight: CGFloat = TranscriberRowHeight.twoLine.height
    /// Both lanes with the gap between them.
    static let twoRowStripHeight: CGFloat = 2 * TranscriberRowHeight.twoLine.height + 4
    /// The hour axis over the strip: the labels stand close over the first lane, as drawn.
    static let axisHeight: CGFloat = 18
    /// The room between the axis and the strip, which folding also gives up.
    static let stopAxisGap: CGFloat = TranscriberStep.space8
    /// The gap between the header and the strip, which folding also gives up.
    static let headerStripSpacing: CGFloat = TranscriberStep.space6
    /// The width of one hour label, centred on its hour line. Half of it stands before the
    /// first line and half after the last, so every label centres on its line inside the day.
    static let hourLabelWidth: CGFloat = 40
    /// The least bar width along a card's foot.
    static let barLeastWidth: CGFloat = 4
    /// The least room between the time of now and the hour label beside it.
    static let nowLabelGap: CGFloat = TranscriberStep.space4
    /// The least room a card needs in one row to show the start of its title. Below it the card
    /// joins the "+N" control at its time instead of standing as a sliver.
    static let oneRowMinimumWidth: CGFloat = 72
    /// The width of the "+N" control at a hidden time, which hidden times closer than it share.
    static let overflowControlWidth: CGFloat = 48
}

// MARK: - 3. TODAY ADAPTER
/// Turns one day overview into timeline strip frames in points as drawn, for a viewport width
/// and a row count. Hours follow the overview's window, which runs from 8 to 18 widened to fit.
enum TodayTimelineLayout {
    /// The laid-out day plus the hour marks and the now line on the same axis.
    struct Day: Equatable {
        var strip: TimelineStripLayout<TodayCardID>
        /// The hour each mark stands for, from the window's first hour to its last.
        var hours: [Date] = []
        /// Where now stands on the axis, clamped inside the drawn window.
        var nowX: CGFloat = 0
        /// The hour labels that leave because the time of now needs the room beside its line.
        /// The time of now always stands, so the hour it presses against gives way.
        var hiddenHourIndices: [Int] = []
        /// How far the first hour line stands from the leading edge: half an hour label,
        /// so the first label centres on its line instead of starting at the edge.
        var axisLeading: CGFloat = 0
    }

    static func layout(
        overview: TodayOverview,
        now: Date,
        recordingID: Int64?,
        viewportWidth: CGFloat,
        rows: Int,
        idealWidth: (TodayCard) -> CGFloat,
        hasAction: (TodayCard) -> Bool = { _ in false }
    ) -> Day {
        let windowStart = overview.windowStart
        let totalHours = max(1, Int((overview.windowEnd.timeIntervalSince(windowStart) / 3_600).rounded()))
        let items = overview.cards.map { card -> TimelineStripItem<TodayCardID> in
            let startHour = card.start.timeIntervalSince(windowStart) / 3_600
            let barEndHour = barEndHour(card, recordingID: recordingID, now: now, windowStart: windowStart)
            return TimelineStripItem(
                id: card.id,
                startHour: startHour,
                endHour: barEndHour ?? startHour,
                idealWidth: idealWidth(card),
                hasAction: hasAction(card)
            )
        }
        // A card face is wider than its bar, so a last event that ends in the final hour takes
        // one more hour of axis rather than running past the end of its day.
        let lastEnd = items.map(\.endHour).max() ?? 0
        let drawnHours = lastEnd > Double(totalHours - 1) ? totalHours + 1 : totalHours
        // The axis keeps half an hour label before its first line and after its last, so
        // the hours share what is left of the viewport and every label centres on its line.
        let labelWidth = rem(TodayTimelineMetrics.hourLabelWidth)
        let leading = labelWidth / 2
        var strip = TimelineStripLogic.layout(
            items: items,
            rows: rows,
            viewport: max(0, viewportWidth - labelWidth),
            hours: drawnHours,
            leastHourWidth: rem(TodayTimelineMetrics.leastHourWidth),
            gap: rem(TodayTimelineMetrics.laneGap),
            minimumWidth: rem(TodayOverviewBand.cardMinimumWidth),
            maximumWidth: rem(TodayOverviewBand.stripCardMinimumWidth),
            actionMaximumWidth: rem(TodayOverviewBand.actionCardMaximumWidth),
            oneRowMinimumWidth: rem(TodayTimelineMetrics.oneRowMinimumWidth),
            barLeastWidth: rem(TodayTimelineMetrics.barLeastWidth),
            overflowWidth: rem(TodayTimelineMetrics.overflowControlWidth)
        )
        for index in strip.frames.indices { strip.frames[index].x += leading }
        for index in strip.overflows.indices { strip.overflows[index].x += leading }
        strip.contentWidth += labelWidth
        let hours = (0...drawnHours).map { windowStart.addingTimeInterval(Double($0) * 3_600) }
        let nowHour = now.timeIntervalSince(windowStart) / 3_600
        let nowX = leading + min(max(0, nowHour * strip.hourWidth), strip.contentWidth - labelWidth)
        // The time of now and an hour label stand at their measured widths, centred on
        // their lines, so an hour label leaves when the room between the two texts would
        // fall under the least gap. The time of now never leaves.
        let calendar = Calendar.current
        let nowText = String(format: "%d:%02d", calendar.component(.hour, from: now),
                             calendar.component(.minute, from: now))
        let nowWidth = rem(TodayHeaderLogic.textWidth(nowText, size: TranscriberStep.text11, weight: .medium))
        let gap = rem(TodayTimelineMetrics.nowLabelGap)
        let hiddenHours = hours.indices.filter { index in
            let hourText = "\(calendar.component(.hour, from: hours[index])):00"
            let hourWidth = rem(TodayHeaderLogic.textWidth(hourText, size: TranscriberStep.text11, weight: .medium))
            let room = abs(leading + CGFloat(index) * strip.hourWidth - nowX) - (nowWidth + hourWidth) / 2
            return room < gap
        }
        return Day(strip: strip, hours: hours, nowX: nowX, hiddenHourIndices: hiddenHours,
                   axisLeading: leading)
    }

    /// Where a card's length bar ends, in hours from the window start. The recording card runs
    /// to now, an interrupted one ends at the length it saved, a recorded one after its length
    /// without its pauses, and a note with no recorded second has no bar. While an event waits,
    /// its bar has its scheduled length.
    static func barEndHour(_ card: TodayCard, recordingID: Int64?, now: Date, windowStart: Date) -> Double? {
        let end: Date?
        switch card.kind {
        case .live:
            if TodayOverviewLogic.isInterrupted(card, recordingID: recordingID) {
                end = card.storedLength > 0 ? card.start.addingTimeInterval(card.storedLength) : nil
            } else {
                end = max(now, card.start)
            }
        case .recorded:
            let length = card.end.timeIntervalSince(card.start)
            end = length > 0 ? card.end : nil
        case .upcoming:
            end = card.end > card.start ? card.end : nil
        }
        guard let end else { return nil }
        return end.timeIntervalSince(windowStart) / 3_600
    }

    /// Whether a card can return a bar at all, for hosts that draw the bar themselves.
    static func hasBar(_ card: TodayCard, recordingID: Int64?, now: Date) -> Bool {
        barEndHour(card, recordingID: recordingID, now: now, windowStart: card.start) != nil
    }
}
