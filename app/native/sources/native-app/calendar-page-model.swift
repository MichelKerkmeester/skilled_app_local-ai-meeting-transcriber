// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Page Model
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore

// MARK: - 1. DAY ITEMS
/// One meeting or one coming event of the shown day, as a block and as a card share it.
enum CalendarDayRelation: Equatable {
    case today, past, future
}

/// What a card's own button runs. A past card can open its meeting, and only the next coming
/// card offers the join or the add, as the Today band decides it.
enum CalendarCardPrimary: Equatable {
    case none
    case join(MeetingJoinDefaultAction)
    case addToMeetings
    case openMeeting

    var label: String? {
        switch self {
        case .none: return nil
        case .join(let action): return action.buttonLabel
        case .addToMeetings: return "Add to meetings"
        case .openMeeting: return "Open"
        }
    }
}

/// One open task a card shows, from the notes of the meeting it belongs to. The line is the
/// line of the checkbox in those notes, so ticking it flips the same line there.
struct CalendarTaskLine: Equatable, Identifiable {
    let line: Int
    let title: String
    var owner: String? = nil
    var dueLabel: String? = nil
    let isDone: Bool
    let meetingID: Int64

    var id: Int { line }
}

/// One card at the right of the day: a coming meeting with what to prepare, a past meeting with
/// what it left open, or a finished meeting of today.
struct CalendarCardData: Equatable, Identifiable {
    let id: TodayCardID
    let title: String
    let start: Date
    let end: Date
    var attendees: [String] = []
    var tasks: [CalendarTaskLine] = []
    /// The line under the tasks, such as the last time of a series or that nothing is left open.
    var footerLine: String? = nil
    /// The summary line of a past meeting, under its tasks.
    var summaryLine: String? = nil
    var primary: CalendarCardPrimary = .none
    var meetingID: Int64? = nil
    var event: UnifiedCalendarEvent? = nil

    var duration: TimeInterval { end.timeIntervalSince(start) }
}

/// One meeting block of the hour column, placed by the overlap rule into a column of its group.
struct CalendarBlockData: Equatable, Identifiable {
    enum Kind: Equatable {
        case recorded, live, upcoming
    }

    let id: TodayCardID
    let title: String
    let start: Date
    let end: Date
    let kind: Kind
    /// The words at the trailing edge: the length of a recording, how soon the next meeting
    /// starts, or who a coming meeting is with.
    var trailing: String? = nil
    var column: Int = 0
    var columns: Int = 1
    var meetingID: Int64? = nil
    var event: UnifiedCalendarEvent? = nil

    var duration: TimeInterval { end.timeIntervalSince(start) }
}

/// One day column of the week: its blocks at the hours of the day. A block that overlaps another
/// stands in its own column of the day, so the two share the width of the day.
struct CalendarWeekColumn: Equatable, Identifiable {
    let day: Date
    let isWeekend: Bool
    var blocks: [CalendarBlockData] = []

    var id: Date { day }
}

/// Everything one shown week draws. The columns hold the blocks of their days, and the counts
/// read the same blocks, so the week holds what its days hold.
struct CalendarWeekSnapshot: Equatable {
    let anchor: Date
    let weekStart: Date
    let now: Date
    let today: Date
    let factsLine: String
    let recordedCount: Int
    let recordedSeconds: Double
    let upcomingCount: Int
    let firstHour: Int
    let lastHour: Int
    var columns: [CalendarWeekColumn] = []
    var nextJoinID: TodayCardID? = nil
    var defaultChosenID: TodayCardID? = nil
    var failures: [String] = []

    /// Every block of the week in the order it starts.
    var allBlocks: [CalendarBlockData] {
        columns.flatMap(\.blocks).sorted { ($0.start, $0.end) < ($1.start, $1.end) }
    }
}

/// One day cell of the month grid: the meetings that start on that day.
struct CalendarMonthCellData: Equatable, Identifiable {
    let date: Date
    let dayNumber: Int
    let isOutsideMonth: Bool
    let isWeekend: Bool
    var entries: [CalendarBlockData] = []

    var id: Date { date }

    /// The entries past the three a cell draws, as the count line under them.
    var moreCount: Int { max(0, entries.count - 3) }
}

/// Everything one shown month draws: whole week rows from the week the month starts in to the
/// week it ends in, and the counts of the month itself.
struct CalendarMonthSnapshot: Equatable {
    let anchor: Date
    let monthStart: Date
    let now: Date
    let today: Date
    let factsLine: String
    let recordedCount: Int
    let upcomingCount: Int
    var weeks: [[CalendarMonthCellData]] = []
    var failures: [String] = []

    var allCells: [CalendarMonthCellData] { weeks.flatMap { $0 } }

    func cell(for date: Date, calendar: Calendar) -> CalendarMonthCellData? {
        let dayStart = calendar.startOfDay(for: date)
        return allCells.first { calendar.isDate($0.date, inSameDayAs: dayStart) }
    }
}

/// One row of the day pane: a meeting of the chosen day with the words its line reads.
struct CalendarPaneRow: Equatable, Identifiable {
    let id: TodayCardID
    let title: String
    let start: Date
    let duration: TimeInterval
    let isUpcoming: Bool
    var attendees: [String] = []
    /// How soon the next meeting to come starts, in the words of the day blocks, when it holds.
    var startsIn: String? = nil
}

/// Everything the day pane draws for one chosen day of the month.
struct CalendarDayPaneData: Equatable {
    let day: Date
    let factsLine: String
    var recorded: [CalendarPaneRow] = []
    var upcoming: [CalendarPaneRow] = []
    var nextPrimary: CalendarCardPrimary = .none
    var nextEvent: UnifiedCalendarEvent? = nil

    var isEmpty: Bool { recorded.isEmpty && upcoming.isEmpty }
}

/// Everything the meeting pane draws for one chosen block of the week.
struct CalendarMeetingPaneData: Equatable {
    let id: TodayCardID
    let title: String
    /// The weekday and date with the start time and length, in one line of facts.
    let dateLine: String
    /// The second line of facts: the state of the meeting in words.
    let stateLine: String
    let kind: CalendarBlockData.Kind
    var attendees: [String] = []
    /// The words under Summary for a recorded meeting and under Last time for a coming one.
    var summary: String? = nil
    var tasks: [CalendarTaskLine] = []
    var primary: CalendarCardPrimary = .none
    var meetingID: Int64? = nil
    var event: UnifiedCalendarEvent? = nil
    /// The recording file a Play press opens, when the recording is still on disk.
    var recordingPath: String? = nil

