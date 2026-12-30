// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Week
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pure rules of the week strip over the Meetings page: the Monday week a day stands
// in, the week the page opens on, the blocks a day shows and hides, and the month grid
// under the week label. Nothing here draws, so a test reaches every rule without a window.
import Foundation
import TranscriberCore

// MARK: - 1. WEEK
/// The week the strip opens on and the day it rings, if any.
struct MeetingsWeekChoice: Equatable {
    let weekStart: Date
    /// The first busy day of a week past this one, ringed in a neutral circle. Nil in this week.
    let firstBusyDay: Date?
    /// Whether any meeting or event still comes after now.
    let hasComing: Bool
}

/// One day column of the strip: its blocks in time order and the count it holds back.
struct MeetingsWeekDay: Equatable, Identifiable {
    let day: Date
    let shown: [TodayCard]
    let overflow: Int

    var id: Date { day }
}

/// One prepared day column of a week, with the words already formatted for its header, its
/// spoken label and the month picker. It holds no view, so the Calendar can draw the same week
/// without preparing it again.
struct MeetingsWeekPreparedDay: Equatable, Identifiable {
    let date: Date
    let shown: [TodayCard]
    let overflow: Int
    /// The day of the month in the strip, such as 2.
    let number: Int
    /// The weekday as the strip names it beside the number, such as Mon.
    let weekdayShort: String
    /// What VoiceOver reads for the day column, such as Monday, December 2.
    let accessibilityLabel: String
    /// The unzoomed width of the short weekday, measured when the week is prepared.
    let weekdayWidth: CGFloat

    var id: Date { date }
}

/// A whole week prepared once from its events: its title, both range forms and its seven day
/// columns with their words already made. It is a plain value, so a page or the Calendar can
/// hold it across width changes and draw it without preparing it again.
struct MeetingsWeekPrepared: Equatable {
    let weekStart: Date
    let weekTitle: String
    let rangeTitle: String
    let shortRangeTitle: String
    let days: [MeetingsWeekPreparedDay]
}

/// A day column of the strip as the day rules read it: its day and the blocks it holds.
/// The plain column and the prepared one both answer, so one rule serves the strip and
/// its tests.
protocol MeetingsWeekDayReading {
    var day: Date { get }
    var shown: [TodayCard] { get }
    var overflow: Int { get }
}

extension MeetingsWeekDay: MeetingsWeekDayReading {}

extension MeetingsWeekPreparedDay: MeetingsWeekDayReading {
    var day: Date { date }
}

extension FolderMeetingRow {
    /// The full record a light row stands for, with no notes or transcript.
    /// A reader that matches meetings to calendar events reads this record,
    /// so a meeting past the loaded records keeps its identity and status.
    var asRecord: MeetingRecord {
        MeetingRecord(id: id, title: title, startTime: startTime,
                      durationSeconds: durationSeconds, rawTranscript: "",
                      formattedNotes: "", wordCount: 0, folderID: folderID,
                      calendarEventID: calendarEventID,
                      calendarOccurrence: calendarOccurrence,
                      status: status, source: source, pauses: pauses)
    }
}

enum MeetingsWeekLogic {
    /// How many blocks a day shows before the "+N" row.
    static let shownPerDay = 3

    /// The Monday that opens the week holding `day`. Weeks run Monday to Sunday here,
    /// as the strip draws them.
    static func weekStart(of day: Date, calendar: Calendar = .current) -> Date {
        let start = calendar.startOfDay(for: day)
        let weekday = calendar.component(.weekday, from: start)
        let back = (weekday + 5) % 7
        return calendar.date(byAdding: .day, value: -back, to: start) ?? start
    }

