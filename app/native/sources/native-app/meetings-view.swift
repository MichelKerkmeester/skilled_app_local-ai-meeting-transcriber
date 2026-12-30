// ───────────────────────────────────────────────────────────────
// MODULE: Meetings View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import SwiftUI
import TranscriberCore

extension PerformanceCounters.Name {
    /// The Meetings view body was described again.
    static let meetingsViewBodyRuns = PerformanceCounters.Name(rawValue: "meetingsViewBodyRuns")
}

/// The days a person picked, first and last both counted. The two are kept in order, so a later
/// first pick swaps them.
struct MeetingDateRange: Hashable {
    let first: Date
    let last: Date

    init(_ one: Date, _ other: Date, calendar: Calendar = .current) {
        let a = calendar.startOfDay(for: one), b = calendar.startOfDay(for: other)
        first = min(a, b)
        last = max(a, b)
    }

    /// "9 Oct", "6 to 16 Oct" or "28 Sep to 3 Oct", with the year where it is not this year's.
    func label(now: Date = Date(), calendar: Calendar = .current) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = Locale(identifier: "en_US_POSIX")
        let thisYear = calendar.component(.year, from: now)
        let showsYear = [first, last].contains { calendar.component(.year, from: $0) != thisYear }
        func text(_ date: Date, _ format: String) -> String {
            formatter.dateFormat = showsYear ? format + " yyyy" : format
            return formatter.string(from: date)
        }
        if first == last { return text(first, "d MMM") }
        if calendar.isDate(first, equalTo: last, toGranularity: .month) {
            formatter.dateFormat = "d"
            return formatter.string(from: first) + " to " + text(last, "d MMM")
        }
        return text(first, "d MMM") + " to " + text(last, "d MMM")
    }
}

enum MeetingBrowserFilter: Hashable {
    case all, last2Days, lastWeek, last2Weeks, lastMonth, last3Months
    case dates(MeetingDateRange)

    var label: String {
        switch self {
        case .all: return "All time"
        case .last2Days: return "Last 2 days"
        case .lastWeek: return "Last week"
        case .last2Weeks: return "Last 2 weeks"
        case .lastMonth: return "Last month"
        case .last3Months: return "Last 3 months"
        case .dates(let range): return range.label()
        }
    }
}

enum MeetingBrowserSort: Hashable {
    case newestFirst
    case oldestFirst

    var label: String {
        switch self {
        case .newestFirst: return "Newest first"
        case .oldestFirst: return "Oldest first"
        }
    }
}

struct MeetingBrowserPresentation {
    let meetings: [MeetingRecord]
    let meetingIDsWithFollowUps: Set<Int64>
}

struct MeetingDayGroup: Identifiable, Equatable {
    let id: Date
    let header: String
    let meetings: [MeetingRecord]

    // MeetingRecord carries no Equatable conformance, so the meeting ids are compared.
    // They are the part of the row list a redraw can meaningfully observe.
    static func == (lhs: MeetingDayGroup, rhs: MeetingDayGroup) -> Bool {
        lhs.id == rhs.id
            && lhs.header == rhs.header
            && lhs.meetings.map(\.id) == rhs.meetings.map(\.id)
    }
}

enum MeetingBrowserLogic {