    var isUpcoming: Bool { kind == .upcoming }
}

/// Everything one shown day draws, built from the recorded meetings and the merged range events.
struct CalendarDaySnapshot: Equatable {
    let day: Date
    let now: Date
    let relation: CalendarDayRelation
    let factsLine: String
    let recordedCount: Int
    let recordedSeconds: Double
    let upcomingCount: Int
    let openTaskCount: Int
    /// The first and last hour label of the column, the last one included.
    let firstHour: Int
    let lastHour: Int
    var blocks: [CalendarBlockData] = []
    /// The cards beside the hours: Prepare for today and later days, Left open for past days.
    var cards: [CalendarCardData] = []
    /// The finished meetings of today, behind their disclosure.
    var finishedCards: [CalendarCardData] = []
    var nextJoinID: TodayCardID? = nil
    var defaultChosenID: TodayCardID? = nil
    var failures: [String] = []

    var isToday: Bool { relation == .today }

    /// The card a Return press opens and a past card's Open button belongs to.
    var chosenCard: CalendarCardData? {
        guard let defaultChosenID else { return cards.first }
        return cards.first { $0.id == defaultChosenID }
            ?? finishedCards.first { $0.id == defaultChosenID }
    }
}

/// The two sources of one day, already read. Recorded meetings come from the store by their
/// start, the series meetings are the store's answer for the coming events, and the events are
/// the merged range answer.
struct CalendarPageInputs {
    var recorded: [MeetingRecord] = []
    var seriesMeetings: [MeetingRecord] = []
    var events: [UnifiedCalendarEvent] = []
    var knownAs: [String: Set<String>] = [:]
    var attendeesByMeeting: [Int64: [String]] = [:]
    /// The recordings a pane may play, by meeting. An entry stands only while its file is on disk.
    var playableRecordingPaths: [Int64: String] = [:]
    var joinDefault: MeetingJoinDefaultAction = .joinAndRecord
    var isRecordingBusy: Bool = false
    var failures: [String] = []
}

/// Which ranges have read their recorded meetings and their account events. A day may
/// only say it is empty once both reads for its range have landed, so a slow account
/// never makes a loaded day look bare while its meetings already stand.
struct CalendarRangeLoadState: Equatable {
    private(set) var recordedKeys: Set<String> = []
    private(set) var eventsKeys: Set<String> = []

    /// Starts a fresh read of one range. The last content stays on screen, but the
    /// empty claim waits for the new read to land.
    mutating func beginReload(_ key: String) {
        recordedKeys.remove(key)
        eventsKeys.remove(key)
    }

    mutating func markRecorded(_ key: String) {
        recordedKeys.insert(key)
    }

    mutating func markEvents(_ key: String) {
        eventsKeys.insert(key)
    }

    func allowsEmptyDay(key: String) -> Bool {
        recordedKeys.contains(key) && eventsKeys.contains(key)
    }
}

/// The last snapshots the page built, one per kind. A snapshot parses the notes of
/// its range, so a redraw that changes nothing the snapshot reads, such as a window
/// resize step, takes the kept snapshot instead of parsing the range again. The key
/// names the range, the chosen day, the version of its inputs and the minute, and a
/// changed key rebuilds once.
final class CalendarSnapshotCache {
    struct Key: Equatable {
        let range: String
        let day: Date
        let version: Int
        let minute: Int
    }

    private var daySlot: (Key, CalendarDaySnapshot)?
    private var weekSlot: (Key, CalendarWeekSnapshot)?
    private var monthSlot: (Key, CalendarMonthSnapshot)?
    private var weekPaneSlot: (String, CalendarMeetingPaneData)?

    func day(key: Key, build: () -> CalendarDaySnapshot) -> CalendarDaySnapshot {
        if let slot = daySlot, slot.0 == key { return slot.1 }
        let built = build()
        daySlot = (key, built)
        return built
    }

    func week(key: Key, build: () -> CalendarWeekSnapshot) -> CalendarWeekSnapshot {
        if let slot = weekSlot, slot.0 == key { return slot.1 }
        let built = build()
        weekSlot = (key, built)
        return built
    }

    func month(key: Key, build: () -> CalendarMonthSnapshot) -> CalendarMonthSnapshot {
        if let slot = monthSlot, slot.0 == key { return slot.1 }
        let built = build()
        monthSlot = (key, built)
        return built
    }

    /// The pane of one week block, kept until its key changes. The pane reads the
    /// summary and open tasks of one meeting, so a redraw must not read them again.
    func weekPane(key: String, build: () -> CalendarMeetingPaneData?) -> CalendarMeetingPaneData? {
        if let slot = weekPaneSlot, slot.0 == key { return slot.1 }
        let built = build()
        weekPaneSlot = built.map { (key, $0) }
        return built
    }
}

// MARK: - 2. LAYOUT RULES
/// How the page shares its width: the hour column takes the day length, and below the narrow
/// breakpoint the cards stand first and the hours under them in one scroll.
enum CalendarPageLayout {
    static func isStacked(pageWidth: CGFloat, factor: CGFloat) -> Bool {
        TranscriberPageGrid.isBelow(TranscriberPageGrid.narrowBreakpoint, width: pageWidth, factor: factor)
    }

    static func hourColumnWidth(pageWidth: CGFloat, factor: CGFloat) -> CGFloat {
        TranscriberFluidLength.dayHours.points(width: pageWidth, factor: factor)
    }

    static func pageBarWraps(pageWidth: CGFloat, controls: CGFloat, titleLeast: CGFloat = 240, factor: CGFloat) -> Bool {
        TranscriberPageBarPlan.plan(available: pageWidth / factor, least: titleLeast, controls: controls, gap: 12).wraps
    }

    /// Whether the pane stands over the grid instead of beside it. Below the narrow breakpoint
    /// the grid keeps the width and the pane opens over it from a chosen meeting or day.
    static func paneCovers(pageWidth: CGFloat, factor: CGFloat) -> Bool {
        TranscriberPageGrid.isBelow(TranscriberPageGrid.narrowBreakpoint, width: pageWidth, factor: factor)
    }