    /// The seven day starts of the week opening at `start`.
    static func days(of week: Date, calendar: Calendar = .current) -> [Date] {
        (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: week) }
    }

    /// The week the strip opens on. While the rest of this week holds a meeting or an
    /// event, it opens here. Past that it opens on the next week that holds one and
    /// rings that week's first busy day. With nothing coming at all it opens here and
    /// `firstBusyDay` stays nil.
    static func openingWeek(now: Date, busyDays: Set<Date>, calendar: Calendar = .current) -> MeetingsWeekChoice {
        let today = calendar.startOfDay(for: now)
        let thisWeek = weekStart(of: today, calendar: calendar)
        let coming = busyDays.filter { $0 >= today }.sorted()
        let restOfWeek = coming.filter { $0 < (calendar.date(byAdding: .day, value: 7, to: thisWeek) ?? thisWeek) }
        guard restOfWeek.isEmpty else {
            return MeetingsWeekChoice(weekStart: thisWeek, firstBusyDay: nil, hasComing: true)
        }
        guard let first = coming.first else {
            return MeetingsWeekChoice(weekStart: thisWeek, firstBusyDay: nil, hasComing: false)
        }
        return MeetingsWeekChoice(weekStart: weekStart(of: first, calendar: calendar),
                                  firstBusyDay: first, hasComing: true)
    }

    /// "Week 50", the ISO week number of the week opening at `start`.
    static func weekTitle(of week: Date, calendar: Calendar = .current) -> String {
        let number = calendar.component(.weekOfYear, from: week)
        return "Week \(number)"
    }

    /// "7 to 13 December 2026", or with both months where the week straddles one. The short
    /// form drops the year and shortens the month, such as "7 to 13 Dec", so the range keeps
    /// one line where the full words no longer fit.
    static func rangeTitle(of week: Date, calendar: Calendar = .current, short: Bool = false) -> String {
        let days = self.days(of: week, calendar: calendar)
        guard let first = days.first, let last = days.last else { return "" }
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale(identifier: "en_US_POSIX")
        let firstDay = calendar.component(.day, from: first)
        let lastDay = calendar.component(.day, from: last)
        let year = calendar.component(.year, from: last)
        if calendar.component(.month, from: first) == calendar.component(.month, from: last) {
            formatter.dateFormat = short ? "MMM" : "MMMM"
            let month = formatter.string(from: first)
            return short ? "\(firstDay) to \(lastDay) \(month)" : "\(firstDay) to \(lastDay) \(month) \(year)"
        }
        formatter.dateFormat = short ? "d MMM" : "d MMMM"
        let tail = short ? formatter.string(from: last) : "\(formatter.string(from: last)) \(year)"
        return "\(formatter.string(from: first)) to \(tail)"
    }

    /// The width one day column holds for its blocks, in unzoomed points, at a page width in
    /// unzoomed points. The strip pads the page by 12 at both sides and each column by 4.
    static func columnWidth(pageWidth: CGFloat) -> CGFloat {
        columnWidth(pageWidth: pageWidth, shownCount: 7)
    }

    /// The width one shown day column holds, in unzoomed points, when `shownCount`
    /// days share the page width evenly.
    static func columnWidth(pageWidth: CGFloat, shownCount: Int) -> CGFloat {
        max((pageWidth - 24) / CGFloat(max(shownCount, 1)) - 8, 0)
    }

    /// The days that stand while empty days are hidden: only days with a block.
    /// A week without any meeting keeps all seven days.
    static func visibleDays(_ days: [MeetingsWeekDay], hidesEmpty: Bool) -> [MeetingsWeekDay] {
        guard hidesEmpty else { return days }
        let busy = days.filter { !$0.shown.isEmpty || $0.overflow > 0 }
        return busy.isEmpty ? days : busy
    }

    /// How many days the empty-days choice hides in this week.
    static func hiddenDayCount(_ days: [MeetingsWeekDay], hidesEmpty: Bool) -> Int {
        max(0, days.count - visibleDays(days, hidesEmpty: hidesEmpty).count)
    }

    /// The day columns the strip shows under its two choices, in their week order.
    /// `hidesEmpty` keeps only the days with a block, and a week without any block keeps
    /// all its days. `hidesPast` drops the days before today, but only in the week that
    /// holds today: a week wholly past or ahead keeps its days, so the strip is never
    /// empty, and today always stays. When both choices together leave nothing, the
    /// strip shows today.
    static func shownDays<D: MeetingsWeekDayReading>(_ days: [D], today: Date, hidesEmpty: Bool,
                                                     hidesPast: Bool, calendar: Calendar = .current) -> [D] {
        let todayStart = calendar.startOfDay(for: today)
        let holdsToday = days.contains { calendar.isDate($0.day, inSameDayAs: todayStart) }
        var kept = days
        if hidesPast, holdsToday {
            kept = kept.filter { calendar.startOfDay(for: $0.day) >= todayStart }
        }
        if hidesEmpty {
            let busy = kept.filter { !$0.shown.isEmpty || $0.overflow > 0 }
            if !busy.isEmpty {
                kept = busy
            } else if hidesPast, holdsToday {
                // Both choices leave nothing: the strip shows today.
                kept = days.filter { calendar.isDate($0.day, inSameDayAs: todayStart) }
            }
        }
        return kept.isEmpty ? days : kept
    }

    /// The month grid under the week label: the weeks that hold the month, Monday first,
    /// from the Monday of the week holding the first to the Sunday of the last.
    static func monthDays(containing day: Date, calendar: Calendar = .current) -> [Date] {
        guard let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: day)),
              let range = calendar.dateInterval(of: .month, for: monthStart),
              let end = calendar.date(byAdding: .day, value: -1, to: range.end) else {
            return days(of: weekStart(of: day, calendar: calendar), calendar: calendar)
        }
        let start = weekStart(of: monthStart, calendar: calendar)
        let lastWeek = weekStart(of: end, calendar: calendar)
        var days: [Date] = []
        var current = start
        while current <= lastWeek {
            days += self.days(of: current, calendar: calendar)
            current = calendar.date(byAdding: .day, value: 7, to: current) ?? current.addingTimeInterval(7 * 86_400)
        }
        return days
    }

    /// The blocks of one week from the stored meetings and the calendar events. A stored
    /// meeting shows once, in place of the event that holds it.
    static func events(meetings: [MeetingRecord], lightRows: [FolderMeetingRow] = [],
                       recordingID: Int64? = nil, upcoming: [UnifiedCalendarEvent],
                       knownAs names: [String: Set<String>] = [:], now: Date,
                       calendar: Calendar = .current) -> [TodayCard] {
        var cards: [TodayCard] = []
        var stored: [MeetingRecord] = []
        for meeting in meetings {
            guard let start = MeetingBrowserLogic.parseDate(meeting.startTime) else { continue }
            stored.append(meeting)
            if meeting.status == .recording, start <= now,
               now.timeIntervalSince(start) < TodayOverviewLogic.liveHorizon,
               meeting.id == recordingID {
                cards.append(TodayCard(id: .meeting(meeting.id), kind: .live, title: meeting.title,
                                       start: start, end: max(now, start),
                                       storedLength: max(0, meeting.durationSeconds),
                                       holdsRecordingOrTranscript: holdsRecordingOrTranscript(meeting)))
            } else {
                cards.append(TodayCard(id: .meeting(meeting.id), kind: .recorded(meeting.status),
                                       title: meeting.title, start: start,
                                       end: start.addingTimeInterval(max(0, meeting.durationSeconds)),
                                       clockEnd: meeting.pauses.clockEnd(recorded: max(0, meeting.durationSeconds), from: start),
                                       isAudioImport: meeting.source == .audioImport,
                                       holdsRecordingOrTranscript: holdsRecordingOrTranscript(meeting)))
            }
        }
        // Light rows past the loaded records stand with a plain record each, so a scoped
        // list hides no day block and an event a light meeting already carries shows once.
        let recordedIDs = Set(meetings.map(\.id))
        for row in lightRows where !recordedIDs.contains(row.id) {
            guard let start = MeetingBrowserLogic.parseDate(row.startTime) else { continue }
            stored.append(row.asRecord)
            if row.status == .recording, start <= now,
               now.timeIntervalSince(start) < TodayOverviewLogic.liveHorizon,
               row.id == recordingID {
                cards.append(TodayCard(id: .meeting(row.id), kind: .live, title: row.title,
                                       start: start, end: max(now, start),
                                       storedLength: max(0, row.durationSeconds),
                                       holdsRecordingOrTranscript: row.hasRecording || row.durationSeconds > 0))
            } else {
                cards.append(TodayCard(
                    id: .meeting(row.id), kind: .recorded(row.status),
                    title: row.title, start: start,
                    end: start.addingTimeInterval(max(0, row.durationSeconds)),
                    clockEnd: row.pauses.clockEnd(
                        recorded: max(0, row.durationSeconds), from: start),
                    isAudioImport: row.source == .audioImport,
                    holdsRecordingOrTranscript: row.hasRecording || row.durationSeconds > 0))
            }
        }
        let allNames = names.values.reduce(into: Set(upcoming.map(CalendarAnswers.key))) { $0.formUnion($1) }
        for event in upcoming where !event.isAllDay {
            let alreadyStored = stored.contains(where: {
                CalendarMeetings.isStored($0, for: event, knownAs: names[CalendarAnswers.key(event)] ?? [],
                                          among: allNames, at: now, calendar: calendar)
            })
            guard !alreadyStored else { continue }
            cards.append(TodayCard(id: .event(event.id), kind: .upcoming, title: event.title,
                                   start: event.startDate, end: event.endDate, event: event))
        }
        return cards.sorted { lhs, rhs in
            if lhs.start != rhs.start { return lhs.start < rhs.start }
            return lhs.id == rhs.id ? false : String(describing: lhs.id) < String(describing: rhs.id)
        }
    }

    /// True when the app holds a recording or a transcript for the meeting: an audio file
    /// stands for it, or transcript words were saved. A note-only meeting holds neither.
    private static func holdsRecordingOrTranscript(_ meeting: MeetingRecord) -> Bool {
        meeting.micAudioPath != nil || meeting.systemAudioPath != nil || meeting.savedRecordingPath != nil
            || !meeting.rawTranscript.isEmpty
    }

    /// The day columns of one week. Each day shows its first `shownPerDay` blocks in time
    /// order and holds the rest behind its overflow count.
    static func days(_ events: [TodayCard], of week: Date, calendar: Calendar = .current) -> [MeetingsWeekDay] {
        days(of: week, calendar: calendar).map { day in
            let end = calendar.date(byAdding: .day, value: 1, to: day) ?? day.addingTimeInterval(86_400)
            let held = events.filter { $0.start >= day && $0.start < end }
            return MeetingsWeekDay(day: day, shown: Array(held.prefix(shownPerDay)),
                                   overflow: max(0, held.count - shownPerDay))
        }
    }

    /// One whole week prepared once from the events. The day columns keep all seven days so the
    /// empty-days choice stays a view choice. A week with these events and this start always
    /// prepares the same value, so a host can keep it across width changes.
    static func prepareWeek(events: [TodayCard], weekStart: Date,
                            calendar: Calendar = .current,
                            locale: Locale = .current) -> MeetingsWeekPrepared {
        let weekDays = days(events, of: weekStart, calendar: calendar)
        var weekdayStyle = Date.FormatStyle.dateTime.weekday(.abbreviated)
        weekdayStyle.locale = locale
        weekdayStyle.timeZone = calendar.timeZone
        var labelStyle = Date.FormatStyle.dateTime.weekday(.wide).day().month()
        labelStyle.locale = locale
        labelStyle.timeZone = calendar.timeZone
        let preparedDays = weekDays.map { day -> MeetingsWeekPreparedDay in
            let weekday = day.day.formatted(weekdayStyle)
            return MeetingsWeekPreparedDay(
                date: day.day, shown: day.shown, overflow: day.overflow,
                number: calendar.component(.day, from: day.day),
                weekdayShort: weekday,
                accessibilityLabel: day.day.formatted(labelStyle),
                weekdayWidth: TranscriberEventCardLineLayout.textWidth(
                    weekday, size: TranscriberStep.text13, weight: .regular))
        }
        return MeetingsWeekPrepared(
            weekStart: weekStart,
            weekTitle: weekTitle(of: weekStart, calendar: calendar),
            rangeTitle: rangeTitle(of: weekStart, calendar: calendar),
            shortRangeTitle: rangeTitle(of: weekStart, calendar: calendar, short: true),
            days: preparedDays)
    }

    /// Whether a block stands in the past at `now`. The end decides: a block that has
    /// ended reads as past even when no recording stands for it. A live block never
    /// reads as past.
    static func isPast(_ card: TodayCard, now: Date) -> Bool {
        card.kind != .live && card.end <= now
    }

    /// Whether the calendar access line stands under the week: the notice stands only while
    /// no calendar can be read, and folding folds it away with the strip.
    static func showsCalendarAccessLine(notice: CalendarAccessNotice?, isFolded: Bool) -> Bool {
        notice != nil && !isFolded
    }

    /// The day starts that hold a block, for the opening week choice.
    static func busyDays(_ events: [TodayCard], calendar: Calendar = .current) -> Set<Date> {
        Set(events.map { calendar.startOfDay(for: $0.start) })
    }

    /// The first coming block: an upcoming block that has not ended. A block
    /// that already started counts, because its join still stands.
    static func nextComingCard(_ cards: [TodayCard], now: Date) -> TodayCard? {
        cards.filter { $0.kind == .upcoming && $0.end > now }
            .min { $0.start < $1.start }
    }
}
