// ───────────────────────────────────────────────────────────────
// MODULE: Folders Page
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The Folders page of Meetings: folders open in place in one list with their folders and meetings,
// the same columns at every depth, and the chosen row beside it. It is part of the Meetings view,
// so a meeting keeps the menu, the keys and the dialogs it has on the other pages.
import AppKit
import Observation
import SwiftUI
import TranscriberCore

// MARK: - 1. METRICS
enum FoldersPageMetrics {
    /// The most the Filter menu takes, so one long folder name never widens the short rows.
    static let filterMenuMaxWidth: CGFloat = 260
    /// Under this page width, in unzoomed points, the count leaves the tools row.
    static let countLeavesBelow: CGFloat = 700
    /// The height of the tools row, in unzoomed points.
    static let toolsRowHeight: CGFloat = 56
    /// The width and height of the recording dot on the live line, in unzoomed points.
    static let liveDot: CGFloat = 6
    /// The least width of the Name column, in unzoomed points, before another column gives way.
    static let nameLeast: CGFloat = 200
    /// The faces a row shows before the count of the others.
    static let faces = 3
    /// Names the place above every row and statement of the list.
    static let listTop = "folders-list-top"
    /// The longest words each column holds, which give the column its width.
    static let tasksSample = "99 open"
    static let lengthSamples = ["99h 59m"]

    /// The widest day and time values the region can show, at the hours that can carry the
    /// widest hour or day period.
    static var dateTimeSamples: [String] {
        samples(locale: .current, timeZone: .current)
    }

    static func samples(locale: Locale, timeZone: TimeZone) -> [String] {
        var calendar = Calendar.current
        calendar.timeZone = timeZone
        return [12, 23].compactMap { calendar.date(bySettingHour: $0, minute: 59, second: 0, of: Date()) }
            .map { FoldersPageText.dateTime($0, locale: locale, timeZone: timeZone) }
    }

    /// The room of the faces and the count beside them, in points on screen.
    static var facesWidth: CGFloat {
        rem(TranscriberBrowserMetrics.avatar) * CGFloat(faces + 1) - rem(TranscriberBrowserMetrics.overlap) * CGFloat(faces)
    }
}

/// The words of the rows of the Folders page.
enum FoldersPageText {
    /// The words of a length in the Length column.
    static func length(_ seconds: Double) -> String? {
        longLength(seconds) ?? MeetingsListFormatting.recordingLength(seconds)
    }

    /// From a hundred hours on the minutes leave, and the hours are rounded to the nearest one, so
    /// the value still fits the column. Nil below that.
    static func longLength(_ seconds: Double) -> String? {
        guard (seconds / 60).rounded() >= 100 * 60 else { return nil }
        return "\(Int((seconds / 3_600).rounded()))h"
    }

    /// A day and its clock time in one value, such as "13.11.2026 16:45". The clock follows
    /// the region of the Mac.
    static func dateTime(_ date: Date, locale: Locale = .current, timeZone: TimeZone = .current) -> String {
        TranscriberDateFormatting.listDateTime(date, locale: locale, timeZone: timeZone)
    }
}

/// The regional choices a prepared page reads: the locale and calendar identity, the first
/// weekday and zone, together with the revision of the region itself.
enum FoldersFormatting {
    static func calendar(for input: FoldersContentInput) -> Calendar {
        calendar(calendarIdentifier: input.calendarIdentifier, firstWeekday: input.firstWeekday,
                 timeZoneIdentifier: input.timeZoneIdentifier)
    }

    static func calendar(calendarIdentifier: Calendar.Identifier, firstWeekday: Int,
                         timeZoneIdentifier: String) -> Calendar {
        var calendar = Calendar(identifier: calendarIdentifier)
        if let zone = TimeZone(identifier: timeZoneIdentifier) { calendar.timeZone = zone }
        if (1...7).contains(firstWeekday) { calendar.firstWeekday = firstWeekday }
        return calendar
    }

    static func locale(for input: FoldersContentInput) -> Locale {
        input.localeIdentifier == Locale.current.identifier
            ? Locale.current : Locale(identifier: input.localeIdentifier)
    }
}

/// The revision of the regional choices, advanced when the system reports a locale change even
/// while the identifier stays the same, such as a switch between a 12 and a 24 hour clock.
@MainActor
@Observable
final class FoldersFormattingRevision {
    static let shared = FoldersFormattingRevision()
    private(set) var revision = 0
    @ObservationIgnored private var observer: NSObjectProtocol?

    init() {
        observer = NotificationCenter.default.addObserver(
            forName: NSLocale.currentLocaleDidChangeNotification, object: nil, queue: nil
        ) { [weak self] _ in
            Task { @MainActor in self?.bump() }
        }
    }

    func bump() {
        revision &+= 1
        PerformanceCounters.count(.foldersFormattingRevisionChanges)
    }
}

/// The width of each column beside Name: the wider of its head and its longest value. The
/// cells draw flush, so the columns stand close and leave the room to Name and the preview.
enum FoldersPageColumns {
    static func widths(locale: Locale = .current, timeZone: TimeZone = .current) -> [FoldersColumn: CGFloat] {
        func words(_ values: [String]) -> CGFloat {
            values.map {
                TranscriberTableMeasurement.textWidth($0, size: TranscriberInlineTableMetrics.headerLabelSize,
                                                      weight: .medium)
            }.max() ?? 0
        }
        // The dates and lengths stand at the row's text size, one step above the head.
        func values(_ texts: [String]) -> CGFloat {
            texts.map { TranscriberTableMeasurement.textWidth($0, size: TranscriberStep.text13, weight: .regular) }
                .max() ?? 0
        }
        func width(_ column: FoldersColumn, _ value: CGFloat) -> CGFloat {
            let arrow = column.sortKey == nil ? 0 : TranscriberTheme.spacing4 + TranscriberTheme.glyphSmall
            return ceil(max(words([column.title]) + arrow, value))
        }
        return [
            .tasks: width(.tasks, words([FoldersPageMetrics.tasksSample]) + 2 * TranscriberTheme.spacing8),
            // The faces keep a full gap before the date values begin.
            .people: width(.people, FoldersPageMetrics.facesWidth + TranscriberTheme.spacing32),
            .dateTime: width(.dateTime, values(FoldersPageMetrics.samples(locale: locale, timeZone: timeZone))
                + TranscriberTheme.spacing32 + TranscriberTheme.spacing16),
            .length: width(.length, values(FoldersPageMetrics.lengthSamples)),
        ]
    }
}

/// The one folder panel read the page keeps, with the key it was made under.
/// A read for another key replaces it, so no stale keys pile up.
struct FolderStatsEntry {
    let root: Int64?
    let key: String
    let stats: FolderPanelStats
}

// MARK: - 2. PAGE INPUTS
extension PerformanceCounters.Name {
    /// The content of the Folders page was built again.
    static let foldersContentBuild = PerformanceCounters.Name(rawValue: "foldersContentBuild")
    /// The cache key of a folder panel read was built.
    static let folderStatsKeyBuild = PerformanceCounters.Name(rawValue: "folderStatsKeyBuild")
    /// The Folders page content view was described again.
    static let foldersPageBodyRuns = PerformanceCounters.Name(rawValue: "foldersPageBodyRuns")
    /// The context of the Folders page was built for one draw.
    static let foldersContextRuns = PerformanceCounters.Name(rawValue: "foldersContextRuns")
    /// The column widths of the Folders page were measured again.
    static let foldersColumnWidthsMeasured = PerformanceCounters.Name(rawValue: "foldersColumnWidthsMeasured")
    /// The meetings of the Folders page were filtered again.
    static let foldersFilterRuns = PerformanceCounters.Name(rawValue: "foldersFilterRuns")
    /// The folder summaries of the Folders page were built again.
    static let foldersSummariesBuilds = PerformanceCounters.Name(rawValue: "foldersSummariesBuilds")
    /// The week blocks of the Folders page were prepared again.
    static let foldersWeekEventsBuilds = PerformanceCounters.Name(rawValue: "foldersWeekEventsBuilds")
    /// The day columns of the shown week were prepared again.
    static let foldersWeekDaysBuilds = PerformanceCounters.Name(rawValue: "foldersWeekDaysBuilds")
    /// A meeting row of the Folders page prepared its content again.
    static let foldersMeetingRowRuns = PerformanceCounters.Name(rawValue: "foldersMeetingRowRuns")
    /// A folder row of the Folders page prepared its content again.
    static let foldersPlaceRowRuns = PerformanceCounters.Name(rawValue: "foldersPlaceRowRuns")
    /// The regional formatting revision advanced by a locale or clock report.
    static let foldersFormattingRevisionChanges = PerformanceCounters.Name(rawValue: "foldersFormattingRevisionChanges")
    /// The tree index of the Folders page was built again.
    static let foldersTreeIndexBuilds = PerformanceCounters.Name(rawValue: "foldersTreeIndexBuilds")
    /// The list search projected a query into rows and scoped match ids.
    static let foldersSearchProjections = PerformanceCounters.Name(rawValue: "foldersSearchProjections")
}

/// Everything the content of the Folders page reads, as one value. The page
/// width, the week choice and the empty-days choice stand outside it, so a
/// width step or a week arrow rebuilds no content.
struct FoldersContentInput: Equatable {
    var folders: [MeetingFolder] = []
    var folderBrowserMeetings: [FolderMeetingRow] = []
    var browserPeople: [Int64: [MeetingParticipantDraft]] = [:]
    var meetingPeopleByMeeting: [Int64: [String]] = [:]
    var meetingRows: [MeetingRecord] = []
    var todayBandEvents: [UnifiedCalendarEvent] = []
    var calendarMeetingNames: [String: Set<String>] = [:]
    var recordingID: Int64? = nil
    var storedSort: FolderSort? = nil
    var selectedFilter: MeetingBrowserFilter = .all
    var personFilterID: String? = nil
    var state = FoldersPageState()
    var nowMinute = Date(timeIntervalSinceReferenceDate: 800_000_000)
    var calendarAccessNotice: CalendarAccessNotice? = nil
    var totalMeetingCount = 0
    var readingRevision = 0
    var libraryAnnouncements = 0
    var timeZoneIdentifier = TimeZone.current.identifier
    var localeIdentifier = Locale.current.identifier
    var calendarIdentifier = Calendar.current.identifier
    var firstWeekday = Calendar.current.firstWeekday
    var formattingRevision = 0

    /// Equality over the values the content reads. Loaded records compare by
    /// the fields the content uses, never by their transcript or notes:
    /// those words are megabytes, and a changed note lands through the
    /// reading memory on the rows, not through a rebuild of the page content.
    static func == (lhs: FoldersContentInput, rhs: FoldersContentInput) -> Bool {
        guard lhs.folders == rhs.folders,
              lhs.folderBrowserMeetings == rhs.folderBrowserMeetings,
              lhs.browserPeople == rhs.browserPeople,
              lhs.meetingPeopleByMeeting == rhs.meetingPeopleByMeeting,
              lhs.todayBandEvents == rhs.todayBandEvents,
              lhs.calendarMeetingNames == rhs.calendarMeetingNames,
              lhs.recordingID == rhs.recordingID,
              lhs.storedSort == rhs.storedSort,
              lhs.selectedFilter == rhs.selectedFilter,
              lhs.personFilterID == rhs.personFilterID,
              lhs.state == rhs.state,
              lhs.nowMinute == rhs.nowMinute,
              lhs.calendarAccessNotice == rhs.calendarAccessNotice,
              lhs.totalMeetingCount == rhs.totalMeetingCount,
              lhs.readingRevision == rhs.readingRevision,
              lhs.libraryAnnouncements == rhs.libraryAnnouncements,
              lhs.timeZoneIdentifier == rhs.timeZoneIdentifier,
              lhs.localeIdentifier == rhs.localeIdentifier,
              lhs.calendarIdentifier == rhs.calendarIdentifier,
              lhs.firstWeekday == rhs.firstWeekday,
              lhs.formattingRevision == rhs.formattingRevision,
              lhs.meetingRows.count == rhs.meetingRows.count
        else { return false }
        for (left, right) in zip(lhs.meetingRows, rhs.meetingRows)
        where !FoldersContentInput.sameLight(left, right) {
            return false
        }
        return true
    }

    private static func sameLight(_ left: MeetingRecord, _ right: MeetingRecord) -> Bool {
        left.id == right.id && left.title == right.title
            && left.startTime == right.startTime
            && left.durationSeconds == right.durationSeconds
            && left.folderID == right.folderID
            && left.calendarEventID == right.calendarEventID
            && left.calendarOccurrence == right.calendarOccurrence
            && left.status == right.status && left.source == right.source
            && left.pauses == right.pauses
    }

    struct LightRecord: Equatable {
        let id: Int64
        let title: String
        let startTime: String
        let durationSeconds: Double
        let folderID: Int64?
        let calendarEventID: String?
        let calendarOccurrence: CalendarOccurrenceReference?
        let status: MeetingStatus
        let source: MeetingSource
        let pauses: MeetingPauses

        init(_ record: MeetingRecord) {
            id = record.id
            title = record.title
            startTime = record.startTime
            durationSeconds = record.durationSeconds
            folderID = record.folderID
            calendarEventID = record.calendarEventID
            calendarOccurrence = record.calendarOccurrence
            status = record.status
            source = record.source
            pauses = record.pauses
        }
    }
}

/// The content of the Folders page as plain values, with no views. It depends
/// on the library, the filters and the minute, never on the page width.
struct FoldersContent {
    var meetings: [FolderMeetingRow] = []
    var summaries: [FolderSummary] = []
    var rows: [FoldersTree.Row] = []
    var chosen: FoldersTree.Row? = nil
    var selection: FoldersTree.Row? = nil
    var panelStatsKey: String? = nil
    var selectedFolder: FolderSummary? = nil
    var sort: FolderSort? = FolderSort(key: .name, ascending: true)
    var storedSort: FolderSort? = nil
    var scope: FoldersScope = .all
    var weekEvents: [TodayCard] = []
    var busyDays: Set<Date> = []
    var opening: MeetingsWeekChoice = MeetingsWeekChoice(
        weekStart: Date(timeIntervalSinceReferenceDate: 0),
        firstBusyDay: nil, hasComing: false)
    var weekFolderColours: [TodayCardID: CalendarFolderColour] = [:]
    var weekFolderNames: [TodayCardID: String] = [:]
    var liveWeekCard: TodayCard? = nil
    var chosenWeekCard: TodayCard? = nil
    var showsLibraryWelcome = false
    var calendarAccessNotice: CalendarAccessNotice? = nil
    var seriesRecords: [MeetingRecord] = []
    /// The meeting rows of the list in their shown order, for the previous and next keys.
    var meetingOrder: [Int64] = []
    /// The row words prepared once per change of the library.
    var preparedRows = FoldersPreparedRows()
    /// The shown meetings' count and total length, for the tools row facts.
    var meetingCount = 0
    var totalDuration: TimeInterval = 0
    /// The light identities of the effective series records the panel key reads.
    var seriesKeys: [FoldersSeriesKey] = []
    /// The immutable tree index the search projects every query from.
    var index = FoldersTreeIndex(folders: [], summaries: [], meetings: [], sort: nil, revision: 0)
}

/// The week part of the Folders page, made from the library alone. A search, a filter, a width
/// step or a note landing keeps it.
struct FoldersWeekContent {
    var events: [TodayCard] = []
    var busyDays: Set<Date> = []
    var opening: MeetingsWeekChoice = MeetingsWeekChoice(
        weekStart: Date(timeIntervalSinceReferenceDate: 0),
        firstBusyDay: nil, hasComing: false)
    var folderColours: [TodayCardID: CalendarFolderColour] = [:]
    var folderNames: [TodayCardID: String] = [:]
    var liveWeekCard: TodayCard? = nil
    var seriesRecords: [MeetingRecord] = []
}

/// A meeting row of the Folders page with its words already made: title, date and time, length
/// and people. It follows a change of the library, never a width or a search letter.
struct FoldersPreparedMeetingContent: Equatable {
    let id: Int64
    let title: String
    let dateTime: String
    let length: String
    let people: [MeetingParticipantDraft]
    let peopleNames: [String]
}

/// A folder row of the Folders page with its name, count, newest date and length already made.
struct FoldersPreparedPlaceContent: Equatable {
    let name: String
    let count: Int
    let dateTime: String?
    let length: String
}