    /// Whether weekend columns take the width of the other columns. Below 600 unzoomed points
    /// every column of the week and the month stands at one width.
    static func equalWeekendColumns(pageWidth: CGFloat, factor: CGFloat) -> Bool {
        TranscriberPageGrid.isBelow(600, width: pageWidth, factor: factor)
    }

    /// Whether the month draws a count per day in place of its entries. Below 600 unzoomed
    /// points a cell holds the number and the count, and nothing else.
    static func showsMonthCounts(pageWidth: CGFloat, factor: CGFloat) -> Bool {
        TranscriberPageGrid.isBelow(600, width: pageWidth, factor: factor)
    }

    /// The height of one hour block in unzoomed points. A block grows with its length at the
    /// hour scale, less a two point gap, and never stands shorter than the height its one line
    /// of words needs, so a short meeting still reads whole and two meetings of forty five
    /// minutes stand the same height. A block that would run past the last hour stops there.
    static func blockHeight(durationSeconds: Double, remainingPoints: Double) -> Double {
        let scaled = durationSeconds / 3_600 * 56 - 2
        return min(max(scaled, 30), max(remainingPoints, 30))
    }

    /// The height of a week block whose name stands on two lines, in unzoomed points: its
    /// start time line with two name lines under it at the block type sizes. A full hour keeps
    /// both lines when the next meeting follows at once.
    static let weekTwoLineBlockHeight: Double = 54

    /// The height of one week block in unzoomed points. A short meeting stands as tall as its
    /// time line with two name lines when the time after it is free, so its name wraps by
    /// words instead of cutting on one line. The block stops two points before the next block
    /// in its lane and at the last hour, so a following meeting keeps its own place.
    static func weekBlockHeight(durationSeconds: Double, remainingPoints: Double,
                                nextStartPoints: Double?) -> Double {
        let durationHeight = blockHeight(durationSeconds: durationSeconds, remainingPoints: remainingPoints)
        let wanted = max(durationHeight, weekTwoLineBlockHeight)
        let nextLimit = nextStartPoints.map { $0 - 2 } ?? .infinity
        return min(wanted, max(min(remainingPoints, nextLimit), 0))
    }
}

// MARK: - 3. SNAPSHOT
/// The pure rules of the day page: which meetings stand on the day, how the blocks overlap, what
/// each card prepares or left open, and the counts the bar and the columns read.
enum CalendarPageModel {
    /// The working hours every day draws before a meeting or the present time widens them.
    static let defaultFirstHour = 9
    static let defaultLastHour = 18

    static func snapshot(
        day inputDay: Date,
        now: Date,
        inputs: CalendarPageInputs,
        calendar: Calendar = .current
    ) -> CalendarDaySnapshot {
        let day = calendar.startOfDay(for: inputDay)
        let today = calendar.startOfDay(for: now)
        let relation: CalendarDayRelation = day < today ? .past : day > today ? .future : .today

        var recorded: [MeetingRecord] = []
        for meeting in inputs.recorded {
            guard let start = MeetingBrowserLogic.parseDate(meeting.startTime) else { continue }
            if meeting.status == .recording, relation == .today, start <= now,
               now.timeIntervalSince(start) < 24 * 3_600 {
                recorded.append(meeting)
            } else if calendar.isDate(start, inSameDayAs: day) {
                recorded.append(meeting)
            }
        }
        recorded.sort { ($0.startTime, $0.id) < ($1.startTime, $1.id) }

        let allNames = inputs.knownAs.values.reduce(into: Set(inputs.events.map(CalendarAnswers.key))) { $0.formUnion($1) }
        var upcoming: [UnifiedCalendarEvent] = []
        if relation != .past {
            for event in inputs.events where !event.isAllDay && calendar.isDate(event.startDate, inSameDayAs: day) {
                if relation == .today, event.endDate <= now { continue }
                let stored = recorded.contains {
                    CalendarMeetings.isStored($0, for: event, knownAs: inputs.knownAs[CalendarAnswers.key(event)] ?? [],
                                              among: allNames, at: now, calendar: calendar)
                }
                if !stored { upcoming.append(event) }
            }
            upcoming.sort { $0.startDate < $1.startDate }
        }

        let nextEvent = upcoming.first
        let nextJoinID = nextEvent.map { TodayCardID.event(CalendarAnswers.key($0)) }
        var blocks: [CalendarBlockData] = []
        var recordedSeconds = 0.0
        for meeting in recorded {
            guard let start = MeetingBrowserLogic.parseDate(meeting.startTime) else { continue }
            let isLive = meeting.status == .recording && start <= now
            let seconds = isLive ? max(meeting.durationSeconds, now.timeIntervalSince(start)) : max(0, meeting.durationSeconds)
            recordedSeconds += seconds
            let end = isLive ? max(now, start.addingTimeInterval(seconds)) : start.addingTimeInterval(seconds)
            blocks.append(CalendarBlockData(
                id: .meeting(meeting.id), title: meeting.title, start: start, end: end,
                kind: isLive ? .live : .recorded,
                trailing: isLive ? "Recording" : durationLabel(seconds: seconds),
                meetingID: meeting.id))
        }
        for event in upcoming {
            let id = TodayCardID.event(CalendarAnswers.key(event))
            let trailing = id == nextJoinID && event.startDate > now
                ? relativeLabel(start: event.startDate, now: now)
                : attendeeSummary(event.attendees.map(\.displayName))
            blocks.append(CalendarBlockData(
                id: id, title: event.title, start: event.startDate, end: event.endDate,
                kind: .upcoming, trailing: trailing, event: event))
        }
        blocks.sort {
            if $0.start != $1.start { return $0.start < $1.start }
            return $0.end < $1.end
        }
        blocks = overlapped(blocks)

        let (firstHour, lastHour) = hourWindow(blocks: blocks, now: now, isToday: relation == .today, calendar: calendar)
        let (cards, finishedCards, openTaskCount) = cards(
            relation: relation, recorded: recorded, upcoming: upcoming, now: now, inputs: inputs,
            nextJoinID: nextJoinID)

        let facts = factsLine(week: TranscriberCalendarLogic.weekNumber(of: day, calendar: calendar),
                              relation: relation, day: day, now: now, recordedCount: recorded.count,
                              recordedSeconds: recordedSeconds, upcoming: upcoming, calendar: calendar)
        let defaultChosen = nextJoinID ?? blocks.first?.id
        return CalendarDaySnapshot(
            day: day, now: now, relation: relation, factsLine: facts,
            recordedCount: recorded.count, recordedSeconds: recordedSeconds,
            upcomingCount: upcoming.count, openTaskCount: openTaskCount,
            firstHour: firstHour, lastHour: lastHour,
            blocks: blocks, cards: cards, finishedCards: finishedCards,
            nextJoinID: nextJoinID, defaultChosenID: defaultChosen, failures: inputs.failures)
    }

