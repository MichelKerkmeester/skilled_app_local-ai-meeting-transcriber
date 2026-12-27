// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Timeline Layout
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pure rules of the Timeline view: the current and previous calendar weeks as day rows on one
// hour axis, the figures of a week heading, and the lanes of overlapping cards. Nothing here draws,
// so a test reaches every rule without a window.
import Foundation
import SwiftUI
import TranscriberCore

// MARK: - 1. MODEL
/// One day of a Timeline week: the day and the cards that stand on it, in start order.
struct MeetingsTimelineDay: Identifiable, Equatable {
    let date: Date
    var isToday: Bool
    var cards: [TodayCard]

    var id: Date { date }
}

/// One calendar week of the Timeline, newest week first. A week stands even while no day of it
/// holds a card, so its heading can say so.
struct MeetingsTimelineWeek: Identifiable, Equatable {
    let start: Date
    var title: String
    /// The heading facts at the trailing end, such as "Week 50 · 6 recorded, 3h 15m · 5 to come".
    var facts: String
    var days: [MeetingsTimelineDay]

    var id: Date { start }
}

/// Two weeks on one hour axis: the week headings with their days, the shared hour window, and the
/// meetings a scope holds outside the two weeks.
struct MeetingsTimeline: Equatable {
    var weeks: [MeetingsTimelineWeek]
    /// The first hour every row shares.
    var windowStartHour: Int
    /// The last hour every row shares.
    var windowEndHour: Int
    /// Meetings of the scope whose readable start stands before the previous week.
    var olderMeetingCount = 0
    /// Every meeting the scope handed in, before the weeks took theirs.
    var scopedMeetingCount = 0

    /// Every card in the order the page draws and walks them: newest week and day first, then by start.
    var entries: [TodayCard] { weeks.flatMap { $0.days.flatMap(\.cards) } }
    /// The meetings in walking order, for the selection the page keeps between views.
    var meetingIDs: [Int64] {
        entries.compactMap { if case .meeting(let id) = $0.id { id } else { nil } }
    }
    var isEmpty: Bool { entries.isEmpty }

    func card(_ id: TodayCardID) -> TodayCard? {
        entries.first { $0.id == id }
    }
}

// MARK: - 2. BUILD
enum MeetingsTimelineLayout {
    /// The first hour of the shared axis and the hours it covers when nothing asks for more.
    static let defaultStartHour = 8
    static let defaultEndHour = 18