    static func availableFilters(
        for meetings: [MeetingRecord],
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> [MeetingBrowserFilter] {
        filters(oldest: meetings.compactMap { parseDate($0.startTime) }.min(),
                now: now, calendar: calendar)
    }

    /// The date choices the full folders list offers, from its oldest meeting.
    static func availableFilters(
        for rows: [FolderMeetingRow],
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> [MeetingBrowserFilter] {
        filters(oldest: rows.compactMap { parseDate($0.startTime) }.min(),
                now: now, calendar: calendar)
    }

    private static func filters(
        oldest: Date?,
        now: Date,
        calendar: Calendar
    ) -> [MeetingBrowserFilter] {
        var filters: [MeetingBrowserFilter] = [.all]
        guard let oldest else { return filters }
        let daysSinceOldest = calendar.dateComponents([.day], from: oldest, to: now).day ?? 0

        if daysSinceOldest >= 1 { filters.append(.last2Days) }
        if daysSinceOldest >= 3 { filters.append(.lastWeek) }
        if daysSinceOldest >= 8 { filters.append(.last2Weeks) }
        if daysSinceOldest >= 15 { filters.append(.lastMonth) }
        if daysSinceOldest >= 31 { filters.append(.last3Months) }

        return filters
    }

    static func filteredMeetings(
        from meetings: [MeetingRecord],
        filter: MeetingBrowserFilter,
        sort: MeetingBrowserSort,
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> [MeetingRecord] {
        presentation(
            from: meetings,
            filter: filter,
            sort: sort,
            now: now,
            calendar: calendar
        ).meetings
    }

    static func presentation(
        from meetings: [MeetingRecord],
        filter: MeetingBrowserFilter,
        sort: MeetingBrowserSort,
        titleQuery: String = "",
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> MeetingBrowserPresentation {
        let threshold = threshold(for: filter, now: now, calendar: calendar)
        let before = upperBound(for: filter, calendar: calendar)
        let normalizedTitleQuery = titleQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        var meetingIDsWithFollowUps = Set<Int64>()
        var filtered: [MeetingRecord] = []

        for meeting in meetings {
            if let followUpToID = meeting.followUpToID {
                meetingIDsWithFollowUps.insert(followUpToID)
            }
            if isAfterThreshold(meeting, threshold: threshold, before: before),
               matchesTitleQuery(meeting, query: normalizedTitleQuery) {
                filtered.append(meeting)
            }
        }

        // Parse each start time once. Parsing inside the comparator costs
        // O(n log n) ISO8601 parses, which is seconds of CPU for a few hundred rows.
        let dated = filtered.map { ($0, parseDate($0.startTime) ?? Date.distantPast) }
        let sorted = dated.sorted { lhs, rhs in
            switch sort {
            case .newestFirst:
                return lhs.1 > rhs.1
            case .oldestFirst:
                return lhs.1 < rhs.1
            }
        }.map(\.0)

        return MeetingBrowserPresentation(
            meetings: sorted,
            meetingIDsWithFollowUps: meetingIDsWithFollowUps
        )
    }

    /// The ids of the meetings a filter, words and sort keep, without building the follow-up set.
    /// The match counts key on these ids and their order.
    static func matchingMeetingIDs(
        from meetings: [MeetingRecord],
        filter: MeetingBrowserFilter,
        sort: MeetingBrowserSort,
        titleQuery: String = "",
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> [Int64] {
        let threshold = threshold(for: filter, now: now, calendar: calendar)
        let before = upperBound(for: filter, calendar: calendar)
        let normalizedTitleQuery = titleQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        var filtered: [MeetingRecord] = []
        filtered.reserveCapacity(meetings.count)
        for meeting in meetings where
            isAfterThreshold(meeting, threshold: threshold, before: before)
                && matchesTitleQuery(meeting, query: normalizedTitleQuery) {
            filtered.append(meeting)
        }
        let dated = filtered.map { ($0, parseDate($0.startTime) ?? Date.distantPast) }
        return dated.sorted { lhs, rhs in
            switch sort {
            case .newestFirst:
                return lhs.1 > rhs.1
            case .oldestFirst:
                return lhs.1 < rhs.1
            }
        }.map(\.0.id)
    }

    /// The wait until an upcoming event starts, rounded up to the next minute so a
    /// running countdown never reads zero while the meeting is still ahead. Nil keeps
    /// the row quiet for events too far out to count down and for events already over.
    static func timeUntilLabel(start: Date, end: Date, now: Date) -> String? {
        if now >= end { return nil }
        if start <= now { return "now" }

        let minutes = Int((start.timeIntervalSince(now) / 60).rounded(.up))
        if minutes < 60 { return "in \(minutes) min" }
        if minutes > 720 { return nil }

        let hours = minutes / 60
        let remainder = minutes % 60
        return remainder == 0 ? "in \(hours) h" : "in \(hours) h \(remainder) min"
    }

    static func dayGroups(
        _ meetings: [MeetingRecord],
        now: Date,
        calendar: Calendar
    ) -> [MeetingDayGroup] {
        var groups: [MeetingDayGroup] = []
        var currentStart: Date?
        var currentMeetings: [MeetingRecord] = []

        func appendCurrentGroup() {
            guard let currentStart else { return }
            groups.append(MeetingDayGroup(
                id: currentStart,
                header: dayHeader(for: currentStart, now: now, calendar: calendar),
                meetings: currentMeetings
            ))
        }

        for meeting in meetings {
            // An unparseable start time still needs a home; distantPast comes after
            // every real day and keeps the input order the caller already chose.
            let date = parseDate(meeting.startTime) ?? Date.distantPast
            let start = calendar.startOfDay(for: date)
            if start != currentStart {
                appendCurrentGroup()
                currentStart = start
                currentMeetings = []
            }
            currentMeetings.append(meeting)
        }
        appendCurrentGroup()

        return groups
    }

    static func dayHeader(for day: Date, now: Date, calendar: Calendar) -> String {
        if let relative = relativeDay(for: day, now: now, calendar: calendar) { return relative }
        return day.formatted(.dateTime.weekday(.wide).day().month(.wide))
    }

    /// "Today" or "Yesterday" for a date on either day, else nil. The day headers and the rows
    /// that stand without one share it, so both say the same thing about the same day.
    static func relativeDay(for date: Date, now: Date, calendar: Calendar) -> String? {
        if calendar.isDate(date, inSameDayAs: now) { return "Today" }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now),
           calendar.isDate(date, inSameDayAs: yesterday) {
            return "Yesterday"
        }
        return nil
    }

    static func matchesTitleQuery(_ meeting: MeetingRecord, query: String) -> Bool {
        guard !query.isEmpty else { return true }
        return meeting.title.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) != nil
    }

    static func threshold(
        for filter: MeetingBrowserFilter,
        now: Date,
        calendar: Calendar
    ) -> Date? {
        switch filter {
        case .all:
            return nil
        case .last2Days:
            return calendar.date(byAdding: .day, value: -2, to: now)
        case .lastWeek:
            return calendar.date(byAdding: .day, value: -7, to: now)
        case .last2Weeks:
            return calendar.date(byAdding: .day, value: -14, to: now)
        case .lastMonth:
            return calendar.date(byAdding: .month, value: -1, to: now)
        case .last3Months:
            return calendar.date(byAdding: .month, value: -3, to: now)
        case .dates(let range):
            return range.first
        }
    }

    /// The first moment after the filter: the day after a picked range, none for a period that
    /// runs to now.
    static func upperBound(for filter: MeetingBrowserFilter, calendar: Calendar) -> Date? {
        guard case .dates(let range) = filter else { return nil }
        return calendar.date(byAdding: .day, value: 1, to: range.last)
    }

    static func isAfterThreshold(_ meeting: MeetingRecord, threshold: Date?, before: Date? = nil) -> Bool {
        holds(meeting.startTime, from: threshold, before: before)
    }

    /// Whether a stored start time lies in the bounds, where no bound keeps everything.
    static func holds(_ startTime: String, from: Date?, before: Date?) -> Bool {
        guard from != nil || before != nil else { return true }
        guard let date = parseDate(startTime) else { return false }
        return (from.map { date >= $0 } ?? true) && (before.map { date < $0 } ?? true)
    }

    // Start times repeat on every render of the list, the timeline and the filter
    // menu, and each uncached parse is an ICU call. Only strings with an explicit
    // UTC offset are cached: a local-time string means a different instant when the
    // system time zone changes. Failed parses are not cached.
    static let parsedDates = NSCache<NSString, NSDate>()
    static let localParserLock = NSLock()

    static func parseDate(_ raw: String) -> Date? {
        parseDate(raw, timeZone: .current)
    }

    static func parseDate(_ raw: String, timeZone: TimeZone) -> Date? {
        let key = raw as NSString
        if let cached = parsedDates.object(forKey: key) { return cached as Date }
        if let parsed = isoParsers.lazy.compactMap({ $0.date(from: raw) }).first {
            parsedDates.setObject(parsed as NSDate, forKey: key)
            return parsed
        }
        // Local timestamps follow the given zone; refresh and parse atomically
        // because background exports share these formatters with the meeting list.
        localParserLock.lock()
        defer { localParserLock.unlock() }
        for parser in localParsers {
            if parser.timeZone != timeZone { parser.timeZone = timeZone }
            if let parsed = parser.date(from: raw) { return parsed }
        }
        return nil
    }

    static func formatStartTime(
        _ raw: String,
        locale: Locale = .current,
        timeZone: TimeZone = .current
    ) -> String {
        guard let date = parseDate(raw) else {
            return formatStartTimeFallback(raw)
        }
        return startTimeFormatter(locale: locale, timeZone: timeZone).string(from: date)
    }

    // DateFormatter construction loads ICU symbol tables, which dominated list
    // rendering when every row built its own. One formatter per locale and zone.
    static let startTimeFormatterLock = NSLock()
    nonisolated(unsafe) private static var startTimeFormatters: [String: DateFormatter] = [:]

    // The 12/24-hour preference can change without changing the locale identifier,
    // so the identifier key alone would keep serving a stale clock format.
    static let localeChangeObserver: NSObjectProtocol = NotificationCenter.default.addObserver(
        forName: NSLocale.currentLocaleDidChangeNotification,
        object: nil,
        queue: nil
    ) { _ in
        startTimeFormatterLock.lock()
        startTimeFormatters.removeAll()
        startTimeFormatterLock.unlock()
    }

    static func startTimeFormatter(locale: Locale, timeZone: TimeZone) -> DateFormatter {
        _ = localeChangeObserver
        let key = "\(locale.identifier)|\(timeZone.identifier)"
        startTimeFormatterLock.lock()
        defer { startTimeFormatterLock.unlock() }
        if let cached = startTimeFormatters[key] { return cached }
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.timeZone = timeZone
        formatter.dateStyle = .medium
        formatter.timeStyle = .medium
        startTimeFormatters[key] = formatter
        return formatter
    }

    static func formatStartTimeFallback(_ raw: String) -> String {
        let clean = raw.replacingOccurrences(of: "T", with: " ")
        if clean.count > 16 {
            return String(clean.prefix(16))
        }
        return clean
    }

    static let isoParsers: [ISO8601DateFormatter] = {
        let iso1 = ISO8601DateFormatter()
        iso1.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let iso2 = ISO8601DateFormatter()
        iso2.formatOptions = [.withInternetDateTime]
        return [iso1, iso2]
    }()

    static let localParsers: [DateFormatter] = {
        let local1: DateFormatter = {
            let f = DateFormatter()
            f.locale = Locale(identifier: "en_US_POSIX")
            f.timeZone = .current
            f.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSS"
            return f
        }()
        let local2: DateFormatter = {
            let f = DateFormatter()
            f.locale = Locale(identifier: "en_US_POSIX")
            f.timeZone = .current
            f.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
            return f
        }()
        return [local1, local2]
    }()
}

struct MeetingsView: View {
    let appState: AppState
    let controller: TranscriberController
    /// The dashboard sidebar the Command-K panel offers to show or hide. Absent outside the
    /// dashboard, so a page drawn on its own lists no sidebar row.
    @Environment(DashboardSidebarPresentation.self) var dashboardSidebar: DashboardSidebarPresentation?
    /// Shared with the dashboard, which draws the bottom edge of the list.
    var chrome = MeetingsListChrome()
    /// The counter scope of this page, empty in the app and the home of a test's own page there.
    var counterScope = ""
    @Environment(\.meetingsTodayNow) var fixedNow
    @Environment(\.meetingsTodayFinishedExpanded) var finishedExpandedPreset
    @Environment(\.meetingsListRenderSelection) var renderSelection
    @Environment(\.meetingsListCollapsedSections) var collapsedPreset
    @Environment(\.meetingsListOpenPanel) var openPanelOnAppear
    @Environment(\.meetingsListOpenPanelQuery) var openPanelQuery
    @Environment(\.meetingsListOpenPanelPage) var openPanelPage
    @Environment(\.meetingsListPanelSteps) var panelSteps
    @Environment(\.meetingsListPickedDates) var pickedDatesPreset
    @Environment(\.meetingsFolderBrowserRender) var folderRenderState
    @Environment(\.meetingsWeekRender) var weekRenderState
    @Environment(\.transcriberPresetSearch) var presetSearch
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @State var importRequest: ImportRequest?
    @State var selectedFilter: MeetingBrowserFilter = .all
    @State var titleQuery = ""
    @State var selectedSort: MeetingBrowserSort = .newestFirst
    @FocusState var titleQueryFocused: Bool
    // Bumped when the system locale changes so cached start-time labels redraw.
    @State var localeChangeVersion = 0
    /// The selected stop of the Today band; nil while the browser below holds the selection.
    @State var todaySelection: MeetingsListItemID?
    /// The calendar event chosen in Timeline, kept apart from the meeting selection because an
    /// event is not a meeting row.
    @State private var timelineEventSelection: String?
    /// Whether the resize edge of the Today strip holds the keyboard, so the arrows stay with it.
    @State var todayResizeFocused = false
    /// The day whose finished group is open in the Today band. The local day keys the state,
    /// so a new day starts collapsed and a new launch or view starts collapsed again.
    @State var finishedExpandedDay: Date?
    /// The height the Today band asks for, which says whether the list fits under it.
    @State var todayBandHeight: CGFloat = 0
    /// Counts the keyboard moves, each of which brings its part of a page that scrolls as one in sight.
    @State var pageReveals = 0
    @State var panel = TranscriberActionPanelState()
    @State var toast: String?
    @State var toastGeneration = 0
    @State var renameTarget: MeetingRecord?
    @State var lastJoinActivation: TodayCardJoinActivation?
    @State var renameText = ""
    @State var deleteTarget: MeetingRecord?
    @State var newFolderTarget: MeetingRecord?
    @State var newFolderName = ""
    @State var personFilter: MeetingParticipantDraft?
    @State var folderEdit: TranscriberInlineEdit<Int64>?
    @FocusState var folderFocus: Int64?
    @State var folderToDelete: MeetingFolder?
    @AppStorage(MeetingsFolderBrowserMemory.storageKey) var folderBrowserStored = ""
    /// The folder browser's selection in the current place; nil follows the first item.
    @State var browserSelection: FolderBrowserItem?
    /// Selecting below takes the selection out of the Today band, so one stop is selected at a time.
    var folderSelection: FolderBrowserItem? {
        get { browserSelection }
        nonmutating set {
            browserSelection = newValue
            todaySelection = nil
            timelineEventSelection = nil
        }
    }
    /// Type-to-select: the letters typed in a row and when the last one arrived.
    @State var folderTypePrefix = ""
    @State var folderTypeLastAt = Date.distantPast
    @State var folderSummaries = FolderSummaryLogic.SummaryMemory()
    /// The filtered and grouped library of the place on screen, kept between redraws.
    @State var placeMemory = FolderBrowserLogic.PlaceMemory()
    /// The Today overview of the last pass, kept under everything it reads so a width step
    /// inside one minute does not loop every meeting again.
    @State var todayOverviews = TodayOverviewMemory()
    @State var folderPathFocused = false
    /// Counts the clicks on the path. The reading list takes it as its identity, so each click
    /// draws the list afresh from the top, also when the place and the selected row stay the same.
    @State var pathVisits = 0
    /// The folder sections folded away in this view; every section opens again with a new view.
    @State var collapsedSections: Set<String> = []
    /// The notes Desk and Cards have read, kept between redraws.
    @State var readingMemory = MeetingsReadingMemory()
    /// Counts the ticks, so rows and cards draw the new counts at once.
    @State var readingRevision = 0
    /// The Desk list and preview widths a pull stands at, in unzoomed points, until release.
    @State var meetingsPreviewWidthPreview: CGFloat? = nil

    /// The panel width the page follows: the pull's width while held, else a picture's held
    /// width, else the stored one. A picture reads no stored width, so it draws the standard a
    /// fresh page takes unless its render state holds an edge.
    var chosenMeetingsPreviewWidth: CGFloat? {
        meetingsPreviewWidthPreview ?? folderRenderState?.previewPaneWidth
            ?? (folderRenderState == nil
                ? TranscriberPanelWidthStore.live.storedWidth(panel: TranscriberPanelWidthID.meetingsPreview)
                : nil)
    }
    /// The search of the Folders page. Owned here with the browser across document visits, read
    /// in the search field and the results alone.
    @State var browserSearch = BrowserSearch()
    /// The words typed on the Folders page, apart from the search of the list of meetings.
    var foldersQuery: String {
        get { browserSearch.query }
        nonmutating set { browserSearch.query = newValue }
    }
    @FocusState var foldersQueryFocused: Bool
    /// The week the person picked on the strip, or nil while it stands on the week the
    /// opening rule chooses.
    @State var weekStartOverride: Date?
    /// Whether the week strip hides its days without meetings. They are hidden from the start, so
    /// the titles of the busy days get their width. The choice is remembered, and it changes no
    /// content of the page.
    @AppStorage("meetings.week.hideEmptyDays") var hideEmptyDays = true
    /// Whether the week strip hides the days before today in the week that holds it. Off
    /// from the start, so the whole week stands until the person asks. The choice is
    /// remembered, and it changes no content of the page.
    @AppStorage("meetings.week.hidePastDays") var hidePastDays = false
    /// The column widths of the list as a person pulled them, and the ones of a pull that still runs.
    @AppStorage("meetings.list.columnWidths") var meetingsColumnWidths = ""
    @State var meetingsColumnDraft: [FoldersColumn: CGFloat]?
    /// The folder panel facts already computed. Only the newest read stands.
    @State var folderStatsEntry: FolderStatsEntry?
    @State var folderStatsLoading: Set<String> = []
    /// The kept content of the Folders page, rebuilt only on a real change.
    @State var foldersContentBox = FoldersContentCacheBox()

    /// Everything the keyboard, the action panel and the action bar read from one render.
    var scopedMeetings: [MeetingRecord] {
        appState.meetingRows
    }

    var browserPresentation: MeetingBrowserPresentation {
        MeetingBrowserLogic.presentation(
            from: scopedMeetings,
            filter: selectedFilter,
            sort: selectedSort,
            titleQuery: titleQuery
        )
    }

    var currentDocumentMeeting: MeetingRecord? {
        guard case let .document(id) = appState.meetingsNavigationState else { return nil }
        if appState.selectedMeetingID == id, let selectedMeeting = appState.selectedMeeting {
            return selectedMeeting
        }
        return controller.meeting(id: id)
    }

    var body: some View {
        let _ = PerformanceCounters.count(.meetingsViewBodyRuns)
        return Group {
            if let meeting = currentDocumentMeeting {
                let onBack = {
                    if appState.meetingChatDocumentTarget != nil { controller.returnToMeetingChat() }
                    else if appState.pageVisits.back.last?.page == .folders { controller.stepPage(forward: false) }
                    else { controller.showMeetingsHome(folderID: appState.selectedFolderID) }
                }
                let pass = MeetingPagePass()
                GeometryReader { proxy in
                    MeetingPageSlot(pass: pass, size: proxy.size) { size in
                        MeetingDetailView(
                            meeting: meeting,
                            controller: controller,
                            appState: appState,
                            onBack: onBack,
                            backLabel: appState.meetingChatDocumentTarget != nil ? "Back to Chat" : "Back to Meetings",
                            chrome: chrome,
                            onFilterPerson: { person in
                                personFilter = person
                                controller.showMeetingsList()
                            },
                            onOpenPlace: openPathPlace,
                            initialPageSize: size
                        )
                    }
                    .equatable()
                    .environment(\.meetingPageHostSize, proxy.size)
                    .id(meeting.id)
                }
                // The meeting page edits notes the list may have read.
                .onAppear { readingMemory.forgetAll() }
            } else {
                browserView
                    .transcriberPageContainer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(TranscriberTheme.backgroundBase)
        .onChange(of: appState.folders) { _, folders in reconcileFolderStates(folders) }
        // Picked days open their first week, and clearing them returns the strip to its own.
        .onChange(of: selectedFilter) { old, filter in
            if case .dates(let range) = filter {
                weekStartOverride = MeetingsWeekLogic.weekStart(of: range.first)
            } else if case .dates = old {
                weekStartOverride = nil
            }
        }
        .sheet(item: $importRequest) { request in
            ImportMeetingsView(controller: controller, urls: request.urls)
        }
    }

    // MARK: - 1. BROWSER

    @ViewBuilder
    var browserView: some View {
        if chrome.showsPeople || appState.meetingsActivity.showsFeed {
            VStack(spacing: 0) {
                meetingStartNotices
                if chrome.showsPeople {
                    peopleView
                } else {
                    ActivityFeedView(appState: appState, controller: controller, chrome: chrome,
                                     search: $titleQuery, scopeChip: AnyView(scopeMenu(maximum: MeetingsSearchRowForm.maximumScope)))
                }
            }
        } else {
            foldersPage
        }
    }

    /// The People directory keeps the page layout, and the dashboard docks the composer under it.
    var peopleView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing24) {
                TranscriberSegmentedControl(
                    options: [false, true],
                    selection: Binding(get: { chrome.showsPeople }, set: { chrome.showsPeople = $0 }),
                    accessibilityLabel: "Meetings view",
                    title: { $0 ? "People" : "Meetings" }
                )
                .frame(maxWidth: .infinity, alignment: .center)
                MeetingPeopleDirectory(controller: controller)
            }
            .transcriberPage()
        }
    }


    /// What the match counts answer to: the query and the exact meetings it lists, so a changed
    /// filter or sort reads the counts again. An empty query clears the counts either way.
    /// Derived once per render so the key and the read name the same set, and the library is
    /// filtered and sorted once per letter, not once for the key and again for the read.
    struct MatchCountRequest {
        let query: String
        let key: String
        let ids: [String]
    }

    var matchCountRequest: MatchCountRequest { matchCountRequest(for: titleQuery) }

    /// The meetings the Folders page shows: the full folders list narrowed by
    /// the person filter and the date range, kept until one of its inputs moves.
    /// The scope narrowing stands apart, so the page facts keep the meetings of every folder.
    func foldersFilteredMeetings(now: Date) -> [FolderMeetingRow] {
        let personID = personFilter?.personID
        let input = FoldersFilterInput(
            folderBrowserMeetings: appState.folderBrowserMeetings,
            browserPeople: appState.browserPeople,
            personID: personID, filter: selectedFilter, nowMinute: now,
            timeZoneIdentifier: TimeZone.current.identifier)
        return foldersContentBox.filtered(for: input) {
            foldersFilteredMeetings(now: now, personID: personID, filter: selectedFilter)
        }
    }

    /// The full folders list narrowed by one person and one date range.
    func foldersFilteredMeetings(now: Date, personID: String?,
                                 filter: MeetingBrowserFilter) -> [FolderMeetingRow] {
        PerformanceCounters.count(.foldersFilterRuns)
        let filtered = FolderBrowserLogic.filtered(
            appState.folderBrowserMeetings, people: appState.browserPeople,
            personID: personID)
        let threshold = MeetingBrowserLogic.threshold(
            for: filter, now: now, calendar: .current)
        let before = MeetingBrowserLogic.upperBound(for: filter, calendar: .current)
        guard threshold != nil || before != nil else { return filtered }
        return filtered.filter { row in
            MeetingBrowserLogic.holds(row.startTime, from: threshold, before: before)
        }
    }

    /// The meetings of one scope: all of them, the unfiled ones, or the ones
    /// at and under the scoped folder.
    func foldersScopedMeetings(_ meetings: [FolderMeetingRow],
                               scope: FoldersScope) -> [FolderMeetingRow] {
        switch scope {
        case .all:
            return meetings
        case .unfiled:
            let inside = FolderPanelLogic.subtreeIDs(of: nil, in: appState.folders)
            let known = Set(appState.folders.map(\.id))
            return meetings.filter {
                inside.contains($0.folderID.flatMap { known.contains($0) ? $0 : nil })
            }
        case .folder(let scopeID):
            let inside = FolderPanelLogic.subtreeIDs(of: scopeID, in: appState.folders)
            let known = Set(appState.folders.map(\.id))
            return meetings.filter {
                inside.contains($0.folderID.flatMap { known.contains($0) ? $0 : nil })
            }
        }
    }

    func matchCountRequest(for words: String) -> MatchCountRequest {
        let query = words.trimmingCharacters(in: .whitespacesAndNewlines)
        let scope = appState.foldersPage.scope
        let person = personFilter?.personID ?? "-"
        guard !query.isEmpty else {
            let key = "|\(selectedFilter)|\(person)|\(scope)|"
            return MatchCountRequest(query: query, key: key, ids: [])
        }
        let now = fixedNow ?? TodayOverviewMemory.minuteStart(Date())
        let meetings = foldersScopedMeetings(
            foldersFilteredMeetings(now: now), scope: scope)
        let ids = meetings
            .filter {
                $0.title.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) != nil
            }
            .prefix(GlobalSearchIndex.maximumSummaryCount)
            .map { "meeting:\($0.id)" }
        let key = ([query, String(describing: selectedFilter), person,
                    String(describing: scope)] + ids)
            .joined(separator: "|")
        return MatchCountRequest(query: query, key: key, ids: ids)
    }

    /// The scope chip: the whole library or a folder, a source, an activity feed, or People.
    /// A name longer than `maximum`, in unzoomed points, is cut. The search row passes none, so
    /// its name stands whole, or `short` where the chips have to make room.
    func scopeMenu(maximum: CGFloat? = nil, short: Bool = false,
                           sections: [TranscriberActionSection]? = nil,
                           location: MeetingsFolderLocation? = nil) -> some View {
        let resolvedLocation = location ?? effectiveFolderLocation
        let showsMeetings = !appState.meetingsActivity.showsFeed
        let title = showsMeetings
            ? folderLocationTitle(resolvedLocation)
            : appState.meetingsActivity.label
        let isWholeLibrary = showsMeetings
            && (resolvedLocation == .all || resolvedLocation == .library)
        let shortTitle = MeetingsSearchRowForm.shortScope(title, isWholeLibrary: isWholeLibrary)
        return TranscriberMenuTrigger(itemID: "meetings.scope", title: "Meetings scope",
                                 sections: sections ?? scopeSections(showsMeetings: showsMeetings,
                                                                     location: resolvedLocation),
                                 keepsSectionTitles: true,
                                 help: short ? "\(title): choose which meetings or activity to show"
                                     : "Choose which meetings or activity to show",
                                 variant: .list) {
            Group {
                if let maximum {
                    MeetingsCappedLabel(maximum: rem(maximum)) { TranscriberScopeChipLabel(title: title) }
                } else if !short {
                    TranscriberScopeChipLabel(title: title)
                } else if let shortTitle {
                    TranscriberScopeChipLabel(title: shortTitle)
                } else {
                    TranscriberIcon(.folderSimple, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.textTertiary)
                }
            }
            .transcriberScopeChip()
        }
        .accessibilityLabel("Meetings scope")
        .accessibilityValue(title)
    }

    /// The scope chip's sections: All meetings, Unfiled and the folders, Activity, Sources when
    /// shown, then People.
    func scopeSections(showsMeetings: Bool, location: MeetingsFolderLocation) -> [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = []
        var meetingRows: [TranscriberAction] = [
            TranscriberAction(id: "scope-all", title: "All meetings", symbol: "calendar",
                         mark: (showsMeetings && location == .all) ? .on : .off) {
                foldersQuery = ""
                personFilter = nil
                appState.meetingsActivity = .meetings
                controller.showMeetingsHome(folderID: nil)
            },
        ]
        meetingRows.append(TranscriberAction(id: "scope-unfiled", title: "Unfiled", symbol: "tray",
                                        mark: showsMeetings && location == .unfiled ? .on : .off) {
            appState.meetingsActivity = .meetings
            folderNavigate(to: .unfiled)
        })
        let paths = MeetingsListLogic.folderPaths(folders: appState.folders)
        for folder in appState.folders {
            // The path only tells two folders of one name apart.
            let isShared = appState.folders.contains { $0.id != folder.id && $0.name == folder.name }
            let title = isShared ? paths[folder.id] ?? folder.name : folder.name
            let chosen = showsMeetings && appState.selectedFolderID == folder.id
            meetingRows.append(TranscriberAction(id: "scope-folder-\(folder.id)", title: title, symbol: "folder",
                                            mark: chosen ? .on : .off) {
                foldersQuery = ""
                appState.meetingsActivity = .meetings
                controller.showMeetingsHome(folderID: folder.id)
            })
        }
        sections.append(TranscriberActionSection(id: "meetings-scope", actions: meetingRows, kind: .radio))
        sections.append(TranscriberActionSection(id: "activity-scope", title: "Activity",
                                            actions: MeetingsActivityScope.activities.map { activity in
            TranscriberAction(id: "activity-\(activity.rawValue)", title: activity.label, symbol: activity.symbol,
                         mark: appState.meetingsActivity == activity ? .on : .off) {
                appState.meetingsActivity = activity
            }
        }, kind: .radio))
        if appState.showsDeviceOriginFilter {
            sections.append(TranscriberActionSection(id: "sources-scope", title: "Sources",
                                                actions: RecordOriginFilter.allCases.map { origin in
                let chosen = MeetingsListLogic.marksSource(origin, current: appState.meetingOriginFilter,
                                                           showsMeetings: showsMeetings)
                return TranscriberAction(id: "source-\(origin.rawValue)",
                                    title: origin == .all ? "All sources" : origin.label,
                                    symbol: "iphone.and.arrow.forward", mark: chosen ? .on : .off) {
                    appState.meetingsActivity = .meetings
                    controller.filterMeetings(origin: origin)
                }
            }, kind: .radio))
        }
        sections.append(TranscriberActionSection(id: "people-scope", actions: [
            TranscriberAction(id: "scope-people", title: "People", symbol: "users") {
                chrome.showsPeople = true
            },
        ]))
        return sections
    }

    // MARK: - CAPTURE MODE

    /// The live switch as the controller publishes it: the mode it reads back, a switch in flight
    /// and a refusal notice.
    var liveCaptureMode: TodayCardCaptureMode? {
        let state = appState.meetingCaptureModeSwitch
        guard let mode = state.displayed(active: appState.activeMeetingCaptureMode) else { return nil }
        return TodayCardCaptureMode(mode: mode, isSwitching: state.isSwitching, notice: state.notice)
    }

    func eventCaptureMode(_ event: UnifiedCalendarEvent) -> MeetingCaptureMode {
        MeetingCaptureModeControl.eventMode(
            choices: appState.eventCaptureModes,
            eventID: MeetingCaptureModeControl.choiceKey(for: event),
            hasMeetingLink: event.meetingURL != nil,
            fallback: appState.config.meetingCaptureModeDefault
        )
    }

    func setCaptureMode(_ mode: MeetingCaptureMode, for event: UnifiedCalendarEvent) {
        controller.setCaptureMode(mode, forEventID: MeetingCaptureModeControl.choiceKey(for: event))
        showToast("\(event.title) records \(mode.label)")
    }

    func todayMenuSections(_ card: TodayCard) -> [TranscriberActionSection] {
        if case .meeting(let id) = card.id,
           let meeting = scopedMeetings.first(where: { $0.id == id }) {
            return meetingSections(meeting, title: card.title)
        }
        if let event = card.event {
            var sections = eventSections(event)
            if !sections.isEmpty {
                sections[0] = TranscriberActionSection(id: sections[0].id, title: card.title, actions: sections[0].actions)
            }
            return sections
        }
        return []
    }

    func startModelControl(_ size: MeetingModelControl.Size) -> MeetingStartModelControl {
        MeetingStartModelControl(next: controller.meetingModelMenu(for: .nextMeeting),
                                 standard: controller.defaultMeetingModelMenu, size: size)
    }

    var isRecordingBusy: Bool {
        appState.isMeetingRecording || appState.isMeetingStarting
    }

    func eventPrimary(_ event: UnifiedCalendarEvent) -> TodayEventPrimary {
        TodayEventPrimary.resolve(hasMeetingURL: event.meetingURL != nil,
                                  joinDefault: appState.config.meetingJoinDefaultAction,
                                  isRecordingBusy: isRecordingBusy)
    }

    /// The meeting the rows, the preview and the menu take for the recording session, also in the
    /// moment before a start has published its id.
    var sessionMeetingID: Int64? {
        MeetingsRecordingOwnership.sessionMeetingID(
            published: appState.activeMeetingCaptureID, isStarting: appState.isMeetingStarting,
            isImporting: appState.activeAudioImportCount > 0, meetings: appState.meetingRows,
            now: fixedNow ?? Date())
    }

    /// The glyph of a meeting a preview or a table lists by name, in step with its row.
    func meetingGlyph(_ id: Int64) -> TranscriberListIcon {
        guard let meeting = appState.meetingRows.first(where: { $0.id == id }) ?? controller.meetingToDraw(id: id) else {
            return .symbol("waveform")
        }
        return MeetingsListLogic.namedGlyph(
            for: meeting,
            recordingIsLive: MeetingsRecordingOwnership.isLive(meeting, liveMeetingID: sessionMeetingID),
            isStarting: appState.isMeetingStarting, isPaused: appState.isMeetingRecordingPaused)
    }

    func ownsRecording(_ meeting: MeetingRecord) -> Bool {
        MeetingsRecordingOwnership.ownsRecording(meeting: meeting, recordingID: appState.recordingMeetingID)
    }

    func meetingSections(_ meeting: MeetingRecord, title: String? = nil) -> [TranscriberActionSection] {
        let isLive = ownsRecording(meeting)
        let canDiscardProcessing = meeting.status == .processing
            && appState.discardableStopMeetingIDs.contains(meeting.id)
        let layout = MeetingsMeetingActionLayout.sections(isLive: isLive, hasCaptureMode: isLive && liveCaptureMode != nil,
                                                          canDiscardProcessing: canDiscardProcessing,
                                                          canHideWindow: isLive)
        let actions = meetingActions(meeting)
        var sections = layout.map { section in
            TranscriberActionSection(id: section.id,
                                title: section.id == "meeting" ? (title ?? meeting.title)
                                    : MeetingsMeetingActionLayout.title(of: section.id),
                                actions: section.actionIDs.compactMap { actions[$0] })
        }
        if MeetingsRecordingOwnership.isInterrupted(meeting: meeting, liveMeetingID: sessionMeetingID),
           let state = MeetingsStateLabel.of(meeting, liveMeetingID: sessionMeetingID) {
            var rows = [TranscriberAction(id: "interrupted", title: state.text, symbol: state.symbol, isEnabled: false,
                                          subtitle: "This recording stopped before it was finished.",
                                          stateTone: state.tone)]
            if let active = recordingMeeting {
                rows.append(TranscriberAction(id: "recording-open-owner", title: "Open \(active.title)",
                                              symbol: "arrow.up.right.square", subtitle: "This meeting is recording now. Open it to pause or stop.") {
                    controller.showMeetingDocument(id: active.id)
                })
            }
            sections.insert(TranscriberActionSection(id: "recording-interrupted", actions: rows), at: min(1, sections.count))
        }
        return sections
    }

    /// The meeting that really records, whichever row or card is marked.
    var recordingMeeting: MeetingRecord? {
        appState.recordingMeetingID.flatMap { id in
            appState.meetingRows.first { $0.id == id } ?? controller.meeting(id: id)
        }
    }

    func meetingActions(_ meeting: MeetingRecord) -> [String: TranscriberAction] {
        let isLive = ownsRecording(meeting)
        var actions: [TranscriberAction] = [
            TranscriberAction(id: "open", title: isLive ? "Open notes" : "Open meeting", symbol: "arrow.up.right.square",
                         shortcut: .returnKey) { controller.showMeetingDocument(id: meeting.id) },
            TranscriberAction(id: "copy-summary", title: MeetingsPreviewCopy.title(for: meeting), symbol: "doc.on.doc",
                         shortcut: MeetingsBottomEdge.copySummaryShortcut,
                         isEnabled: MeetingsPreviewCopy.hasText(meeting)) { _ = copySummary(meeting) },
        ]
        // Without a summary section the copy above already takes the notes.
        if MeetingsPreviewCopy.hasSummary(meeting) {
            actions.append(TranscriberAction(id: "copy-notes", title: "Copy notes", symbol: "doc.on.clipboard") {
                copyNotes(meeting)
            })
        }
        if isLive {
            let paused = appState.isMeetingRecordingPaused
            actions.append(TranscriberAction(id: "stop", title: "Stop recording", symbol: "stop.fill",
                                        shortcut: MeetingsBottomEdge.stopShortcut, isEnabled: appState.isMeetingRecording,
                                        shortcutIsMenuOwned: true) { controller.requestStopMeetingRecording() })
            actions.append(TranscriberAction(id: "pause", title: paused ? "Resume recording" : "Pause recording",
                                        symbol: paused ? "play.fill" : "pause.fill",
                                        isEnabled: appState.isMeetingRecording) { controller.toggleMeetingRecordingPause() })
            let hidden = appState.isMeetingWindowHidden
            actions.append(TranscriberAction(id: "recording-window",
                                        title: hidden ? LiveTranscriptCopy.Recorder.showWindow : LiveTranscriptCopy.Recorder.hideWindow,
                                        symbol: hidden ? "eye" : "eye.slash",
                                        isEnabled: appState.isMeetingRecording) { controller.toggleMeetingWindowHidden() })
            if let live = liveCaptureMode {
                actions.append(TranscriberAction(id: "capture-mode", title: MeetingCaptureModeControl.switchTitle(from: live.mode),
                                            symbol: MeetingCaptureModeControl.symbol(for: live.mode.toggled),
                                            shortcut: MeetingsBottomEdge.captureModeShortcut,
                                            isEnabled: appState.isMeetingRecording && !live.isSwitching) {
                    controller.setActiveMeetingCaptureMode(live.mode.toggled)
                })
            }
            actions.append(TranscriberAction(id: "discard", title: MeetingDiscardCopy.panelTitle, symbol: MeetingDiscardCopy.symbol,
                                        shortcut: MeetingsBottomEdge.discardShortcut, role: .destructive,
                                        isEnabled: appState.isMeetingRecording,
                                        shortcutIsMenuOwned: true) { controller.discardMeetingWithConfirmation() })
        }
        if meeting.status == .processing {
            actions.append(TranscriberAction(id: "discard-processing", title: MeetingDiscardCopy.processingPanelTitle,
                                        symbol: MeetingDiscardCopy.symbol, shortcut: MeetingsBottomEdge.discardShortcut,
                                        role: .destructive, shortcutIsMenuOwned: true) {
                controller.discardProcessingMeetingWithConfirmation(id: meeting.id)
            })
        }
        actions.append(TranscriberAction(id: "rename", title: "Rename…", symbol: "pencil",
                                    shortcut: MeetingsBottomEdge.renameShortcut) {
            renameText = meeting.title
            renameTarget = meeting
        })
        actions.append(TranscriberAction(id: "move", title: "Move to folder", symbol: "folder",
                                    shortcut: MeetingsBottomEdge.moveShortcut,
                                    children: folderSections(selected: meeting.folderID) { folderID, _ in
            controller.moveMeeting(id: meeting.id, toFolder: folderID)
        } onCreate: {
            newFolderName = ""
            newFolderTarget = meeting
        }))
        actions.append(TranscriberAction(id: "edit-people", title: "Edit people…", symbol: "person.2",
                                    shortcut: MeetingDetailShortcuts.people) {
            chrome.peopleRequest = meeting.id
            controller.showMeetingDocument(id: meeting.id)
        })
        actions.append(controller.sharingMenuAction(meetingID: meeting.id, marked: meeting.doNotShare))
        let canDelete = controller.canDeleteMeeting(meeting)
        var delete = TranscriberAction(id: "delete", title: "Delete meeting…", symbol: "trash",
                                       shortcut: MeetingsBottomEdge.deleteShortcut, role: .destructive,
                                       isEnabled: canDelete) { deleteTarget = meeting }
        if !canDelete {
            delete.subtitle = isLive ? "Recording"
                : MeetingsRecordingOwnership.isInterrupted(meeting: meeting, liveMeetingID: sessionMeetingID)
                ? "Recording not finished" : "Still processing"
        }
        actions.append(delete)
        return Dictionary(uniqueKeysWithValues: actions.map { ($0.id, $0) })
    }

    /// Puts the meeting's summary on the pasteboard and names what was copied in the action bar.
    /// Answers whether the pasteboard took it.
    func copySummary(_ meeting: MeetingRecord) -> Bool {
        let copy = MeetingsPreviewCopy.copy(for: meeting)
        guard !copy.text.isEmpty else { return false }
        var copied = false
        controller.copyGate(meetingIDs: [meeting.id]).run {
            NSPasteboard.general.clearContents()
            guard NSPasteboard.general.setString(copy.text, forType: .string) else { return }
            showToast(copy.toast)
            copied = true
        }
        return copied
    }

    func copyNotes(_ meeting: MeetingRecord) {
        controller.copyGate(meetingIDs: [meeting.id], copying: "notes").run {
            controller.copyToClipboard(NotesColorMarkup.removing(from: MeetingDetailView.notesCopyContent(
                for: meeting, speakerNames: controller.speakerDisplayNames(meetingID: meeting.id))))
            showToast("Copied the notes")
        }
    }

    /// A calendar event's actions in sections: the join rows and capture mode under the event
    /// title, Add to meetings and Add to folder, then Hide from Today apart.
    func eventSections(_ event: UnifiedCalendarEvent) -> [TranscriberActionSection] {
        var joinActions: [TranscriberAction] = []
        let primary = eventPrimary(event)
        if let meetingURL = event.meetingURL {
            if case .join(let armed) = primary {
                joinActions.append(TranscriberAction(id: "join-armed", title: armed.buttonLabel, symbol: armed.symbolName,
                                                shortcut: .returnKey) { performJoinAction(armed, for: event, meetingURL: meetingURL) })
            }
            let alternatives = TodayEventPrimary.alternatives(hasMeetingURL: true,
                                                              joinDefault: appState.config.meetingJoinDefaultAction,
                                                              isRecordingBusy: isRecordingBusy)
            for alternative in alternatives {
                joinActions.append(TranscriberAction(id: "join-\(alternative.buttonLabel)", title: alternative.buttonLabel,
                                                symbol: alternative.symbolName) {
                    performJoinAction(alternative, for: event, meetingURL: meetingURL)
                })
            }
        }
        let mode = eventCaptureMode(event)
        joinActions.append(TranscriberAction(id: "capture-mode", title: MeetingCaptureModeControl.switchTitle(from: mode),
                                        symbol: MeetingCaptureModeControl.symbol(for: mode.toggled),
                                        shortcut: MeetingsBottomEdge.captureModeShortcut) {
            setCaptureMode(mode.toggled, for: event)
        })
        let models = controller.meetingModelMenu(for: .event(event))
        joinActions.append(TranscriberAction(id: "models", title: "Transcription models", symbol: "waveform",
                                        children: models.sections, valueText: models.final.label))
        var addActions: [TranscriberAction] = [
            TranscriberAction(id: "add", title: "Add to meetings", symbol: "plus.square",
                         shortcut: primary == .addToMeetings ? .returnKey : nil) {
                controller.createMeetingFromCalendarEvent(event, folderID: nil)
                showToast("Added \(event.title)")
            },
        ]
        if !appState.folders.isEmpty {
            addActions.append(TranscriberAction(id: "add-folder", title: "Add to folder", symbol: "folder.badge.plus",
                                           shortcut: MeetingsBottomEdge.moveShortcut,
                                           children: folderSections(selected: nil, includesUnfiled: false) { folderID, name in
                controller.createMeetingFromCalendarEvent(event, folderID: folderID)
                showToast("Added to \(name)")
            }))
        }
        let hideActions = [
            TranscriberAction(id: "hide", title: "Hide from Today", symbol: "eye.slash") {
                TranscriberMotion.perform(TranscriberMotion.reveal) { controller.hideCalendarEvent(event) }
            },
        ]
        return [
            TranscriberActionSection(id: "event", title: event.title, actions: joinActions),
            TranscriberActionSection(id: "event-add", actions: addActions),
            TranscriberActionSection(id: "event-hide", actions: hideActions),
        ]
    }

    func screenActions() -> [TranscriberAction] {
        let busy = appState.isMeetingRecording || appState.isMeetingStarting
        var actions = [
            TranscriberAction(id: "new", title: TranscriberCreationActions.newMeetingTitle, symbol: "person.wave.2",
                         shortcut: MeetingsBottomEdge.newMeetingShortcut, isEnabled: !busy) {
                controller.startQuickNoteMeeting(folderID: appState.selectedFolderID)
            },
            MeetingsActivityActions.ask(scope: .meetings) { controller.showMeetingChatWindow() },
            TranscriberAction(id: "import-audio", title: "Import audio file…", symbol: "square.and.arrow.down",
                         isEnabled: !busy) { controller.importAudioFile(folderID: appState.selectedFolderID) },
            TranscriberAction(id: "import-meetings", title: MeetingsCopy.ImportCopy.actionTitle,
                         symbol: "tray.and.arrow.down", isEnabled: !busy,
                         searchTerms: MeetingsCopy.ImportCopy.actionSearchTerms) {
                NewFeatureDiscovery.shared.markUsed(.granolaImport)
                importRequest = ImportRequest()
            },
            TranscriberAction(id: "templates", title: "Meeting templates…", symbol: "square.and.pencil") {
                controller.showMeetingTemplatesManager()
            },
            TranscriberAction(id: "next-models", title: "Transcription models", symbol: "waveform",
                              children: controller.meetingModelMenu(for: .nextMeeting).sections),
            TranscriberAction(id: "calendar", title: "Calendar", symbol: "calendar",
                              shortcut: SidebarShortcuts.calendar) {
                openCalendarPage()
            },
            MeetingsActivityActions.showActivity(current: .meetings) { appState.meetingsActivity = $0 },
            TranscriberAction(id: "people", title: "Show people", symbol: "person.2") { chrome.showsPeople = true },
            MeetingsActivityActions.openInsights { controller.openInsights(section: .meetings) },
            DashboardICloudSyncAction.make(appState: appState, controller: controller),
        ]
        if emptyStateHasFilters {
            actions.append(TranscriberAction(id: "clear", title: "Clear filters", symbol: "xmark.circle") { clearMeetingFilters() })
        }
        return actions
    }

    /// The folder page of a move: the shared folder list, Unfiled, the folder paths and New folder….
    func folderSections(
        selected: Int64?,
        includesUnfiled: Bool = true,
        onPick: @escaping (Int64?, String) -> Void,
        onCreate: (() -> Void)? = nil
    ) -> [TranscriberActionSection] {
        TranscriberFolderSections.sections(idPrefix: "meeting-folder", folders: appState.folders, selected: selected,
                                      includesUnfiled: includesUnfiled, omittingCurrent: true, onPick: onPick, onNewFolder: onCreate)
    }

    // MARK: - 5. ACTION PANEL AND BAR

    func run(_ action: TranscriberAction) {
        guard let action = panel.run(action) else { return }
        action.perform()
        // The search field takes the caret back, unless the action opened a field of its own. A
        // folder name saves as soon as it loses the keyboard.
        if folderEdit == nil && !chrome.chatPanelOpen {
            titleQueryFocused = true
            foldersQueryFocused = true
        }
    }

    /// The bar's Move opens the folder page afresh. The bar stays clickable over an open panel, so
    /// a second press would otherwise stack another copy of the page.
    func runBarMove(in sections: [TranscriberActionSection]) {
        guard let action = TranscriberActionPanelLogic.action(for: MeetingsBottomEdge.moveShortcut, in: sections) else { return }
        panel.close()
        run(action)
    }

    /// The bar's Move of a chosen folder opens its destinations page afresh, as the bar's Move
    /// of a meeting does. The bar stays clickable over an open panel, so a second press would
    /// otherwise stack another copy of the page.
    func runBarAction(id: String, in sections: [TranscriberActionSection]) {
        guard let action = TranscriberActionPanelLogic.action(id: id, in: sections) else { return }
        panel.close()
        run(action)
    }

    func toggleActionPanel() {
        if panel.isOpen { closeActionPanel() } else { openActionPanel() }
    }

    func openActionPanel() {
        chrome.chatPanelOpen = false
        panel.open()
        if let openPanelQuery { panel.query = openPanelQuery }
    }

    func openExportPage(_ meeting: MeetingRecord) {
        openActionPanel()
        panel.openPage(title: "Export", sections: exportSections(meeting))
    }

    func closeActionPanel() {
        panel.close()
        titleQueryFocused = true
        foldersQueryFocused = true
    }

    /// Opens the panel a picture asks for, on every width and layout the page draws.
    func openPresetPanel() {
        if let pickedDatesPreset { selectedFilter = .dates(pickedDatesPreset) }
        switch openPanelOnAppear {
        case .actions: openActionPanel()
        case .chat: if !chrome.chatPanelOpen { toggleChatPanel() }
        case .none: break
        }
    }

    func toggleChatPanel() {
        panel.close()
        chrome.toggleChatPanel()
        // The composer takes the caret as it opens; the search field takes it back on close.
        titleQueryFocused = !chrome.chatPanelOpen
    }

    func showToast(_ text: String) {
        toast = text
        toastGeneration &+= 1
        let generation = toastGeneration
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            if toastGeneration == generation { toast = nil }
        }
    }