/// The prepared row content of the Folders page.
struct FoldersPreparedRows: Equatable {
    var meetings: [Int64: FoldersPreparedMeetingContent] = [:]
    var places: [FoldersTree.Item: FoldersPreparedPlaceContent] = [:]
}

/// The input of the prepared rows: the library, the filtered meetings and their summaries.
struct FoldersRowsInput: Equatable {
    let folders: [MeetingFolder]
    let meetings: [FolderMeetingRow]
    let browserPeople: [Int64: [MeetingParticipantDraft]]
    let summaries: [FolderSummary]
    var library: FolderSummary? = nil
    let localeIdentifier: String
    let timeZoneIdentifier: String
    let calendarIdentifier: Calendar.Identifier
    let firstWeekday: Int
    let formattingRevision: Int
}

/// The input of the week part, narrow so a letter in the search or a note landing keeps it.
struct FoldersWeekInput: Equatable {
    let folders: [MeetingFolder]
    let folderBrowserMeetings: [FolderMeetingRow]
    let meetingRowKeys: [FoldersContentInput.LightRecord]
    let recordingID: Int64?
    let todayBandEvents: [UnifiedCalendarEvent]
    let calendarMeetingNames: [String: Set<String>]
    let nowMinute: Date
    let timeZoneIdentifier: String
    let localeIdentifier: String
    let calendarIdentifier: Calendar.Identifier
    let firstWeekday: Int
    let formattingRevision: Int

    init(_ input: FoldersContentInput) {
        folders = input.folders
        folderBrowserMeetings = input.folderBrowserMeetings
        meetingRowKeys = input.meetingRows.map(FoldersContentInput.LightRecord.init)
        recordingID = input.recordingID
        todayBandEvents = input.todayBandEvents
        calendarMeetingNames = input.calendarMeetingNames
        nowMinute = input.nowMinute
        timeZoneIdentifier = input.timeZoneIdentifier
        localeIdentifier = input.localeIdentifier
        calendarIdentifier = input.calendarIdentifier
        firstWeekday = input.firstWeekday
        formattingRevision = input.formattingRevision
    }
}

/// The input of the tree index: the filtered library, summaries, sort and regional formatting.
struct FoldersTreeIndexInput: Equatable {
    let folders: [MeetingFolder]
    let summaries: [FolderSummary]
    let library: FolderSummary
    let meetings: [FolderMeetingRow]
    let sort: FolderSort?
    let localeIdentifier: String
    let calendarIdentifier: Calendar.Identifier
    let firstWeekday: Int
    let timeZoneIdentifier: String
    let formattingRevision: Int
}

/// The input of the filter step, narrow so a letter or a note landing keeps the filtered rows.
struct FoldersFilterInput: Equatable {
    let folderBrowserMeetings: [FolderMeetingRow]
    let browserPeople: [Int64: [MeetingParticipantDraft]]
    let personID: String?
    let filter: MeetingBrowserFilter
    let nowMinute: Date
    let timeZoneIdentifier: String
}

/// The widths of the columns beside Name depend on the zoom and the region alone.
struct FoldersColumnWidthsInput: Equatable {
    let zoom: CGFloat
    let localeIdentifier: String
    let timeZoneIdentifier: String
    let calendarIdentifier: Calendar.Identifier
    let firstWeekday: Int
    let formattingRevision: Int
}

/// The light fields of one series record that the folder statistics key reads.
struct FoldersSeriesKey: Equatable, Hashable {
    let id: Int64
    let folderID: Int64?
    let calendarEventID: String?
    let occurrence: String?
    let startTime: String

    init(_ record: MeetingRecord) {
        id = record.id
        folderID = record.folderID
        calendarEventID = record.calendarEventID
        occurrence = record.calendarOccurrence?.identityKey
        startTime = record.startTime
    }
}

/// The effective series meetings of the page: the browser rows overridden by any loaded records,
/// in a stable id order so the week and the panel read the same list.
enum FoldersSeriesLogic {
    static func effective(folderBrowserMeetings: [FolderMeetingRow],
                          loaded: [MeetingRecord]) -> [MeetingRecord] {
        var byID: [Int64: MeetingRecord] = [:]
        byID.reserveCapacity(folderBrowserMeetings.count + loaded.count)
        for row in folderBrowserMeetings { byID[row.id] = row.asRecord }
        for record in loaded { byID[record.id] = record }
        return byID.values.sorted { $0.id < $1.id }
    }

    static func keys(_ records: [MeetingRecord]) -> [FoldersSeriesKey] {
        records.map(FoldersSeriesKey.init)
    }
}

/// The input of the folder panel's stats key. The work behind the key walks every meeting in
/// the subtree, so it runs only while the panel shows that folder and nothing it reads moved.
struct FoldersStatsKeyInput: Equatable {
    let root: Int64?
    let meetings: [FolderMeetingRow]
    let folders: [MeetingFolder]
    let peopleByMeeting: [Int64: [String]]
    let todayBandEvents: [UnifiedCalendarEvent]
    let calendarMeetingNames: [String: Set<String>]
    let folderBrowserMeetings: [FolderMeetingRow]
    let personFilterID: String?
    let readingRevision: Int
    let libraryAnnouncements: Int
    let nowMinute: Date
    let timeZoneIdentifier: String
    let series: [FoldersSeriesKey]
}

/// The input of the list search's match count read.
struct FoldersMatchRequestInput: Equatable {
    let folders: [MeetingFolder]
    let folderBrowserMeetings: [FolderMeetingRow]
    let browserPeople: [Int64: [MeetingParticipantDraft]]
    let query: String
    let scope: FoldersScope
    let selectedFilter: MeetingBrowserFilter
    let personID: String?
    let nowMinute: Date
    let timeZoneIdentifier: String
}

/// When the page content can next change by the clock alone. The rows and the folder summaries
/// change with the day and when a meeting enters or leaves the eight week window, the week when
/// a block starts or ends. Between those moments a passing minute changes nothing they show.
enum FoldersClockLogic {
    static func nextChange(after now: Date, input: FoldersContentInput, weekEvents: [TodayCard],
                           calendar: Calendar) -> Date {
        // A live recording and a period that runs to now move by the minute.
        guard input.recordingID == nil,
              MeetingBrowserLogic.threshold(for: input.selectedFilter, now: now, calendar: .current) == nil
                || { if case .dates = input.selectedFilter { return true } else { return false } }()
        else { return now.addingTimeInterval(60) }
        var next = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now))
            ?? now.addingTimeInterval(60)
        let window = Double(FolderSummaryLogic.timelineDays) * 86_400
        for row in input.folderBrowserMeetings {
            guard let date = MeetingBrowserLogic.parseDate(row.startTime, timeZone: calendar.timeZone) else { continue }
            if date > now { next = min(next, date) } else if date + window > now { next = min(next, date + window) }
        }
        for card in weekEvents {
            if card.start > now { next = min(next, card.start) } else if card.end > now { next = min(next, card.end) }
        }
        return next
    }
}

/// The content kept between draws, keyed by its input. A width step hands
/// back the kept content. A real change builds it once and replaces it.
@MainActor
final class FoldersContentCacheBox {
    private var clockAnchor: Date?
    private var clockValidUntil: Date?

    /// The moment the content is built for. Until the clock can change what the content shows,
    /// it stays the moment of the last build, so a passing minute keeps every part below.
    func contentClock(_ now: Date) -> Date {
        if let clockAnchor, let clockValidUntil, now >= clockAnchor, now < clockValidUntil { return clockAnchor }
        clockAnchor = now
        clockValidUntil = nil
        return now
    }

    /// Set by each build, from the moment it was built for.
    func keepClock(until moment: Date) { clockValidUntil = moment }

    private(set) var input: FoldersContentInput?
    private(set) var content: FoldersContent?
    private var filterInput: FoldersFilterInput?
    private var filteredMeetings: [FolderMeetingRow]?
    private var weekInput: FoldersWeekInput?
    private var weekContent: FoldersWeekContent?
    private var preparedWeeks: [Date: MeetingsWeekPrepared] = [:]
    /// How many prepared weeks the cache keeps, at most the viewed week and its two neighbours.
    var preparedWeekCount: Int { preparedWeeks.count }
    private var widthsInput: FoldersColumnWidthsInput?
    private var widths: [FoldersColumn: CGFloat]?
    private var statsInput: FoldersStatsKeyInput?
    private var statsKeyValue: String?
    private var matchInput: FoldersMatchRequestInput?
    private var matchRequestValue: MeetingsView.MatchCountRequest?
    private var rowsInput: FoldersRowsInput?
    private var rowsValue: FoldersPreparedRows?
    private var indexInput: FoldersTreeIndexInput?
    private var indexValue: FoldersTreeIndex?
    private var indexRevision = 0

    /// The tree index, built once per library, summaries, sort and regional formatting change.
    func index(for input: FoldersTreeIndexInput,
               build: (Int) -> FoldersTreeIndex) -> FoldersTreeIndex {
        if indexInput == input, let indexValue { return indexValue }
        PerformanceCounters.count(.foldersTreeIndexBuilds)
        indexRevision += 1
        let built = build(indexRevision)
        indexInput = input
        indexValue = built
        return built
    }

    func content(for input: FoldersContentInput,
                 build: () -> FoldersContent) -> FoldersContent {
        if self.input == input, let content { return content }
        let built = build()
        self.input = input
        self.content = built
        return built
    }

    /// The filtered rows, built once per filter and person choice.
    func filtered(for input: FoldersFilterInput,
                  build: () -> [FolderMeetingRow]) -> [FolderMeetingRow] {
        if filterInput == input, let filteredMeetings { return filteredMeetings }
        let built = build()
        filterInput = input
        filteredMeetings = built
        return built
    }

    /// The week blocks and their folders, built once per library change.
    func weekContent(for input: FoldersContentInput,
                     build: () -> FoldersWeekContent) -> FoldersWeekContent {
        let key = FoldersWeekInput(input)
        if weekInput == key, let weekContent { return weekContent }
        PerformanceCounters.count(.foldersWeekEventsBuilds)
        let built = build()
        weekInput = key
        weekContent = built
        preparedWeeks.removeAll(keepingCapacity: true)
        return built
    }

    /// One week prepared from the kept events, reused across widths and search letters. The cache
    /// keeps the viewed week and two neighbours each side, so stepping through the calendar never
    /// keeps more than five weeks.
    func preparedWeek(for weekStart: Date, events: [TodayCard],
                      calendar: Calendar = .current,
                      locale: Locale = .current) -> MeetingsWeekPrepared {
        retainWeeks(around: weekStart, calendar: calendar)
        if let kept = preparedWeeks[weekStart] { return kept }
        PerformanceCounters.count(.foldersWeekDaysBuilds)
        let made = MeetingsWeekLogic.prepareWeek(events: events, weekStart: weekStart,
                                                 calendar: calendar, locale: locale)
        preparedWeeks[weekStart] = made
        return made
    }

    private func retainWeeks(around weekStart: Date, calendar: Calendar) {
        let allowed = Set((-2...2).compactMap {
            calendar.date(byAdding: .day, value: $0 * 7, to: weekStart)
        })
        preparedWeeks = preparedWeeks.filter { allowed.contains($0.key) }
    }

    /// The widths of the columns beside Name, measured once per zoom and region.
    func columnWidths(for input: FoldersColumnWidthsInput,
                      build: () -> [FoldersColumn: CGFloat]) -> [FoldersColumn: CGFloat] {
        if widthsInput == input, let widths { return widths }
        PerformanceCounters.count(.foldersColumnWidthsMeasured)
        let built = build()
        widthsInput = input
        widths = built
        return built
    }

    /// The key of a folder panel read, made only while the panel shows a folder and kept until
    /// one of its inputs moves.
    func statsKey(for input: FoldersStatsKeyInput, build: () -> String) -> String {
        if statsInput == input, let statsKeyValue { return statsKeyValue }
        let made = build()
        statsInput = input
        statsKeyValue = made
        return made
    }

    /// The list search's request, built once per query and kept across width steps.
    func matchRequest(for input: FoldersMatchRequestInput,
                      build: () -> MeetingsView.MatchCountRequest) -> MeetingsView.MatchCountRequest {
        if matchInput == input, let matchRequestValue { return matchRequestValue }
        let built = build()
        matchInput = input
        matchRequestValue = built
        return built
    }

    /// The row words, prepared once per change of the library.
    func rowContent(for input: FoldersRowsInput,
                    build: () -> FoldersPreparedRows) -> FoldersPreparedRows {
        if rowsInput == input, let rowsValue { return rowsValue }
        let built = build()
        rowsInput = input
        rowsValue = built
        return built
    }

    private var positionRows: [FoldersTree.Row] = []
    private var positionValues: [FoldersTree.Item: String] = [:]

    /// The meeting positions of these rows. Every row asks with the same array, so the answer is
    /// made once and each later read costs one comparison of the same storage.
    func positions(of rows: [FoldersTree.Row],
                   places: [FoldersTree.Item: FoldersPreparedPlaceContent]) -> [FoldersTree.Item: String] {
        if rows == positionRows { return positionValues }
        positionRows = rows
        positionValues = FoldersTree.positions(rows).mapValues { position in
            let words = "\(position.index) of \(position.count)"
            return position.parent.flatMap { places[$0]?.name }.map { "\(words) in \($0)" } ?? words
        }
        return positionValues
    }
}

extension FoldersTree {
    /// Where each meeting row stands among the meetings of its folder, the held back ones counted.
    static func positions(_ rows: [Row]) -> [Item: (index: Int, count: Int, parent: Item?)] {
        var shown: [Item?: Int] = [:]
        var held: [Item?: Int] = [:]
        var places: [Item: (index: Int, parent: Item?)] = [:]
        for row in rows {
            if row.meeting != nil {
                shown[row.parent, default: 0] += 1
                places[row.item] = (shown[row.parent, default: 0], row.parent)
            }
            held[row.parent, default: 0] += row.hiddenCount
        }
        return places.mapValues { ($0.index, shown[$0.parent, default: 0] + held[$0.parent, default: 0], $0.parent) }
    }
}

/// One render's worth of facts, computed once per body and handed to the parts and the keys.
struct FoldersContext {
    let now: Date
    let rows: [FoldersTree.Row]
    let meetings: [FolderMeetingRow]
    let summaries: [FolderSummary]
    let sort: FolderSort?
    /// The stored sort, nil while the page keeps the sidebar order.
    let storedSort: FolderSort?
    let scope: FoldersScope
    /// The row that wears the plate. Nil at rest.
    let chosen: FoldersTree.Row?
    /// What the panel, the bar and Return act on: the chosen row, else the first one.
    let selection: FoldersTree.Row?
    let selectedMeeting: MeetingRecord?
    let selectedFolder: FolderSummary?
    let plan: FoldersPagePlan
    let layout: TranscriberTableColumnLayout<FoldersColumn>
    let previewWidth: CGFloat
    /// The preview width at the standard side panel share, which the fold rule reads.
    let previewStandardWidth: CGFloat
    /// The least width beside the preview and its hairline: the list least width and the room
    /// the shown columns need, whichever is wider.
    let previewMainLeast: CGFloat
    /// The week strip: its choice, its prepared week and its live card.
    let weekChoice: MeetingsWeekChoice
    let week: MeetingsWeekPrepared
    let weekEvents: [TodayCard]
    let weekFolderColours: [TodayCardID: CalendarFolderColour]
    let weekFolderNames: [TodayCardID: String]
    let liveWeekCard: TodayCard?
    /// The coming meeting chosen on the timeline, whose panel stands open.
    let chosenWeekCard: TodayCard?
    /// The page width in unzoomed points.
    let widthUnzoomed: CGFloat
    /// True while the open panel covers the search and list area under the week instead
    /// of standing beside the list, because the page is too narrow for both.
    let panelCovers: Bool
    /// True in a picture while the panel close cross stands under the pointer.
    let panelCloseHovered: Bool
    /// True while the library holds no meeting and the welcome stands in place of the tree.
    let showsLibraryWelcome: Bool
    /// The calendar access notice while no calendar can be read. Nil while the access is
    /// unknown, given, readable through an account or turned off in Settings.
    let calendarAccessNotice: CalendarAccessNotice?
    /// Every meeting as a record, for matching events to their series.
    let seriesRecords: [MeetingRecord]
    /// Whether days without meetings are hidden in the week strip.
    let hidesEmptyDays: Bool
    /// Whether the days before today are hidden in the week strip.
    let hidesPastDays: Bool
    /// The cache key of the chosen folder's panel read, nil without one.
    let panelStatsKey: String?
    /// The meeting rows of the list in their shown order.
    let meetingOrder: [Int64]
    /// The row words prepared once per change of the library.
    let preparedRows: FoldersPreparedRows
    /// The shown meetings' count and total length, for the tools row facts.
    let meetingCount: Int
    let totalDuration: TimeInterval
    /// The content input the panel stats key and loaded overrides read.
    let contentInput: FoldersContentInput
    /// The light identities of the effective series records the panel key reads.
    let seriesKeys: [FoldersSeriesKey]
}