    private static func cards(
        relation: CalendarDayRelation,
        recorded: [MeetingRecord],
        upcoming: [UnifiedCalendarEvent],
        now: Date,
        inputs: CalendarPageInputs,
        nextJoinID: TodayCardID?
    ) -> (cards: [CalendarCardData], finished: [CalendarCardData], openTaskCount: Int) {
        switch relation {
        case .past:
            var past: [CalendarCardData] = []
            var open = 0
            for meeting in recorded {
                guard let start = MeetingBrowserLogic.parseDate(meeting.startTime) else { continue }
                let end = start.addingTimeInterval(max(0, meeting.durationSeconds))
                let tasks = openTasks(of: meeting)
                open += tasks.count
                var card = CalendarCardData(
                    id: .meeting(meeting.id), title: meeting.title, start: start, end: end,
                    attendees: inputs.attendeesByMeeting[meeting.id] ?? [], tasks: tasks,
                    primary: .openMeeting, meetingID: meeting.id)
                if tasks.isEmpty { card.footerLine = "Nothing left open." }
                if let summary = summary(of: meeting.formattedNotes) { card.summaryLine = "Summary: \(summary)" }
                past.append(card)
            }
            return (past, [], open)
        case .today, .future:
            var prepare: [CalendarCardData] = []
            var open = 0
            let candidates = inputs.seriesMeetings + recorded
            for event in upcoming {
                let id = TodayCardID.event(CalendarAnswers.key(event))
                var card = CalendarCardData(
                    id: id, title: event.title, start: event.startDate, end: event.endDate,
                    attendees: event.attendees.map(\.displayName), event: event)
                if let last = lastSeriesMeeting(of: event, in: candidates, knownAs: inputs.knownAs) {
                    card.tasks = openTasks(of: last)
                    open += card.tasks.count
                    if let summary = summary(of: last.formattedNotes) {
                        card.footerLine = "Last time: \(summary)"
                    } else if card.tasks.isEmpty {
                        card.footerLine = "Nothing left open."
                    }
                } else {
                    card.footerLine = "Nothing from before"
                }
                if id == nextJoinID {
                    switch TodayEventPrimary.resolve(hasMeetingURL: event.meetingURL != nil,
                                                     joinDefault: inputs.joinDefault,
                                                     isRecordingBusy: inputs.isRecordingBusy) {
                    case .join(let action): card.primary = .join(action)
                    case .addToMeetings: card.primary = .addToMeetings
                    }
                }
                prepare.append(card)
            }
            var finished: [CalendarCardData] = []
            if relation == .today {
                for meeting in recorded {
                    guard let start = MeetingBrowserLogic.parseDate(meeting.startTime) else { continue }
                    let end = start.addingTimeInterval(max(0, meeting.durationSeconds))
                    let isLive = meeting.status == .recording && start <= now
                    guard !isLive, end <= now, meeting.status == .completed || meeting.status == .noteOnly else { continue }
                    finished.append(CalendarCardData(
                        id: .meeting(meeting.id), title: meeting.title, start: start, end: end,
                        attendees: inputs.attendeesByMeeting[meeting.id] ?? [],
                        primary: .openMeeting, meetingID: meeting.id))
                }
            }
            return (prepare, finished, open)
        }
    }

    /// The last meeting of the same series before a coming event, or nil for a one-off event.
    /// Only the same series links an event to an earlier meeting for certain.
    static func lastSeriesMeeting(
        of event: UnifiedCalendarEvent,
        in candidates: [MeetingRecord],
        knownAs: [String: Set<String>]
    ) -> MeetingRecord? {
        let own = event.resolvedCalendarOccurrence
        let names = knownAs[CalendarAnswers.key(event)] ?? []
        return candidates.compactMap { meeting -> (MeetingRecord, Date)? in
            guard let start = MeetingBrowserLogic.parseDate(meeting.startTime), start < event.startDate else { return nil }
            if let series = own.seriesID, meeting.calendarOccurrence?.seriesID == series { return (meeting, start) }
            if let occurrence = meeting.calendarOccurrence, names.contains(CalendarAnswers.key(occurrence)) { return (meeting, start) }
            if meeting.calendarEventID == event.id { return (meeting, start) }
            return nil
        }.max { $0.1 < $1.1 }?.0
    }

    /// The open tasks of a meeting's notes, with the owner and due words they carry.
    static func openTasks(of meeting: MeetingRecord) -> [CalendarTaskLine] {
        MeetingNotesStructure.parse(meeting.formattedNotes).actions
            .filter { !$0.isDone }
            .map { action in
                CalendarTaskLine(line: action.line, title: action.text, owner: action.owner,
                                 dueLabel: dueLabel(action.due), isDone: action.isDone, meetingID: meeting.id)
            }
    }

    /// A due word in the day-month-year form the cards draw, read from the ISO form the notes
    /// carry. A word in any other form stands as it was written.
    static func dueLabel(_ due: String?) -> String? {
        guard let due, !due.isEmpty else { return nil }
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.isLenient = false
        guard let date = formatter.date(from: due) else { return due }
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter.string(from: date)
    }