    // MARK: - 6. KEYBOARD

    /// What every layout of the page asks first: an open item menu keeps its own keys, then the
    /// folder name being typed and the Actions panel take theirs. Nil when none of them is up.
    /// The root comes as a closure built on demand, because a key most often reads none of it.
    func handleOpenSurfaceKey(_ command: TranscriberListCommand, root: () -> [TranscriberActionSection]) -> Bool? {
        if TranscriberContextMenuCoordinator.isAnyOpen { return false }
        if let edit = folderEdit {
            if command == .escape {
                if edit.escape == .revert { folderEdit = edit.reverted() } else { folderEdit = nil }
                return true
            }
            if command == .activate { commitFolder(); return true }
            return false
        }
        return panel.isOpen ? handlePanelKey(command, root: root) : nil
    }

    /// Escape on a page with nothing open over it: the Ask panel closes, then the search clears.
    func handlePageEscape() -> Bool {
        if chrome.chatPanelOpen { chrome.chatPanelOpen = false; titleQueryFocused = true; return true }
        if !titleQuery.isEmpty { titleQuery = ""; return true }
        return false
    }

    func handlePanelKey(_ command: TranscriberListCommand, root: () -> [TranscriberActionSection]) -> Bool {
        guard panel.keeps(command) else { return false }
        switch command {
        case .moveUp, .moveDown:
            panel.move(by: command == .moveUp ? -1 : 1, root: root())
            return true
        case .activate:
            let root = root()
            let current = panel.selectedID(root: root)
            if let action = TranscriberActionPanelLogic.flattened(panel.visibleSections(root: root)).first(where: { $0.id == current }) {
                run(action)
            }
            return true
        case .escape:
            panel.back()
            if !panel.isOpen { titleQueryFocused = true }
            return true
        case .itemMenu:
            return false
        case .shortcut(let shortcut):
            if shortcut == MeetingsBottomEdge.actionsShortcut { closeActionPanel(); return true }
            if shortcut == MeetingsBottomEdge.askShortcut { controller.showMeetingChatWindow(); return true }
            guard let action = TranscriberActionPanelLogic.action(for: shortcut, in: panel.currentSections(root: root())) else { return false }
            run(action)
            return true
        }
    }