    /// Builds the two weeks from the meetings of a scope and the calendar events the app holds.
    /// A meeting whose start cannot be read stands in no week. An event a stored meeting already
    /// holds stands once, as that meeting. Days without a card have no row.
    static func build(
        meetings: [MeetingRecord],
        events: [UnifiedCalendarEvent],
        knownAs names: [String: Set<String>] = [:],
        recordingID: Int64? = nil,
        isStarting: Bool = false,
        now: Date,
        calendar: Calendar = .current
    ) -> MeetingsTimeline {
        let currentStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start
            ?? calendar.startOfDay(for: now)
        let previousStart = calendar.date(byAdding: .weekOfYear, value: -1, to: currentStart)
            ?? currentStart.addingTimeInterval(-7 * 86_400)
        let nextStart = calendar.date(byAdding: .weekOfYear, value: 1, to: currentStart)
            ?? currentStart.addingTimeInterval(7 * 86_400)

        var byDay: [Date: [TodayCard]] = [:]
        var older = 0
        for meeting in meetings {
            guard let start = MeetingBrowserLogic.parseDate(meeting.startTime) else { continue }
            if start < previousStart {
                older += 1
                continue
            }
            guard start < nextStart else { continue }
            let day = calendar.startOfDay(for: start)
            if meeting.status == .recording, isStarting {
                // The start notice over the page says that nothing records yet, and the meeting
                // still counts as a stored meeting for its calendar event.
                continue
            }
            if meeting.status == .recording, start <= now {
                byDay[day, default: []].append(TodayCard(
                    id: .meeting(meeting.id), kind: .live, title: meeting.title,
                    start: start, end: max(now, start),
                    storedLength: max(0, meeting.durationSeconds)))
            } else {
                byDay[day, default: []].append(TodayCard(
                    id: .meeting(meeting.id), kind: .recorded(meeting.status), title: meeting.title,
                    start: start, end: start.addingTimeInterval(max(0, meeting.durationSeconds)),
                    clockEnd: meeting.pauses.clockEnd(recorded: max(0, meeting.durationSeconds), from: start),
                    isAudioImport: meeting.source == .audioImport))
            }
        }

        let allNames = names.values.reduce(into: Set(events.map(CalendarAnswers.key))) { $0.formUnion($1) }
        for event in events where !event.isAllDay && event.endDate > now
            && event.startDate >= previousStart && event.startDate < nextStart {
            let day = calendar.startOfDay(for: event.startDate)
            let stored = meetings.contains { meeting in
                guard let start = MeetingBrowserLogic.parseDate(meeting.startTime),
                      calendar.isDate(start, inSameDayAs: event.startDate) else { return false }
                return CalendarMeetings.isStored(
                    meeting, for: event,
                    knownAs: names[CalendarAnswers.key(event)] ?? [], among: allNames,
                    at: now, calendar: calendar)
            }
            guard !stored else { continue }
            byDay[day, default: []].append(TodayCard(
                id: .event(event.id), kind: .upcoming, title: event.title,
                start: event.startDate, end: event.endDate, event: event))
        }

        func week(start: Date, title: String) -> MeetingsTimelineWeek {
            var days: [MeetingsTimelineDay] = []
            var cursorEnd = calendar.date(byAdding: .weekOfYear, value: 1, to: start) ?? start
                .addingTimeInterval(7 * 86_400)
            while let dayStart = calendar.date(byAdding: .day, value: -1, to: cursorEnd), dayStart >= start {
                if let cards = byDay[calendar.startOfDay(for: dayStart)] {
                    let sorted = cards.sorted { lhs, rhs in
                        if lhs.start != rhs.start { return lhs.start < rhs.start }
                        return order(lhs.id) < order(rhs.id)
                    }
                    days.append(MeetingsTimelineDay(
                        date: calendar.startOfDay(for: dayStart),
                        isToday: calendar.isDate(dayStart, inSameDayAs: now),
                        cards: sorted))
                }
                cursorEnd = dayStart
            }
            let cards = days.flatMap(\.cards)
            return MeetingsTimelineWeek(
                start: start, title: title,
                facts: facts(cards: cards, weekStart: start, recordingID: recordingID, calendar: calendar),
                days: days)
        }

        let cards = byDay.values.flatMap { $0 }
        let firstHour = cards.map { card in
            let dayStart = calendar.startOfDay(for: card.start)
            return Int(hoursFromDayStart(card.start, dayStart: dayStart).rounded(.down))
        }.min() ?? defaultStartHour
        let lastHour = cards.map { card in
            let dayStart = calendar.startOfDay(for: card.start)
            return Int(hoursFromDayStart(card.lineEnd, dayStart: dayStart).rounded(.up))
        }.max() ?? defaultStartHour
        let startHour = max(0, min(defaultStartHour, firstHour))
        // The axis runs one hour past the last meeting. `grid` adds the room a late card needs.
        let endHour = min(24, max(defaultEndHour, startHour + 1, lastHour + 1))

        return MeetingsTimeline(
            weeks: [
                week(start: currentStart, title: "This week"),
                week(start: previousStart, title: "Last week"),
            ],
            windowStartHour: startHour,
            windowEndHour: endHour,
            olderMeetingCount: older,
            scopedMeetingCount: meetings.count)
    }