    /// The first paragraph under a Summary heading, cleaned to plain words for one card line.
    static func summary(of notes: String) -> String? {
        var inSummary = false
        var collected: [String] = []
        for rawLine in notes.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n") {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("#") {
                if inSummary { break }
                let heading = line.drop(while: { $0 == "#" }).trimmingCharacters(in: .whitespaces).lowercased()
                inSummary = heading == "summary"
                continue
            }
            guard inSummary, !line.isEmpty, !line.hasPrefix("-"), !line.hasPrefix(">") else { continue }
            collected.append(line)
            if line.hasSuffix(".") || line.hasSuffix("!") || line.hasSuffix("?") { break }
        }
        guard !collected.isEmpty else { return nil }
        var text = collected.joined(separator: " ")
        if let linkPattern = try? NSRegularExpression(pattern: "\\[([^\\]]+)\\]\\([^)]*\\)") {
            text = linkPattern.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: "$1")
        }
        text = text.replacingOccurrences(of: "**", with: "")
        text = text.replacingOccurrences(of: "*", with: "")
        text = text.replacingOccurrences(of: "`", with: "")
        let cleaned = text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        return cleaned.isEmpty ? nil : cleaned
    }

    /// The notes with one checkbox line flipped, as a tick on a card writes it.
    static func toggledNotes(_ notes: String, line: Int) -> String? {
        MeetingNotesCheckbox.toggled(notes, line: line)
    }

    // MARK: Blocks and hours

    /// Overlap groups side by side in columns, as a calendar day draws two meetings at one time.
    static func overlapped(_ blocks: [CalendarBlockData]) -> [CalendarBlockData] {
        var result: [CalendarBlockData] = []
        var group: [CalendarBlockData] = []
        var groupEnd = Date.distantPast
        func flush() {
            guard !group.isEmpty else { return }
            var columnEnds: [Date] = []
            var placed: [CalendarBlockData] = []
            for block in group.sorted(by: { ($0.start, $0.end) < ($1.start, $1.end) }) {
                if let free = columnEnds.firstIndex(where: { $0 <= block.start }) {
                    columnEnds[free] = block.end
                    placed.append(block.with(column: free))
                } else {
                    columnEnds.append(block.end)
                    placed.append(block.with(column: columnEnds.count - 1))
                }
            }
            let total = max(columnEnds.count, 1)
            result += placed.map { $0.with(columns: total) }
            group = []
            groupEnd = .distantPast
        }
        for block in blocks.sorted(by: { ($0.start, $0.end) < ($1.start, $1.end) }) {
            if !group.isEmpty, block.start >= groupEnd { flush() }
            group.append(block)
            groupEnd = max(groupEnd, block.end)
        }
        flush()
        return result.sorted { ($0.start, $0.end, $0.column) < ($1.start, $1.end, $1.column) }
    }

    private static func hourWindow(blocks: [CalendarBlockData], now: Date, isToday: Bool, calendar: Calendar) -> (Int, Int) {
        var first = defaultFirstHour
        var last = defaultLastHour
        for block in blocks {
            first = min(first, calendar.component(.hour, from: block.start))
            let endHour = calendar.component(.hour, from: block.end)
            let endsOnHour = calendar.component(.minute, from: block.end) == 0 && calendar.component(.second, from: block.end) == 0
            last = max(last, endsOnHour ? endHour : endHour + 1)
        }
        if isToday { first = min(first, calendar.component(.hour, from: now)) }
        return (max(0, first), min(24, max(last, first + 1)))
    }

    private static func factsLine(
        week: Int, relation: CalendarDayRelation, day: Date, now: Date,
        recordedCount: Int, recordedSeconds: Double, upcoming: [UnifiedCalendarEvent], calendar: Calendar
    ) -> String {
        var parts = ["Week \(week)"]
        if recordedCount > 0 {
            parts.append("\(recordedCount) recorded")
            if recordedSeconds > 0 { parts.append(durationLabel(seconds: recordedSeconds)) }
        }
        switch relation {
        case .past:
            let yesterday = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: now))
            if let yesterday, calendar.isDate(day, inSameDayAs: yesterday) { parts.append("Yesterday") }
        case .today, .future:
            if !upcoming.isEmpty {
                parts.append("\(upcoming.count) to come")
                if let next = upcoming.first { parts.append("Next at \(clockLabel(next.startDate, calendar: calendar))") }
            }
        }
        return parts.joined(separator: " · ")
    }

    // MARK: Week, month and panes

    /// The first day of the week that holds a date, on the first weekday of the calendar the
    /// Mac uses. A week everywhere starts on the same day the rest of the system starts it.
    static func weekStart(of date: Date, calendar: Calendar = .current) -> Date {
        let day = calendar.startOfDay(for: date)
        let weekday = calendar.component(.weekday, from: day)
        let leading = (weekday - calendar.firstWeekday + 7) % 7
        return calendar.date(byAdding: .day, value: -leading, to: day) ?? day
    }

    /// Whether a date stands on a Saturday or a Sunday of the calendar.
    static func isWeekend(_ date: Date, calendar: Calendar = .current) -> Bool {
        let weekday = calendar.component(.weekday, from: calendar.startOfDay(for: date))
        return weekday == 1 || weekday == 7
    }

    /// A date in day-month-year figures, as the facts lines and the due words read.
    static func dateLabel(_ date: Date, calendar: Calendar = .current) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter.string(from: date)
    }

    /// The blocks of one day as its own column or cell holds them. A recording still running
    /// from the day before stands only on its start day here, so a week never counts it twice.
    private static func startDayBlocks(of daySnapshot: CalendarDaySnapshot, day: Date, calendar: Calendar) -> [CalendarBlockData] {
        daySnapshot.blocks.filter { calendar.isDate($0.start, inSameDayAs: day) }
    }

    /// The seven day columns of the week that holds the anchor. Each column reads the blocks
    /// its day snapshot holds, with the overlap columns of that day.
    static func weekSnapshot(
        anchor inputAnchor: Date,
        now: Date,
        inputs: CalendarPageInputs,
        calendar: Calendar = .current
    ) -> CalendarWeekSnapshot {
        let anchor = calendar.startOfDay(for: inputAnchor)
        let start = weekStart(of: anchor, calendar: calendar)
        let today = calendar.startOfDay(for: now)
        var columns: [CalendarWeekColumn] = []
        var firstHour = defaultFirstHour
        var lastHour = defaultLastHour
        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: start) else { continue }
            let daySnapshot = snapshot(day: day, now: now, inputs: inputs, calendar: calendar)
            firstHour = min(firstHour, daySnapshot.firstHour)
            lastHour = max(lastHour, daySnapshot.lastHour)
            columns.append(CalendarWeekColumn(
                day: day, isWeekend: isWeekend(day, calendar: calendar),
                blocks: startDayBlocks(of: daySnapshot, day: day, calendar: calendar)))
        }
        let blocks = columns.flatMap(\.blocks).sorted { ($0.start, $0.end) < ($1.start, $1.end) }
        let recorded = blocks.filter { $0.kind != .upcoming }
        let upcoming = blocks.filter { $0.kind == .upcoming }
        let recordedSeconds = recorded.reduce(0.0) { $0 + max($1.duration, 0) }
        let weekEnd = columns.last?.day ?? start
        var parts = ["Week \(TranscriberCalendarLogic.weekNumber(of: start, calendar: calendar))",
                     "\(dateLabel(start, calendar: calendar)) to \(dateLabel(weekEnd, calendar: calendar))"]
        if !recorded.isEmpty {
            parts.append("\(recorded.count) recorded")
            if recordedSeconds > 0 { parts.append(durationLabel(seconds: recordedSeconds)) }
        }
        if !upcoming.isEmpty { parts.append("\(upcoming.count) to come") }
        let nextJoin = upcoming.first { $0.end > now }
        let defaultChosen = nextJoin?.id ?? recorded.last?.id
        return CalendarWeekSnapshot(
            anchor: anchor, weekStart: start, now: now, today: today,
            factsLine: parts.joined(separator: " · "),
            recordedCount: recorded.count, recordedSeconds: recordedSeconds,
            upcomingCount: upcoming.count, firstHour: firstHour, lastHour: lastHour,
            columns: columns, nextJoinID: nextJoin?.id, defaultChosenID: defaultChosen,
            failures: inputs.failures)
    }

    /// The week rows of the month that holds the anchor. The grid fills the days of the months
    /// before and after as dimmed cells, and the counts read the month itself.
    static func monthSnapshot(
        anchor inputAnchor: Date,
        now: Date,
        inputs: CalendarPageInputs,
        calendar: Calendar = .current
    ) -> CalendarMonthSnapshot {
        let anchor = calendar.startOfDay(for: inputAnchor)
        let monthStart = TranscriberCalendarLogic.startOfMonth(anchor, calendar: calendar)
        let monthEnd = calendar.date(byAdding: .month, value: 1, to: monthStart)
            .flatMap { calendar.date(byAdding: .day, value: -1, to: $0) } ?? monthStart
        let today = calendar.startOfDay(for: now)
        let cells = TranscriberCalendarLogic.cells(
            for: monthStart, selected: anchor, today: now, calendar: calendar, fillsAdjacentDays: true)
        var byDay: [Date: [CalendarBlockData]] = [:]
        for cell in cells {
            guard let date = cell.date else { continue }
            let dayStart = calendar.startOfDay(for: date)
            if byDay[dayStart] != nil { continue }
            let daySnapshot = snapshot(day: dayStart, now: now, inputs: inputs, calendar: calendar)
            byDay[dayStart] = startDayBlocks(of: daySnapshot, day: dayStart, calendar: calendar)
        }
        let mapped = cells.map { cell -> CalendarMonthCellData in
            guard let date = cell.date else {
                return CalendarMonthCellData(date: monthStart, dayNumber: 0, isOutsideMonth: true, isWeekend: false)
            }
            let dayStart = calendar.startOfDay(for: date)
            let dayEntries = byDay[dayStart] ?? []
            // Today draws its meetings still to come first, since those are the ones a person can still join.
            let entries = dayStart == today
                ? dayEntries.filter { $0.kind == .upcoming } + dayEntries.filter { $0.kind != .upcoming }
                : dayEntries
            return CalendarMonthCellData(
                date: dayStart, dayNumber: calendar.component(.day, from: dayStart),
                isOutsideMonth: cell.isOutsideMonth, isWeekend: isWeekend(dayStart, calendar: calendar),
                entries: entries)
        }
        var weeks: [[CalendarMonthCellData]] = []
        for index in stride(from: 0, to: mapped.count, by: 7) {
            weeks.append(Array(mapped[index..<min(index + 7, mapped.count)]))
        }
        let inMonth = mapped.filter { $0.date >= monthStart && $0.date <= monthEnd }
        let recordedCount = inMonth.reduce(0) { $0 + $1.entries.filter { $0.kind != .upcoming }.count }
        let upcomingCount = inMonth.reduce(0) { $0 + $1.entries.filter { $0.kind == .upcoming }.count }
        var parts = ["\(dateLabel(monthStart, calendar: calendar)) to \(dateLabel(monthEnd, calendar: calendar))"]
        if recordedCount > 0 { parts.append("\(recordedCount) recorded") }
        if upcomingCount > 0 { parts.append("\(upcomingCount) to come") }
        return CalendarMonthSnapshot(
            anchor: anchor, monthStart: monthStart, now: now, today: today,
            factsLine: parts.joined(separator: " · "),
            recordedCount: recordedCount, upcomingCount: upcomingCount,
            weeks: weeks, failures: inputs.failures)
    }

    /// The primary action of one coming event, read as the day cards read it.
    static func primary(of event: UnifiedCalendarEvent, inputs: CalendarPageInputs) -> CalendarCardPrimary {
        switch TodayEventPrimary.resolve(hasMeetingURL: event.meetingURL != nil,
                                         joinDefault: inputs.joinDefault,
                                         isRecordingBusy: inputs.isRecordingBusy) {
        case .join(let action): return .join(action)
        case .addToMeetings: return .addToMeetings
        }
    }

    /// The row of one block in the day pane. The next meeting to come carries how soon it starts.
    static func paneRow(of block: CalendarBlockData, inputs: CalendarPageInputs, now: Date) -> CalendarPaneRow {
        var row = CalendarPaneRow(
            id: block.id, title: block.title, start: block.start, duration: max(block.duration, 0),
            isUpcoming: block.kind == .upcoming)
        if block.kind == .upcoming {
            row.attendees = block.event?.attendees.map(\.displayName) ?? []
        } else if let meetingID = block.meetingID {
            row.attendees = inputs.attendeesByMeeting[meetingID] ?? []
        }
        return row
    }

    /// The day pane of one day: its recorded meetings and its meetings to come, each row with
    /// the people of that meeting, and the join of the next one to come.
    static func dayPane(
        day inputDay: Date,
        now: Date,
        inputs: CalendarPageInputs,
        calendar: Calendar = .current
    ) -> CalendarDayPaneData {
        let day = calendar.startOfDay(for: inputDay)
        let daySnapshot = snapshot(day: day, now: now, inputs: inputs, calendar: calendar)
        return dayPane(day: day, now: now, inputs: inputs, daySnapshot: daySnapshot, calendar: calendar)
    }

    /// The day pane of one day from a snapshot already built for it, so a page that
    /// holds the day snapshot never builds a second one for the pane beside it.
    static func dayPane(
        day inputDay: Date,
        now: Date,
        inputs: CalendarPageInputs,
        daySnapshot: CalendarDaySnapshot,
        calendar: Calendar = .current
    ) -> CalendarDayPaneData {
        let day = calendar.startOfDay(for: inputDay)
        let blocks = startDayBlocks(of: daySnapshot, day: day, calendar: calendar)
        var pane = CalendarDayPaneData(
            day: day,
            factsLine: dayFacts(recorded: blocks.filter { $0.kind != .upcoming }.count,
                                upcoming: blocks.filter { $0.kind == .upcoming }.count))
        pane.recorded = blocks.filter { $0.kind != .upcoming }
            .map { paneRow(of: $0, inputs: inputs, now: now) }
        pane.upcoming = blocks.filter { $0.kind == .upcoming }
            .map { paneRow(of: $0, inputs: inputs, now: now) }
        if let nextID = daySnapshot.nextJoinID,
           let next = blocks.first(where: { $0.id == nextID }), let event = next.event {
            pane.nextPrimary = primary(of: event, inputs: inputs)
            pane.nextEvent = event
            if let index = pane.upcoming.firstIndex(where: { $0.id == nextID }),
               next.start.timeIntervalSince(now) <= 24 * 3_600 {
                pane.upcoming[index].startsIn = relativeLabel(start: next.start, now: now)
            }
        }
        return pane
    }

    private static func dayFacts(recorded: Int, upcoming: Int) -> String {
        var parts: [String] = []
        if recorded > 0 { parts.append("\(recorded) recorded") }
        if upcoming > 0 { parts.append("\(upcoming) to come") }
        return parts.joined(separator: " · ")
    }

    /// The meeting pane of one chosen block. A recorded meeting reads its own summary and open
    /// tasks. A coming meeting reads the summary and still open tasks of the last meeting of
    /// its series, and offers the join or the add of its event.
    static func meetingPane(
        for block: CalendarBlockData,
        inputs: CalendarPageInputs,
        now: Date,
        calendar: Calendar = .current
    ) -> CalendarMeetingPaneData {
        var pane = CalendarMeetingPaneData(
            id: block.id, title: block.title,
            dateLine: paneDateLine(of: block, now: now, calendar: calendar),
            stateLine: paneStateLine(of: block, now: now),
            kind: block.kind, meetingID: block.meetingID, event: block.event)
        switch block.kind {
        case .recorded, .live:
            if let meetingID = block.meetingID,
               let meeting = inputs.recorded.first(where: { $0.id == meetingID }) {
                pane.summary = summary(of: meeting.formattedNotes)
                pane.tasks = openTasks(of: meeting)
                pane.attendees = inputs.attendeesByMeeting[meetingID] ?? []
            }
            pane.primary = .openMeeting
            if block.kind == .recorded, let meetingID = block.meetingID {
                pane.recordingPath = inputs.playableRecordingPaths[meetingID]
            }
        case .upcoming:
            guard let event = block.event else { return pane }
            pane.attendees = event.attendees.map(\.displayName)
            pane.primary = primary(of: event, inputs: inputs)
            if let last = lastSeriesMeeting(of: event, in: inputs.seriesMeetings + inputs.recorded,
                                             knownAs: inputs.knownAs) {
                pane.summary = summary(of: last.formattedNotes)
                pane.tasks = openTasks(of: last)
            }
        }
        return pane
    }

    /// The weekday, the date, the start time and the length in the words the pane facts read.
    /// A meeting of the present day stands with Today first, as the pane names the day a person
    /// is on before it names the meeting.
    private static func paneDateLine(of block: CalendarBlockData, now: Date, calendar: Calendar) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = calendar.locale
        formatter.dateFormat = "EEEE dd.MM.yyyy"
        let weekday = formatter.string(from: block.start)
        let prefix = calendar.isDate(block.start, inSameDayAs: now) ? "Today, " : ""
        return "\(prefix)\(weekday) · \(clockLabel(block.start, calendar: calendar)) · \(durationLabel(seconds: max(block.duration, 0)))"
    }

    private static func paneStateLine(of block: CalendarBlockData, now: Date) -> String {
        switch block.kind {
        case .recorded: return "Recorded"
        case .live: return "Recording"
        case .upcoming:
            if block.start > now, block.start.timeIntervalSince(now) <= 24 * 3_600,
               let relative = relativeLabel(start: block.start, now: now) {
                return "Starts \(relative)"
            }
            return block.start <= now && block.end > now ? "Started" : "To come"
        }
    }

    // MARK: Words

    /// The clock of the day column and the cards, such as 9:53 or 14:00.
    static func clockLabel(_ date: Date, calendar: Calendar = .current) -> String {
        let hour = calendar.component(.hour, from: date)
        let minute = calendar.component(.minute, from: date)
        return "\(hour):\(String(format: "%02d", minute))"
    }

    /// A length in the words of the facts line and the blocks, such as 25 min or 1h 11m.
    static func durationLabel(seconds: Double) -> String {
        let minutes = Int((seconds / 60).rounded())
        guard minutes >= 60 else { return "\(minutes) min" }
        return "\(minutes / 60)h \(minutes % 60)m"
    }

    static func relativeLabel(start: Date, now: Date) -> String? {
        let minutes = Int((start.timeIntervalSince(now) / 60).rounded())
        guard minutes > 0 else { return nil }
        if minutes < 90 { return minutes == 1 ? "in 1 minute" : "in \(minutes) minutes" }
        let hours = Int((Double(minutes) / 60).rounded())
        return hours == 1 ? "in 1 hour" : "in \(hours) hours"
    }

    static func attendeeSummary(_ names: [String]) -> String? {
        let clean = names.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard let first = clean.first else { return nil }
        switch clean.count {
        case 1: return first
        case 2: return "\(firstWord(first)) and \(firstWord(clean[1]))"
        default: return "\(firstWord(first)) and \(clean.count - 1) more"
        }
    }

    private static func firstWord(_ name: String) -> String {
        String(name.split(whereSeparator: \.isWhitespace).first ?? Substring(name))
    }

    /// The meetings still to come today, for the count of the sidebar row. It reads only the
    /// events the app already holds and drops the ones a meeting of today already carries.
    static func upcomingTodayCount(
        events: [UnifiedCalendarEvent],
        meetings: [MeetingRecord],
        knownAs: [String: Set<String>],
        now: Date,
        calendar: Calendar = .current
    ) -> Int {
        let allNames = knownAs.values.reduce(into: Set(events.map(CalendarAnswers.key))) { $0.formUnion($1) }
        return events.filter { event in
            !event.isAllDay && calendar.isDate(event.startDate, inSameDayAs: now) && event.endDate > now
                && !meetings.contains {
                    CalendarMeetings.isStored($0, for: event, knownAs: knownAs[CalendarAnswers.key(event)] ?? [],
                                              among: allNames, at: now, calendar: calendar)
                }
        }.count
    }
}