    // MARK: - 7. JOIN

    func performJoinAction(
        _ action: MeetingJoinDefaultAction,
        for event: UnifiedCalendarEvent,
        meetingURL: URL
    ) {
        let now = Date()
        guard TodayCardActionLogic.allowsJoinActivation(
            lastJoinActivation,
            eventID: event.id,
            now: now,
            interval: NSEvent.doubleClickInterval
        ) else { return }
        lastJoinActivation = TodayCardJoinActivation(eventID: event.id, at: now)
        // Both transcribe actions must carry calendar occurrence identity: it is
        // what keeps the calendar title (MeetingSession.calendarTitleCandidate)
        // and what createMeetingFromCalendarEvent dedupes against. Without it
        // the same event can end up as two meetings.
        switch action {
        case .joinAndRecord:
            controller.joinAndRecord(
                title: event.title,
                meetingURL: meetingURL,
                endDate: event.endDate,
                calendarOccurrence: event.resolvedCalendarOccurrence
            )
        case .joinOnly:
            // A link opened hours before its meeting is not that meeting's call yet.
            controller.joinOnly(meetingURL: meetingURL,
                                endDate: CalendarMeetings.callEnd(of: event, at: now, lead: DoneMeeting.earlyJoin),
                                calendarOccurrence: event.resolvedCalendarOccurrence)
        case .recordOnly:
            controller.recordOnly(
                title: event.title,
                meetingURL: meetingURL,
                endDate: event.endDate,
                calendarOccurrence: event.resolvedCalendarOccurrence
            )
        }
    }