    /// The days the line of now crosses: from the first day row down to the foot of today's row.
    /// Empty when no day row stands for today, so the line stands nowhere else.
    static func nowLineDates(weeks: [MeetingsTimelineWeek]) -> Set<Date> {
        let days = weeks.flatMap(\.days)
        guard let today = days.firstIndex(where: \.isToday) else { return [] }
        return Set(days[...today].map(\.date))
    }

    /// The heading facts of one week: its number, what was recorded and how long, and what is to come.
    static func facts(cards: [TodayCard], weekStart: Date, recordingID: Int64?,
                      calendar: Calendar = .current) -> String {
        let number = calendar.dateComponents([.weekOfYear], from: weekStart).weekOfYear ?? 1
        var parts: [String] = []
        let recorded = cards.filter { if case .recorded = $0.kind { return true }; return false }
        if !recorded.isEmpty {
            let seconds = recorded.reduce(0) { $0 + $1.end.timeIntervalSince($1.start) }
            parts.append("\(recorded.count) recorded, \(TranscriberDateFormatting.hoursMinutes(seconds))")
        }
        let live = cards.filter { $0.kind == .live }
        let interrupted = live.filter { TodayOverviewLogic.isInterrupted($0, recordingID: recordingID) }.count
        if live.count > interrupted { parts.append("\(live.count - interrupted) live") }
        if interrupted > 0 { parts.append("\(interrupted) interrupted") }
        let upcoming = cards.filter { $0.kind == .upcoming }.count
        if upcoming > 0 { parts.append("\(upcoming) to come") }
        return (["Week \(number)"] + (parts.isEmpty ? ["No meetings"] : parts)).joined(separator: " · ")
    }

    /// Hours from the start of the card's day, so a meeting that runs past midnight keeps its
    /// hours past the day end on its start day.
    static func hoursFromDayStart(_ date: Date, dayStart: Date) -> Double {
        date.timeIntervalSince(dayStart) / 3_600
    }

    private static func order(_ id: TodayCardID) -> String {
        switch id {
        case .meeting(let value): return "0-\(value)"
        case .event(let value): return "1-\(value)"
        }
    }

    // MARK: - 3. GEOMETRY
    /// Where one card stands in its day row: its place on the axis, its lane and its length bar.
    struct CardFrame: Equatable {
        let card: TodayCard
        var x: CGFloat
        var width: CGFloat
        var lane = 0
        var barWidth: CGFloat = 0
    }

    /// The width of one hour and of the whole lane room. The hours shrink until every card stands
    /// whole inside the viewport. At the least hour width the room grows past the viewport
    /// instead, so a card late in the evening keeps its face.
    static func grid(
        timeline: MeetingsTimeline, viewport: CGFloat, axisLeading: CGFloat, labelWidth: CGFloat,
        least: CGFloat, calendar: Calendar = .current, cardWidth: (TodayCard) -> CGFloat
    ) -> (hourWidth: CGFloat, laneWidth: CGFloat) {
        let span = CGFloat(max(1, timeline.windowEndHour - timeline.windowStartHour))
        let tail = TranscriberTheme.spacing4
        let places = timeline.entries.map { card in
            let relative = hoursFromDayStart(card.start, dayStart: calendar.startOfDay(for: card.start))
                - Double(timeline.windowStartHour)
            return (hours: CGFloat(max(0, relative)), width: cardWidth(card))
        }
        let whole = places.filter { $0.hours > 0 }
            .map { (viewport - axisLeading - $0.width - tail) / $0.hours }.min() ?? .infinity
        let hourWidth = max(least, min(whole, (viewport - 2 * labelWidth - tail) / span))
        let lastEdge = places.map { axisLeading + $0.hours * hourWidth + $0.width + tail }.max() ?? 0
        return (hourWidth, max(2 * labelWidth + span * hourWidth, lastEdge))
    }