private extension CalendarBlockData {
    func with(column: Int) -> CalendarBlockData {
        var copy = self
        copy.column = column
        return copy
    }

    func with(columns: Int) -> CalendarBlockData {
        var copy = self
        copy.columns = columns
        return copy
    }
}

// MARK: - 4. KEYS
/// The three spans the page shows: the chosen day, the week that holds it and its month.
enum CalendarPageSegment: String, CaseIterable {
    case day, week, month

    var title: String {
        switch self {
        case .day: return "Day"
        case .week: return "Week"
        case .month: return "Month"
        }
    }

    var key: String {
        switch self {
        case .day: return "d"
        case .week: return "w"
        case .month: return "m"
        }
    }
}

/// What a key press on the page does, settled here so a test reaches every key without a window.
enum CalendarPageKeyAction: Equatable {
    case previousDay, nextDay, goToday, joinNext, openChosen, closePicker, commitPicker, movePicker(days: Int)
    case toggleActions, ask
    case previousPeriod, nextPeriod, moveChoice(days: Int), moveBlock(forward: Bool)
    case setSegment(CalendarPageSegment), closePane, openDay
}

enum CalendarPageKeyLogic {
    static func action(command: TranscriberListCommand, pickerOpen: Bool) -> CalendarPageKeyAction? {
        switch command {
        case .escape:
            return pickerOpen ? .closePicker : nil
        case .activate:
            return pickerOpen ? .commitPicker : .openChosen
        case .moveUp:
            return pickerOpen ? .movePicker(days: -7) : nil
        case .moveDown:
            return pickerOpen ? .movePicker(days: 7) : nil
        case .shortcut(let shortcut):
            if shortcut.key == .leftArrow { return pickerOpen ? .movePicker(days: -1) : .previousDay }
            if shortcut.key == .rightArrow { return pickerOpen ? .movePicker(days: 1) : .nextDay }
            if shortcut == TranscriberShortcut("t", .command) { return .joinNext }
            // The shared bar's keys: Actions opens the page panel and Ask the chat window, as
            // on every list page. While the picker stands open its own keys hold the page.
            if !pickerOpen, shortcut == MeetingsBottomEdge.actionsShortcut { return .toggleActions }
            if !pickerOpen, shortcut == MeetingsBottomEdge.askShortcut { return .ask }
            return nil
        case .itemMenu:
            return nil
        }
    }