    // MARK: - 8. EMPTY STATE

    var availableFilters: [MeetingBrowserFilter] {
        MeetingBrowserLogic.availableFilters(for: appState.folderBrowserMeetings)
    }

    /// The place the folders page shows, all folders or the one it is scoped to.
    private var scopeLocation: MeetingsFolderLocation {
        switch appState.foldersPage.scope {
        case .all: return .all
        case .unfiled: return .unfiled
        case .folder(let id): return .folder(id)
        }
    }

    var emptyCause: MeetingsEmptyCause {
        MeetingsEmptyCause.resolve(query: foldersQuery, location: scopeLocation,
                                   scope: folderLocationTitle(scopeLocation), hasFilters: hasListFilters,
                                   onlySource: selectedFilter == .all && personFilter == nil ? appState.meetingOriginFilter : nil,
                                   libraryIsEmpty: appState.totalMeetingCount == 0)
    }

    /// `showsModelControl` is false where the page already shows the default model above the block.
    func emptyState(showsModelControl: Bool) -> some View {
        let cause = emptyCause
        return TranscriberEmptyState(symbol: cause.symbol, title: cause.title,
                                     detail: cause.detail(in: folderLocationTitle(scopeLocation))) {
            emptyStateActions(cause, showsModelControl: showsModelControl)
        }
        .padding(.horizontal, TranscriberTheme.spacing16)
    }

    /// An empty library spans the unused panes with the one empty state of the page: Start meeting
    /// with its Command-N key cap and Import audio, with no competing Nothing selected pane.
    func libraryEmptyState(showsModelControl: Bool) -> some View {
        emptyState(showsModelControl: showsModelControl).transcriberEmptyPlacement()
    }