extension FoldersContext {
    /// The base context with the current search selection and its derived reads applied.
    func resolving(rows newRows: [FoldersTree.Row]? = nil, selection state: BrowserSelection,
                   selectedMeeting: MeetingRecord?, panelStatsKey: String?) -> FoldersContext {
        FoldersContext(
            now: now, rows: newRows ?? rows, meetings: meetings, summaries: summaries,
            sort: sort, storedSort: storedSort, scope: scope,
            chosen: state.chosen, selection: state.selection,
            selectedMeeting: selectedMeeting, selectedFolder: state.selection?.folder,
            plan: plan, layout: layout, previewWidth: previewWidth,
            previewStandardWidth: previewStandardWidth, previewMainLeast: previewMainLeast,
            weekChoice: weekChoice, week: week, weekEvents: weekEvents,
            weekFolderColours: weekFolderColours, weekFolderNames: weekFolderNames,
            liveWeekCard: liveWeekCard, chosenWeekCard: chosenWeekCard,
            widthUnzoomed: widthUnzoomed, panelCovers: panelCovers,
            panelCloseHovered: panelCloseHovered, showsLibraryWelcome: showsLibraryWelcome,
            calendarAccessNotice: calendarAccessNotice, seriesRecords: seriesRecords,
            hidesEmptyDays: hidesEmptyDays, hidesPastDays: hidesPastDays, panelStatsKey: panelStatsKey,
            meetingOrder: state.meetingOrder, preparedRows: preparedRows,
            meetingCount: meetingCount, totalDuration: totalDuration,
            contentInput: contentInput, seriesKeys: seriesKeys)
    }
}

// MARK: - 3. PAGE
extension MeetingsView {
    var showsFoldersPage: Bool { appState.meetingsNavigationState == .folders }

    var foldersPage: some View {
        pageAlerts(GeometryReader { proxy in
            foldersContent(size: proxy.size)
        }, importsInto: appState.selectedFolderID)
        .onDisappear { chrome.chatPanelOpen = false }
    }