    /// Lays one day out in as many lanes as its overlaps ask for. Each card takes the first lane
    /// that is free at its start, so no card is hidden and a later card returns to the first lane.
    /// A start never moves.
    static func frames(
        cards: [TodayCard],
        windowStartHour: Int,
        hourWidth: CGFloat,
        axisLeading: CGFloat,
        contentWidth: CGFloat,
        gap: CGFloat,
        minimumWidth: CGFloat,
        maximumWidth: CGFloat,
        actionMaximumWidth: CGFloat,
        barLeastWidth: CGFloat,
        recordingID: Int64?,
        now: Date,
        calendar: Calendar = .current,
        idealWidth: (TodayCard) -> CGFloat,
        hasAction: (TodayCard) -> Bool
    ) -> (frames: [CardFrame], laneCount: Int) {
        var laneEnds: [CGFloat] = []
        var result: [CardFrame] = []
        for card in cards {
            let dayStart = calendar.startOfDay(for: card.start)
            let startHour = hoursFromDayStart(card.start, dayStart: dayStart) - Double(windowStartHour)
            let x = axisLeading + CGFloat(max(0, startHour)) * hourWidth
            let preferred = min(max(minimumWidth, idealWidth(card)),
                                hasAction(card) ? actionMaximumWidth : maximumWidth)
            let width = min(preferred, max(0, contentWidth - x))
            var lane = laneEnds.firstIndex(where: { $0 <= x - gap }) ?? laneEnds.count
            if lane == laneEnds.count { laneEnds.append(0) }
            laneEnds[lane] = x + width
            let barEnd = TodayTimelineLayout.barEndHour(
                card, recordingID: recordingID, now: now, windowStart: dayStart)
            let barWidth = TimelineStripLogic.barWidth(
                startHour: startHour,
                endHour: (barEnd ?? hoursFromDayStart(card.start, dayStart: dayStart)) - Double(windowStartHour),
                hourWidth: hourWidth, least: barLeastWidth)
            result.append(CardFrame(card: card, x: x, width: width, lane: lane, barWidth: barWidth))
        }
        return (result, max(laneEnds.count, 1))
    }

    /// Where the horizontal scroll stands when the room changes: on the chosen card while one
    /// is chosen, else on the present time. While the preview edge is pulled the scroll
    /// re-centres without animation, so the grid follows the pull with no jump at each step.
    struct HorizontalAnchor: Equatable {
        let id: String
        let animated: Bool
    }

    static func horizontalAnchor(chosenID: TodayCardID?, isPullingWidth: Bool,
                                 cardAnchor: (TodayCardID) -> String, nowAnchor: String) -> HorizontalAnchor {
        HorizontalAnchor(id: chosenID.map(cardAnchor) ?? nowAnchor, animated: !isPullingWidth)
    }

    // MARK: - 4. KEYBOARD
    /// Where an arrow lands in the two weeks. Up and down walk the cards in the order the page
    /// draws them across the days. Left and right stay inside the card's day. With nothing chosen,
    /// the first arrow marks the first card.
    static func target(in timeline: MeetingsTimeline, current: TodayCardID?,
                       direction: TranscriberTileGridDirection) -> TodayCardID? {
        let days = timeline.weeks.flatMap(\.days)
        let flat = days.flatMap(\.cards)
        guard let first = flat.first?.id else { return nil }
        guard let current, flat.contains(where: { $0.id == current }) else { return first }
        switch direction {
        case .up, .down:
            let index = flat.firstIndex { $0.id == current } ?? 0
            let next = direction == .down ? index + 1 : index - 1
            return flat.indices.contains(next) ? flat[next].id : nil
        case .left, .right:
            guard let day = days.first(where: { $0.cards.contains { $0.id == current } }),
                  let index = day.cards.firstIndex(where: { $0.id == current }) else { return nil }
            let next = direction == .right ? index + 1 : index - 1
            return day.cards.indices.contains(next) ? day.cards[next].id : nil
        }
    }
}