    // Filters that hide every meeting make the empty state an undo, not a dead end.
    var emptyStateHasFilters: Bool {
        !titleQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || hasListFilters
    }

    /// The source, the date range and the person, without the typed words.
    var hasListFilters: Bool {
        appState.meetingOriginFilter != .all || selectedFilter != .all || personFilter != nil
    }

    @ViewBuilder
    func emptyStateActions(_ cause: MeetingsEmptyCause, showsModelControl: Bool) -> some View {
        if cause.actions == [.create] {
            VStack(spacing: TranscriberTheme.spacing12) {
                TranscriberCreationActions(
                    isNewMeetingDisabled: isRecordingBusy,
                    onNewMeeting: { controller.startQuickNoteMeeting(folderID: appState.selectedFolderID) },
                    onImportAudio: { controller.importAudioFile(folderID: appState.selectedFolderID) }
                )
                if showsModelControl { startModelControl(.compact) }
            }
        } else if !cause.actions.isEmpty {
            // Side by side, or one under the other in a narrow column.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: TranscriberTheme.spacing8) { emptyStateButtons(cause) }
                VStack(spacing: TranscriberTheme.spacing8) { emptyStateButtons(cause) }
            }
        }
    }

    func emptyStateButtons(_ cause: MeetingsEmptyCause) -> some View {
        ForEach(Array(cause.actions.enumerated()), id: \.offset) { _, action in
            switch action {
            case .clearSearch: emptyStateButton("Clear search") { foldersQuery = "" }
            case .searchAll: emptyStateButton("Search all meetings") {
                // The typed words stay, since the press asks for the same search in every folder.
                appState.foldersPage.scope = .all
                appState.selectedFolderID = nil
                appState.folderBrowserHistory.go(to: .all)
            }
            case .clearFilters: emptyStateButton(MeetingsEmptyLibraryLogic.clearFiltersTitle) { clearListFilters() }
            case .create: EmptyView()
            }
        }
    }

    func emptyStateButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button {
            action()
            foldersQueryFocused = true
        } label: {
            TranscriberButtonLabel(title)
        }
        .buttonStyle(.transcriber(.secondary, size: .regular))
        .fixedSize()
    }

    /// Clears what narrows the list and keeps the typed words.
    func clearListFilters() {
        selectedFilter = .all
        personFilter = nil
        controller.filterMeetings(origin: .all)
    }

    func clearMeetingFilters() {
        titleQuery = ""
        clearListFilters()
    }

    // MARK: - 10. FOLDER BROWSER



    var effectiveFolderLocation: MeetingsFolderLocation {
        folderRenderState?.location ?? appState.folderBrowserLocation
    }

    var folderBrowserStore: FolderBrowserStore {
        MeetingsFolderBrowserMemory.decode(folderBrowserStored)
    }




    func setFolderSort(_ sort: FolderSort) {
        let location = effectiveFolderLocation
        folderBrowserStored = MeetingsFolderBrowserMemory.encode(
            MeetingsFolderBrowserMemory.updating(folderBrowserStore, location: location) { $0.sort = sort })
    }


    func folderLocationTitle(_ location: MeetingsFolderLocation) -> String {
        switch location {
        case .library: return "Meetings"
        case .all: return "All meetings"
        case .unfiled: return "Unfiled"
        case .folder(let id): return appState.folders.first { $0.id == id }?.name ?? "Folder"
        }
    }

    var folderSearchPlaceholder: String {
        let location = effectiveFolderLocation
        let query = titleQuery.isEmpty
        switch location {
        case .library, .all: return query ? "Search meetings and folders…" : "Search meetings…"
        case .folder(let id): return query ? "Search \(appState.folders.first { $0.id == id }?.name ?? "folder")…" : "Search meetings…"
        case .unfiled: return query ? "Search Unfiled…" : "Search meetings…"
        }
    }

    func folderGridID(_ item: FolderBrowserItem) -> String {
        switch item {
        case .all: return "all"
        case .folder(let id): return "folder-\(id)"
        case .unfiled: return "unfiled"
        case .meeting(let id): return "meeting-\(id)"
        }
    }



    /// True while the library holds nothing at all and no search or filter is active, so one
    /// merged pane replaces the results and the preview.
    var isPristineLibrary: Bool {
        MeetingsEmptyLibraryLogic.isPristine(totalMeetingCount: appState.totalMeetingCount,
                                             hasFolders: !appState.folders.isEmpty,
                                             hasPreset: folderRenderState != nil,
                                             query: titleQuery,
                                             hasOriginFilter: appState.meetingOriginFilter != .all,
                                             hasPersonFilter: personFilter != nil,
                                             filterIsAll: selectedFilter == .all)
    }

    /// A start on its way or one that failed. Every width of the page shows it.
    @ViewBuilder
    var meetingStartNotices: some View {
        if appState.isMeetingStarting {
            let words = MeetingStartCopy.banner(isImporting: appState.activeAudioImportCount > 0)
            TranscriberNotice(
                style: .progress,
                presentation: .banner,
                title: words.title,
                message: appState.meetingStartStatus ?? words.message,
                actionTitle: "Cancel",
                action: { controller.cancelMeetingPreparation() },
                dismissHelp: words.cancelHelp
            )
            .padding(.horizontal, TranscriberTheme.spacing16)
            .padding(.vertical, TranscriberTheme.spacing8)
        }
        if let failure = appState.meetingStartFailure {
            MeetingStartFailureNotice(failure: failure, controller: controller)
        }
    }





    /// A list that ends on whole rows under a fade and "More below", with the scroll bar as the
    /// system setting draws it. `leadingInset` puts those words on the text line of the rows.
    func meetingsFadingList<Content: View>(leadingInset: CGFloat,
                                                   @ViewBuilder content: @escaping () -> Content) -> some View {
        SidebarFadingScroll(surface: TranscriberTheme.backgroundBase, cue: .words(leadingInset: leadingInset),
                            keepsSystemScroller: true, content: content)
    }

    /// The room of the rows in a scroll view, clear of an always-visible scroll bar whether or not the
    /// list is long enough to show one, so a search that shortens it moves nothing.
    func rowsWidth(in scrollWidth: CGFloat) -> CGFloat {
        TranscriberInlineTableLayout.rowWidth(scrollWidth: scrollWidth, margins: 0)
    }


    // MARK: FOLDER ICON VIEW


    // MARK: FOLDER NAVIGATION AND TOOLBAR

    func folderNavigate(to location: MeetingsFolderLocation) {
        // A name field that never got the keyboard would hold the keys of the next page.
        endFolderEdit()
        folderSelection = nil
        folderTypePrefix = ""
        foldersQuery = ""
        controller.openFolderBrowser(location)
    }

    /// Opens a part of the path as a fresh page. A search and a person belong to the list they
    /// narrowed, so both end here, while the date range and the source stay as the page's own
    /// settings. A meeting opened from People or an activity feed leaves that page too, since its
    /// path names the Meetings library.
    func openPathPlace(_ location: MeetingsFolderLocation) {
        titleQuery = ""
        foldersQuery = ""
        personFilter = nil
        chrome.showsPeople = false
        appState.meetingsActivity = .meetings
        pathVisits += 1
        folderNavigate(to: location)
    }

    func folderStepBack() {
        endFolderEdit()
        folderSelection = nil
        controller.stepPage(forward: false)
    }

    func folderStepForward() {
        endFolderEdit()
        folderSelection = nil
        controller.stepPage(forward: true)
    }




    func folderItem(for location: MeetingsFolderLocation) -> FolderBrowserItem {
        switch location {
        case .all, .library: return .all
        case .folder(let id): return .folder(id)
        case .unfiled: return .unfiled
        }
    }

    func folderSortMenuSections(_ sort: FolderSort, marks: Bool = true,
                                set: ((FolderSort) -> Void)? = nil) -> [TranscriberActionSection] {
        let pick = set ?? setFolderSort
        let keys = FolderSortKey.allCases.map { key in
            TranscriberAction(
                id: "folder-sort-\(key.rawValue)",
                title: key.label,
                symbol: key.symbol,
                isChosen: marks && sort.key == key
            ) {
                pick(FolderSort(key: key, ascending: key == sort.key ? sort.ascending : key.defaultAscending))
            }
        }
        let directions = [true, false].map { ascending in
            TranscriberAction(
                id: "folder-order-\(ascending ? "asc" : "desc")",
                title: sort.key.directionLabel(ascending: ascending),
                symbol: ascending ? "arrow.up" : "arrow.down",
                isChosen: marks && sort.ascending == ascending
            ) {
                pick(FolderSort(key: sort.key, ascending: ascending))
            }
        }
        return [
            TranscriberActionSection(id: "sort-by", title: "Sort by", actions: keys),
            TranscriberActionSection(id: "order", title: "Order", actions: directions),
        ]
    }

    // MARK: FOLDER ACTION PANEL AND BAR


    /// The panel's one order: what acts on the marked item, Export, the page's sections from View
    /// on, and the meeting's destructive rows last.
    static func panelOrder(meeting: [TranscriberActionSection], export: [TranscriberActionSection],
                           page: [TranscriberActionSection]) -> [TranscriberActionSection] {
        meeting.filter { $0.id != "delete" } + export + page + meeting.filter { $0.id == "delete" }
    }


    /// The panel's header stays up while a filter or a page changes the rows, so the section that
    /// carries the same name drops it.
    static func namingTitleOnce(_ title: String, in sections: [TranscriberActionSection]) -> [TranscriberActionSection] {
        sections.map { section in
            var section = section
            if section.title == title { section.title = nil }
            return section
        }
    }


    func actionPanelOverlay(root: [TranscriberActionSection], title: String, paneWidth: CGFloat) -> some View {
        GeometryReader { surface in
            // The panel stays 16 u inside the visible width, so a narrow window cuts no word or
            // key cap at the edge.
            let width = TranscriberActionPanelLogic.cappedWidth(maximum: TranscriberListMetrics.actionPanelWidth,
                                                                visibleWidth: min(surface.size.width, paneWidth))
            ZStack(alignment: TranscriberActionBarPlacement.header.panelAlignment) {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { closeActionPanel() }
                    .accessibilityHidden(true)
                TranscriberActionPanel(
                    pageTitle: panel.pageTitle,
                    sections: Self.namingTitleOnce(title, in: panel.visibleSections(root: root)),
                    selectedID: panel.selectedID(root: root),
                    query: $panel.query,
                    width: panel.pages.last?.custom?.width ?? width,
                    header: AnyView(TranscriberActionSectionHeader(title: title)),
                    pageContent: panel.pages.last?.custom?.content(),
                    showsFilterField: panel.pages.last?.custom == nil,
                    onBack: { panel.back() },
                    listedSections: panel.currentSections(root: root),
                    onRun: { run($0) }
                )
                .transcriberActionPanelInset()
            }
        }
        .onChange(of: panel.query) { _, _ in panel.selection = nil }
        .onAppear { openPanelSteps(root: root) }
    }




    /// Walks an open panel down the pages a picture or a test names, one row after another.
    private func openPanelSteps(root: [TranscriberActionSection]) {
        guard !panelSteps.isEmpty, panel.pages.isEmpty else { return }
        var walked = panel
        for id in panelSteps {
            guard let action = TranscriberActionPanelLogic.action(id: id, in: walked.currentSections(root: root)) else { break }
            _ = walked.run(action)
        }
        panel = walked
    }

    // MARK: FOLDER KEYBOARD







}