    /// A bare letter typed while nothing holds the keyboard. Only T belongs to the page: it
    /// brings today back, and closes the picker over it.
    static func action(typedText: String, pickerOpen: Bool) -> CalendarPageKeyAction? {
        guard typedText.lowercased() == "t" else { return nil }
        return .goToday
    }

    /// The keys of one segment with the picker shut, and of the picker over any segment.
    /// Left and right move by day in the day, by week in the week and by day in the month
    /// grid. Up and down walk the chosen block of the week and the chosen day of the month
    /// by a week. Return opens the chosen meeting, and in the month it opens the chosen day.
    static func action(command: TranscriberListCommand, segment: CalendarPageSegment,
                       pickerOpen: Bool, paneOpen: Bool) -> CalendarPageKeyAction? {
        switch command {
        case .escape:
            if pickerOpen { return .closePicker }
            return paneOpen ? .closePane : nil
        case .activate:
            if pickerOpen { return .commitPicker }
            return segment == .month ? .openDay : .openChosen
        case .moveUp:
            if pickerOpen { return .movePicker(days: -7) }
            switch segment {
            case .day: return nil
            case .week: return .moveBlock(forward: false)
            case .month: return .moveChoice(days: -7)
            }
        case .moveDown:
            if pickerOpen { return .movePicker(days: 7) }
            switch segment {
            case .day: return nil
            case .week: return .moveBlock(forward: true)
            case .month: return .moveChoice(days: 7)
            }
        case .shortcut(let shortcut):
            if shortcut.key == .leftArrow {
                if pickerOpen { return .movePicker(days: -1) }
                switch segment {
                case .day: return .previousDay
                case .week: return .previousPeriod
                case .month: return .moveChoice(days: -1)
                }
            }
            if shortcut.key == .rightArrow {
                if pickerOpen { return .movePicker(days: 1) }
                switch segment {
                case .day: return .nextDay
                case .week: return .nextPeriod
                case .month: return .moveChoice(days: 1)
                }
            }
            if shortcut == TranscriberShortcut("t", .command) { return .joinNext }
            // The shared bar keys hold in every segment while the picker stands shut, as the
            // day page settled them.
            if !pickerOpen, shortcut == MeetingsBottomEdge.actionsShortcut { return .toggleActions }
            if !pickerOpen, shortcut == MeetingsBottomEdge.askShortcut { return .ask }
            return nil
        case .itemMenu:
            return nil
        }
    }

    /// A bare letter in one segment. T brings today back in every segment. D, W and M switch
    /// the segment while the picker stands shut, and the picker keeps its own letters while
    /// it stands open.
    static func action(typedText: String, segment: CalendarPageSegment, pickerOpen: Bool) -> CalendarPageKeyAction? {
        let letter = typedText.lowercased()
        if pickerOpen { return letter == "t" ? .goToday : nil }
        switch letter {
        case "t": return .goToday
        case "d": return .setSegment(.day)
        case "w": return .setSegment(.week)
        case "m": return .setSegment(.month)
        default: return nil
        }
    }
}
