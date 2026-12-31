// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Page Model
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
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

    var glyph: TranscriberPhosphorName? {
        switch self {
        case .none: return nil
        case .join(let action): return action.glyph
        case .addToMeetings: return .plus
        case .openMeeting: return .arrowSquareOut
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
    /// The people of the meeting, as the block and the pane write them out.
    var attendees: [String] = []
    /// The folder of the meeting, or of its last meeting, when the library holds one.
    var folderName: String? = nil
    /// The colour of that folder, by its place at the top of the folder tree.
    var folderColour: CalendarFolderColour = .rest
    /// The one sentence beside the title: the summary of a recorded meeting, or the last
    /// time words of a coming one.
    var summaryLine: String? = nil
    /// How many tasks the meeting, or its last meeting, left open.
    var openTaskCount: Int = 0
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

    /// How many meetings the day holds, the count its week head shows under its name.
    var meetingCount: Int { blocks.count }

    /// The summed length of the meetings of the day.
    var totalDuration: TimeInterval { blocks.reduce(0) { $0 + max($1.duration, 0) } }

    /// The words under the day name: the count and the total time. An empty day shows none.
    var headerSummary: String? {
        guard !blocks.isEmpty else { return nil }
        return "\(CalendarCopy.Page.meetings(meetingCount)) · \(CalendarPageModel.durationLabel(seconds: totalDuration))"
    }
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
    let liveCount: Int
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
    let liveCount: Int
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
    /// The folder of the meeting, or of its last meeting, when one stands.
    var folderName: String? = nil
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
    let liveCount: Int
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
    /// The folder name of each folder, by folder id.
    var folderNamesByID: [Int64: String] = [:]
    /// Every folder by id and parent, in the order the side navigation stands them. The
    /// colour of a folder comes from the place of its top folder in this order.
    var folderTree: [(id: Int64, parentID: Int64?)] = []
    /// The one sentence summary of each meeting, counted from its notes when the range loads.
    var summariesByMeeting: [Int64: String] = [:]
    /// How many tasks each meeting left open, counted when the range loads.
    var openTaskCountsByMeeting: [Int64: Int] = [:]
    /// The recordings a pane may play, by meeting. An entry stands only while its file is on disk.
    var playableRecordingPaths: [Int64: String] = [:]
    var joinDefault: MeetingJoinDefaultAction = .joinAndRecord
    var isRecordingBusy: Bool = false
    var failures: [String] = []
    /// The keys of the shown events no meeting stands behind. They draw a step quieter and
    /// never count as a meeting. Empty on the older page, which never marks any.
    var plainEventKeys: Set<String> = []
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

/// The dots a date picker draws for one month: the days with a recorded meeting and the
/// days with a coming event.
struct CalendarMonthDots: Equatable {
    let recorded: Set<Date>
    let upcoming: Set<Date>

    /// A stored meeting marks its day as recorded, and the event it was made from no longer
    /// marks it as coming. An all day event marks nothing.
    static func make(recorded: [MeetingRecord], events: [UnifiedCalendarEvent], calendar: Calendar) -> CalendarMonthDots {
        var recordedDays = Set<Date>()
        for meeting in recorded {
            if let start = MeetingBrowserLogic.parseDate(meeting.startTime) {
                recordedDays.insert(calendar.startOfDay(for: start))
            }
        }
        var upcomingDays = Set<Date>()
        for event in events where !event.isAllDay {
            let stored = recorded.contains { meeting in
                guard let occurrence = meeting.calendarOccurrence else { return meeting.calendarEventID == event.id }
                return occurrence.identityKey == event.resolvedCalendarOccurrence.identityKey
                    || meeting.calendarEventID == event.id
            }
            if !stored { upcomingDays.insert(calendar.startOfDay(for: event.startDate)) }
        }
        return CalendarMonthDots(recorded: recordedDays, upcoming: upcomingDays)
    }
}

/// The month dots the Calendar page keeps while its picker opens and closes. A key names
/// the month and the page state that decides its dots, so a changed key reads the month again.
struct CalendarMonthDotsCache {
    struct Key: Hashable {
        let month: Date
        let revision: Int
        let disabledCalendarIDs: Set<String>
    }

    private var entries: [Date: (key: Key, dots: CalendarMonthDots)] = [:]

    func dots(for key: Key) -> CalendarMonthDots? {
        guard let entry = entries[key.month], entry.key == key else { return nil }
        return entry.dots
    }

    mutating func store(_ dots: CalendarMonthDots, for key: Key) {
        entries[key.month] = (key, dots)
    }
}

// MARK: - 2. LAYOUT RULES
/// How the page shares its width and height: the timeline takes the room the window
/// leaves, and below the narrow breakpoint the meeting pane stands over the grid.
enum CalendarPageLayout {
    static func pageBarWraps(pageWidth: CGFloat, controls: CGFloat, titleLeast: CGFloat = 240, factor: CGFloat) -> Bool {
        TranscriberPageBarPlan.plan(available: pageWidth / factor, least: titleLeast, controls: controls, gap: 12).wraps
    }

    /// Whether the pane stands over the grid instead of beside it. Below the narrow breakpoint
    /// the grid keeps the width and the pane opens over it from a chosen meeting or day.
    static func paneCovers(pageWidth: CGFloat, factor: CGFloat) -> Bool {
        TranscriberPageGrid.isBelow(TranscriberPageGrid.narrowBreakpoint, width: pageWidth, factor: factor)
    }

    /// Whether month weekend columns take the width of the other columns. Below 600
    /// unzoomed points every column of the month stands at one width.
    static func equalWeekendColumns(pageWidth: CGFloat, factor: CGFloat) -> Bool {
        TranscriberPageGrid.isBelow(600, width: pageWidth, factor: factor)
    }

    /// Whether the month draws a count per day in place of its entries. Below 600 unzoomed
    /// points a cell holds the number and the count, and nothing else.
    static func showsMonthCounts(pageWidth: CGFloat, factor: CGFloat) -> Bool {
        TranscriberPageGrid.isBelow(600, width: pageWidth, factor: factor)
    }

    /// The least height of one hour in unzoomed points. Under it the timeline scrolls.
    static let leastHourHeight: Double = 56

    /// The height of one hour in unzoomed points for a timeline: the room a window leaves
    /// between its edge insets split over the shown hours, and never under the least height,
    /// so the hours fill the window and a short window scrolls instead.
    static func hourHeight(availableHeight: CGFloat, spanHours: Int, factor: CGFloat) -> CGFloat {
        guard availableHeight > 0, spanHours > 0, factor > 0 else { return CGFloat(leastHourHeight) }
        let fitting = (availableHeight / factor - CalendarPageMetrics.hourEdgeInset * 2) / CGFloat(spanHours)
        return max(CGFloat(leastHourHeight), fitting)
    }

    /// The width of one week column in drawn points: seven equal columns after the gutter.
    static func weekColumnWidth(availableWidth: CGFloat, gutterWidth: CGFloat) -> CGFloat {
        max((availableWidth - gutterWidth) / 7, 0)
    }

    /// The words under a week day name at a column width in unzoomed points. The count and the
    /// total stand together while they fit whole, then the count alone, then the count number.
    /// No form is cut in its middle.
    static func weekHeaderSummary(count: Int, totalText: String, availableWidth: CGFloat) -> String? {
        guard count > 0 else { return nil }
        func fits(_ text: String) -> Bool {
            TranscriberEventCardLineLayout.textWidth(text, size: TranscriberStep.text11, weight: .medium)
                <= availableWidth
        }
        let countText = CalendarCopy.Page.meetings(count)
        let full = "\(countText) · \(totalText)"
        if fits(full) { return full }
        if fits(countText) { return countText }
        return "\(count)"
    }

    /// The least height a block stands at in unzoomed points, so its one line reads whole
    /// when the lane after it is free.
    static let leastBlockHeight: Double = 24

    /// The height of one block in unzoomed points: its length at the hour scale less a two
    /// point gap, at least the one line height, and never past the next block in its lane
    /// or the last hour, so meetings close together never cover each other.
    static func blockHeight(durationSeconds: Double, hourHeightPoints: Double,
                            nextStartPoints: Double?, remainingPoints: Double) -> Double {
        let scaled = durationSeconds / 3_600 * hourHeightPoints - 2
        let wanted = max(scaled, leastBlockHeight)
        let nextLimit = nextStartPoints.map { $0 - 2 } ?? .infinity
        return min(wanted, max(min(remainingPoints, nextLimit), 0))
    }

    /// What a block shows beside its time: one line, a title block, or the tall stack with
    /// the people and the folder.
    enum BlockTextLevel: Equatable {
        case short, medium, tall
    }

    /// The drawn line height of the metadata role at a zoom, in drawn points. A line box
    /// here is 1.25 times the font size, the leading the block text stands at.
    private static func drawnMetadataLine(factor: CGFloat) -> Double { 11 * 1.25 * Double(max(factor, 0.01)) }

    /// The drawn line height of the caption role at a zoom, in drawn points.
    private static func drawnCaptionLine(factor: CGFloat) -> Double { 12 * 1.25 * Double(max(factor, 0.01)) }

    /// The drawn height the week tall stack needs: its padding, the time line, two title
    /// lines, the people line, the folder line and the gaps between them. The people line
    /// stands apart from the title by its own small gap.
    static func weekTallHeight(factor: CGFloat) -> Double {
        let f = Double(max(factor, 0.01))
        return 6 * f + drawnMetadataLine(factor: factor) + 4 * drawnCaptionLine(factor: factor) + 10 * f
    }

    /// The drawn height the week medium stack needs: its padding, the time line, one title
    /// line and the gap between them.
    static func weekMediumHeight(factor: CGFloat) -> Double {
        let f = Double(max(factor, 0.01))
        return 6 * f + drawnMetadataLine(factor: factor) + drawnCaptionLine(factor: factor) + 2 * f
    }

    /// The week text level at a drawn height. The height a view measured and the zoom the
    /// window stands at decide it, so the same meeting shows the same level at 150 and
    /// 200 percent on the same unzoomed height.
    static func weekTextLevel(heightPoints: Double, factor: CGFloat) -> BlockTextLevel {
        let drawn = heightPoints * Double(max(factor, 0.01))
        if drawn >= weekTallHeight(factor: factor) { return .tall }
        if drawn >= weekMediumHeight(factor: factor) { return .medium }
        return .short
    }

    /// How many title lines a week block at this height and level can show whole. Two is
    /// the most a block ever shows, and a tall block reserves its people and folder lines
    /// before it counts title lines.
    static func weekTitleLines(heightPoints: Double, factor: CGFloat, level: BlockTextLevel) -> Int {
        let f = Double(max(factor, 0.01))
        let drawn = heightPoints * f
        var room = drawn - 6 * f - drawnMetadataLine(factor: factor) - 2 * f
        if level == .tall { room -= 2 * drawnCaptionLine(factor: factor) + 8 * f }
        guard room > 0 else { return 1 }
        return min(2, max(1, Int(room / drawnCaptionLine(factor: factor))))
    }

    /// The drawn height the day tall stack needs: its padding, the title, the people and
    /// the folder lines and the gaps between them.
    static func dayTallHeight(factor: CGFloat) -> Double {
        let f = Double(max(factor, 0.01))
        return 10 * f + 3 * drawnCaptionLine(factor: factor) + 4 * f
    }

    /// The drawn height the day medium stack needs: its padding, the title and people
    /// lines and the gap between them.
    static func dayMediumHeight(factor: CGFloat) -> Double {
        let f = Double(max(factor, 0.01))
        return 10 * f + 2 * drawnCaptionLine(factor: factor) + 2 * f
    }

    /// The day text level at a drawn height, decided as the week level is.
    static func dayTextLevel(heightPoints: Double, factor: CGFloat) -> BlockTextLevel {
        let drawn = heightPoints * Double(max(factor, 0.01))
        if drawn >= dayTallHeight(factor: factor) { return .tall }
        if drawn >= dayMediumHeight(factor: factor) { return .medium }
        return .short
    }

    /// Whether the present time chip stands over the label of one hour. The centres stand
    /// in unzoomed points, and the reach covers half the chip and half the label at the zoom.
    static func hourLabelCoveredByNow(hourCentrePoints: Double, nowCentrePoints: Double, factor: CGFloat) -> Bool {
        let f = Double(max(factor, 0.01))
        let reach = (Double(CalendarPageMetrics.nowChipHeight) + Double(CalendarPageMetrics.hourLabelHeight)) / 2 * f
        return abs(hourCentrePoints * f - nowCentrePoints * f) < reach
    }
}

/// The colour of a folder, by the place its top folder stands in the side navigation.
/// The six hues are the chart category hues apart from coral, which stands for the
/// present moment only. A meeting with no folder takes the rest gray.
enum CalendarFolderColour: Int, Equatable {
    case one = 1, two = 2, three = 3, five = 5, six = 6, seven = 7, rest = 0

    /// The colours in the order top folders take them. The seventh top folder starts
    /// the row again.
    static let cycle: [CalendarFolderColour] = [.one, .two, .three, .five, .six, .seven]

    var color: Color {
        switch self {
        case .one: TranscriberTheme.chartCategory1
        case .two: TranscriberTheme.chartCategory2
        case .three: TranscriberTheme.chartCategory3
        case .five: TranscriberTheme.chartCategory5
        case .six: TranscriberTheme.chartCategory6
        case .seven: TranscriberTheme.chartCategory7
        case .rest: TranscriberTheme.chartCategoryRest
        }
    }

    /// The colour of one folder. Child folders share the colour of their top folder,
    /// and a renamed folder keeps its colour because only ids and places are read.
    /// A folder outside the tree, or none, takes the rest gray.
    static func colour(folders: [(id: Int64, parentID: Int64?)], folderID: Int64?) -> CalendarFolderColour {
        guard let folderID else { return .rest }
        var parentByID: [Int64: Int64?] = [:]
        for folder in folders where parentByID[folder.id] == nil {
            parentByID[folder.id] = folder.parentID
        }
        guard parentByID[folderID] != nil else { return .rest }
        func parent(of id: Int64) -> Int64? {
            guard let entry = parentByID[id], let above = entry, parentByID[above] != nil else { return nil }
            return above
        }
        var root = folderID
        var seen: Set<Int64> = [folderID]
        while let above = parent(of: root), !seen.contains(above) {
            seen.insert(above)
            root = above
        }
        let tops = folders.filter { parent(of: $0.id) == nil }
        guard let index = tops.firstIndex(where: { $0.id == root }) else { return .rest }
        return cycle[index % cycle.count]
    }
}

/// The colours of one calendar block. A block carries no plate and no border at rest: a
/// line at its left in the colour of its folder carries the colour, full strength for a
/// meeting still to come, at 55 percent for a past one, and coral for the present
/// moment. A hovered block takes a quiet gray plate, and a chosen block a stronger
/// plate with a border.
struct CalendarBlockPalette: Equatable {
    var line: Color
    var plate: Color
    var border: Color?
    var titleInk: Color
    var timeInk: Color

    /// The strength of the line of a past meeting, against the full strength of a
    /// coming one.
    static let pastLineStrength: Double = 0.55

    /// The palette of one block. A started coming meeting and a live recording take
    /// the present moment look in coral.
    static func resolve(kind: CalendarBlockData.Kind, started: Bool, folderColour: CalendarFolderColour,
                        chosen: Bool, hovered: Bool) -> CalendarBlockPalette {
        let isNow = kind == .live || started
        let isComing = kind == .upcoming && !started
        let lineBase = isNow ? TranscriberTheme.chartCategory4 : folderColour.color
        return CalendarBlockPalette(
            line: isNow || isComing ? lineBase : lineBase.opacity(pastLineStrength),
            plate: chosen ? TranscriberTheme.surfaceSelected
                : hovered ? TranscriberTheme.surfacePrimary : .clear,
            border: chosen ? TranscriberTheme.borderStrong : nil,
            titleInk: isNow || isComing ? TranscriberTheme.textPrimary : TranscriberTheme.textPrimary,
            timeInk: isNow ? TranscriberTheme.chartCategory4
                : isComing ? TranscriberTheme.textRow : TranscriberTheme.textPrimary)
    }

    /// Whether a coming meeting has started without a recording yet, at a moment.
    static func hasStarted(_ block: CalendarBlockData, at moment: Date) -> Bool {
        block.kind == .upcoming && block.start <= moment && block.end > moment
    }
}

/// The grey rule of a block, one pure function the week strip and the Calendar page both read.
/// A block reads grey when it is over and the app holds a recording or a transcript for it.
/// A block that runs now, records or processes now, is still to come, or is over but was never
/// recorded keeps its colour, so it stays visible that nothing was recorded.
enum CalendarBlockQuietLogic {
    /// `holdsRecordingOrTranscript` is the app's answer for the block: a stored recording or
    /// transcript stands for it. `status` is the stored meeting's status, nil for a coming
    /// event, which was never recorded.
    static func isQuiet(isLive: Bool, status: MeetingStatus?, holdsRecordingOrTranscript: Bool,
                        end: Date, now: Date) -> Bool {
        guard !isLive, end <= now else { return false }
        guard status != .recording && status != .processing else { return false }
        return holdsRecordingOrTranscript
    }
}

// MARK: - 3. SNAPSHOT
/// The pure rules of the day page: which meetings stand on the day, how the blocks overlap, what
/// each card prepares or left open, and the counts the bar and the columns read.
enum CalendarPageModel {
    /// The first and last hour an empty day draws, the normal hours of a working day.
    static let defaultFirstHour = 9
    static let defaultLastHour = 18

    /// The meetings and the events of a range, put into their start days once, so a week or a
    /// month builds each of its days from these buckets instead of scanning the whole range
    /// again for every day.
    private struct DayBuckets {
        private var recordedByDay: [Date: [MeetingRecord]] = [:]
        private var eventsByDay: [Date: [UnifiedCalendarEvent]] = [:]
        /// A recording still running from an earlier day stands on today as well.
        private var running: [MeetingRecord] = []
        let allNames: Set<String>

        init(inputs: CalendarPageInputs, now: Date, calendar: Calendar) {
            let today = calendar.startOfDay(for: now)
            for meeting in inputs.recorded {
                guard let start = MeetingBrowserLogic.parseDate(meeting.startTime) else { continue }
                let startDay = calendar.startOfDay(for: start)
                recordedByDay[startDay, default: []].append(meeting)
                if meeting.status == .recording, start <= now, now.timeIntervalSince(start) < 24 * 3_600,
                   startDay != today {
                    running.append(meeting)
                }
            }
            for event in inputs.events where !event.isAllDay {
                eventsByDay[calendar.startOfDay(for: event.startDate), default: []].append(event)
            }
            allNames = inputs.knownAs.values.reduce(into: Set(inputs.events.map(CalendarAnswers.key))) { $0.formUnion($1) }
        }

        /// The meetings a day reads: those that start on it, and on today a recording still
        /// running from an earlier day.
        func recorded(on day: Date, today: Date) -> [MeetingRecord] {
            var meetings = recordedByDay[day] ?? []
            if day == today { meetings.append(contentsOf: running) }
            return meetings
        }

        /// The timed events that start on a day, in the order the range holds them.
        func events(on day: Date) -> [UnifiedCalendarEvent] {
            eventsByDay[day] ?? []
        }
    }

    static func snapshot(
        day inputDay: Date,
        now: Date,
        inputs: CalendarPageInputs,
        calendar: Calendar = .current
    ) -> CalendarDaySnapshot {
        let day = calendar.startOfDay(for: inputDay)
        let buckets = DayBuckets(inputs: inputs, now: now, calendar: calendar)
        return snapshot(
            day: day, now: now, inputs: inputs, calendar: calendar,
            recorded: buckets.recorded(on: day, today: calendar.startOfDay(for: now)),
            events: buckets.events(on: day), allNames: buckets.allNames)
    }

    /// The snapshots of several days, keyed by their start. The meetings and the events are put
    /// into their days once, so a week or a month never scans the whole range again per day.
    /// Each day equals the one `snapshot(day:)` builds for it.
    static func snapshots(
        days: [Date],
        now: Date,
        inputs: CalendarPageInputs,
        calendar: Calendar = .current
    ) -> [Date: CalendarDaySnapshot] {
        let buckets = DayBuckets(inputs: inputs, now: now, calendar: calendar)
        let today = calendar.startOfDay(for: now)
        var result: [Date: CalendarDaySnapshot] = [:]
        for inputDay in days {
            let day = calendar.startOfDay(for: inputDay)
            guard result[day] == nil else { continue }
            result[day] = snapshot(
                day: day, now: now, inputs: inputs, calendar: calendar,
                recorded: buckets.recorded(on: day, today: today),
                events: buckets.events(on: day), allNames: buckets.allNames)
        }
        return result
    }

    /// One day from the meetings and the events already put into their days.
    private static func snapshot(
        day: Date, now: Date, inputs: CalendarPageInputs, calendar: Calendar,
        recorded candidates: [MeetingRecord], events eventCandidates: [UnifiedCalendarEvent],
        allNames: Set<String>
    ) -> CalendarDaySnapshot {
        let today = calendar.startOfDay(for: now)
        let relation: CalendarDayRelation = day < today ? .past : day > today ? .future : .today

        let recorded = candidates.sorted { ($0.startTime, $0.id) < ($1.startTime, $1.id) }

        var upcoming: [UnifiedCalendarEvent] = []
        if relation != .past {
            for event in eventCandidates {
                if relation == .today, event.endDate <= now { continue }
                let stored = recorded.contains {
                    CalendarMeetings.isStored($0, for: event, knownAs: inputs.knownAs[CalendarAnswers.key(event)] ?? [],
                                              among: allNames, at: now, calendar: calendar)
                }
                if !stored { upcoming.append(event) }
            }
            upcoming.sort { $0.startDate < $1.startDate }
        }

        let nextEvent = upcoming.first(where: { $0.startDate > now })
        let nextJoinID = nextEvent.map { TodayCardID.event(CalendarAnswers.key($0)) }
        var blocks: [CalendarBlockData] = []
        var recordedSeconds = 0.0
        for meeting in recorded {
            guard let start = MeetingBrowserLogic.parseDate(meeting.startTime) else { continue }
            let isLive = meeting.status == .recording && start <= now
            let seconds = isLive ? max(meeting.durationSeconds, now.timeIntervalSince(start)) : max(0, meeting.durationSeconds)
            if !isLive { recordedSeconds += seconds }
            let end = isLive ? max(now, start.addingTimeInterval(seconds)) : start.addingTimeInterval(seconds)
            blocks.append(CalendarBlockData(
                id: .meeting(meeting.id), title: meeting.title, start: start, end: end,
                kind: isLive ? .live : .recorded,
                trailing: isLive ? "Recording" : durationLabel(seconds: seconds),
                attendees: inputs.attendeesByMeeting[meeting.id] ?? [],
                folderName: meeting.folderID.flatMap { inputs.folderNamesByID[$0] },
                folderColour: CalendarFolderColour.colour(folders: inputs.folderTree, folderID: meeting.folderID),
                summaryLine: summaryLine(of: meeting, inputs: inputs),
                openTaskCount: openTaskCount(of: meeting, inputs: inputs),
                meetingID: meeting.id))
        }
        for event in upcoming {
            let id = TodayCardID.event(CalendarAnswers.key(event))
            let trailing = id == nextJoinID && event.startDate > now
                ? relativeLabel(start: event.startDate, now: now)
                : attendeeSummary(event.attendees.map(\.displayName))
            let lastMeeting = lastSeriesMeeting(of: event, in: inputs.seriesMeetings + recorded,
                                                knownAs: inputs.knownAs)
            blocks.append(CalendarBlockData(
                id: id, title: event.title, start: event.startDate, end: event.endDate,
                kind: .upcoming, trailing: trailing,
                attendees: event.attendees.map(\.displayName),
                folderName: lastMeeting.flatMap { $0.folderID }.flatMap { inputs.folderNamesByID[$0] },
                folderColour: CalendarFolderColour.colour(
                    folders: inputs.folderTree, folderID: lastMeeting?.folderID),
                summaryLine: lastMeeting.flatMap { summaryLine(of: $0, inputs: inputs) },
                openTaskCount: lastMeeting.map { openTaskCount(of: $0, inputs: inputs) } ?? 0,
                event: event))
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

        let blockCounts = blockCounts(blocks, at: now)
        let facts = factsLine(week: TranscriberCalendarLogic.weekNumber(of: day, calendar: calendar),
                              relation: relation, day: day, now: now,
                              recordedCount: blockCounts.recorded, recordedSeconds: recordedSeconds,
                              liveCount: blockCounts.live, upcomingCount: blockCounts.upcoming,
                              nextStart: nextEvent?.startDate, calendar: calendar)
        let defaultChosen = nextJoinID ?? blocks.first?.id
        return CalendarDaySnapshot(
            day: day, now: now, relation: relation, factsLine: facts,
            recordedCount: blockCounts.recorded, recordedSeconds: recordedSeconds,
            liveCount: blockCounts.live, upcomingCount: blockCounts.upcoming,
            openTaskCount: openTaskCount,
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
    /// The line that holds this task now: its own line while the words there still match, else the
    /// one open task with those words. Nil when none or several could be meant.
    static func taskLine(in notes: String, near line: Int, title: String?) -> Int? {
        guard let title else { return line }
        let same = MeetingNotesStructure.parse(notes).actions.filter { $0.text == title }
        if same.contains(where: { $0.line == line }) { return line }
        let open = same.filter { !$0.isDone }
        return open.count == 1 ? open[0].line : nil
    }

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
        let lines = notes.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")
        let codeMask = NotesDividerLine.codeLineMask(lines)
        for (index, rawLine) in lines.enumerated() {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("#") {
                if inSummary { break }
                let heading = line.drop(while: { $0 == "#" }).trimmingCharacters(in: .whitespaces).lowercased()
                inSummary = heading == "summary"
                continue
            }
            guard inSummary, !line.isEmpty,
                  codeMask[index] || !NotesDividerLine.isDividerLine(line),
                  !line.hasPrefix("-"), !line.hasPrefix(">") else { continue }
            collected.append(line)
            if line.hasSuffix(".") || line.hasSuffix("!") || line.hasSuffix("?") { break }
        }
        guard !collected.isEmpty else { return nil }
        let text = NotesInlineParser.words(collected.joined(separator: " "))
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

    /// The summary sentence of a block: the one counted when the range loaded, or the
    /// sentence read from the notes the caller already holds.
    private static func summaryLine(of meeting: MeetingRecord, inputs: CalendarPageInputs) -> String? {
        if let stored = inputs.summariesByMeeting[meeting.id] { return stored }
        return summary(of: meeting.formattedNotes)
    }

    /// How many tasks a block shows: the count taken when the range loaded, or the count
    /// read from the notes the caller already holds.
    private static func openTaskCount(of meeting: MeetingRecord, inputs: CalendarPageInputs) -> Int {
        if let stored = inputs.openTaskCountsByMeeting[meeting.id] { return stored }
        return openTasks(of: meeting).count
    }

    /// The recorded, live and coming counts of one set of blocks. A coming meeting that
    /// has started counts as live, and a live recording counts apart from the recorded.
    static func blockCounts(_ blocks: [CalendarBlockData], at moment: Date) -> (recorded: Int, live: Int, upcoming: Int) {
        var recorded = 0
        var live = 0
        var upcoming = 0
        for block in blocks {
            if block.kind == .recorded {
                recorded += 1
            } else if block.kind == .live || CalendarBlockPalette.hasStarted(block, at: moment) {
                live += 1
            } else {
                upcoming += 1
            }
        }
        return (recorded, live, upcoming)
    }

    /// The first and last hour label of a day. Empty hours at either end stand outside the
    /// window: the first meeting and the last meeting end set it, the present hour joins it
    /// on today so its line stands inside, and an empty day shows the normal hours.
    private static func hourWindow(blocks: [CalendarBlockData], now: Date, isToday: Bool, calendar: Calendar) -> (Int, Int) {
        guard !blocks.isEmpty else {
            return (defaultFirstHour, defaultLastHour)
        }
        var first = Int.max
        var last = 0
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
        recordedCount: Int, recordedSeconds: Double, liveCount: Int, upcomingCount: Int,
        nextStart: Date?, calendar: Calendar
    ) -> String {
        var parts = ["Week \(week)"]
        if recordedCount > 0 {
            parts.append("\(recordedCount) recorded")
            if recordedSeconds > 0 { parts.append(durationLabel(seconds: recordedSeconds)) }
        }
        if liveCount > 0 { parts.append("\(liveCount) live") }
        switch relation {
        case .past:
            let yesterday = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: now))
            if let yesterday, calendar.isDate(day, inSameDayAs: yesterday) { parts.append("Yesterday") }
        case .today, .future:
            if upcomingCount > 0 {
                parts.append("\(upcomingCount) to come")
                if let nextStart { parts.append("Next at \(clockLabel(nextStart, calendar: calendar))") }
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
        var days: [Date] = []
        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: start) else { continue }
            days.append(day)
        }
        let byDay = snapshots(days: days, now: now, inputs: inputs, calendar: calendar)
        var columns: [CalendarWeekColumn] = []
        var daySnapshots: [CalendarDaySnapshot] = []
        for day in days {
            guard let daySnapshot = byDay[calendar.startOfDay(for: day)] else { continue }
            daySnapshots.append(daySnapshot)
            columns.append(CalendarWeekColumn(
                day: day, isWeekend: isWeekend(day, calendar: calendar),
                blocks: startDayBlocks(of: daySnapshot, day: day, calendar: calendar)))
        }
        // The week window reads only the days that hold a meeting, so empty days at either
        // end of the week widen nothing.
        let hourCandidates = daySnapshots.filter { !$0.blocks.isEmpty }
        let firstHour = hourCandidates.map(\.firstHour).min() ?? defaultFirstHour
        let lastHour = hourCandidates.map(\.lastHour).max() ?? defaultLastHour
        let blocks = columns.flatMap(\.blocks).sorted { ($0.start, $0.end) < ($1.start, $1.end) }
        let recorded = blocks.filter { $0.kind == .recorded }
        let upcoming = blocks.filter { $0.kind == .upcoming }
        let counts = blockCounts(blocks, at: now)
        let recordedSeconds = recorded.reduce(0.0) { $0 + max($1.duration, 0) }
        let weekEnd = columns.last?.day ?? start
        var parts = ["Week \(TranscriberCalendarLogic.weekNumber(of: start, calendar: calendar))",
                     "\(dateLabel(start, calendar: calendar)) to \(dateLabel(weekEnd, calendar: calendar))"]
        if !recorded.isEmpty {
            parts.append("\(recorded.count) recorded")
            if recordedSeconds > 0 { parts.append(durationLabel(seconds: recordedSeconds)) }
        }
        if counts.live > 0 { parts.append("\(counts.live) live") }
        if counts.upcoming > 0 { parts.append("\(counts.upcoming) to come") }
        let nextJoin = upcoming.first { $0.start > now }
        let defaultChosen = nextJoin?.id ?? recorded.last?.id
        return CalendarWeekSnapshot(
            anchor: anchor, weekStart: start, now: now, today: today,
            factsLine: parts.joined(separator: " · "),
            recordedCount: counts.recorded, recordedSeconds: recordedSeconds,
            liveCount: counts.live, upcomingCount: counts.upcoming,
            firstHour: firstHour, lastHour: lastHour,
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
        var dayOrder: [Date] = []
        var seen: Set<Date> = []
        for cell in cells {
            guard let date = cell.date else { continue }
            let dayStart = calendar.startOfDay(for: date)
            guard seen.insert(dayStart).inserted else { continue }
            dayOrder.append(dayStart)
        }
        let daySnapshots = snapshots(days: dayOrder, now: now, inputs: inputs, calendar: calendar)
        for dayStart in dayOrder {
            guard let daySnapshot = daySnapshots[dayStart] else { continue }
            byDay[dayStart] = startDayBlocks(of: daySnapshot, day: dayStart, calendar: calendar)
        }
        let mapped = cells.map { cell -> CalendarMonthCellData in
            guard let date = cell.date else {
                return CalendarMonthCellData(date: monthStart, dayNumber: 0, isOutsideMonth: true, isWeekend: false)
            }
            let dayStart = calendar.startOfDay(for: date)
            let dayEntries = byDay[dayStart] ?? []
            // Today draws its meetings still to come first, since those are the ones a person can still join,
            // then the meeting of the present moment, then the recorded ones.
            let entries = dayStart == today
                ? dayEntries.filter { $0.kind == .upcoming && $0.start > now }
                    + dayEntries.filter { CalendarBlockPalette.hasStarted($0, at: now) }
                    + dayEntries.filter { $0.kind != .upcoming }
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
        let counts = blockCounts(inMonth.flatMap(\.entries), at: now)
        var parts = ["\(dateLabel(monthStart, calendar: calendar)) to \(dateLabel(monthEnd, calendar: calendar))"]
        if counts.recorded > 0 { parts.append("\(counts.recorded) recorded") }
        if counts.live > 0 { parts.append("\(counts.live) live") }
        if counts.upcoming > 0 { parts.append("\(counts.upcoming) to come") }
        return CalendarMonthSnapshot(
            anchor: anchor, monthStart: monthStart, now: now, today: today,
            factsLine: parts.joined(separator: " · "),
            recordedCount: counts.recorded, liveCount: counts.live, upcomingCount: counts.upcoming,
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
            dateLine: paneDateLine(of: block, calendar: calendar),
            stateLine: paneStateLine(of: block, now: now),
            kind: block.kind, folderName: block.folderName,
            meetingID: block.meetingID, event: block.event)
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

    /// The weekday, the date and the start to end times in the words the pane facts read.
    private static func paneDateLine(of block: CalendarBlockData, calendar: Calendar) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = calendar.locale
        formatter.dateFormat = "EEEE dd.MM.yyyy"
        let weekday = formatter.string(from: block.start)
        return "\(weekday) · \(clockLabel(block.start, calendar: calendar)) to \(clockLabel(block.end, calendar: calendar))"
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
        MeetingsListFormatting.recordingLength(seconds) ?? "0m"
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

    /// The first names of a set of people, each once in the order given, as a block and
    /// the pane write the people out. A name without a space stands whole.
    static func firstNames(_ names: [String]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for name in names {
            let first = firstWord(name.trimmingCharacters(in: .whitespaces))
            guard !first.isEmpty, seen.insert(first).inserted else { continue }
            result.append(first)
        }
        return result
    }

    /// The first names joined in one line, or nil when nobody stands in the set.
    static func firstNamesLine(_ names: [String]) -> String? {
        let first = firstNames(names)
        return first.isEmpty ? nil : first.joined(separator: ", ")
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
            // The shared bar keys hold in every segment while the picker stands shut.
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