/// The meeting directory uses the same bounded indexed queries as global search.
private struct MeetingPeopleDirectory: View {
    let controller: TranscriberController
    @State var query = ""
    @State var people: [MeetingParticipantDraft] = []
    @State var selected: MeetingParticipantDraft?
    @State var meetings: [GlobalSearchResult] = []
    @State var moreMeetings = false
    @State var displayedMeetingsRevision: [Int64]?
    @State var meetingPageGeneration = UUID()
    @State var duplicates: [DuplicateMeetingPeople] = []
    @State var history: [MeetingPeopleMerge] = []
    @State var candidate: DuplicateMeetingPeople?
    @State var peopleError: String?
    @State var meetingsError: String?
    @State var reviewError: String?
    @State var actionError: String?
    @State var busy = false
    @State var revision = 0
    @FocusState var peopleQueryFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            if let selected {
                Button { self.selected = nil; meetings = [] } label: {
                    Label { Text("People") } icon: { TranscriberIcon(.caretLeft, size: TranscriberTheme.glyphMedium) }
                }.buttonStyle(.transcriber(.quiet))
                Text(selected.displayName).font(TranscriberTheme.title2())
                if let email = selected.emailAddress { Text(email).foregroundStyle(TranscriberTheme.textTertiary) }
                if meetings.isEmpty { Text("No meetings found.").foregroundStyle(TranscriberTheme.textRow) }
                ForEach(meetings) { meeting in
                    Button {
                        if let id = Int64(meeting.sourceID) { controller.showMeetingDocument(id: id) }
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                                Text(meeting.title).font(TranscriberTheme.headline())
                                Text(TranscriberDateFormatting.listDateTime(meeting.date))
                                    .font(TranscriberTheme.caption()).foregroundStyle(TranscriberTheme.textTertiary)
                            }
                            Spacer()
                            TranscriberIcon(.caretRight, size: TranscriberTheme.glyphSmall).foregroundStyle(TranscriberTheme.textTertiary)
                        }.padding(.horizontal, TranscriberTheme.spacing12).frame(minHeight: TranscriberTheme.controlHeight).contentShape(Rectangle())
                    }.buttonStyle(.transcriber(.quiet))
                }
                if moreMeetings {
                    Button("Show more meetings") { Task { await loadMeetings(selected, append: true) } }
                        .buttonStyle(.transcriber(.quiet)).disabled(busy)
                }
            } else {
                TranscriberSearchField("Search people…", text: $query, isFocused: $peopleQueryFocused,
                                  accessibilityLabel: "Search people")
                    .transcriberListSearchBar(dragsWindow: false)
                if !duplicates.isEmpty {
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                        Label { Text("Possible duplicates") } icon: { TranscriberIcon(.users, size: TranscriberTheme.glyphMedium, weight: .state) }
                            .font(TranscriberTheme.paneTitle())
                            .foregroundStyle(TranscriberTheme.warningText)
                        if duplicates.count == 100 {
                            Text("Showing the first 100 pairs.").font(TranscriberTheme.caption()).foregroundStyle(TranscriberTheme.textRow)
                        }
                        ForEach(duplicates) { pair in
                            HStack {
                                VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                                    Text("\(pair.first.displayName) · \(pair.second.displayName)")
                                    Text(pair.evidence.hasPrefix("contact:") ? "Same contact" : "Same email: \(pair.evidence)")
                                        .font(TranscriberTheme.caption()).foregroundStyle(TranscriberTheme.warningText)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .fixedSize(horizontal: false, vertical: true)
                                Button { candidate = pair } label: {
                                    Text("Review")
                                        .font(TranscriberTheme.callout())
                                        .padding(.horizontal, TranscriberTheme.spacing12)
                                        .padding(.vertical, TranscriberTheme.spacing8)
                                }
                                .buttonStyle(.transcriber(.secondary))
                                .fixedSize()
                                .disabled(busy)
                            }
                            .padding(TranscriberTheme.spacing16)
                            .background {
                                RoundedRectangle(cornerRadius: MeetingsViewMetrics.duplicateCardCorner)
                                    .fill(TranscriberTheme.backgroundRaised)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: MeetingsViewMetrics.duplicateCardCorner)
                                            .fill(TranscriberTheme.warningText.opacity(TranscriberTheme.opacitySubtle))
                                    }
                            }
                            .overlay {
                                RoundedRectangle(cornerRadius: MeetingsViewMetrics.duplicateCardCorner)
                                    .strokeBorder(TranscriberTheme.warningText.opacity(TranscriberTheme.opacityMedium), lineWidth: TranscriberTheme.hairline)
                                    .allowsHitTesting(false)
                            }
                        }
                    }
                }
                if !history.isEmpty {
                    DisclosureGroup("Merged people") {
                        ForEach(history) { merge in
                            HStack {
                                Text("\(merge.sourceName) → \(merge.targetName)")
                                Spacer()
                                Button { Task { await undo(merge) } } label: { TranscriberButtonLabel("Undo") }
                                    .buttonStyle(.transcriber(.secondary, size: .regular)).disabled(busy)
                            }.padding(.vertical, TranscriberTheme.spacing4)
                        }
                    }
                    .disclosureGroupStyle(TranscriberDisclosureStyle())
                }
                if people.isEmpty {
                    Text("No people found.").foregroundStyle(TranscriberTheme.textRow)
                } else {
                    if people.count == 100 {
                        Text("Showing the first 100 people. Search to narrow the list.").font(TranscriberTheme.caption()).foregroundStyle(TranscriberTheme.textRow)
                    }
                    LazyVStack(spacing: 0) {
                        ForEach(people, id: \.participantIdentifier) { person in
                            Button { selected = person } label: {
                                HStack {
                                    PeopleMonogram(name: person.displayName)
                                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                                        Text(person.displayName).font(TranscriberTheme.headline())
                                        if let email = person.emailAddress {
                                            Text(email).font(TranscriberTheme.caption()).foregroundStyle(TranscriberTheme.textTertiary)
                                        }
                                    }
                                    Spacer()
                                    TranscriberIcon(.caretRight, size: TranscriberTheme.glyphSmall).foregroundStyle(TranscriberTheme.textTertiary)
                                }.padding(.horizontal, TranscriberTheme.spacing12).frame(minHeight: TranscriberTheme.controlHeight).contentShape(Rectangle())
                            }.buttonStyle(.transcriber(.quiet))
                        }
                    }
                }
            }
            Group {
                if let peopleError { PeopleErrorLine(message: peopleError) }
                if let meetingsError { PeopleErrorLine(message: meetingsError) }
                if let reviewError { PeopleErrorLine(message: reviewError) }
                if let actionError { PeopleErrorLine(message: actionError) }
            }
        }
        .task(id: "\(query)|\(revision)") {
            do {
                try await Task.sleep(for: .milliseconds(200))
                let result = try await controller.globalSearchWorker.people(matching: query)
                guard !Task.isCancelled else { return }
                people = result
                peopleError = nil
            } catch is CancellationError {} catch {
                guard !Task.isCancelled else { return }
                peopleError = "People couldn’t load. Try again."
            }
        }
        .task(id: selected?.personID) {
            meetingPageGeneration = UUID()
            meetings = []; moreMeetings = false; displayedMeetingsRevision = nil; meetingsError = nil
            if let selected { await loadMeetings(selected, append: false) }
        }
        .task(id: revision) { await refreshReview() }
        .onReceive(NotificationCenter.default.publisher(for: .meetingParticipantsDidChange)) { _ in revision += 1 }
        .transcriberDialog(isPresented: Binding(get: { candidate != nil }, set: { if !$0 { candidate = nil } }),
                           title: "Merge these people?",
                           message: "Pick the name to keep. Their meetings and email addresses are combined, and Merged people can undo it.",
                           actions: candidate.map { pair in
            [pair.first, pair.second].map { keep in
                TranscriberDialogAction(title: "Merge as \(keep.displayName)", role: .secondary) { Task { await merge(pair, keep: keep) } }
            } + [.cancel("Cancel") { candidate = nil }]
        } ?? [])
    }

    func refreshReview() async {
        do {
            duplicates = try await controller.globalSearchWorker.duplicatePeople()
            history = try await controller.globalSearchWorker.peopleMergeHistory()
            guard !Task.isCancelled else { return }
            reviewError = nil
        } catch is CancellationError {} catch {
            guard !Task.isCancelled else { return }
            reviewError = "Duplicate review couldn’t load."
        }
    }

    func merge(_ pair: DuplicateMeetingPeople, keep: MeetingParticipantDraft) async {
        guard let target = keep.personID else { return }
        let other = pair.first.personID == target ? pair.second.personID : pair.first.personID
        guard let other else { return }
        busy = true; defer { busy = false }
        do {
            try await controller.globalSearchWorker.mergePeople(targetID: target, sourceID: other)
            candidate = nil; actionError = nil; revision += 1
        } catch { actionError = error.localizedDescription; revision += 1 }
    }

    func undo(_ merge: MeetingPeopleMerge) async {
        busy = true; defer { busy = false }
        do {
            try await controller.globalSearchWorker.undoPeopleMerge(id: merge.id)
            actionError = nil; revision += 1
        } catch { actionError = error.localizedDescription }
    }

    func loadMeetings(_ person: MeetingParticipantDraft, append: Bool) async {
        guard !append || !busy else { return }
        if !append { meetingPageGeneration = UUID() }
        let generation = meetingPageGeneration
        if append { busy = true }
        defer { if append { busy = false } }
        do {
            var token = try await controller.globalSearchWorker.changeToken()
            guard !Task.isCancelled, meetingPageGeneration == generation, selected?.participantIdentifier == person.participantIdentifier else { return }
            if append, displayedMeetingsRevision != token {
                await loadMeetings(person, append: false)
                return
            }
            var request = GlobalSearchQuery(text: "", kinds: [.meeting], person: person, limit: 101)
            if append { request.offset = meetings.count }
            var found = try await controller.globalSearchWorker.search(request)
            guard !Task.isCancelled, meetingPageGeneration == generation, selected?.participantIdentifier == person.participantIdentifier else { return }
            var latest = try await controller.globalSearchWorker.changeToken()
            guard !Task.isCancelled, meetingPageGeneration == generation, selected?.participantIdentifier == person.participantIdentifier else { return }
            if !append && latest != token {
                token = latest
                found = try await controller.globalSearchWorker.search(request)
                latest = try await controller.globalSearchWorker.changeToken()
                guard !Task.isCancelled, meetingPageGeneration == generation, selected?.participantIdentifier == person.participantIdentifier else { return }
            }
            if latest != token {
                if append { await loadMeetings(person, append: false) }
                else { meetingsError = "Meetings changed. Try again." }
                return
            }
            if append { meetings.append(contentsOf: found.prefix(100)) }
            else { meetings = Array(found.prefix(100)) }
            moreMeetings = found.count > 100
            displayedMeetingsRevision = latest
            meetingsError = nil
        } catch is CancellationError {} catch {
            guard !Task.isCancelled, meetingPageGeneration == generation, selected?.participantIdentifier == person.participantIdentifier else { return }
            meetingsError = "Meetings couldn’t load."
        }
    }
}

// MARK: - RESTING CHOICE
extension FolderBrowserLogic {
    /// The row that wears the selection plate: a picture's preset, else the one the person moved
    /// to, while it is listed. A search typed is a move too, so Return opens its first result.
    /// Otherwise no row is chosen.
    static func chosenItem(presets: [FolderBrowserItem?], stored: FolderBrowserItem?,
                           items: [FolderBrowserItem], query: String) -> FolderBrowserItem? {
        if let item = (presets + [stored]).compactMap({ $0 }).first(where: { items.contains($0) }) { return item }
        return query.trimmingCharacters(in: .whitespaces).isEmpty ? nil : items.first
    }
}

// MARK: - 11. MERGED BROWSER
extension MeetingsView {
    /// The shared Export page for the document the preview shows: the notes, or the transcript of a
    /// meeting that has none, then the full meeting.
    func exportSections(_ meeting: MeetingRecord) -> [TranscriberActionSection] {
        let current: MeetingExportContent = MeetingsDetailPane.summaryTitle(meeting) == "Transcript" ? .transcript : .notes
        return MeetingExporter.exportSections(currentContent: current) { choice in
            controller.shareMeeting(.export, id: meeting.id) {
                MeetingExporter.export(meeting: meeting, content: choice.content, format: choice.format,
                                       notesOverride: choice.content == .notes
                                           ? MeetingDetailView.notesExportOverride(for: meeting) : nil,
                                       speakerNames: controller.speakerDisplayNames(meetingID: meeting.id))
            }
        }
    }