    private func foldersContent(size: CGSize) -> some View {
        let _ = PerformanceCounters.count(.foldersPageBodyRuns)
        let width = size.width
        let context = makeFoldersContext(width: width)
        let base = TranscriberListScreen(search: {
            EmptyView()
        }) {
            FilingNoticeBar(appState: appState)
            meetingStartNotices
            // The week timeline keeps the whole page width. The panel stands under it,
            // beside the search row and the list.
            VStack(spacing: 0) {
                FoldersObserved(search: browserSearch) { search in
                    meetingsWeekTimeline(
                        resolvedFoldersContext(context, selection: search.selectionState))
                }
                // The week picker hangs under its strip, so the strip stands over the search
                // row and the list.
                .zIndex(TranscriberLayer.cover.zIndex)
                calendarAccessLine(context)
                HStack(spacing: 0) {
                    VStack(spacing: 0) {
                        if context.showsLibraryWelcome {
                            FoldersWelcomeHost(
                                search: browserSearch, baseShowsWelcome: context.showsLibraryWelcome,
                                welcome: { foldersLibraryWelcome() },
                                tools: { foldersToolsRow(context, width: width) },
                                list: {
                                    FoldersObserved(search: browserSearch) { search in
                                        foldersList(context, search: search)
                                    }
                                    .frame(maxWidth: .infinity, maxHeight: .infinity,
                                           alignment: .topLeading)
                                })
                        } else {
                            foldersToolsRow(context, width: width)
                            FoldersObserved(search: browserSearch) { search in
                                foldersList(context, search: search)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    if appState.foldersPage.panelOpen && !context.panelCovers {
                        TranscriberDivider(orientation: .vertical, tone: .list)
                        FolderDragPreview(session: appState.folderDrag) { held in
                            FoldersObserved(search: browserSearch) { search in
                                foldersPreview(
                                    resolvedFoldersContext(context, selection: search.selectionState),
                                    held: held)
                            }
                        }
                            .frame(width: context.previewWidth)
                            .frame(maxHeight: .infinity, alignment: .top)
                            .clipped()
                            .overlay(alignment: .leading) { foldersPreviewDivider(context, pageWidth: width) }
                    }
                }
                // A narrow page gives the panel the whole room under the week. The week
                // stays in sight over it, and the list under it keeps its place, so closing
                // the panel brings the list back where it stood.
                .overlay(alignment: .topTrailing) {
                    if appState.foldersPage.panelOpen && context.panelCovers {
                        FolderDragPreview(session: appState.folderDrag) { held in
                            FoldersObserved(search: browserSearch) { search in
                                foldersPreview(
                                    resolvedFoldersContext(context, selection: search.selectionState),
                                    held: held)
                            }
                        }
                            .frame(width: width)
                            .frame(maxHeight: .infinity, alignment: .top)
                            .background(TranscriberTheme.backgroundBase)
                            .clipped()
                    }
                }
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if panel.isOpen {
                FoldersObserved(search: browserSearch) { search in
                    foldersPanelOverlay(
                        resolvedFoldersContext(
                            context, rows: search.result.rows, selection: search.selectionState),
                        paneWidth: width)
                }
            }
        }
        return foldersPageFocus(
            foldersPageRequests(
                foldersPageMonitor(base, context: context), context: context),
            context: context)
    }

    private func foldersPageMonitor<Content: View>(_ content: Content,
                                                  context: FoldersContext) -> some View {
        FoldersKeyScope(
            search: browserSearch,
            panelOpen: panel.isOpen,
            panelResizeFocused: chrome.panelResizeFocused,
            content: content,
            onTypeSelect: { characters in
                guard !panel.isOpen else { return false }
                return foldersTypeSelect(characters, context: resolvedFoldersContext(context))
            },
            handler: { command, focus in
                if chrome.panelResizeFocused,
                   command == .shortcut(.leftArrow) || command == .shortcut(.rightArrow) {
                    return false
                }
                return handleFoldersKey(command, focus: focus,
                                        context: resolvedFoldersContext(context))
            })
    }

    private func foldersPageRequests<Content: View>(_ content: Content,
                                                   context: FoldersContext) -> some View {
        FoldersChromeSync(
            search: browserSearch, chrome: chrome,
            barContent: { selection in
                foldersBarContent(resolvedFoldersContext(context, selection: selection))
            },
            content: content)
            .onChange(of: chrome.backRequest) { _, _ in leaveFoldersPage() }
            .onChange(of: chrome.primaryRequest) { _, _ in
                foldersPagePrimary(resolvedFoldersContext(context))
            }
            .onChange(of: chrome.secondaryRequest) { _, _ in
                foldersPageSecondary(resolvedFoldersContext(context))
            }
            .onChange(of: chrome.actionsRequest) { _, _ in toggleActionPanel() }
    }

    private func foldersPagePrimary(_ context: FoldersContext) {
        // The welcome holds no row to open, so the bar primary has no answer there.
        if context.showsLibraryWelcome, context.chosenWeekCard == nil { return }
        if let card = context.chosenWeekCard {
            runTodayAction(todayRowAction(card).action, for: card)
        } else if appState.foldersPage.panelOpen,
                  let key = context.selection?.item.folderKey {
            scopeToFolder(key)
        } else if appState.foldersPage.chosen == nil,
                  let first = context.rows.first(where: { $0.meeting != nil }) {
            activateFolders(first.item, context: context)
        } else if let item = context.selection?.item {
            activateFolders(item, context: context)
        }
    }

    private func foldersPageSecondary(_ context: FoldersContext) {
        if context.chosenWeekCard != nil {
            runBarAction(id: "add-folder", in: foldersActionSections(context))
            return
        }
        if movableFolder(in: context) != nil {
            runBarAction(id: "folder-move", in: foldersActionSections(context))
            return
        }
        guard targetMeetingForBar(context) != nil else {
            showToast("Select a meeting to move it")
            return
        }
        runBarMove(in: foldersActionSections(context))
    }

    private func foldersPageFocus<Content: View>(_ content: Content,
                                                 context: FoldersContext) -> some View {
        content
            .onChange(of: folderFocus) { (previous: Int64?, current: Int64?) in
                if previous != nil, current == nil { endFolderEdit() }
            }
            .onChange(of: chrome.chatPanelOpen) { _, open in
                if !open && !panel.isOpen { foldersQueryFocused = true }
            }
            .onAppear {
                if chrome.showsPeople { chrome.showsPeople = false }
                let focusSearch = !chrome.chatPanelOpen
                foldersQueryFocused = focusSearch
                if let presetSearch, foldersQuery != presetSearch { foldersQuery = presetSearch }
                openPresetPanel()
                seedFirstUse()
                applyRenderPreset()
                let bar = foldersBarContent(resolvedFoldersContext(context))
                if chrome.bar != bar { chrome.bar = bar }
            }
    }


    // MARK: CONTEXT

    /// A fixture render pins where the page starts: its words, its scope and its chosen
    /// meeting, with the panel open on that meeting.
    private func applyRenderPreset() {
        if let preset = folderRenderState {
            if let query = preset.query { foldersQuery = query }
            if let location = preset.location {
                appState.foldersPage.scope = FoldersScope.of(location)
            }
            if let renaming = preset.renaming,
               let folder = appState.folders.first(where: { $0.id == renaming }) {
                folderEdit = TranscriberInlineEdit(cell: folder.id, original: folder.name)
            }
            if case .meeting(let id)? = preset.selection {
                chooseMeetingForRender(id)
            }
        }
        if let id = renderSelection?.meetingID {
            chooseMeetingForRender(id)
        }
    }

    private func chooseMeetingForRender(_ id: Int64) {
        if let row = appState.folderBrowserMeetings.first(where: { $0.id == id }),
           let folderID = row.folderID {
            appState.foldersPage.reveal(folderID, folders: appState.folders)
        }
        appState.foldersPage.choose(.meeting(id))
        appState.foldersPage.panelOpen = true
    }

    /// The first-use state, once: top folders open, children closed, the sort by name.
    /// A scope or a choice made before the first appearance stands.
    private func seedFirstUse() {
        guard !appState.foldersPage.seeded else { return }
        let scope = appState.foldersPage.scope
        let chosen = appState.foldersPage.chosen
        let chosenWeekEvent = appState.foldersPage.chosenWeekEvent
        let panelOpen = appState.foldersPage.panelOpen
        appState.foldersPage = FoldersPageState.firstUse(folders: appState.folders)
        appState.foldersPage.scope = scope
        if let chosenWeekEvent {
            appState.foldersPage.chooseWeekEvent(chosenWeekEvent)
        } else {
            appState.foldersPage.choose(chosen)
        }
        appState.foldersPage.panelOpen = panelOpen
        if folderBrowserStore.foldersSort == nil, folderBrowserStore.foldersSortPicked != true {
            setFoldersSort(MeetingsFolderBrowserMemory.firstUseSort(
                store: folderBrowserStore, storedText: folderBrowserStored))
        }
    }

    /// Everything the content reads on this draw, as one value. The width, the
    /// week choice and the empty-days choice stay out, so they rebuild nothing.
    private func foldersContentInput(now: Date) -> FoldersContentInput {
        FoldersContentInput(
            folders: appState.folders,
            folderBrowserMeetings: appState.folderBrowserMeetings,
            browserPeople: appState.browserPeople,
            meetingPeopleByMeeting: appState.meetingPeopleByMeeting,
            meetingRows: appState.meetingRows,
            todayBandEvents: appState.todayBandEvents,
            calendarMeetingNames: appState.calendarMeetingNames,
            recordingID: appState.recordingMeetingID,
            storedSort: folderBrowserStore.shownFoldersSort,
            selectedFilter: selectedFilter,
            personFilterID: personFilter?.personID,
            state: appState.foldersPage,
            nowMinute: now,
            calendarAccessNotice: appState.calendarAccessNotice,
            totalMeetingCount: appState.totalMeetingCount,
            readingRevision: readingRevision,
            libraryAnnouncements: appState.libraryAnnouncements,
            timeZoneIdentifier: TimeZone.current.identifier,
            localeIdentifier: Locale.current.identifier,
            calendarIdentifier: Calendar.current.identifier,
            firstWeekday: Calendar.current.firstWeekday,
            formattingRevision: FoldersFormattingRevision.shared.revision)
    }

    /// The row words of the page, made once from the library, the filtered meetings and their
    /// summaries. A width step, a search letter and a return to the list reuse them.
    private func buildFoldersPreparedRows(_ input: FoldersRowsInput) -> FoldersPreparedRows {
        var prepared = FoldersPreparedRows()
        let calendar = FoldersFormatting.calendar(
            calendarIdentifier: input.calendarIdentifier, firstWeekday: input.firstWeekday,
            timeZoneIdentifier: input.timeZoneIdentifier)
        let timeZone = calendar.timeZone
        let locale = input.localeIdentifier == Locale.current.identifier
            ? Locale.current : Locale(identifier: input.localeIdentifier)
        for meeting in input.meetings {
            PerformanceCounters.count(.foldersMeetingRowRuns)
            let start = MeetingBrowserLogic.parseDate(meeting.startTime, timeZone: timeZone)
            let people = input.browserPeople[meeting.id] ?? []
            prepared.meetings[meeting.id] = FoldersPreparedMeetingContent(
                id: meeting.id, title: meeting.title,
                dateTime: start.map { FoldersPageText.dateTime($0, locale: locale, timeZone: timeZone) } ?? "",
                length: FoldersPageText.length(meeting.durationSeconds) ?? "",
                people: people, peopleNames: people.map(\.displayName))
        }
        var summaries: [Int64?: FolderSummary] = [:]
        for summary in input.summaries { summaries[summary.id] = summary }
        func preparePlace(_ item: FoldersTree.Item, name: String, summary: FolderSummary?) {
            PerformanceCounters.count(.foldersPlaceRowRuns)
            let newest = summary?.newestDate
            prepared.places[item] = FoldersPreparedPlaceContent(
                name: name, count: summary?.count ?? 0,
                dateTime: newest.map { FoldersPageText.dateTime($0, locale: locale, timeZone: timeZone) },
                length: summary.flatMap { folder in
                    FolderBrowserLogic.recordedLabel(folder.totalDuration)
                        .map { FoldersPageText.longLength(folder.totalDuration) ?? $0 }
                } ?? "")
        }
        preparePlace(.library, name: FoldersCopy.meetings, summary: input.library)
        preparePlace(.unfiled, name: FoldersCopy.List.unfiled, summary: summaries[nil])
        for folder in input.folders {
            preparePlace(.folder(folder.id), name: folder.name, summary: summaries[folder.id])
        }
        return prepared
    }

    /// The week part of the page from the library alone: the blocks, their folder colours and
    /// names, and every meeting as a record for the series matching.
    private func buildFoldersWeekContent(_ input: FoldersContentInput) -> FoldersWeekContent {
        let now = input.nowMinute
        let calendar = FoldersFormatting.calendar(for: input)
        let weekEvents = MeetingsWeekLogic.events(
            meetings: input.meetingRows,
            lightRows: input.folderBrowserMeetings,
            recordingID: input.recordingID,
            upcoming: input.todayBandEvents,
            knownAs: input.calendarMeetingNames, now: now, calendar: calendar)
        let busyDays = MeetingsWeekLogic.busyDays(weekEvents, calendar: calendar)
        let opening = MeetingsWeekLogic.openingWeek(now: now, busyDays: busyDays, calendar: calendar)
        let folderTree = input.folders.map { (id: $0.id, parentID: $0.parentID) }
        let folderByMeeting = Dictionary(
            input.folderBrowserMeetings.map { ($0.id, $0.folderID) },
            uniquingKeysWith: { first, _ in first })
        let meetingByID = Dictionary(
            input.meetingRows.map { ($0.id, $0) },
            uniquingKeysWith: { first, _ in first })
        let folderByID = Dictionary(
            input.folders.map { ($0.id, $0) },
            uniquingKeysWith: { first, _ in first })
        let seriesRecords = FoldersSeriesLogic.effective(
            folderBrowserMeetings: input.folderBrowserMeetings, loaded: input.meetingRows)
        var weekFolderColours: [TodayCardID: CalendarFolderColour] = [:]
        var weekFolderNames: [TodayCardID: String] = [:]
        for card in weekEvents {
            let folderID: Int64?
            switch card.id {
            case .meeting(let id):
                folderID = folderByMeeting[id] ?? meetingByID[id]?.folderID
            case .event:
                folderID = card.event.flatMap {
                    CalendarPageModel.lastSeriesMeeting(
                        of: $0, in: seriesRecords,
                        knownAs: input.calendarMeetingNames)
                }?.folderID
            }
            weekFolderColours[card.id] = CalendarFolderColour.colour(
                folders: folderTree, folderID: folderID)
            if let folderID, let name = folderByID[folderID]?.name {
                weekFolderNames[card.id] = name
            }
        }
        return FoldersWeekContent(
            events: weekEvents, busyDays: busyDays, opening: opening,
            folderColours: weekFolderColours, folderNames: weekFolderNames,
            liveWeekCard: weekEvents.first { $0.kind == .live },
            seriesRecords: seriesRecords)
    }

    /// The content of the page from one input: the filtered meetings, their
    /// summaries and rows, and the week blocks it keeps from the week cache.
    private func buildFoldersContent(_ input: FoldersContentInput) -> FoldersContent {
        PerformanceCounters.count(.foldersContentBuild)
        let now = input.nowMinute
        let state = input.state
        let sort = input.storedSort
        let meetings = foldersFilteredMeetings(now: now)
        let calendar = FoldersFormatting.calendar(for: input)
        let locale = FoldersFormatting.locale(for: input)
        let (summaries, library) = folderSummaries.summaries(
            meetings: meetings, folders: input.folders,
            participants: input.meetingPeopleByMeeting, now: now, calendar: calendar, locale: locale)
        let indexInput = FoldersTreeIndexInput(
            folders: input.folders, summaries: summaries, library: library, meetings: meetings, sort: sort,
            localeIdentifier: input.localeIdentifier, calendarIdentifier: input.calendarIdentifier,
            firstWeekday: input.firstWeekday, timeZoneIdentifier: input.timeZoneIdentifier,
            formattingRevision: input.formattingRevision)
        let index = foldersContentBox.index(for: indexInput) { revision in
            FoldersTreeIndex(
                folders: input.folders, summaries: summaries, library: library, meetings: meetings, sort: sort,
                revision: revision, localeIdentifier: input.localeIdentifier,
                calendarIdentifier: input.calendarIdentifier, firstWeekday: input.firstWeekday,
                timeZoneIdentifier: input.timeZoneIdentifier,
                formattingRevision: input.formattingRevision)
        }
        let base = index.project(query: "", state: state, scope: state.scope)
        let rows = base.rows
        let chosen = base.chosen
        let selection = base.selection
        let week = foldersContentBox.weekContent(for: input) {
            self.buildFoldersWeekContent(input)
        }
        let rowsInput = FoldersRowsInput(
            folders: input.folders, meetings: meetings,
            browserPeople: input.browserPeople, summaries: summaries, library: library,
            localeIdentifier: input.localeIdentifier,
            timeZoneIdentifier: input.timeZoneIdentifier,
            calendarIdentifier: input.calendarIdentifier,
            firstWeekday: input.firstWeekday,
            formattingRevision: input.formattingRevision)
        let preparedRows = foldersContentBox.rowContent(for: rowsInput) {
            self.buildFoldersPreparedRows(rowsInput)
        }
        foldersContentBox.keepClock(until: FoldersClockLogic.nextChange(
            after: now, input: input, weekEvents: week.events, calendar: calendar))
        let chosenWeekCard = state.chosenWeekEvent.flatMap { key in
            week.events.first { card in
                if case .event(let eventKey) = card.id { return eventKey == key }
                return false
            }
        }
        return FoldersContent(
            meetings: meetings, summaries: summaries, rows: rows,
            chosen: chosen, selection: selection, panelStatsKey: nil,
            selectedFolder: selection?.folder, sort: sort,
            storedSort: input.storedSort, scope: state.scope,
            weekEvents: week.events, busyDays: week.busyDays, opening: week.opening,
            weekFolderColours: week.folderColours,
            weekFolderNames: week.folderNames,
            liveWeekCard: week.liveWeekCard,
            chosenWeekCard: chosenWeekCard,
            showsLibraryWelcome: FoldersLibraryWelcomeLogic.shows(
                totalMeetingCount: input.totalMeetingCount,
                folderCount: input.folders.count,
                scope: state.scope, query: ""),
            calendarAccessNotice: input.calendarAccessNotice,
            seriesRecords: week.seriesRecords,
            meetingOrder: base.meetingOrder,
            preparedRows: preparedRows,
            meetingCount: meetings.count,
            totalDuration: meetings.reduce(0) { $0 + $1.durationSeconds },
            seriesKeys: FoldersSeriesLogic.keys(week.seriesRecords),
            index: index)
    }

    private func makeFoldersContext(width: CGFloat) -> FoldersContext {
        let _ = PerformanceCounters.count(.foldersContextRuns)
        // Rows past the loaded list take their record through the loader, which reads off the
        // main thread in the memory's batch.
        if readingMemory.recordLoader == nil {
            let databaseURL = controller.dictationStore.resolvedDatabaseURL
            readingMemory.recordLoader = { id in
                await Task.detached(priority: .utility) {
                    try? DictationStore(databaseURL: databaseURL, readOnly: true).meeting(id: id)
                }.value
            }
        }
        let now = fixedNow ?? TodayOverviewMemory.minuteStart(Date())
        let state = appState.foldersPage
        let input = foldersContentInput(now: foldersContentBox.contentClock(now))
        let content = foldersContentBox.content(for: input) {
            self.buildFoldersContent(input)
        }
        // The plan folds the columns at the standard panel width while the panel stands
        // open beside the list, so opening it folds Tasks, then People, then Length, then
        // Date and time. A panel that covers the list area leaves the list its whole width.
        let standardPreviewWidth = TranscriberFluidLength.sidePanel.points(width: width)
        let widths = foldersColumnWidths()
        let plate = rem(TranscriberPageGrid.listPlateInset)
        let inset = rem(TranscriberInlineTableMetrics.horizontalInset)
        let gap = rem(TranscriberInlineTableMetrics.columnGap)
        // Name gives the room after the last column, so that room folds no column sooner.
        // token-exempt(stepValue): the factor counts both plate edges and is no length
        let insets = 2 * (plate + inset)
        let nameLeast = rem(FoldersPageMetrics.nameLeast)
        let factor = TranscriberTheme.zoom.factor
        let panelCovers = state.panelOpen
            && MeetingsPaneMetrics.panelCovers(page: width, factor: factor)
        let panelWidth = state.panelOpen && !panelCovers
            ? standardPreviewWidth + TranscriberTheme.hairline : 0
        let plan = FoldersPagePlan.plan(page: width, preview: panelWidth,
                                        widths: widths, nameLeast: nameLeast, gap: gap, insets: insets)
        let previewMainLeast = max(MeetingsPaneMetrics.mainLeastWidth(factor: factor),
                                   FoldersPagePlan.needed(columns: plan.columns, widths: widths,
                                                          nameLeast: nameLeast, gap: gap, insets: insets))
        let previewWidth = state.panelOpen
            ? MeetingsPaneMetrics.previewWidth(page: width, factor: factor,
                 chosenWidth: chosenMeetingsPreviewWidth, mainLeast: previewMainLeast)
            : standardPreviewWidth
        let table = width - (state.panelOpen && !panelCovers
            ? previewWidth + TranscriberTheme.hairline : 0) - 2 * plate
        // The week choice stands outside the content: an arrow step picks another prepared week.
        let shownWeek = weekRenderState?.weekStart ?? weekStartOverride
            ?? content.opening.weekStart
        let thisWeekStart = MeetingsWeekLogic.weekStart(of: now)
        let ringDay = shownWeek == thisWeekStart ? nil
            : content.busyDays
                .filter { MeetingsWeekLogic.weekStart(of: $0) == shownWeek }.min()
        let choice = MeetingsWeekChoice(
            weekStart: shownWeek,
            firstBusyDay: ringDay
                ?? (shownWeek == content.opening.weekStart ? content.opening.firstBusyDay : nil),
            hasComing: content.opening.hasComing)
        let formattingCalendar = FoldersFormatting.calendar(for: input)
        let formattingLocale = FoldersFormatting.locale(for: input)
        let preparedWeek = foldersContentBox.preparedWeek(
            for: shownWeek, events: content.weekEvents, calendar: formattingCalendar,
            locale: formattingLocale)
        // Read on each draw and never kept: a record past the loaded list lands
        // through the memory after the content was built, and a loaded one changes
        // its notes without changing the content.
        var selectedMeeting: MeetingRecord?
        if let id = content.selection?.item.meetingID {
            selectedMeeting = appState.meetingRows.first { $0.id == id }
                ?? readingMemory.record(id: id)
        }
        let base = FoldersContext(
            now: now, rows: content.rows, meetings: content.meetings,
            summaries: content.summaries, sort: content.sort,
            storedSort: content.storedSort, scope: content.scope,
            chosen: content.chosen, selection: content.selection,
            selectedMeeting: selectedMeeting,
            selectedFolder: content.selectedFolder, plan: plan,
            layout: foldersLayout(plan: plan, widths: widths, table: table),
            previewWidth: previewWidth,
            previewStandardWidth: standardPreviewWidth,
            previewMainLeast: previewMainLeast,
            weekChoice: choice,
            week: preparedWeek,
            weekEvents: content.weekEvents,
            weekFolderColours: content.weekFolderColours,
            weekFolderNames: content.weekFolderNames,
            liveWeekCard: content.liveWeekCard, chosenWeekCard: content.chosenWeekCard,
            widthUnzoomed: factor > 0 ? width / factor : width,
            panelCovers: panelCovers,
            panelCloseHovered: folderRenderState?.panelCloseHovered ?? false,
            showsLibraryWelcome: content.showsLibraryWelcome,
            calendarAccessNotice: content.calendarAccessNotice,
            seriesRecords: content.seriesRecords,
            hidesEmptyDays: weekRenderState?.hideEmptyDays ?? hideEmptyDays,
            hidesPastDays: weekRenderState?.hidePastDays ?? hidePastDays,
            panelStatsKey: nil,
            meetingOrder: content.meetingOrder,
            preparedRows: content.preparedRows,
            meetingCount: content.meetingCount,
            totalDuration: content.totalDuration,
            contentInput: input,
            seriesKeys: content.seriesKeys)
        let worker = controller.globalSearchWorker
        browserSearch.update(
            input: BrowserSearchInput(
                index: content.index, state: state,
                filterKey: "\(input.selectedFilter)|\(input.personFilterID ?? "-")|\(state.scope)"),
            decorate: { query, ids in
                try await worker.matchSummaries(text: query, resultIDs: ids)
            })
        return base
    }

    /// The base context with the current search selection and its derived reads applied.
    /// Call from a child view body or an event, never from the page body itself.
    func resolvedFoldersContext(_ base: FoldersContext) -> FoldersContext {
        let result = browserSearch.result
        return resolvedFoldersContext(base, rows: result.rows, selection: browserSearch.selectionState)
    }

    func resolvedFoldersContext(_ base: FoldersContext, rows: [FoldersTree.Row]? = nil,
                                selection state: BrowserSelection) -> FoldersContext {
        var selectedMeeting: MeetingRecord?
        if let id = state.selection?.item.meetingID {
            selectedMeeting = appState.meetingRows.first { $0.id == id }
                ?? readingMemory.record(id: id)
        }
        return base.resolving(
            rows: rows, selection: state, selectedMeeting: selectedMeeting,
            panelStatsKey: foldersPanelStatsKey(base, selection: state.selection))
    }

    /// The cache key of the shown folder panel, made from the current selection and the same
    /// effective series records the panel result reads.
    func foldersPanelStatsKey(_ base: FoldersContext, selection: FoldersTree.Row?) -> String? {
        guard appState.foldersPage.panelOpen, let selection, selection.folder != nil else {
            return nil
        }
        let root = selection.item.folderKey ?? nil
        let input = base.contentInput
        let statsInput = FoldersStatsKeyInput(
            root: root, meetings: base.meetings, folders: input.folders,
            peopleByMeeting: input.meetingPeopleByMeeting,
            todayBandEvents: input.todayBandEvents,
            calendarMeetingNames: input.calendarMeetingNames,
            folderBrowserMeetings: input.folderBrowserMeetings,
            personFilterID: input.personFilterID,
            readingRevision: input.readingRevision,
            libraryAnnouncements: input.libraryAnnouncements,
            nowMinute: input.nowMinute,
            timeZoneIdentifier: input.timeZoneIdentifier,
            series: base.seriesKeys)
        return foldersContentBox.statsKey(for: statsInput) {
            FolderPanelLogic.statsKey(
                root: root,
                subtree: FolderPanelLogic.subtreeMeetings(
                    root: root, folders: input.folders, meetings: base.meetings),
                folders: input.folders,
                peopleByMeeting: input.meetingPeopleByMeeting,
                upcoming: input.todayBandEvents,
                seriesMeetings: base.seriesRecords,
                knownAs: input.calendarMeetingNames,
                personFilterID: input.personFilterID,
                readingRevision: input.readingRevision,
                libraryAnnouncements: input.libraryAnnouncements,
                day: input.nowMinute)
        }
    }

    private func foldersColumnWidths() -> [FoldersColumn: CGFloat] {
        let key = FoldersColumnWidthsInput(
            zoom: TranscriberTheme.zoom.factor,
            localeIdentifier: Locale.current.identifier,
            timeZoneIdentifier: TimeZone.current.identifier,
            calendarIdentifier: Calendar.current.identifier,
            firstWeekday: Calendar.current.firstWeekday,
            formattingRevision: FoldersFormattingRevision.shared.revision)
        return foldersContentBox.columnWidths(for: key) {
            let locale = key.localeIdentifier == Locale.current.identifier
                ? Locale.current : Locale(identifier: key.localeIdentifier)
            return FoldersPageColumns.widths(
                locale: locale,
                timeZone: TimeZone(identifier: key.timeZoneIdentifier) ?? .current)
        }
    }

    /// How narrow a person can pull each column, in points on screen. The air around the faces and
    /// the dates may go, their content may not be cut.
    private func foldersLeastWidths(_ widths: [FoldersColumn: CGFloat]) -> [FoldersColumn: CGFloat] {
        var least = widths
        least[.name] = rem(FoldersPageMetrics.nameLeast)
        least[.people] = (widths[.people] ?? 0) - TranscriberTheme.spacing32
        least[.dateTime] = (widths[.dateTime] ?? 0) - TranscriberTheme.spacing32 - TranscriberTheme.spacing16
        return least
    }

    /// Name takes what the other columns leave, and a width a person pulled wins over the measured one.
    private func foldersLayout(plan: FoldersPagePlan, widths: [FoldersColumn: CGFloat],
                               table: CGFloat) -> TranscriberTableColumnLayout<FoldersColumn> {
        let gaps = CGFloat(plan.columns.count - 1) * rem(TranscriberInlineTableMetrics.columnGap)
        let others = plan.columns.reduce(0) { $0 + (widths[$1] ?? 0) }
        var shown = widths.filter { plan.columns.contains($0.key) }
        shown[.name] = max(table - others - gaps - rem(TranscriberInlineTableMetrics.horizontalInset
            + TranscriberFolderTreeRowMetrics.trailingInset), 0)
        let columns = plan.columns.map {
            TranscriberTableColumn(key: $0, title: $0.title, minWidth: 0, sortStyle: $0.sortKey.map {
                $0 == .name ? .text : $0 == .lastMeeting ? .date : .number
            }, alignsTrailing: $0 != .name && $0 != .tasks,
                // The head of a flush column ends where its values end.
                headerInset: $0 == .name ? 0 : -TranscriberInlineTableMetrics.cellInset)
        }
        return TranscriberTableColumnLayout(columns: columns, widths: shown)
            .applying(meetingsColumnDraft ?? TranscriberColumnWidths.read(meetingsColumnWidths),
                      least: foldersLeastWidths(widths))
    }

    // MARK: WEEK TIMELINE

    private func meetingsWeekTimeline(_ context: FoldersContext) -> some View {
        let today = Calendar.current.startOfDay(for: context.now)
        let chosenMeetingID: Int64? = context.chosen?.item.meetingID
        // Only a block standing in this week wears the chosen plate, so a choice elsewhere
        // changes nothing the strip draws.
        func weekShows(_ id: TodayCardID) -> Bool {
            context.week.days.contains { $0.shown.contains { $0.id == id } }
        }
        let chosenCardID: TodayCardID? = if let card = context.chosenWeekCard?.id, weekShows(card) {
            card
        } else if let id = chosenMeetingID, weekShows(.meeting(id)) {
            .meeting(id)
        } else {
            nil
        }
        let key = MeetingsWeekTimelineKey(
            week: context.week, now: context.now, today: today,
            firstBusyDay: context.weekChoice.firstBusyDay,
            pageWidth: context.widthUnzoomed, folderColours: context.weekFolderColours,
            folderNames: context.weekFolderNames, chosenCardID: chosenCardID,
            hasComing: context.weekChoice.hasComing,
            isFolded: appState.config.meetingsTodayFolded,
            hidesEmptyDays: context.hidesEmptyDays,
            hidesPastDays: context.hidesPastDays,
            liveWeekCard: context.liveWeekCard,
            calendarAccessNotice: context.calendarAccessNotice)
        return EquatableMeetingsWeekTimeline(content: MeetingsWeekTimeline<AnyView>(
            week: context.week, now: context.now,
            today: today,
            firstBusyDay: context.weekChoice.firstBusyDay,
            pageWidth: context.widthUnzoomed, folderColours: context.weekFolderColours,
            folderNames: context.weekFolderNames,
            chosenCardID: chosenCardID,
            hasComing: context.weekChoice.hasComing,
            isFolded: appState.config.meetingsTodayFolded,
            hidesEmptyDays: context.hidesEmptyDays,
            hidesPastDays: context.hidesPastDays,
            onPreviousWeek: {
                weekStartOverride = Calendar.current.date(byAdding: .day, value: -7, to: context.weekChoice.weekStart)
            },
            onNextWeek: {
                weekStartOverride = Calendar.current.date(byAdding: .day, value: 7, to: context.weekChoice.weekStart)
            },
            onToday: { weekStartOverride = nil },
            onPickWeek: { day in weekStartOverride = MeetingsWeekLogic.weekStart(of: day) },
            onOpenCalendarDay: { day in openCalendarDay(day) },
            onOpenCalendar: { openCalendarPage() },
            onToggleFold: {
                let folded = appState.config.meetingsTodayFolded
                controller.updateConfig { $0.meetingsTodayFolded = !folded }
            },
            onToggleHideEmptyDays: { hideEmptyDays = !hideEmptyDays },
            onToggleHidePastDays: { hidePastDays = !hidePastDays },
            onSelectCard: { card in selectWeekCard(card) },
            onActivateCard: { card in activateWeekCard(card) },
            onJoinCard: { card in runTodayAction(todayRowAction(card).action, for: card) },
            joinsCard: { card in
                if case .join = todayRowAction(card).action { return true }
                return false
            },
            menuItemID: { card in TodayOverflowLogic.menuItemID(card.id) },
            menuSections: { card in todayMenuSections(card) },
            nextLine: { AnyView(weekNextLine(context)) }
        ), key: key)
        .equatable()
    }

    /// The live recording under the week header, with its capture mode and Stop. It stands
    /// only while a recording runs. A coming meeting keeps its join, capture mode and
    /// models in its panel and in the menu of its line.
    @ViewBuilder
    private func weekNextLine(_ context: FoldersContext) -> some View {
        if let live = context.liveWeekCard, ownsRecording(live) {
            HStack(spacing: TranscriberTheme.spacing8) {
                Circle().fill(TranscriberTheme.recording)
                    .frame(width: rem(FoldersPageMetrics.liveDot), height: rem(FoldersPageMetrics.liveDot))
                Text(MeetingsCopy.TodayOverview.recording)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.destructiveText)
                Text(live.title)
                    .font(TranscriberTheme.headline())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(live.title)
                FoldersLiveClock(recorded: appState.meetingRecordedTime, start: live.start,
                                 isPaused: appState.isMeetingRecordingPaused, pinnedNow: fixedNow)
                Spacer(minLength: TranscriberTheme.spacing12)
                if let mode = todayCaptureMode(live) {
                    TranscriberMenuTrigger(
                        itemID: "week-live-capture-mode",
                        title: FolderBrowserTodayLine.captureTitle(mode.mode),
                        sections: FolderBrowserTodayLine.captureSections(current: mode.mode) { selected in
                            setCaptureMode(selected, for: live)
                        },
                        keepsSectionTitles: true,
                        help: MeetingsCopy.TodayLine.chooseHowCaptured) {
                        HStack(spacing: TranscriberTheme.spacing4) {
                            TranscriberStoredIcon(symbol: MeetingCaptureModeControl.symbol(for: mode.mode),
                                                  size: TranscriberTheme.glyphSmall)
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .accessibilityHidden(true)
                            Text(mode.mode.label)
                                .font(TranscriberTheme.captionMedium())
                                .foregroundStyle(TranscriberTheme.textPrimary)
                            TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
                                .foregroundStyle(TranscriberTheme.textRow)
                                .accessibilityHidden(true)
                        }
                        .padding(.horizontal, TranscriberTheme.spacing8)
                        .transcriberTriggerChrome(.chip)
                    }
                }
                Button { runTodayAction(.stop, for: live) } label: {
                    TranscriberButtonLabel(MeetingsCopy.TodayOverview.stop)
                        .padding(.horizontal, TranscriberTheme.spacing8)
                }
                .buttonStyle(.transcriber(.secondary, size: .compact))
                .accessibilityIdentifier("meetings.week.stop")
            }
            .padding(.horizontal, TranscriberTheme.spacing20)
            .padding(.vertical, TranscriberTheme.spacing6)
            .accessibilityElement(children: .contain)
        }
    }

    /// The one quiet line under the week while no calendar can be read. It carries the same
    /// words and action as the Calendar page notice, and folding the week folds it away.
    @ViewBuilder
    private func calendarAccessLine(_ context: FoldersContext) -> some View {
        if MeetingsWeekLogic.showsCalendarAccessLine(notice: context.calendarAccessNotice,
                                                     isFolded: appState.config.meetingsTodayFolded),
           let notice = context.calendarAccessNotice {
            TranscriberNotice(presentation: .bar, message: notice.message, symbol: "calendar",
                              actionTitle: notice.action, action: { Task { await controller.grantCalendarAccess() } },
                              dismissHelp: CalendarCopy.Page.hideCalendarAccessHelp,
                              onDismiss: { controller.updateConfig { $0.showCalendarAccessRow = false } })
                .padding(.horizontal, TranscriberTheme.spacing20)
                .padding(.vertical, TranscriberTheme.spacing6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .bottom) { TranscriberDivider(tone: .list) }
        }
    }

    /// A tap on a week block. A meeting is chosen in the tree and its panel opens. A
    /// coming event opens its panel under the timeline, beside the search and the list.
    private func selectWeekCard(_ card: TodayCard) {
        switch card.id {
        case .meeting(let id):
            if let row = appState.folderBrowserMeetings.first(where: { $0.id == id }) {
                let scope = appState.foldersPage.scope
                let inside: Bool
                switch scope {
                case .all: inside = true
                case .unfiled: inside = row.folderID == nil
                case .folder(let scopeID):
                    inside = FolderBrowserLogic.ancestorChain(of: row.folderID ?? -1, in: appState.folders)
                        .contains { $0.id == scopeID } || row.folderID == scopeID
                }
                if !inside {
                    appState.foldersPage.scope = .all
                    appState.selectedFolderID = nil
                }
                if let folderID = row.folderID {
                    appState.foldersPage.reveal(folderID, folders: appState.folders)
                }
            }
            appState.foldersPage.choose(.meeting(id))
            appState.foldersPage.panelOpen = true
        case .event(let key):
            appState.foldersPage.chooseWeekEvent(key)
            appState.foldersPage.panelOpen = true
        }
    }

    /// A double tap or Return on a week block. A meeting opens. A coming event opens its
    /// panel, where its join action stands.
    private func activateWeekCard(_ card: TodayCard) {
        switch card.id {
        case .meeting(let id):
            controller.showMeetingDocument(id: id)
        case .event:
            selectWeekCard(card)
        }
    }

    /// Opens the Calendar page on one day, as a day block's "+N" does.
    private func openCalendarDay(_ day: Date) {
        appState.calendarPageDay = Calendar.current.startOfDay(for: day)
        appState.selectedTab = .calendar
    }

    // MARK: TOOLS ROW

    private func foldersToolsRow(_ context: FoldersContext, width: CGFloat) -> some View {
        let facts = foldersScopeFacts(context)
        let placeholder: String
        switch context.scope {
        case .all: placeholder = FoldersCopy.Header.searchPlaceholder
        case .unfiled: placeholder = "Search Unfiled…"
        case .folder(let id):
            placeholder = "Search \(appState.folders.first { $0.id == id }?.name ?? "folder")…"
        }
        return VStack(spacing: 0) {
            HStack(spacing: TranscriberTheme.spacing12) {
                FoldersSearchFieldHost(
                    search: browserSearch, placeholder: placeholder, isFocused: $foldersQueryFocused)
                    .frame(maxWidth: .infinity)
                if (context.widthUnzoomed - (appState.foldersPage.panelOpen
                        ? (context.previewWidth + TranscriberTheme.hairline) / TranscriberTheme.zoom.factor : 0))
                    >= FoldersPageMetrics.countLeavesBelow, !(context.rows.isEmpty && (!foldersQuery.isEmpty || hasListFilters)) {
                    Text(facts)
                        .font(TranscriberTheme.callout())
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(facts)
                        .fixedSize()
                }
                if let person = personFilter {
                    MeetingsFilterChip(title: person.displayName, symbol: "person.2") { personFilter = nil }
                }
                if selectedFilter != .all {
                    MeetingsFilterChip(title: selectedFilter.label, symbol: "calendar") { selectedFilter = .all }
                }
                TranscriberMenuTrigger(itemID: "meetings.filter", title: MeetingsCopy.Controls.filterMeetings,
                                       sections: [],
                                       sectionsProvider: { foldersFilterSections(context) },
                                       keepsSectionTitles: true,
                                       maxWidth: FoldersPageMetrics.filterMenuMaxWidth,
                                       help: MeetingsCopy.Controls.filterMeetingsHelp, variant: .list) {
                    TranscriberScopeChipLabel(title: MeetingsCopy.Controls.filter).transcriberScopeChip()
                }
                if appState.privateMode {
                    TranscriberPrivacyControl(appState: appState, controller: controller)
                }
                Button { createFolder(parent: context.scope.folderID) } label: {
                    TranscriberButtonLabel(FoldersCopy.newFolder, leading: .plus)
                }
                .buttonStyle(.transcriber(.secondary))
                .fixedSize()
                .transcriberHelp(FoldersCopy.Header.createFolderHelp)
                .accessibilityIdentifier("folders.newFolder")
            }
            .padding(.horizontal, TranscriberTheme.spacing20)
            .frame(height: rem(FoldersPageMetrics.toolsRowHeight))
            .overlay(alignment: .bottom) { TranscriberDivider(tone: .list) }
        }
    }

    /// The count and total length of the scope, from its summary.
    private func foldersScopeFacts(_ context: FoldersContext) -> String {
        let summary: FolderSummary?
        switch context.scope {
        case .all:
            summary = nil
        case .unfiled:
            summary = context.summaries.first { $0.id == nil && !$0.isLibrary }
        case .folder(let id):
            summary = context.summaries.first { $0.id == id }
        }
        let count = summary?.count ?? context.meetingCount
        let total = summary?.totalDuration ?? context.totalDuration
        let length = FolderBrowserLogic.recordedLabel(total) ?? FoldersCopy.Header.zeroLength
        return FoldersCopy.Header.facts(meetings: FolderBrowserLogic.countLabel(count), length: length)
    }

    /// "Pick dates..." turns the panel it stands in into a calendar, and the days picked there
    /// become the date filter.
    private var pickDatesAction: TranscriberAction {
        var picked: MeetingDateRange?
        if case .dates(let range) = selectedFilter { picked = range }
        var action = TranscriberAction(id: "range-pick", title: MeetingsCopy.Controls.pickDates, symbol: "calendar",
                                       isChosen: picked != nil)
        action.customPage = TranscriberActionCustomPage(width: TranscriberRangeCalendarPage.width) {
            AnyView(TranscriberRangeCalendarPage(first: picked?.first, last: picked?.last,
                                                 now: { [fixedNow] in fixedNow ?? Date() }) { first, last in
                selectedFilter = .dates(MeetingDateRange(first, last))
            })
        }
        return action
    }

    /// The Filter menu of the one page: the sort, the date range, the scope with its
    /// activity, sources and People, and Privacy.
    private func foldersFilterSections(_ context: FoldersContext) -> [TranscriberActionSection] {
        var sections = foldersSortSections(context.storedSort)
        sections.append(TranscriberActionSection(id: "date", title: "Date", actions: [
            MeetingsActivityActions.dateRange(availableFilters, current: selectedFilter,
                                              label: { $0.label }, then: [pickDatesAction]) { selectedFilter = $0 },
        ]))
        sections.append(TranscriberActionSection(id: "week", title: "Week", actions: [
            weekFoldAction(),
        ]))
        sections += scopeSections(showsMeetings: true, location: context.scope.location)
        sections.append(TranscriberActionSection(id: "privacy", actions: [
            TranscriberAction(id: "privacy", title: "Privacy", symbol: "eye.slash",
                              mark: appState.privateMode ? .on : .off) {
                controller.setPrivateMode(!appState.privateMode)
            },
        ]))
        return sections
    }

    /// Back to all folders, with the search of the scoped form left behind.
    private func leaveFoldersPage() {
        foldersQuery = ""
        appState.foldersPage.scope = .all
        appState.foldersPage.panelOpen = false
        appState.foldersPage.clearChoice()
        appState.selectedFolderID = nil
        appState.folderBrowserHistory.go(to: .all)
    }

    // MARK: LIST

    /// The welcome of an empty library under the week, with Start meeting and Import audio
    /// both bordered, so a first use starts from the page itself.
    private func foldersLibraryWelcome() -> some View {
        TranscriberEmptyState(symbol: MeetingsEmptyCause.library.symbol,
                              title: MeetingsEmptyLibraryLogic.title,
                              detail: MeetingsEmptyLibraryLogic.detail) {
            TranscriberCreationActions(
                isNewMeetingDisabled: isRecordingBusy,
                onNewMeeting: { controller.startQuickNoteMeeting(folderID: appState.selectedFolderID) },
                onImportAudio: { controller.importAudioFile(folderID: appState.selectedFolderID) }
            )
        }
        .padding(.horizontal, TranscriberTheme.spacing16)
        .transcriberEmptyPlacement()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityIdentifier("meetings.libraryWelcome")
    }

    @ViewBuilder
    private func foldersList(_ base: FoldersContext, search: BrowserSearch) -> some View {
        let result = search.result
        let context = resolvedFoldersContext(base, rows: result.rows, selection: search.selectionState)
        // The head starts three points left of the rows' own inset, so its name column is that much
        // wider and every heading after it ends where its values end.
        let headWidths = context.layout.widths.merging([.name: TranscriberTheme.spacing3], uniquingKeysWith: +)
        VStack(spacing: 0) {
            TranscriberTableHeader(
                layout: TranscriberTableColumnLayout(columns: context.layout.columns, widths: headWidths),
                hairlineInset: -rem(TranscriberPageGrid.listPlateInset),
                leastWidths: foldersLeastWidths(foldersColumnWidths()),
                onResize: { widths, ended in
                    meetingsColumnDraft = ended ? nil : widths
                    if ended { meetingsColumnWidths = TranscriberColumnWidths.write(widths) }
                },
                activeKey: FoldersColumn.allCases.first { $0.sortKey != nil && $0.sortKey == context.sort?.key },
                ascending: context.sort?.ascending ?? false,
                onSort: { column in
                    guard let key = column.sortKey else { return }
                    setFoldersSort(FolderBrowserLogic.headerClick(key, current: context.sort ?? FolderSort(key: key, ascending: !key.defaultAscending)))
                }
            )
            // The leading inset is three points narrower, so the Name heading stands on the
            // title row edge.
            .padding(.leading, rem(TranscriberPageGrid.listPlateInset) - TranscriberTheme.spacing3)
            .padding(.trailing, rem(TranscriberPageGrid.listPlateInset))
            if context.rows.isEmpty {
                // An empty folder, a search and a filter each name their own cause and way out.
                foldersEmptyState(context)
            } else {
                ScrollViewReader { reader in
                    meetingsFadingList(leadingInset: rem(TranscriberPageGrid.listTextInset)) {
                        LazyVStack(alignment: .leading, spacing: 0) {
                            Color.clear.frame(height: 0).id(FoldersPageMetrics.listTop)
                            // A quiet statement stands inside the list, on the text
                            // line of the names, and scrolls away with the rows.
                            if !context.weekChoice.hasComing {
                                Text("No meetings coming")
                                    .font(TranscriberTheme.callout())
                                    .foregroundStyle(TranscriberTheme.textTertiary)
                                    .lineLimit(1)
                                    .padding(.top, TranscriberTheme.spacing8)
                                    .padding(.bottom, TranscriberTheme.spacing6)
                                    .padding(.leading, rem(TranscriberPageGrid.listTextInset)
                                        - rem(TranscriberPageGrid.listPlateInset))
                            }
                            ForEach(context.rows) { row in
                                foldersRow(row, context: context).id(row.item)
                            }
                        }
                        .padding(.horizontal, rem(TranscriberPageGrid.listPlateInset))
                        .padding(.bottom, TranscriberTheme.spacing8)
                        .keepsPlaceThroughZoom()
                    }
                    .focusSection()
                    .onChange(of: context.chosen?.item, initial: true) { _, item in
                        guard let item else { return }
                        // The quiet statements stand above the first row, so that row brings
                        // the list back to its very top instead of hiding them.
                        let isFirst = item == context.rows.first?.item
                        Task { @MainActor in
                            if isFirst { reader.scrollTo(FoldersPageMetrics.listTop, anchor: .top) } else { reader.scrollTo(item) }
                        }
                    }
                    .onChange(of: appState.foldersPage.reveals) {
                        guard let item = appState.foldersPage.chosen else { return }
                        Task { @MainActor in reader.scrollTo(item, anchor: .center) }
                    }
                    // A new folder can lie below the window, where a lazy list never builds its
                    // name field.
                    .onChange(of: folderEdit?.cell, initial: true) { _, id in
                        guard let id else { return }
                        Task { @MainActor in reader.scrollTo(FoldersTree.Item.folder(id)) }
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(FoldersCopy.folders)
    }

    /// An empty folder takes a meeting dropped anywhere in its free room.
    @ViewBuilder
    private func foldersEmptyState(_ context: FoldersContext) -> some View {
        let placed = libraryEmptyState(showsModelControl: false)
        if emptyCause == .folder, let folderID = context.scope.folderID {
            let spot = FolderDropSpot(surface: .emptyFolder, folderID: folderID)
            placed
                .contentShape(Rectangle())
                .background { TranscriberDropOutline(mark: appState.folderDrag.spotMark(spot)) }
                .folderDropPlate(session: appState.folderDrag) { FolderDropPlate(spot: spot, surface: .emptyFolder) }
        } else {
            placed
        }
    }

    @ViewBuilder
    private func foldersRow(_ row: FoldersTree.Row, context: FoldersContext) -> some View {
        switch row.item {
        case .library, .unfiled, .folder:
            foldersPlaceRow(row, context: context)
        case .meeting, .recent:
            if let meeting = row.meeting { foldersMeetingRow(row, meeting: meeting, context: context) }
        case .older:
            let title = FoldersTree.olderTitle(row.hiddenCount)
            TranscriberFolderTreeRow(
                content: TranscriberFolderTreeRowContent(kind: .more, depth: row.depth, name: title, spoken: title),
                layout: context.layout, isSelected: context.chosen?.item == row.item,
                forceHover: folderRenderState?.hoveredItem == row.item,
                onSelect: { activateFolders(row.item, context: context) },
                onOpen: { activateFolders(row.item, context: context) },
                onToggle: {}, marks: { EmptyView() }, people: { EmptyView() }, editor: EmptyView?.none)
            .folderDropPlate(session: appState.folderDrag) { foldersMemberPlate(row) }
        }
    }

    private func foldersDateTime(_ start: String?, context: FoldersContext) -> String {
        let calendar = FoldersFormatting.calendar(for: context.contentInput)
        guard let start, let date = MeetingBrowserLogic.parseDate(start, timeZone: calendar.timeZone) else { return "" }
        return FoldersPageText.dateTime(date, locale: FoldersFormatting.locale(for: context.contentInput),
                                        timeZone: calendar.timeZone)
    }

    @ViewBuilder
    private func foldersPlaceRow(_ row: FoldersTree.Row, context: FoldersContext) -> some View {
        let id: Int64? = if case .folder(let value) = row.item { value } else { nil }
        let prepared = context.preparedRows.places[row.item]
        let name = prepared?.name ?? id.flatMap { key in appState.folders.first { $0.id == key }?.name } 
            ?? (row.item == .library ? FoldersCopy.meetings : FoldersCopy.List.unfiled)
        // A search states what it shows: a folder found by its name alone keeps its own figures.
        let found = row.found
        let count = found?.count ?? prepared?.count ?? row.folder?.count ?? 0
        let stamp = found.map { foldersDateTime($0.newestStart, context: context) } ?? prepared?.dateTime
        let length = found.map { FolderBrowserLogic.recordedLabel($0.seconds) ?? "" } ?? prepared?.length ?? ""
        let content = TranscriberFolderTreeRowContent(
            kind: .folder(isOpen: row.isOpen, symbol: row.item == .library ? .userSound : id == nil ? .tray : .folderSimple), depth: row.depth, name: name,
            count: count,
            hasContent: count > 0 || (id.map { key in appState.folders.contains { $0.parentID == key } } ?? false),
            dateTime: stamp ?? "",
            length: length,
            spoken: FoldersTree.spoken(folder: name, count: count, newest: stamp, isOpen: row.isOpen,
                                       depth: row.depth))
        let editor = id.flatMap { key in
            folderEdit?.cell == key ? folderNameField(key, height: TranscriberInlineTableMetrics.cellHeight) : nil
        }
        let view = TranscriberFolderTreeRow(
            content: content, layout: context.layout, isSelected: context.chosen?.item == row.item,
            forceHover: folderRenderState?.hoveredItem == row.item,
            separatesAbove: row.depth == 0 && row.item != context.rows.first?.item,
            onSelect: { chooseFromList(row.item) },
            onOpen: { activateFolders(row.item, context: context) },
            onToggle: { toggleFoldersFolder(row.item, context: context) },
            marks: { EmptyView() }, people: { EmptyView() }, editor: editor,
            drop: row.item == .library ? nil : appState.folderDrag.spotMark(FolderDropSpot(surface: .page, folderID: id)))
        // Meetings holds every meeting already, so it takes no drop and has no folder menu.
        if editor != nil || row.item == .library {
            view
        } else {
            managedFolder(id.map(FolderBrowserItem.folder) ?? .unfiled) { view }
                .folderDropPlate(session: appState.folderDrag) { foldersDropPlate(folderID: id) }
        }
    }

    @ViewBuilder
    private func foldersMeetingRow(_ row: FoldersTree.Row, meeting: FolderMeetingRow,
                                   context: FoldersContext) -> some View {
        // Read here, so a tick or a landed batch draws the counts again.
        let _ = readingRevision
        let _ = readingMemory.revision
        let prepared = context.preparedRows.meetings[meeting.id]
        let entry = readingMemory.loadedEntry(
            id: meeting.id, known: appState.meetingRows.first { $0.id == meeting.id },
            announcements: appState.libraryAnnouncements)
        let marks = entry.map { readingMarks($0.record, now: context.now) } ?? []
        let links = personLinks(meeting.id, people: prepared?.people)
        let stamp = prepared?.dateTime ?? ""
        let lengthText = prepared?.length ?? ""
        let length = lengthText.isEmpty ? nil : lengthText
        let open = entry?.notes.openCount ?? 0
        let matches = browserSearch.matchCounts[meeting.id] ?? 0
        let glyph: TranscriberListIcon = entry.map {
            MeetingsListLogic.rowGlyph(for: $0.record,
                                         recordingIsLive: MeetingsRecordingOwnership.isLive(
                                             $0.record, liveMeetingID: sessionMeetingID),
                                         isStarting: appState.isMeetingStarting,
                                         isPaused: appState.isMeetingRecordingPaused)
        } ?? .symbol("waveform")
        let content = TranscriberFolderTreeRowContent(
            kind: .meeting(glyph: glyph), depth: row.depth,
            name: prepared?.title ?? meeting.title,
            dateTime: stamp, length: lengthText, openTasks: open,
            spoken: FoldersTree.spoken(meeting: prepared?.title ?? meeting.title,
                                       marks: MeetingsReadingMarks.spoken(marks), open: open,
                                       people: prepared?.peopleNames ?? links.map(\.person.displayName),
                                       dateTime: stamp, length: length,
                                       depth: row.depth))
        TranscriberFolderTreeRow(
            content: content, layout: context.layout, isSelected: context.chosen?.item == row.item,
            forceHover: folderRenderState?.hoveredItem == row.item,
            onSelect: { chooseFromList(row.item) },
            onOpen: { controller.showMeetingDocument(id: meeting.id) },
            onToggle: {},
            marks: {
                MeetingsReadingMarks(marks: marks)
                if matches > 0 {
                    Text(TranscriberMatchCount.label(matches))
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .fixedSize()
                }
            },
            people: {
                if !links.isEmpty {
                    TranscriberAvatarStack(links: links, meetingID: meeting.id, faces: FoldersPageMetrics.faces,
                                           controlActive: context.selectedMeeting?.id == meeting.id)
                }
            },
            editor: EmptyView?.none)
        .transcriberListPosition(words: foldersContentBox.positions(
            of: context.rows, places: context.preparedRows.places)[row.item] ?? "")
        .transcriberItemContextMenu(
            itemID: (row.parent == .library ? "recent-" : "") + folderGridID(.meeting(meeting.id)), title: meeting.title,
            // Read at the click, so a row whose notes still load has its menu too.
            lazySections: {
                (appState.meetingRows.first { $0.id == meeting.id } ?? readingMemory.record(id: meeting.id))
                    .map { meetingSections($0) } ?? []
            },
            cornerRadius: TranscriberTheme.cornerMedium,
            onSelect: { appState.foldersPage.choose(row.item) },
            onClose: { foldersQueryFocused = true })
        .folderDragSource(.meeting(meeting.id, from: meeting.folderID), title: meeting.title,
                          session: appState.folderDrag)
        .folderDropPlate(session: appState.folderDrag) { foldersMemberPlate(row) }
    }

    // MARK: PREVIEW

    /// The preview's leading edge. A pull previews the preview and the list beside it and the
    /// release stores the width in unzoomed points, shared with the Timeline pane.
    private func foldersPreviewDivider(_ context: FoldersContext, pageWidth: CGFloat) -> some View {
        let store = TranscriberPanelWidthStore.live
        let factor = TranscriberTheme.zoom.factor
        return TranscriberPanelWidthDivider(
            value: context.previewWidth,
            minimum: rem(MeetingsPaneMetrics.previewMinimum),
            maximum: MeetingsPaneMetrics.previewPullMaximum(
                page: pageWidth, factor: factor, mainLeast: context.previewMainLeast),
            standard: context.previewStandardWidth,
            side: .trailing,
            label: FoldersCopy.List.previewWidth,
            previewValue: folderRenderState?.previewPaneWidth == nil ? nil : context.previewWidth,
            previewHeldY: folderRenderState?.previewHeldY.map { rem($0) },
            onPreview: { drawn in
                meetingsPreviewWidthPreview = drawn.map { factor > 0 ? $0 / factor : $0 }
            },
            onCommit: { drawn in
                if factor > 0 { store.setWidth(drawn / factor, panel: TranscriberPanelWidthID.meetingsPreview) }
                meetingsPreviewWidthPreview = nil
            },
            onReset: {
                store.clear(panel: TranscriberPanelWidthID.meetingsPreview)
                meetingsPreviewWidthPreview = nil
            },
            onFocusChange: { focused in chrome.panelResizeFocused = focused })
            .offset(x: -rem(TranscriberPaneDividerMetrics.verticalEdgeWidth) / 2)
    }

    // The glyph from the loaded rows alone, so choosing a folder reads nothing from the store.
    private func foldersGlyph(_ id: Int64) -> TranscriberListIcon {
        guard let meeting = appState.meetingRows.first(where: { $0.id == id }) else {
            return .symbol("waveform")
        }
        return MeetingsListLogic.namedGlyph(
            for: meeting,
            recordingIsLive: MeetingsRecordingOwnership.isLive(meeting, liveMeetingID: sessionMeetingID),
            isStarting: appState.isMeetingStarting, isPaused: appState.isMeetingRecordingPaused)
    }

    @ViewBuilder
    private func foldersPreview(_ context: FoldersContext, held: Int64?) -> some View {
        let _ = readingMemory.revision
        // A dragged meeting is the one in question, so the preview shows it until the drag ends.
        let dragged = held.flatMap { id in appState.folderBrowserMeetings.first { $0.id == id } }
        if dragged == nil, let card = context.chosenWeekCard, let event = card.event {
            comingMeetingPanel(card, event: event, context: context)
                .frame(maxHeight: .infinity, alignment: .top)
                .background(TranscriberTheme.backgroundBase)
        } else if let meeting = dragged ?? context.selection?.meeting {
            let known = dragged == nil ? context.selectedMeeting
                : appState.meetingRows.first { $0.id == meeting.id } ?? controller.meetingToDraw(id: meeting.id)
            foldersReading(meeting, known: known, context: context)
                .frame(maxHeight: .infinity, alignment: .top)
                .background(TranscriberTheme.backgroundBase)
        } else if let folder = context.selectedFolder {
            let root = context.selection?.item.folderKey ?? nil
            let key = context.panelStatsKey ?? ""
            // The facts of the same folder stay up until the new read lands.
            let shownStats = folderStatsEntry.flatMap { entry -> FolderPanelStats? in
                entry.key == key || entry.root == root ? entry.stats : nil
            }
            FolderPanelDetail(summary: folder, stats: shownStats, now: context.now,
                              closeForceHover: context.panelCloseHovered,
                              onClose: { closePanel() },
                              onOpenFolder: { id in
                                  scopeToFolder(folder.isLibrary && id == nil ? FoldersTree.libraryKey : id)
                              },
                              onOpenMeeting: { id in controller.showMeetingDocument(id: id) })
            .task(id: key) { await loadFolderStats(key: key, root: root, context: context) }
        } else {
            MeetingsNothingSelected()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(TranscriberTheme.backgroundBase)
        }
    }

    /// The panel of a coming meeting chosen on the timeline. Its join action stands at the
    /// top under the facts, and the capture mode and the transcription models under it.
    /// The choices the line menu holds stand here too, so nothing is reachable only in one
    /// place.
    private func comingMeetingPanel(_ card: TodayCard, event: UnifiedCalendarEvent,
                                    context: FoldersContext) -> some View {
        let rowAction = todayRowAction(card)
        let length = FolderBrowserLogic.recordedLabel(event.endDate.timeIntervalSince(event.startDate))
        let facts = MeetingsReadingLayout.factsLine([
            TranscriberDateFormatting.listDateTime(card.start), length])
        // The people, the folder, the last time and the open tasks read as the Calendar
        // panel reads them: the people first names and the folder as labelled lines, then
        // the summary and open tasks of the last meeting of the series.
        // The last meeting of the series, with its notes where the page holds them.
        // A loaded record stands first, then the reading memory, then the light row alone.
        let seriesLast = CalendarPageModel.lastSeriesMeeting(
            of: event, in: context.seriesRecords,
            knownAs: appState.calendarMeetingNames)
        let last = seriesLast.flatMap { found -> MeetingRecord? in
            appState.meetingRows.first { $0.id == found.id }
                ?? readingMemory.record(id: found.id) ?? found
        }
        let lastSummary = last.flatMap { CalendarPageModel.summary(of: $0.formattedNotes) }
        let lastTasks = last.map { CalendarPageModel.openTasks(of: $0) } ?? []
        let peopleLine = CalendarPageModel.firstNamesLine(event.attendees.map(\.displayName))
        let folderName = context.weekFolderNames[card.id]
        let mode = eventCaptureMode(event)
        let models = controller.meetingModelMenu(for: .event(event))
        return ScrollView {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing20) {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                    HStack(alignment: .top, spacing: TranscriberTheme.spacing12) {
                        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                            Text(card.title)
                                .font(TranscriberTheme.title2Semibold())
                                .foregroundStyle(TranscriberTheme.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityAddTraits(.isHeader)
                            if !facts.isEmpty {
                                Text(facts)
                                    .font(TranscriberTheme.callout())
                                    .foregroundStyle(TranscriberTheme.textTertiary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        TranscriberCloseButton(action: closePanel)
                    }
                    Button { runTodayAction(rowAction.action, for: card) } label: {
                        TranscriberButtonLabel(rowAction.label, leading: .microphone)
                            .padding(.horizontal, TranscriberTheme.spacing14)
                    }
                    .buttonStyle(.transcriber(.secondary, size: .regular))
                    .transcriberHelp(rowAction.label)
                    .accessibilityIdentifier("folders.weekJoin")
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                        if FolderBrowserTodayLine.offersCaptureChoice(card) {
                            TranscriberMenuTrigger(
                                itemID: "week-event-capture-mode",
                                title: FolderBrowserTodayLine.captureTitle(mode),
                                sections: FolderBrowserTodayLine.captureSections(current: mode) { selected in
                                    setCaptureMode(selected, for: event)
                                },
                                keepsSectionTitles: true,
                                help: MeetingsCopy.TodayLine.chooseHowCaptured) {
                                HStack(spacing: TranscriberTheme.spacing4) {
                                    TranscriberStoredIcon(symbol: MeetingCaptureModeControl.symbol(for: mode),
                                                          size: TranscriberTheme.glyphSmall)
                                        .foregroundStyle(TranscriberTheme.textTertiary)
                                        .accessibilityHidden(true)
                                    Text(mode.label)
                                        .font(TranscriberTheme.captionMedium())
                                        .foregroundStyle(TranscriberTheme.textPrimary)
                                    TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
                                        .foregroundStyle(TranscriberTheme.textRow)
                                        .accessibilityHidden(true)
                                }
                                .padding(.horizontal, TranscriberTheme.spacing8)
                                .transcriberTriggerChrome(.chip)
                            }
                        }
                        MeetingModelControl(itemID: "week-event-models", final: models.final,
                                            live: models.live, sections: models.sections, size: .compact)
                            .fixedSize()
                    }
                }
                if peopleLine != nil || folderName != nil {
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                        if let peopleLine {
                            MeetingsComingFactLine(symbol: .users, text: peopleLine)
                        }
                        if let folderName {
                            MeetingsComingFactLine(symbol: .folderSimple, text: folderName)
                        }
                    }
                }
                if let lastSummary {
                    TranscriberDetailSection(title: CalendarCopy.DetailPane.lastTime) {
                        Text(lastSummary)
                            .font(TranscriberTheme.callout())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                            .transcriberHelp(lastSummary)
                    }
                }
                if !lastTasks.isEmpty, let last {
                    TranscriberDetailSection(title: CalendarCopy.DetailPane.openTasks(lastTasks.count)) {
                        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                            ForEach(lastTasks) { task in
                                HStack(alignment: .center, spacing: TranscriberTheme.spacing10) {
                                    Button { toggleTask(of: last, line: task.line) } label: {
                                        NotesTickFace(isOn: task.isDone)
                                            .frame(width: rem(CalendarPageMetrics.taskTickSide),
                                                   height: rem(CalendarPageMetrics.taskTickSide))
                                            .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.transcriber(.quiet, compresses: false))
                                    .transcriberHelp(task.isDone ? CalendarCopy.Shared.markNotDone : CalendarCopy.Shared.markDone)
                                    .accessibilityLabel(CalendarCopy.Shared.taskToggleLabel(isDone: task.isDone, title: task.title))
                                    Text(task.title)
                                        .font(TranscriberTheme.caption())
                                        .foregroundStyle(task.isDone ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary)
                                        .transcriberCut(task.title, lines: 2)
                                        .transcriberHelp(task.title)
                                    Spacer(minLength: 0)
                                }
                            }
                        }
                    }
                }
            }
            .padding(TranscriberTheme.spacing20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(TranscriberTheme.backgroundBase)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(card.title) details")
    }

    @ViewBuilder
    private func foldersReading(_ meeting: FolderMeetingRow, known: MeetingRecord?,
                                context: FoldersContext) -> some View {
        let _ = readingRevision
        let _ = readingMemory.revision
        if let entry = readingMemory.loadedEntry(id: meeting.id, known: known,
                                                  announcements: appState.libraryAnnouncements,
                                                  priority: true) {
            let folder = MeetingsListLogic.folderFact(entry.record.folderID, folders: appState.folders)
            MeetingsReadingArea(
                entry: entry,
                links: personLinks(meeting.id),
                marks: readingMarks(entry.record, now: context.now),
                folderName: [folder, entry.record.selectedTemplateName ?? ""]
                    .filter { !$0.isEmpty }.joined(separator: " · "),
                searchTerms: TranscriberSearchHighlightLogic.terms(in: foldersQuery),
                showsSummaryHeading: true,
                onClosePanel: { closePanel() },
                panelActionTitle: meeting.id == appState.recordingMeetingID
                    ? FoldersCopy.openNotes : FoldersCopy.openMeeting,
                onPanelAction: { controller.showMeetingDocument(id: meeting.id) },
                onCopySummary: { copySummary($0) },
                onToggle: { toggleTask(of: entry.record, line: $0) }
            )
        } else {
            // The batch is still reading, so the head stands from the light row alone until
            // the entry lands.
            let start = MeetingBrowserLogic.parseDate(meeting.startTime)
                .map { TranscriberDateFormatting.listDateTime($0) }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                HStack(alignment: .top, spacing: TranscriberTheme.spacing12) {
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                        Text(TranscriberSearchHighlightLogic.attributed(
                            meeting.title, terms: TranscriberSearchHighlightLogic.terms(in: foldersQuery),
                            font: TranscriberTheme.title2Semibold()))
                            .font(TranscriberTheme.title2Semibold())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        Text(MeetingsReadingLayout.factsLine([
                            start, MeetingsReadingLayout.lengthLabel(meeting.durationSeconds),
                            MeetingsListLogic.folderFact(meeting.folderID, folders: appState.folders)]))
                            .font(TranscriberTheme.callout())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    TranscriberCloseButton(action: closePanel)
                }
                Button { controller.showMeetingDocument(id: meeting.id) } label: {
                    TranscriberButtonLabel(meeting.id == appState.recordingMeetingID
                                           ? FoldersCopy.openNotes : FoldersCopy.openMeeting)
                        .padding(.horizontal, TranscriberTheme.spacing14)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .accessibilityIdentifier("folders.openMeeting")
            }
            .padding(TranscriberTheme.spacing20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(TranscriberTheme.backgroundBase)
        }
    }

    /// Scopes the page to one folder, or to Unfiled for nil. The panel closes and the
    /// search of the wider form ends.
    private func scopeToFolder(_ id: Int64?) {
        foldersQuery = ""
        // Meetings is the page itself, so opening it shows all its meetings in place.
        if id == FoldersTree.libraryKey {
            appState.foldersPage.open.insert(id)
            appState.foldersPage.showsAll.insert(id)
            appState.foldersPage.choose(.library)
            appState.foldersPage.panelOpen = false
            return
        }
        appState.foldersPage.scope = id.map(FoldersScope.folder) ?? .unfiled
        appState.foldersPage.panelOpen = false
        appState.foldersPage.clearChoice()
        appState.selectedFolderID = id
        appState.folderBrowserHistory.go(to: id.map { .folder($0) } ?? .unfiled)
    }

    /// The folder panel facts, computed off the main thread once per folder. The panel
    /// stands without them until the read lands, so a click never waits.
    private func loadFolderStats(key: String, root: Int64?, context: FoldersContext) async {
        guard folderStatsEntry?.key != key, !folderStatsLoading.contains(key) else { return }
        folderStatsLoading.insert(key)
        defer { folderStatsLoading.remove(key) }
        let folders = appState.folders
        let meetings = context.meetings
        let subtree = FolderPanelLogic.subtreeMeetings(root: root, folders: folders, meetings: meetings)
        let databaseURL = controller.dictationStore.resolvedDatabaseURL
        let people = appState.meetingPeopleByMeeting
        let upcoming = appState.todayBandEvents
        let seriesMeetings = context.seriesRecords
        let knownAs = appState.calendarMeetingNames
        let now = context.now
        let loadedNotes: [Int64: String] = Dictionary(uniqueKeysWithValues: subtree.compactMap { meeting in
            readingMemory.loadedEntry(id: meeting.id,
                                      known: appState.meetingRows.first { $0.id == meeting.id },
                                      announcements: appState.libraryAnnouncements)
                .map { (meeting.id, $0.record.formattedNotes) }
        })
        let stats = await Task.detached(priority: .utility) {
            // The notes of the subtree read in the detached store, once per folder. A
            // meeting already in the reading memory keeps its loaded words.
            var notes = loadedNotes
            if let store = try? DictationStore(databaseURL: databaseURL, readOnly: true) {
                for meeting in subtree where notes[meeting.id] == nil {
                    if let record = try? store.meeting(id: meeting.id) {
                        notes[meeting.id] = record.formattedNotes
                    }
                }
            }
            let tasks = FolderPanelLogic.tasks(meetings: subtree, notesByMeeting: notes)
            return FolderPanelLogic.stats(root: root, folders: folders, meetings: meetings,
                                          peopleByMeeting: people, tasks: tasks, now: now,
                                          upcoming: upcoming, seriesMeetings: seriesMeetings,
                                          knownAs: knownAs)
        }.value
        folderStatsEntry = FolderStatsEntry(root: root, key: key, stats: stats)
    }

    // MARK: MOVES

    /// A click on a row chooses it and opens the panel beside the list.
    private func chooseFromList(_ item: FoldersTree.Item) {
        appState.foldersPage.choose(item)
        appState.foldersPage.panelOpen = true
    }

    /// The cross and Esc close the panel and return the caret to the search.
    private func closePanel() {
        appState.foldersPage.panelOpen = false
        appState.foldersPage.clearChoice()
        if !chrome.chatPanelOpen { foldersQueryFocused = true }
    }

    private func toggleFoldersFolder(_ item: FoldersTree.Item, context: FoldersContext) {
        guard let key = item.folderKey else { return }
        endFolderEdit()
        appState.foldersPage = FoldersTree.toggled(key, in: appState.foldersPage, rows: context.rows)
    }

    /// Return, a double click and the bar: a meeting opens, a folder opens or closes in place and
    /// the row of older meetings shows them.
    private func activateFolders(_ item: FoldersTree.Item, context: FoldersContext) {
        switch item {
        case .meeting(let id), .recent(let id):
            controller.showMeetingDocument(id: id)
        case .library, .unfiled, .folder:
            appState.foldersPage.choose(item)
            toggleFoldersFolder(item, context: context)
        case .older(let key):
            // The row leaves, so the choice moves to the one before it.
            if let index = context.rows.firstIndex(where: { $0.item == item }), index > 0 {
                appState.foldersPage.choose(context.rows[index - 1].item)
            }
            appState.foldersPage.showsAll.insert(key)
        }
    }

    /// Puts a new folder into the list with its name field open.
    func createFolderOnFoldersPage(_ id: Int64, parent: Int64?, name: String) {
        if !showsFoldersPage { controller.openFoldersPage() }
        foldersQuery = ""
        appState.foldersPage.scope = FoldersScope.newFolderScope(
            parent: parent, current: appState.foldersPage.scope, folders: appState.folders)
        appState.selectedFolderID = appState.foldersPage.scope.folderID
        appState.foldersPage.reveal(id, folders: appState.folders)
        // Revealing opens the new folder too, which has nothing to show yet.
        appState.foldersPage.open.remove(id)
        if let parent { appState.foldersPage.open.insert(parent) }
        folderEdit = TranscriberInlineEdit(cell: id, original: name)
    }

    // MARK: SORT

    private func setFoldersSort(_ sort: FolderSort?) {
        folderBrowserStored = MeetingsFolderBrowserMemory.encode(
            MeetingsFolderBrowserMemory.sortingFolders(folderBrowserStore, by: sort))
    }

    private func foldersSortSections(_ sort: FolderSort?) -> [TranscriberActionSection] {
        var sections = folderSortMenuSections(sort ?? .default, marks: sort != nil) { setFoldersSort($0) }
        sections[0] = TranscriberActionSection(id: sections[0].id, title: sections[0].title, actions: [
            TranscriberAction(id: "folder-sort-sidebar", title: FoldersCopy.Actions.sidebarOrder, symbol: "sidebar.left",
                              isChosen: sort == nil) { setFoldersSort(nil) },
        ] + sections[0].actions)
        return sections
    }

    // MARK: ACTIONS AND BAR

    /// The meeting the panel and its shortcuts act on: the chosen one, else at rest the first
    /// meeting row, as the bar acts on the first row with nothing chosen.
    private func foldersTargetMeeting(_ context: FoldersContext) -> MeetingRecord? {
        // A chosen coming event stands in place of a row, so no meeting is targeted.
        if context.chosenWeekCard != nil { return nil }
        if let meeting = context.selectedMeeting { return meeting }
        guard context.chosen == nil,
              let row = context.rows.first(where: { $0.meeting != nil })?.meeting else { return nil }
        return appState.meetingRows.first { $0.id == row.id } ?? readingMemory.record(id: row.id)
    }

    /// The fold of the week strip, in Filter and in Actions. It toggles the
    /// stored choice the week header button toggles.
    private func weekFoldAction() -> TranscriberAction {
        let folded = appState.config.meetingsTodayFolded
        return TranscriberAction(
            id: "week-fold", title: folded ? "Show timeline" : "Hide timeline",
            symbol: folded ? "eye" : "eye.slash",
            mark: folded ? .on : .off) {
            controller.updateConfig { $0.meetingsTodayFolded = !folded }
        }
    }

    /// The empty-days choice of the week strip, in Actions beside the fold.
    private func weekHideEmptyDaysAction() -> TranscriberAction {
        TranscriberAction(
            id: "week-hide-empty-days",
            title: hideEmptyDays ? MeetingsCopy.Week.showAllDays : MeetingsCopy.Week.hideEmptyDays,
            symbol: "calendar.badge.minus",
            mark: hideEmptyDays ? .on : .off) {
            hideEmptyDays = !hideEmptyDays
        }
    }

    /// The past-days choice of the week strip, in Actions beside the empty days.
    private func weekHidePastDaysAction() -> TranscriberAction {
        TranscriberAction(
            id: "week-hide-past-days",
            title: hidePastDays ? MeetingsCopy.Week.showPastDays : MeetingsCopy.Week.hidePastDays,
            symbol: "clock.arrow.circlepath",
            mark: hidePastDays ? .on : .off) {
            hidePastDays = !hidePastDays
        }
    }

    private func foldersActionSections(_ context: FoldersContext) -> [TranscriberActionSection] {
        var own: [TranscriberActionSection] = []
        var export: [TranscriberActionSection] = []
        if let card = context.chosenWeekCard, let event = card.event {
            own = eventSections(event)
        } else if let meeting = foldersTargetMeeting(context) {
            own = meetingSections(meeting)
            export = [TranscriberActionSection(id: "export", actions: [
                TranscriberAction(id: "export", title: FoldersCopy.Actions.export, symbol: "square.and.arrow.up",
                                  children: exportSections(meeting)),
            ])]
        } else if case .folder(let id)? = context.selection?.item,
                  let folder = appState.folders.first(where: { $0.id == id }) {
            own = placeActions(folder)
        }
        var sections = [TranscriberActionSection(id: "new", title: FoldersCopy.Actions.new, actions: [
            TranscriberAction(id: "new-folder", title: FoldersCopy.newFolder, symbol: "folder.badge.plus") {
                createFolder(parent: context.scope.folderID)
            },
        ])]
        sections += foldersSortSections(context.storedSort)
        let screen = screenActions() + [
            MeetingsActivityActions.dateRange(
                availableFilters, current: selectedFilter, label: { $0.label }, then: [pickDatesAction]) {
                selectedFilter = $0
            },
            weekFoldAction(),
            weekHideEmptyDaysAction(),
            weekHidePastDaysAction(),
        ]
        sections.append(TranscriberActionSection(
            id: "screen", title: FoldersCopy.meetings, actions: screen))
        sections.append(contentsOf: DashboardSidebarCommand.panelSections(dashboardSidebar, setUpAgain: { controller.showOnboardingAgain() }))
        return Self.panelOrder(meeting: own, export: export, page: sections)
    }

    private func foldersPanelOverlay(_ context: FoldersContext, paneWidth: CGFloat) -> some View {
        var title = foldersTargetMeeting(context)?.title ?? FoldersCopy.folders
        if let card = context.chosenWeekCard {
            title = card.title
        } else if case .folder(let id)? = context.selection?.item,
           let folder = appState.folders.first(where: { $0.id == id }) {
            title = folder.name
        }
        return actionPanelOverlay(root: foldersActionSections(context), title: title, paneWidth: paneWidth)
    }

    /// The chosen folder, where it can move to another place. A folder with nowhere to go
    /// keeps no Move in the bar, as its menu leaves the action switched off.
    /// At rest the first row is marked but nobody chose it, so Move stays with the first meeting.
    private func movableFolder(in context: FoldersContext) -> MeetingFolder? {
        guard context.chosen != nil, case .folder(let id)? = context.selection?.item,
              let folder = appState.folders.first(where: { $0.id == id }),
              !FolderMenu.destinations(for: folder, in: appState.folders).isEmpty
        else { return nil }
        return folder
    }

    /// The meeting the bar's Move acts on: the selected one, else the first listed meeting.
    private func targetMeetingForBar(_ context: FoldersContext) -> MeetingRecord? {
        if let selected = context.selectedMeeting { return selected }
        guard let meeting = context.rows.first(where: { $0.meeting != nil })?.meeting else { return nil }
        let id = meeting.id
        return appState.meetingRows.first { $0.id == id }
    }

    private func foldersBarContent(_ context: FoldersContext) -> MeetingsActionBarContent {
        let primary: String?
        if let card = context.chosenWeekCard {
            primary = todayRowAction(card).label
        } else if appState.foldersPage.chosen == nil {
            primary = FoldersCopy.openMeeting
        } else {
            switch context.selection {
            case nil: primary = nil
            case let row? where row.meeting != nil:
                primary = row.meeting?.id == appState.recordingMeetingID ? FoldersCopy.openNotes : FoldersCopy.openMeeting
            case let row? where row.item.folderKey != nil:
                // While the folder panel stands open, the bar action opens the folder
                // page, as the panel button beside it does.
                primary = appState.foldersPage.panelOpen
                    ? FoldersCopy.Actions.openFolder
                    : (row.isOpen ? FoldersCopy.Actions.closeFolder : FoldersCopy.Actions.openFolder)
            default: primary = FoldersCopy.Actions.showOlder
            }
        }
        let barTitle: String
        switch context.scope {
        case .all: barTitle = FoldersCopy.meetings
        case .unfiled: barTitle = FoldersCopy.List.unfiled
        case .folder(let id): barTitle = appState.folders.first { $0.id == id }?.name ?? FoldersCopy.meetings
        }
        var content = MeetingsActionBarContent(title: barTitle, detail: nil, toast: toast, primaryLabel: primary)
        // A scoped page goes back to all folders from the bar, before its own name.
        switch context.scope {
        case .all: break
        case .unfiled:
            content.backLabel = FoldersCopy.meetings
            content.backSymbol = .tray
        case .folder:
            content.backLabel = FoldersCopy.meetings
            content.backSymbol = .folderSimple
        }
        if context.chosenWeekCard != nil {
            content.secondaryLabel = "Add to folder"
            content.secondaryShortcut = MeetingsBottomEdge.moveShortcut
            content.secondaryEnabled = !appState.folders.isEmpty
        } else if context.selectedMeeting != nil || appState.foldersPage.chosen == nil
            || movableFolder(in: context) != nil {
            content.secondaryLabel = "Move"
            content.secondaryShortcut = MeetingsBottomEdge.moveShortcut
        }
        // With no meeting to open and nothing chosen, the bar actions have no answer. The
        // welcome stands in place of the tree, so it holds no answer either.
        if context.selection == nil || context.showsLibraryWelcome, context.chosenWeekCard == nil,
           context.meetingOrder.isEmpty {
            switch emptyCause {
            // An empty place offers its own actions, so the bar draws none it cannot answer.
            case .library, .unfiled, .folder:
                content.primaryLabel = nil
                content.secondaryLabel = nil
            // A search or a filter without a match keeps the main action in its place, switched off.
            case .query, .filters, .source:
                content.primaryEnabled = false
                content.secondaryEnabled = false
            }
        }
        content.asksInWindow = true
        content.showsAsk = false
        return content
    }

    // MARK: KEYS

    private func foldersTypeSelect(_ characters: String, context: FoldersContext) -> Bool {
        guard !context.showsLibraryWelcome else { return false }
        guard !characters.isEmpty,
              characters.allSatisfy({ $0.isLetter || $0.isNumber || $0 == " " }) else { return false }
        if Date().timeIntervalSince(folderTypeLastAt) > 1.0 { folderTypePrefix = "" }
        folderTypeLastAt = Date()
        folderTypePrefix += characters
        let titles = context.rows.map { row -> String in
            switch row.item {
            case .library: return FoldersCopy.meetings
            case .unfiled: return FoldersCopy.List.unfiled
            case .folder(let id): return appState.folders.first { $0.id == id }?.name ?? ""
            case .meeting, .recent: return row.meeting?.title ?? ""
            case .older: return FoldersTree.olderTitle(row.hiddenCount)
            }
        }
        let current = context.chosen.flatMap { chosen in context.rows.firstIndex { $0.item == chosen.item } }
        if let index = FolderBrowserLogic.typeSelectIndex(titles: titles, prefix: folderTypePrefix, from: current) {
            appState.foldersPage.choose(context.rows[index].item)
        }
        return true
    }

    private func moveFolders(by offset: Int, context: FoldersContext) -> Bool {
        guard !context.showsLibraryWelcome else { return false }
        let order = context.rows.map(\.item)
        guard !order.isEmpty else { return false }
        if let next = TranscriberListSelection.moved(context.chosen?.item, in: order, by: offset) {
            appState.foldersPage.choose(next)
        }
        return true
    }

    /// Command-T: join the next coming meeting in one press. While a recording
    /// runs or no join stands, it chooses the next coming block. While the week
    /// is folded it runs the action its header line names.
    private func jumpToNextComing(_ context: FoldersContext) -> Bool {
        if let card = MeetingsWeekLogic.nextComingCard(context.weekEvents, now: context.now) {
            let join = TodayFinishedGroupLogic.joinTarget(
                next: card, rowAction: { todayRowAction($0) },
                isRecordingBusy: isRecordingBusy)
            if let join {
                runTodayAction(todayRowAction(join).action, for: join)
                return true
            }
            if appState.config.meetingsTodayFolded {
                runTodayAction(todayRowAction(card).action, for: card)
                return true
            }
            selectWeekCard(card)
            return true
        }
        if let live = context.liveWeekCard {
            selectWeekCard(live)
            return true
        }
        return false
    }

    private func handleFoldersKey(_ command: TranscriberListCommand, focus: TranscriberKeyRouting.Focus,
                                  context: FoldersContext) -> Bool {
        var built: [TranscriberActionSection]?
        func root() -> [TranscriberActionSection] {
            if let built { return built }
            let sections = foldersActionSections(context)
            built = sections
            return sections
        }
        if let used = handleOpenSurfaceKey(command, root: root) { return used }
        switch command {
        case .moveUp: return moveFolders(by: -1, context: context)
        case .moveDown: return moveFolders(by: 1, context: context)
        case .activate:
            if let card = context.chosenWeekCard {
                runTodayAction(todayRowAction(card).action, for: card)
                return true
            }
            guard !context.showsLibraryWelcome, let item = context.selection?.item else { return false }
            activateFolders(item, context: context)
            return true
        case .escape:
            if appState.foldersPage.panelOpen { closePanel(); return true }
            if chrome.chatPanelOpen { chrome.chatPanelOpen = false; foldersQueryFocused = true; return true }
            if !foldersQuery.isEmpty { foldersQuery = ""; return true }
            return false
        case .itemMenu:
            if let card = context.chosenWeekCard {
                return TranscriberSecondaryClickRegistry.shared.trigger(
                    itemID: TodayOverflowLogic.menuItemID(card.id))
            }
            guard let item = context.selection?.item.browserItem else { return false }
            return TranscriberSecondaryClickRegistry.shared.trigger(itemID: folderGridID(item))
        case .shortcut(let shortcut):
            if shortcut == MeetingsBottomEdge.askShortcut { controller.showMeetingChatWindow(); return true }
            if focus == .multiLineEditor { return false }
            if shortcut == MeetingsBottomEdge.todayShortcut {
                return jumpToNextComing(context)
            }
            if shortcut == MeetingsBottomEdge.actionsShortcut { toggleActionPanel(); return true }
            if shortcut == MeetingsBottomEdge.personShortcut, let id = context.selectedMeeting?.id {
                return TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == TranscriberAvatarStack.triggerID(meetingID: id, index: 0) }, in: NSApp.keyWindow)
            }
            if shortcut == FolderBrowserLogic.backShortcut { folderStepBack(); return true }
            if shortcut == FolderBrowserLogic.forwardShortcut { folderStepForward(); return true }
            if shortcut == FolderBrowserLogic.enclosingShortcut {
                guard context.chosenWeekCard == nil, !context.showsLibraryWelcome,
                      let parent = context.selection?.parent else { return false }
                appState.foldersPage.choose(parent)
                return true
            }
            if shortcut == FolderBrowserLogic.openShortcut {
                guard context.chosenWeekCard == nil, !context.showsLibraryWelcome,
                      let item = context.selection?.item else { return false }
                activateFolders(item, context: context)
                return true
            }
            if shortcut == .leftArrow || shortcut == .rightArrow {
                guard !context.showsLibraryWelcome, let row = context.chosen else { return false }
                let next = shortcut == .leftArrow
                    ? FoldersTree.left(of: row, state: appState.foldersPage, rows: context.rows)
                    : FoldersTree.right(of: row, state: appState.foldersPage, rows: context.rows)
                guard let next else { return false }
                appState.foldersPage = next
                return true
            }
            if shortcut == MeetingsBottomEdge.moveShortcut, movableFolder(in: context) != nil {
                runBarAction(id: "folder-move", in: root())
                return true
            }
            if let action = TranscriberActionPanelLogic.action(for: shortcut, in: root()) {
                run(action)
                return true
            }
            return false
        }
    }
}

// MARK: - 3b. SEARCH OBSERVATION HOSTS
/// Runs a part of the page body with the search object in hand, so only this part follows the
/// properties it reads and a letter leaves the page shell and the week strip still.
private struct FoldersObserved<Content: View>: View {
    let search: BrowserSearch
    let content: (BrowserSearch) -> Content

    var body: some View { content(search) }
}

/// The search field with its match total, the only control that reads the query.
private struct FoldersSearchFieldHost: View {
    let search: BrowserSearch
    let placeholder: String
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        let _ = search.query
        let text = Binding(get: { search.query }, set: { search.query = $0 })
        return TranscriberSearchField(placeholder, text: text,
                                      isFocused: isFocused, accessibilityIdentifier: "folders.search",
                                      chrome: .search,
                                      trailingText: TranscriberMatchCount.total(search.matchCounts.values))
    }
}

/// The key monitor of the page. Only its own body reads the query to tell whether the arrows
/// belong to the list or to the field.
private struct FoldersKeyScope<Content: View>: View {
    let search: BrowserSearch
    let panelOpen: Bool
    let panelResizeFocused: Bool
    let content: Content
    let onTypeSelect: (String) -> Bool
    let handler: (TranscriberListCommand, TranscriberKeyRouting.Focus) -> Bool

    var body: some View {
        content.transcriberKeyMonitor(
            isActive: true,
            editorShortcuts: [MeetingsBottomEdge.askShortcut],
            takesSideArrows: search.query.isEmpty && !panelOpen && !panelResizeFocused,
            onTypeSelect: onTypeSelect,
            handler: handler)
    }
}

/// Keeps the action bar and the page's meeting order in step with the search selection.
private struct FoldersChromeSync<Content: View>: View {
    let search: BrowserSearch
    let chrome: MeetingsListChrome
    let barContent: (BrowserSelection) -> MeetingsActionBarContent
    let content: Content

    var body: some View {
        return content
            .onChange(of: barContent(search.selectionState), initial: true) { _, value in
                if chrome.bar != value { chrome.bar = value }
            }
            .onChange(of: search.selectionState.meetingOrder, initial: true) { _, order in
                if chrome.meetingOrder != order { chrome.meetingOrder = order }
            }
    }
}

/// Puts the welcome in place of the tools and list while an empty library stands unscoped and
/// unsearched, and brings them back once words are typed.
private struct FoldersWelcomeHost<Welcome: View, Tools: View, List: View>: View {
    let search: BrowserSearch
    let baseShowsWelcome: Bool
    @ViewBuilder let welcome: () -> Welcome
    @ViewBuilder let tools: () -> Tools
    @ViewBuilder let list: () -> List

    var body: some View {
        if baseShowsWelcome,
           search.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            welcome()
        } else {
            tools()
            list()
        }
    }
}

// MARK: - 4. LIVE CLOCK
/// The clock of the live line under the week header. It reads its own one second
/// timeline, so only this text redraws while the recording runs and the page stands.
struct FoldersLiveClock: View {
    let recorded: MeetingRecordedTime?
    let start: Date
    let isPaused: Bool
    /// A pinned moment for a picture. Nil ticks on every second.
    var pinnedNow: Date? = nil

    var body: some View {
        if let pinnedNow {
            clockText(at: pinnedNow)
        } else {
            TimelineView(MeetingClockSchedule(every: 1, paused: isPaused, recorded: recorded)) { timeline in
                clockText(at: timeline.date)
            }
        }
    }

    @ViewBuilder
    private func clockText(at now: Date) -> some View {
        if let clock = TodayLiveClockLogic.clock(recorded: recorded, start: start,
                                                 now: now, isPaused: isPaused) {
            Text(clock)
                .font(TranscriberTheme.caption())
                .monospacedDigit()
                .foregroundStyle(TranscriberTheme.textRow)
        }
    }
}

// MARK: - 5. COMING FACT LINE
/// One labelled fact line of the coming panel: its glyph and its words whole, as the
/// Calendar panel writes its people and folder lines.
struct MeetingsComingFactLine: View {
    let symbol: TranscriberPhosphorName
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
            TranscriberIcon(symbol, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textTertiary)
                .accessibilityHidden(true)
            // Names are read, so they stand in the ink of text that is read.
            Text(text)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(text)
                .transcriberHelp(text)
            Spacer(minLength: 0)
        }
    }
}

// MARK: - 6. FILTER CHIP
/// A set filter with the cross that clears it.
struct MeetingsFilterChip: View {
    let title: String
    /// What kind of filter the word belongs to, such as a person or a period.
    var symbol: String? = nil
    let onClear: () -> Void

    var body: some View {
        Button(action: onClear) {
            // The chip stands between the search field and Filter, so it takes their height.
            TranscriberTagFace(label: title, symbol: symbol, size: .regular) {
                TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textLabel)
                    .accessibilityHidden(true)
            }
            .fixedSize()
        }
        .transcriberTriggerPress()
        .transcriberHelp(MeetingsCopy.Controls.removeFilter(title))
        .accessibilityLabel(MeetingsCopy.Controls.removeFilter(title))
    }
}