    func personLinks(_ id: Int64, people: [MeetingParticipantDraft]? = nil) -> [TranscriberPersonLink] {
        (people ?? appState.browserPeople[id] ?? []).map { person in
            let show: @MainActor (Bool) -> Void = { rename in
                appState.peopleDestination = (person, rename)
                appState.selectedTab = .people
            }
            return TranscriberPersonLink(person: person, card: {
                let rows = FolderBrowserLogic.filtered(appState.folderBrowserMeetings, people: appState.browserPeople,
                                                       personID: person.personID)
                let last = rows.compactMap { MeetingBrowserLogic.parseDate($0.startTime) }.max()
                let counts = Dictionary(grouping: rows.compactMap(\.folderID), by: { $0 }).mapValues(\.count)
                let folders = counts.keys.sorted { (counts[$0] ?? 0, $0) > (counts[$1] ?? 0, $1) }
                    .compactMap { key -> String? in
                        guard let name = MeetingsListLogic.folderPath(key, folders: appState.folders) else { return nil }
                        return "\(name) · \(counts[key] ?? 0)"
                    }
                return TranscriberPersonCard(name: person.displayName, count: rows.count, last: last, folders: folders)
            }, open: { show(false) }, filter: { personFilter = person }, rename: { show(true) })
        }
    }

    func createFolder(parent: Int64?) {
        let name = "New Folder"
        let id = parent.map { controller.createSubfolder(name: name, parentID: $0) } ?? controller.createFolder(name: name)
        guard let id else { return }
        createFolderOnFoldersPage(id, parent: parent, name: name)
    }

    /// Return: saves the name. One a sibling already has keeps the field open and says why.
    func commitFolder() {
        guard let edit = folderEdit else { return }
        if let warning = FolderBrowserLogic.renameWarning(edit, in: appState.folders) {
            showToast(warning)
            return
        }
        endFolderEdit()
    }

    /// Leaves the field and saves the name. One a sibling already has is not saved, and the folder
    /// keeps its own.
    func endFolderEdit() {
        guard let edit = folderEdit else { return }
        folderEdit = nil
        if let warning = FolderBrowserLogic.renameWarning(edit, in: appState.folders) {
            showToast(warning)
        } else if case .save(let name) = edit.commit(allowsEmpty: false) {
            controller.renameFolder(id: edit.cell, name: name)
        }
    }

    func placeActions(_ folder: MeetingFolder) -> [TranscriberActionSection] {
        FolderMenu.sections(for: folder, in: appState.folders, commands: FolderMenu.Commands(
            open: { folderNavigate(to: .folder(folder.id)) },
            createBeside: { createFolder(parent: folder.parentID) },
            createInside: { createFolder(parent: folder.id) },
            rename: { folderEdit = TranscriberInlineEdit(cell: folder.id, original: folder.name) },
            move: { controller.moveFolder(id: folder.id, toParent: $0) },
            reorder: { controller.reorderFolders(ids: $0, moved: folder.id) },
            delete: { folderToDelete = folder }
        ))
    }

    @ViewBuilder
    func managedFolder(_ item: FolderBrowserItem, renameHeight: CGFloat? = nil, menuCorner: CGFloat? = nil,
                       @ViewBuilder content: () -> some View) -> some View {
        if case .folder(let id) = item, let folder = appState.folders.first(where: { $0.id == id }) {
            if folderEdit?.cell == id {
                folderNameField(id)
                    .frame(height: renameHeight.map { rem($0) })
            } else {
                content()
                    .transcriberItemContextMenu(itemID: folderGridID(item), title: folder.name,
                                                lazySections: { placeActions(folder) },
                                                cornerRadius: menuCorner)
                    .folderDragSource(.folder(id), title: folder.name, session: appState.folderDrag)
            }
        } else { content() }
    }

    func folderNameField(_ id: Int64, height: CGFloat = TranscriberInlineTableMetrics.cellHeight) -> some View {
        TranscriberInlineTextCell(placeholder: "Folder name",
                             text: Binding(get: { folderEdit?.text ?? "" }, set: { folderEdit?.text = $0 }),
                             focus: $folderFocus, focusValue: id, isEditing: true, height: height,
                             accessibilityLabel: "Folder name", onSubmit: commitFolder)
            .onAppear {
                // A row that a scroll builds is not in the window yet. The focus was refused there, which
                // counts as leaving the field and ended the edit before a letter was typed.
                Task { @MainActor in folderFocus = id }
            }
    }
}

// MARK: - 11b. DESK AND CARDS
extension MeetingsView {






    func readingMarks(_ meeting: MeetingRecord, now: Date) -> [TranscriberListAccessory] {
        MeetingsListLogic.readingAccessories(
            for: meeting,
            recordingIsLive: MeetingsRecordingOwnership.isLive(meeting, liveMeetingID: sessionMeetingID),
            isStarting: appState.isMeetingStarting,
            isPaused: appState.isMeetingRecordingPaused)
    }


    /// Ticks a task through the guarded save and draws the new counts.
    func toggleTask(of meeting: MeetingRecord, line: Int) {
        let warning = MeetingsTaskTick.toggle(line: line, of: meeting, controller: controller)
        let stored = controller.storedMeeting(id: meeting.id)
        // The held entry stays while the store holds its text, and a saved tick is flipped in
        // place, so the pane and the counts stay as the person left them. Only notes that
        // changed elsewhere are read afresh.
        let keepsEntry = stored.map { stored in
            stored.formattedNotes == meeting.formattedNotes
                || (warning == nil && readingMemory.storeTicked(
                    record: stored, line: line, announcements: appState.libraryAnnouncements))
        } ?? false
        if !keepsEntry { readingMemory.forget(meeting.id) }
        readingRevision &+= 1
        if let warning { showToast(warning) }
    }
}

// MARK: - 11c. TIMELINE
private extension MeetingsView {









}

// MARK: - 12. PRISTINE LIBRARY
extension MeetingsView {
    // MARK: PRISTINE LIBRARY



    var pristineBarContent: MeetingsActionBarContent {
        MeetingsActionBarContent(title: "Meetings",
                                 detail: MeetingsEmptyLibraryLogic.footerDetail(count: 0),
                                 toast: toast)
    }

    /// The place the empty library stands on, for its path. New meeting and Import audio file
    /// into the selected folder, so a selected folder wins over the location.
    var pristineLocation: MeetingsFolderLocation {
        let location = appState.selectedFolderID.map { MeetingsFolderLocation.folder($0) } ?? appState.folderBrowserLocation
        // Without a meeting the library root and All meetings are one place.
        return location == .library ? .all : location
    }

    var pristineActionSections: [TranscriberActionSection] {
        let actions: [TranscriberAction] = [
            TranscriberAction(id: "new-meeting", title: TranscriberCreationActions.newMeetingTitle,
                         symbol: "plus", shortcut: MeetingsBottomEdge.newMeetingShortcut) {
                controller.startQuickNoteMeeting(folderID: appState.selectedFolderID)
            },
            TranscriberAction(id: "import-audio", title: TranscriberCreationActions.importAudioTitle,
                         symbol: "tray.and.arrow.down") {
                controller.importAudioFile(folderID: appState.selectedFolderID)
            },
            TranscriberAction(id: "new-folder", title: "New folder", symbol: "folder.badge.plus") {
                createFolder(parent: nil)
            },
        ]
        var sections = [TranscriberActionSection(id: "create", title: "Create", actions: actions)]
        sections.append(TranscriberActionSection(id: "screen", title: "Meetings", actions: screenActions()))
        sections.append(contentsOf: DashboardSidebarCommand.panelSections(dashboardSidebar, setUpAgain: { controller.showOnboardingAgain() }))
        return sections
    }

}

// MARK: - 13. TODAY BAND
extension MeetingsView {


    /// The Calendar button of the Today header and the Calendar row of Actions open the
    /// Calendar page on today, as the sidebar row opens the page itself.
    func openCalendarPage() {
        appState.calendarPageDay = Calendar.current.startOfDay(for: Date())
        appState.selectedTab = .calendar
    }




    // MARK: TODAY ACTIONS

    func todayRowAction(_ card: TodayCard) -> TodayCardRowAction {
        TodayCardActionLogic.resolve(kind: card.kind, hasMeetingURL: card.event?.meetingURL != nil,
                                     joinDefault: appState.config.meetingJoinDefaultAction, isRecordingBusy: isRecordingBusy)
    }

    /// Stop asks through the shared warning first. A join and Add to meetings are what Return does.
    func runTodayAction(_ action: TodayCardAction, for card: TodayCard) {
        switch action {
        case .stop:
            guard ownsRecording(card) else { return }
            controller.requestStopMeetingRecording()
        case .join(let join):
            guard let event = card.event, let url = event.meetingURL else { return }
            performJoinAction(join, for: event, meetingURL: url)
        case .addToMeetings:
            guard let event = card.event else { return }
            controller.createMeetingFromCalendarEvent(event, folderID: nil)
            showToast("Added \(event.title)")
        case .none:
            todaySelection = .today(card.id)
        }
    }




    /// Whether a live card is the meeting that records, and not a left-over recording status.
    func ownsRecording(_ card: TodayCard) -> Bool {
        appState.recordingMeetingID.map { card.id == .meeting($0) } ?? false
    }

    /// An event shows the mode its recording will start in, the live card the mode it records in.
    func todayCaptureMode(_ card: TodayCard) -> TodayCardCaptureMode? {
        switch card.kind {
        case .upcoming: return card.event.map { TodayCardCaptureMode(mode: eventCaptureMode($0)) }
        case .live: return ownsRecording(card) ? liveCaptureMode : nil
        case .recorded: return nil
        }
    }

    func setCaptureMode(_ mode: MeetingCaptureMode, for card: TodayCard) {
        if let event = card.event {
            setCaptureMode(mode, for: event)
        } else if ownsRecording(card) {
            controller.setActiveMeetingCaptureMode(mode)
        }
    }

    // MARK: TODAY KEYBOARD







}

// MARK: - XCODE PREVIEW
#if DEBUG
#Preview("Meetings with the folder browser", traits: .fixedLayout(width: 1225, height: 800)) {
    let library = SampleLibrary.preview { library in
        library.controller.showMeetingsHome(folderID: nil)
    }
    return MeetingsView(appState: library.controller.appState, controller: library.controller)
        .environment(\.meetingsTodayNow, SampleLibrary.base.addingTimeInterval(1_800))
        .environment(\.meetingsFolderBrowserRender, MeetingsFolderBrowserRenderState())
}
#endif

// MARK: - PAGE PARTS

// MARK: - MEETINGS VIEW METRICS
/// Local lengths for the lists of places and the people duplicate rows. The theme
/// applies the window zoom when it reads a length.
private enum MeetingsViewMetrics {
    /// The plates of the lists run this close to the pane, so the text in them, 10 points further
    /// in, stands on the text line of the page.
    static var plateInset: CGFloat { rem(TranscriberPageGrid.listPlateInset) }
    static var duplicateCardCorner: CGFloat { rem(10) }
}

extension MeetingsView {
    func reconcileFolderStates(_ folders: [MeetingFolder]) {
        let remaining = Set(folders.map(\.id))
        if let id = folderEdit?.cell, !remaining.contains(id) {
            folderEdit = nil
            folderFocus = nil
        }
        if let folder = folderToDelete, !remaining.contains(folder.id) { folderToDelete = nil }
        if case .some(.folder(let id)) = browserSelection, !remaining.contains(id) { browserSelection = nil }
        if let id = folderFocus, !remaining.contains(id) { folderFocus = nil }
    }
}
