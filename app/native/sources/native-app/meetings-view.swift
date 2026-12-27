// ───────────────────────────────────────────────────────────────
// MODULE: Meetings View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import SwiftUI
import TranscriberCore

enum MeetingBrowserFilter: Hashable {
    case all, last2Days, lastWeek, last2Weeks, lastMonth, last3Months

    var label: String {
        switch self {
        case .all: return "All time"
        case .last2Days: return "Last 2 days"
        case .lastWeek: return "Last week"
        case .last2Weeks: return "Last 2 weeks"
        case .lastMonth: return "Last month"
        case .last3Months: return "Last 3 months"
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
        var filters: [MeetingBrowserFilter] = [.all]
        let oldestDate = meetings.compactMap { parseDate($0.startTime) }.min()

        guard let oldest = oldestDate else { return filters }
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
        let normalizedTitleQuery = titleQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        var meetingIDsWithFollowUps = Set<Int64>()
        var filtered: [MeetingRecord] = []

        for meeting in meetings {
            if let followUpToID = meeting.followUpToID {
                meetingIDsWithFollowUps.insert(followUpToID)
            }
            if isAfterThreshold(meeting, threshold: threshold),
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
        let normalizedTitleQuery = titleQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        var filtered: [MeetingRecord] = []
        filtered.reserveCapacity(meetings.count)
        for meeting in meetings where
            isAfterThreshold(meeting, threshold: threshold)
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
        }
    }

    static func isAfterThreshold(_ meeting: MeetingRecord, threshold: Date?) -> Bool {
        guard let threshold else { return true }
        guard let date = parseDate(meeting.startTime) else { return false }
        return date >= threshold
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
    @Environment(\.meetingsFolderBrowserRender) var folderRenderState
    @Environment(\.transcriberPresetSearch) var presetSearch
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @State var isGranolaImportPresented = false
    @State var selectedFilter: MeetingBrowserFilter = .all
    @State var titleQuery = ""
    @State var selectedSort: MeetingBrowserSort = .newestFirst
    @FocusState var titleQueryFocused: Bool
    /// How often the search matches in each listed meeting, read from the search index once
    /// the typing settles, keyed by meeting id.
    @State var matchCounts: [Int64: Int] = [:]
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
    @State var deskListWidthPreview: CGFloat? = nil
    @State var meetingsPreviewWidthPreview: CGFloat? = nil

    /// The Desk list width the page follows: the pull's width while held, else a picture's held
    /// width, else the stored one. A picture reads no stored width, so it draws the standard a
    /// fresh page takes unless its render state holds an edge.
    var chosenDeskListWidth: CGFloat? {
        deskListWidthPreview ?? folderRenderState?.previewDeskListWidth
            ?? (folderRenderState == nil
                ? TranscriberPanelWidthStore.live.storedWidth(panel: TranscriberPanelWidthID.meetingsDeskList)
                : nil)
    }

    /// The preview width Timeline and Folders share, read as the Desk list width is.
    var chosenMeetingsPreviewWidth: CGFloat? {
        meetingsPreviewWidthPreview ?? folderRenderState?.previewPaneWidth
            ?? (folderRenderState == nil
                ? TranscriberPanelWidthStore.live.storedWidth(panel: TranscriberPanelWidthID.meetingsPreview)
                : nil)
    }
    /// The words typed on the Folders page, apart from the search of the list of meetings.
    @State var foldersQuery = ""
    @FocusState var foldersQueryFocused: Bool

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
        Group {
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
        .sheet(isPresented: $isGranolaImportPresented) {
            GranolaImportView(controller: controller)
        }
    }

    // MARK: - 1. BROWSER

    @ViewBuilder
    var browserView: some View {
        if showsFoldersPage {
            foldersPage
        } else if chrome.showsPeople || appState.meetingsActivity.showsFeed {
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
            listView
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

    var listView: some View { folderBrowserPage }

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

    func matchCountRequest(for words: String) -> MatchCountRequest {
        let query = words.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            return MatchCountRequest(query: query, key: "|\(selectedFilter)|\(selectedSort)|", ids: [])
        }
        let ids = MeetingBrowserLogic.matchingMeetingIDs(
            from: scopedMeetings, filter: selectedFilter, sort: selectedSort, titleQuery: words
        )
        .prefix(GlobalSearchIndex.maximumSummaryCount)
        .map { "meeting:\($0)" }
        let key = ([query, String(describing: selectedFilter), String(describing: selectedSort)] + ids)
            .joined(separator: "|")
        return MatchCountRequest(query: query, key: key, ids: ids)
    }

    /// Counts the matches of the typed words in the listed meetings with one read of the search
    /// index, never per row as the list draws. The last counts stay up until the new read lands,
    /// so they do not blink on each keystroke. Counts only decorate the rows, so a failed read
    /// leaves the rows without them.
    func refreshMatchCounts(_ request: MatchCountRequest) async {
        guard !request.query.isEmpty else {
            matchCounts = [:]
            return
        }
        do {
            try await Task.sleep(for: .milliseconds(150))
            let summaries = try await controller.globalSearchWorker.matchSummaries(text: request.query, resultIDs: request.ids)
            try Task.checkCancellation()
            matchCounts = MeetingsListLogic.matchCounts(summaries)
        } catch is CancellationError {
            return
        } catch {
            matchCounts = [:]
        }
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
                        .foregroundStyle(TranscriberTheme.textSecondary)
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
            let title = paths[folder.id] ?? folder.name
            let chosen = showsMeetings && appState.selectedFolderID == folder.id
            meetingRows.append(TranscriberAction(id: "scope-folder-\(folder.id)", title: title, symbol: "folder",
                                            mark: chosen ? .on : .off) {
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
                                                          canDiscardProcessing: canDiscardProcessing)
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
        NSPasteboard.general.clearContents()
        guard NSPasteboard.general.setString(copy.text, forType: .string) else { return false }
        showToast(copy.toast)
        return true
    }

    func copyNotes(_ meeting: MeetingRecord) {
        controller.copyToClipboard(MeetingDetailView.notesCopyContent(
            for: meeting, speakerNames: controller.speakerDisplayNames(meetingID: meeting.id)))
        showToast("Copied the notes")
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
            TranscriberAction(id: "import-granola", title: "Import from Granola…", symbol: "tray.and.arrow.down",
                         isEnabled: !busy) {
                NewFeatureDiscovery.shared.markUsed(.granolaImport)
                isGranolaImportPresented = true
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
        if !showsFoldersPage {
            actions.append(TranscriberAction(id: "all-folders", title: "All folders", symbol: "folder") {
                controller.openFoldersPage()
            })
        }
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
        MeetingBrowserLogic.availableFilters(for: scopedMeetings)
    }

    var emptyCause: MeetingsEmptyCause {
        MeetingsEmptyCause.resolve(query: titleQuery, location: effectiveFolderLocation,
                                   scope: folderLocationTitle(effectiveFolderLocation), hasFilters: hasListFilters,
                                   onlySource: selectedFilter == .all && personFilter == nil ? appState.meetingOriginFilter : nil,
                                   libraryIsEmpty: appState.totalMeetingCount == 0)
    }

    /// `showsModelControl` is false where the page already shows the default model above the block.
    func emptyState(showsModelControl: Bool) -> some View {
        let cause = emptyCause
        return TranscriberEmptyState(symbol: cause.symbol, title: cause.title,
                                     detail: cause.detail(in: folderLocationTitle(effectiveFolderLocation))) {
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
            case .clearSearch: emptyStateButton("Clear search") { titleQuery = "" }
            case .searchAll: emptyStateButton("Search all meetings") { folderNavigate(to: .all) }
            case .clearFilters: emptyStateButton(MeetingsEmptyLibraryLogic.clearFiltersTitle) { clearListFilters() }
            case .create: EmptyView()
            }
        }
    }

    func emptyStateButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button {
            action()
            titleQueryFocused = true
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

    /// One render's worth of folder browser facts, computed once per body and handed to the
    /// drawing helpers and the keyboard handler.
    struct FolderContext {
        /// A narrow page shortens the path and may open a meeting at once for want of a preview.
        let isNarrow: Bool
        let now: Date
        let location: MeetingsFolderLocation
        let settings: FolderBrowserSettings
        let summaries: [FolderSummary]
        let entries: FolderBrowserEntries
        /// What the current view shows in order: the selection, arrows and type-to-select walk it.
        let visibleItems: [FolderBrowserItem]
        /// The row the person moved to, which alone wears the selection plate. Nil at rest.
        let chosen: FolderBrowserItem?
        /// What the preview, the page actions and Return act on: the chosen item, else the first
        /// one, which keeps both in place while no row is marked.
        var selection: FolderBrowserItem?
        let meetingsByID: [Int64: FolderMeetingRow]
        let locationTitle: String
        let rows: [FolderMeetingRow]
        var selectedMeeting: MeetingRecord?
        let selectedFolder: FolderSummary?
        /// Every meeting in the current filters as one summary, for the All meetings place.
        let allSummary: FolderSummary
        /// The Today band above the browser, nil in a place or search that shows none.
        let today: TodayState?
        /// Whether a preview pane beside the list shows what is selected.
        let showsPane: Bool
        /// How many cards a row of Cards holds.
        let cardColumns: Int
        /// The date groups of the list.
        let groups: [MeetingsReadingLayout.Group]
        /// The two weeks of Timeline, nil in the other views.
        let timeline: MeetingsTimeline?
        /// The card the Timeline pane follows: the chosen one, else the first meeting, else the
        /// first event. Nil in the other views and while Timeline holds no card.
        let timelineMarkedID: TodayCardID?
        let selectedEvent: UnifiedCalendarEvent?
        /// The meetings on screen from the top down, with the folder, the search and the filters applied.
        var meetingOrder: [Int64] {
            visibleItems.compactMap { if case .meeting(let id) = $0 { id } else { nil } }
        }
    }

    /// The Today band of one render: what it draws and the stops the keyboard walks in it.
    struct TodayState {
        let now: Date
        let overview: TodayOverview
        let isCompact: Bool
        let isFolded: Bool
        /// The stored row count of the open strip, written when the edge is released.
        let storedRows: Int
        let isFinishedExpanded: Bool
        /// Nil in a folder, whose band holds no events and so says nothing about the calendar.
        let calendarAccess: CalendarAccessSnapshot?
        let accessNotice: CalendarAccessNotice?
        /// Empty while the band is folded.
        let order: [MeetingsListItemID]
        let selection: MeetingsListItemID?

        var selectedCard: TodayCard? {
            selection?.todayCardID.flatMap { id in overview.cards.first { $0.id == id } }
        }
        var selectedEvent: UnifiedCalendarEvent? { selectedCard?.event }
        var nextUpcoming: TodayCard? { overview.cards.first { $0.kind == .upcoming } }
        /// Whether an empty library has anything to say about today.
        var hasContent: Bool { !overview.isEmpty || overview.nextLine != nil || accessNotice != nil }
    }

    var effectiveFolderLocation: MeetingsFolderLocation {
        folderRenderState?.location ?? appState.folderBrowserLocation
    }

    var folderBrowserStore: FolderBrowserStore {
        MeetingsFolderBrowserMemory.decode(folderBrowserStored)
    }

    func folderSettings(for location: MeetingsFolderLocation) -> FolderBrowserSettings {
        var settings = MeetingsFolderBrowserMemory.settings(for: location, in: folderBrowserStore)
        if let preset = folderRenderState {
            if let view = preset.view { settings.view = view }
            if let sort = preset.sort { settings.sort = sort }
        }
        return settings
    }

    func saveFolderSettings(_ change: (inout FolderBrowserSettings) -> Void) {
        let location = effectiveFolderLocation
        folderBrowserStored = MeetingsFolderBrowserMemory.encode(
            MeetingsFolderBrowserMemory.updating(folderBrowserStore, location: location, change))
    }

    func setFolderView(_ view: FolderBrowserViewMode) {
        TranscriberMotion.perform { saveFolderSettings { $0.view = view } }
    }

    func setFolderSort(_ sort: FolderSort) {
        saveFolderSettings { $0.sort = sort }
    }

    /// Copies the place's stored settings, so a place still on the width-driven view leaves the
    /// defaults width-driven too, while a picked view becomes the picked default.
    func useFolderSettingsAsDefaults() {
        let location = effectiveFolderLocation
        folderBrowserStored = MeetingsFolderBrowserMemory.encode(
            MeetingsFolderBrowserMemory.usingAsDefaults(folderBrowserStore, location: location))
        showToast("View defaults saved")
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

    /// Everything of a place that no width changes. `placeMemory` keeps it and names what it reads.
    func makePlace(location: MeetingsFolderLocation, sort: FolderSort,
                           now: Date) -> FolderBrowserLogic.PlaceMemory.Place {
        let filtered = FolderBrowserLogic.filtered(appState.folderBrowserMeetings, people: appState.browserPeople,
                                                   personID: personFilter?.personID)
        let threshold = MeetingBrowserLogic.threshold(for: selectedFilter, now: now, calendar: .current)
        let rows = filtered.filter { row in
            guard let threshold else { return true }
            return (MeetingBrowserLogic.parseDate(row.startTime) ?? .distantPast) >= threshold
        }
        let folders = appState.folders
        let (summaries, allSummary) = folderSummaries.summaries(meetings: rows, folders: folders,
                                                                participants: appState.meetingPeopleByMeeting, now: now)
        var entries = FolderBrowserLogic.entries(location: location, folders: folders, summaries: summaries,
                                                 meetings: rows, query: titleQuery, sort: sort)
        entries.meetings = FolderBrowserLogic.sections(entries.meetings, weekly: location.folderID != nil,
                                                       now: now, sort: sort).flatMap(\.rows)
        return .init(rows: rows, summaries: summaries, allSummary: allSummary, entries: entries,
                     meetingsByID: Dictionary(appState.folderBrowserMeetings.map { ($0.id, $0) },
                                              uniquingKeysWith: { first, _ in first }))
    }

    /// `width` is the whole page, with the preview.
    func makeFolderContext(width: CGFloat, height: CGFloat) -> FolderContext {
        let now = fixedNow ?? TodayOverviewMemory.minuteStart(Date())
        let today = todayState(now: now, height: height)
        let location = effectiveFolderLocation
        let settings = folderSettings(for: location)
        let isNarrow = MeetingsPaneWidths.resolve(pane: width / TranscriberTheme.zoom.factor).isNarrow
        let folders = appState.folders
        let personID = personFilter?.personID
        let place = placeMemory.place(.init(
            meetings: appState.folderBrowserMeetings, people: personID == nil ? [:] : appState.browserPeople,
            personID: personID, filter: selectedFilter, folders: folders,
            participants: appState.meetingPeopleByMeeting, location: location, query: titleQuery,
            sort: settings.sort, clock: .init(now: now)
        )) { makePlace(location: location, sort: settings.sort, now: now) }
        let (summaries, allSummary, entries) = (place.summaries, place.allSummary, place.entries)
        let groups = readingGroups(view: settings.view, location: location, rows: place.rows, entries: entries,
                                   sort: settings.sort, now: now, scope: counterScope)
        let timeline = settings.view == .timeline
            ? timelineResult(location: location, entries: entries, rows: place.rows, now: now) : nil
        let items = settings.view == .timeline
            ? (timeline?.meetingIDs.map { FolderBrowserItem.meeting($0) } ?? [])
            : groups.flatMap { $0.rows.map { FolderBrowserItem.meeting($0.id) } }
        var chosen = today?.selection != nil ? nil : FolderBrowserLogic.chosenItem(
            presets: [folderRenderState?.selection, renderSelection?.meetingID.map { FolderBrowserItem.meeting($0) }],
            stored: folderSelection, items: items,
            // A list narrowed to one person marks its first result as a search does, so the path keeps
            // the place as a part that a click opens whole again.
            query: personFilter?.displayName ?? titleQuery)
        var selection = today?.selection != nil ? nil : chosen ?? items.first
        var selectedMeeting: MeetingRecord?
        if case .meeting(let id)? = today?.selectedCard?.id {
            selectedMeeting = scopedMeetings.first { $0.id == id }
        } else if settings.view == .desk, today?.selectedCard != nil {
            selectedMeeting = nil
        } else if case .meeting(let id)? = selection {
            selectedMeeting = appState.meetingRows.first { $0.id == id } ?? controller.meetingToDraw(id: id)
        }
        var selectedEvent = today?.selectedEvent
        var timelineMarkedID: TodayCardID?
        if settings.view == .timeline, let timeline {
            // The band stands aside in Timeline, so its selection takes no part here.
            chosen = FolderBrowserLogic.chosenItem(
                presets: [folderRenderState?.selection, renderSelection?.meetingID.map { FolderBrowserItem.meeting($0) }],
                stored: folderSelection, items: items,
                query: personFilter?.displayName ?? titleQuery)
            selection = chosen ?? items.first
            if let eventID = timelineEventSelection, let card = timeline.card(.event(eventID)) {
                chosen = nil
                selection = nil
                selectedMeeting = nil
                selectedEvent = card.event
                timelineMarkedID = card.id
            } else {
                selectedEvent = nil
                if case .meeting(let id)? = selection {
                    selectedMeeting = appState.meetingRows.first { $0.id == id } ?? controller.meetingToDraw(id: id)
                    timelineMarkedID = .meeting(id)
                } else if let firstEvent = timeline.entries.first(where: { $0.kind == .upcoming }) {
                    selectedEvent = firstEvent.event
                    timelineMarkedID = firstEvent.id
                }
            }
        }
        let selectedFolder: FolderSummary? = selection == .all
            ? allSummary : selection.flatMap { FolderBrowserLogic.summary(for: $0, in: summaries) }
        // Desk and Timeline keep a reading pane beside the rows and Cards has none.
        let showsPane = (settings.view == .desk || settings.view == .timeline)
            && !MeetingsDeskMetrics.isFolded(page: width)
        return FolderContext(
            isNarrow: isNarrow,
            now: now,
            location: location,
            settings: settings,
            summaries: summaries,
            entries: entries,
                        visibleItems: items,
            chosen: chosen,
            selection: selection,
            meetingsByID: place.meetingsByID,
            locationTitle: folderLocationTitle(location),
            rows: place.rows,
            selectedMeeting: selectedMeeting,
            selectedFolder: selectedFolder,
            allSummary: allSummary,
            today: today,
            showsPane: showsPane,
            cardColumns: MeetingsCardsMetrics.columns(page: width),
            groups: groups,
            timeline: timeline,
            timelineMarkedID: timelineMarkedID,
            selectedEvent: selectedEvent
        )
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
            TranscriberNotice(
                style: .progress,
                presentation: .banner,
                title: MeetingStartCopy.startingTitle,
                message: appState.meetingStartStatus ?? "Meeting transcription will start shortly.",
                actionTitle: "Cancel",
                action: { controller.cancelMeetingPreparation() },
                dismissHelp: "Cancel meeting preparation"
            )
            .padding(.horizontal, TranscriberTheme.spacing16)
            .padding(.vertical, TranscriberTheme.spacing8)
        }
        if let failure = appState.meetingStartFailure {
            MeetingStartFailureNotice(failure: failure, controller: controller)
        }
    }

    var folderBrowserPage: some View {
        let request = matchCountRequest
        return pageAlerts(GeometryReader { proxy in
            if isPristineLibrary {
                pristineLibraryPage(size: proxy.size)
            } else {
                browserPage(size: proxy.size)
            }
        }, importsInto: appState.selectedFolderID)
        // The composer closes with the browser, not with one of its layouts: a window dragged past
        // the compact width swaps the layout and keeps the question.
        .onDisappear { chrome.chatPanelOpen = false }
        .onReceive(NotificationCenter.default.publisher(for: NSLocale.currentLocaleDidChangeNotification)) { _ in
            localeChangeVersion &+= 1
        }
        .task(id: request.key) { await refreshMatchCounts(request) }
        .onChange(of: titleQuery) { _, value in
            if !value.isEmpty && effectiveFolderLocation == .library { folderNavigate(to: .all) }
        }
        // The library root lists every place, so words left over from a search would name a
        // narrowing the page does not show, and hide the Today band without a reason.
        .onChange(of: effectiveFolderLocation) { _, location in
            if location == .library { titleQuery = "" }
        }
    }

    /// The one Meetings page. A wide one has the page actions and the panes of `MeetingsPaneWidths`. A
    /// narrow one drops the action row, so its bar keeps Move and Ask, and shows one list level with a
    /// small preview. Rows, notices, the Today band, the menus and every key are the same.
    func browserPage(size: CGSize) -> some View {
        let width = size.width
        let context = makeFolderContext(width: width, height: size.height)
        let emptyLibrary = context.allSummary.count == 0 && appState.folders.isEmpty && !emptyStateHasFilters
        return TranscriberListScreen(search: {
            VStack(spacing: 0) {
                // At All meetings the action bar names the place, so no path stands above the bar.
                if context.location != .all && context.location != .library {
                    browserHeader(context, width: width)
                }
            }
            // A part that asks for more than the page would widen every part with it and push the
            // rows off their text line, so the header, the band and the panes each hold the width.
            .frame(width: width, alignment: .leading)
            // The explanation of Privacy lies over the list.
            .zIndex(TranscriberLayer.raised.zIndex)
        }) {
            FilingNoticeBar(appState: appState)
            meetingStartNotices
            if let problem = appState.meetingHookProblem {
                TranscriberNotice(
                    style: .warning,
                    title: "Your post-meeting script needs attention",
                    message: problem + " Meetings are still saved, but the script does not handle them.",
                    actionTitle: "Open settings",
                    action: { controller.openMeetingHookSettings() }
                )
                .padding(.top, TranscriberTheme.spacing8)
                .padding(.horizontal, TranscriberTheme.spacing16)
            }
            GeometryReader { room in
                todayAndList(context, size: size, room: room.size.height,
                             emptyLibrary: emptyLibrary)
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if panel.isOpen { folderActionPanelOverlay(context, paneWidth: width) }
        }
        .transcriberKeyMonitor(
            isActive: true,
            editorShortcuts: [MeetingsBottomEdge.askShortcut],
            fieldTakesSpace: todayTakesSpace(context),
            takesSideArrows: titleQuery.isEmpty && !panel.isOpen && !folderPathFocused && !chrome.panelResizeFocused,
            onTypeSelect: { characters in
                guard !folderPathFocused, !panel.isOpen,
                      folderTypeSelect(characters, context: context) else { return false }
                pageReveals += 1
                return true
            }
        ) { command, focus in
            if chrome.panelResizeFocused, command == .shortcut(.leftArrow) || command == .shortcut(.rightArrow) {
                return false
            }
            let used = handleFolderKey(command, focus: focus, context: context)
            let moves: [TranscriberListCommand] = [.moveUp, .moveDown, .shortcut(.leftArrow), .shortcut(.rightArrow),
                                                   .shortcut(MeetingsBottomEdge.todayShortcut)]
            if used && moves.contains(command) { pageReveals += 1 }
            return used
        }
        .onChange(of: folderBarContent(context, width: width), initial: true) { _, content in
            chrome.bar = emptyLibrary ? nil : content
        }
        .onChange(of: chrome.primaryRequest) { _, _ in
            if context.settings.view == .timeline, let card = timelineMarkedCard(context) {
                activateTimeline(card)
            } else if let item = context.today?.selection { activateToday(item, context: context) }
            else if let card = restingReturnCard(context) { runTodayAction(todayRowAction(card).action, for: card) }
            else if let selection = context.selection { _ = folderOpen(selection, context: context) }
        }
        .onChange(of: chrome.actionsRequest) { _, _ in
            toggleActionPanel()
        }
        .onChange(of: chrome.secondaryRequest) { _, _ in
            guard context.selectedMeeting != nil else {
                showToast("Select a meeting to move it")
                return
            }
            runBarMove(in: folderActionSections(context: context))
        }
        .onChange(of: context.meetingOrder, initial: true) { _, order in chrome.meetingOrder = order }
        .onChange(of: context.visibleItems) { previous, current in
            if let next = FolderBrowserLogic.selectionAfterMove(appState.filingNotice?.movedMeetingID, stored: folderSelection,
                                                                from: previous, to: current) {
                folderSelection = next
            }
        }
        .onChange(of: folderFocus) { previous, current in
            if previous != nil && current == nil { endFolderEdit() }
        }
        .onAppear {
            MeetingsFolderBrowserMemory.migrate(.standard)
            if let preset = folderRenderState {
                if let location = preset.location, location != appState.folderBrowserLocation {
                    controller.openFolderBrowser(location)
                }
                if let query = preset.query { titleQuery = query }
                if let selection = preset.selection { folderSelection = selection }
                if let folder = appState.folders.first(where: { $0.id == preset.renaming }) {
                    folderEdit = TranscriberInlineEdit(cell: folder.id, original: folder.name)
                }
            }
            // The page also appears when the first meeting arrives. An open composer keeps the caret then.
            titleQueryFocused = !chrome.chatPanelOpen
            if let presetSearch { titleQuery = presetSearch }
            openPresetPanel()
            // A picture of the Export page opens it by the page button's own route.
            if openPanelPage == .export, let meeting = context.selectedMeeting { openExportPage(meeting) }
            chrome.bar = emptyLibrary ? nil : folderBarContent(context, width: width)
        }
        .onChange(of: chrome.chatPanelOpen) { _, open in
            if !open && !panel.isOpen { titleQueryFocused = true }
        }
    }

    /// The Today band over the list or the empty library. The band always stands at its own height.
    /// Where what is left under it is less than the list keeps, both scroll as one page, on which
    /// the list takes the whole room once the band has scrolled away.
    @ViewBuilder
    func todayAndList(_ context: FolderContext, size: CGSize,
                              room: CGFloat, emptyLibrary: Bool) -> some View {
        let listLeast = rem(TodayBandLayout.listLeastHeight)
        let band = todayBand(context, size: size, maximumHeight: room > 0 ? max(room - listLeast, 0) : nil)
            .fixedSize(horizontal: false, vertical: true)
            .frame(width: size.width, alignment: .leading)
            // The band stands over the list under it, so the line its edge draws while
            // held stays whole across the page instead of ending at the pane beside it.
            .zIndex(TranscriberLayer.raised.zIndex)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { todayBandHeight = $0 }
        let list = browserList(context, width: size.width, emptyLibrary: emptyLibrary)
        // Timeline carries today as its own row, so the band stands aside there and returns unchanged.
        if context.settings.view == .timeline {
            list
        } else if context.today != nil && MeetingsListLogic.pageScrollsAsOne(bandHeight: todayBandHeight, room: room,
                                                                      listLeast: listLeast) {
            ScrollViewReader { reader in
                // The page ends in the fade and "More below" as the lists do, since the list's own cue
                // lies below the window here. Its bar takes no width, so the page keeps its columns
                // when it starts to scroll.
                SidebarFadingScroll(surface: TranscriberTheme.backgroundBase,
                                    cue: .words(leadingInset: rem(TranscriberPageGrid.listTextInset))) {
                    VStack(spacing: 0) {
                        band.id(MeetingsPagePart.today)
                        list.frame(height: max(room, listLeast)).id(MeetingsPagePart.list)
                    }
                }
                .onChange(of: pageReveals) {
                    reader.scrollTo(todaySelection == nil ? MeetingsPagePart.list : .today, anchor: .top)
                }
            }
        } else {
            VStack(spacing: 0) {
                band
                list
            }
        }
    }

    @ViewBuilder
    func browserList(_ context: FolderContext, width: CGFloat, emptyLibrary: Bool) -> some View {
        if emptyLibrary {
            libraryEmptyState(showsModelControl: true)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            // The bar stands under the Today band, with the meetings it narrows.
            VStack(spacing: 0) {
                readingBar(context, width: width)
                readingList(context, width: width)
            }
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

    @ViewBuilder
    func folderPreviewPane(context: FolderContext) -> some View {
        if context.selectedMeeting != nil || context.selectedEvent != nil {
            MeetingsDetailPane(
                meeting: context.selectedMeeting,
                event: context.selectedEvent,
                folders: appState.folders,
                controller: controller,
                links: context.selectedMeeting.map { personLinks($0.id) } ?? [],
                searchTerms: TranscriberSearchHighlightLogic.terms(in: titleQuery),
                sessionMeetingID: sessionMeetingID,
                onCopySummary: { copySummary($0) }
            )
        } else if let folder = context.selectedFolder {
            FolderSummaryDetail(summary: folder.drawingNewest { meetingGlyph($0) }, now: context.now,
                                kindLabel: context.selection == .all ? "Library" : nil) { id in
                controller.showMeetingDocument(id: id)
            }
        } else {
            MeetingsNothingSelected()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(TranscriberTheme.backgroundBase)
        }
    }

    // MARK: FOLDER ICON VIEW

    /// The reason a level is empty, in the middle of its free room. It brings its own scroll view,
    /// so it never stands inside another one. An empty folder takes a meeting dropped anywhere in it.
    @ViewBuilder
    func folderEmptyState(context: FolderContext) -> some View {
        // The page actions or the narrow path row already name the default model.
        let placed = emptyState(showsModelControl: false).transcriberEmptyPlacement()
        if emptyCause == .folder {
            let spot = FolderDropSpot(surface: .emptyFolder, folderID: context.location.folderID)
            placed
                .contentShape(Rectangle())
                .background { TranscriberDropOutline(mark: appState.folderDrag.spotMark(spot)) }
                .folderDropPlate(session: appState.folderDrag) { FolderDropPlate(spot: spot, surface: .emptyFolder) }
        } else {
            placed
        }
    }

    // MARK: FOLDER NAVIGATION AND TOOLBAR

    func folderNavigate(to location: MeetingsFolderLocation) {
        // A name field that never got the keyboard would hold the keys of the next page.
        endFolderEdit()
        folderSelection = nil
        folderTypePrefix = ""
        controller.openFolderBrowser(location)
    }

    /// Opens a part of the path as a fresh page. A search and a person belong to the list they
    /// narrowed, so both end here, while the date range and the source stay as the page's own
    /// settings. A meeting opened from People or an activity feed leaves that page too, since its
    /// path names the Meetings library.
    func openPathPlace(_ location: MeetingsFolderLocation) {
        titleQuery = ""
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

    func folderGoEnclosing(context: FolderContext) -> Bool {
        guard let up = FolderBrowserLogic.enclosing(of: context.location, folders: appState.folders) else {
            return false
        }
        let cameFrom = context.location
        folderNavigate(to: up)
        if case .folder(let id) = cameFrom { folderSelection = .folder(id) }
        return true
    }

    func folderOpen(_ item: FolderBrowserItem, context: FolderContext) -> Bool {
        switch item {
        case .folder(let id):
            folderNavigate(to: .folder(id))
            return true
        case .all:
            folderNavigate(to: .all)
            return true
        case .unfiled:
            folderNavigate(to: .unfiled)
            return true
        case .meeting(let id):
            controller.showMeetingDocument(id: id)
            return true
        }
    }

    func folderCrumbSections(_ crumb: FolderBrowserCrumb, context: FolderContext) -> [TranscriberActionSection] {
        let choices = FolderBrowserLogic.menuChoices(
            for: crumb, location: context.location, folders: appState.folders, summaries: context.summaries)
        let destination: MeetingsFolderLocation
        switch crumb.kind {
        case .root: destination = .library
        case .folder(let id): destination = .folder(id)
        default: return []
        }
        let open = TranscriberAction(id: "open-place", title: "Open \(crumb.title)", symbol: crumb.kind == .root ? "person.wave.2" : "folder") {
            openPathPlace(destination)
        }
        let actions = [open] + choices.map { choice in
            let count: Int?
            switch choice.location {
            case .all, .library: count = context.rows.count
            case .unfiled: count = context.summaries.first { $0.id == nil }?.count
            case .folder(let id): count = context.summaries.first { $0.id == id }?.count
            }
            let title = count.map { "\(choice.title) (\($0))" } ?? choice.title
            return TranscriberAction(
                id: "crumb-\(folderGridID(folderItem(for: choice.location)))",
                title: title,
                symbol: choice.location == .all ? "calendar" : choice.location == .unfiled ? "tray" : "folder",
                isChosen: choice.isChosen
            ) {
                openPathPlace(choice.location)
            }
        }
        return [TranscriberActionSection(id: "crumb-\(crumb.id)-folders",
                                    title: crumb.kind == .root ? "Meetings" : crumb.title,
                                    actions: actions)]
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

    func folderActionSections(context: FolderContext) -> [TranscriberActionSection] {
        let _ = PerformanceCounters.count(.meetingsActionTreeBuilds)
        // Every width and zoom builds this one list, whatever the page's action row also offers.
        var own: [TranscriberActionSection] = []
        var export: [TranscriberActionSection] = []
        if let meeting = context.selectedMeeting {
            own = meetingSections(meeting)
            export = [TranscriberActionSection(id: "export", actions: [
                TranscriberAction(id: "export", title: "Export", symbol: "square.and.arrow.up",
                                  children: exportSections(meeting)),
            ])]
        } else if let event = context.selectedEvent {
            own = eventSections(event)
        }
        var sections: [TranscriberActionSection] = []
        sections.append(TranscriberActionSection(id: "view", title: "View", actions: folderViewActions(context)))
        sections.append(TranscriberActionSection(id: "new", title: "New", actions: [
            TranscriberAction(id: "new-folder", title: "New folder", symbol: "folder.badge.plus") {
                createFolder(parent: context.location.folderID)
            },
        ]))
        sections.append(TranscriberActionSection(id: "sort-by", title: "Sort by",
                                            actions: folderSortMenuSections(context.settings.sort).first?.actions ?? []))
        sections.append(TranscriberActionSection(id: "order", title: "Order",
                                            actions: folderSortMenuSections(context.settings.sort).last?.actions ?? []))
        sections.append(TranscriberActionSection(id: "defaults", actions: [
            TranscriberAction(id: "folder-use-defaults", title: "Use as defaults", symbol: "pin") {
                useFolderSettingsAsDefaults()
            },
        ]))
        sections.append(TranscriberActionSection(id: "screen", title: "Meetings", actions: screenActions()))
        sections.append(contentsOf: DashboardSidebarCommand.panelSections(dashboardSidebar, setUpAgain: { controller.showOnboardingAgain() }))
        return Self.panelOrder(meeting: own, export: export, page: sections)
    }

    /// The panel's one order: what acts on the marked item, Export, the page's sections from View
    /// on, and the meeting's destructive rows last.
    static func panelOrder(meeting: [TranscriberActionSection], export: [TranscriberActionSection],
                           page: [TranscriberActionSection]) -> [TranscriberActionSection] {
        meeting.filter { $0.id != "delete" } + export + page + meeting.filter { $0.id == "delete" }
    }

    func folderViewActions(_ context: FolderContext) -> [TranscriberAction] {
        var actions = FolderBrowserViewMode.allCases.map { mode in
            TranscriberAction(
                id: "folder-view-\(mode.rawValue)",
                title: mode.label,
                symbol: mode.symbol,
                shortcut: mode.shortcut,
                isChosen: mode == context.settings.view
            ) {
                setFolderView(mode)
            }
        }
        actions.append(MeetingsActivityActions.dateRange(availableFilters, current: selectedFilter,
                                                        label: { $0.label }) { selectedFilter = $0 })
        if let today = context.today, !today.overview.isEmpty {
            let stop = TodayTimelineStop.resolved(storedRows: today.storedRows, isFolded: today.isFolded)
            actions.append(TranscriberAction(id: "today-rows-two", title: "Show today in 2 rows",
                                             symbol: "rectangle.topthird.inset.filled",
                                             isChosen: stop == .twoRows) { setTodayStop(.twoRows) })
            actions.append(TranscriberAction(id: "today-rows-one", title: "Show today in 1 row",
                                             symbol: "rectangle.bottomthird.inset.filled",
                                             isChosen: stop == .oneRow) { setTodayStop(.oneRow) })
            actions.append(TranscriberAction(id: "today-fold", title: TodayFinishedGroupLogic.foldTitle(isFolded: today.isFolded),
                                             symbol: today.isFolded ? "chevron.down" : "chevron.up") { toggleTodayFold(today) })
        }
        return actions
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

    func folderActionPanelOverlay(_ context: FolderContext, paneWidth: CGFloat) -> some View {
        let title = context.selectedMeeting?.title ?? context.selectedEvent?.title ?? context.locationTitle
        return actionPanelOverlay(root: folderActionSections(context: context), title: title, paneWidth: paneWidth)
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
                    width: width,
                    header: AnyView(TranscriberActionSectionHeader(title: title)),
                    listedSections: panel.currentSections(root: root),
                    onRun: { run($0) }
                )
                .transcriberActionPanelInset()
            }
        }
        .onChange(of: panel.query) { _, _ in panel.selection = nil }
    }

    /// What Return does for the marked stop of the band or the marked item of the browser.
    func folderPrimaryTitle(_ context: FolderContext) -> String? {
        if context.settings.view == .timeline, let card = timelineMarkedCard(context) {
            if case .meeting = card.id {
                return ownsRecording(card) ? "Open notes" : "Open meeting"
            }
            return card.event.map { eventPrimary($0).label }
        }
        return todayPrimaryTitle(context)
            ?? restingReturnCard(context)?.event.map { eventPrimary($0).label }
            ?? recordingRowTitle(context)
            ?? FolderBrowserLogic.primaryActionTitle(selection: context.selection)
    }

    /// The bar and Command-K name the same action for the meeting that records.
    func recordingRowTitle(_ context: FolderContext) -> String? {
        guard let id = context.selectedMeeting?.id, id == appState.recordingMeetingID else { return nil }
        return "Open notes"
    }

    /// The bar: the place, the primary action and Actions. On a wide page Move and Ask stand in the page
    /// action row and leave the bar. A narrow page has no such row, so its bar keeps them and counts
    /// the list where the path row has no room to.
    func folderBarContent(_ context: FolderContext, width: CGFloat) -> MeetingsActionBarContent {
        var content = MeetingsActionBarContent(title: context.locationTitle, detail: nil, toast: toast,
                                               primaryLabel: folderPrimaryTitle(context))
        content.asksInWindow = true
        // A search without a match keeps the main action in its place, dim, as Move is beside it.
        if content.primaryLabel == nil, context.entries.isEmpty,
           !titleQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            content.primaryLabel = "Open meeting"
            content.primaryEnabled = false
        }
        content.showsAsk = false
        // Move keeps its place with nothing selected, so the bar does not shift as the marker moves.
        // The bar draws the action row's own Move, so the two can never disagree on when it is on.
        content.secondaryLabel = "Move"
        content.secondaryShortcut = MeetingsBottomEdge.moveShortcut
        content.secondaryEnabled = context.selectedMeeting != nil
        return content
    }

    // MARK: FOLDER KEYBOARD

    func folderTypeSelect(_ characters: String, context: FolderContext) -> Bool {
        guard !characters.isEmpty,
              characters.allSatisfy({ $0.isLetter || $0.isNumber || $0 == " " }) else { return false }
        // Space opens or folds the marked stop of the Today band, as it does from the search field.
        if FolderBrowserLogic.spaceBelongsToToday(characters, selection: context.today?.selection) { return false }
        if Date().timeIntervalSince(folderTypeLastAt) > 1.0 { folderTypePrefix = "" }
        folderTypeLastAt = Date()
        folderTypePrefix += characters
        let items = context.visibleItems
        let titles = items.map { item -> String in
            switch item {
            case .folder(let id): return appState.folders.first { $0.id == id }?.name ?? ""
            case .all: return "All meetings"
            case .unfiled: return "Unfiled"
            case .meeting(let id): return context.meetingsByID[id]?.title ?? ""
            }
        }
        let current = context.chosen.flatMap { items.firstIndex(of: $0) }
        guard let index = FolderBrowserLogic.typeSelectIndex(titles: titles, prefix: folderTypePrefix, from: current) else {
            return true
        }
        folderSelection = items[index]
        return true
    }

    /// Whether Up has nothing left above it in the browser, so it goes on into the Today band.
    func isAtTop(_ context: FolderContext) -> Bool {
        let items = context.visibleItems
        // Nothing stands above a row nobody chose, so Up at rest goes on into the band.
        guard let chosen = context.chosen else { return true }
        if context.settings.view == .timeline { return chosen == items.first }
        if context.settings.view == .cards, let current = items.firstIndex(of: chosen) {
            return MeetingsReadingLayout.gridTarget(current, counts: context.groups.map(\.rows.count),
                                                    columns: context.cardColumns, direction: .up) == nil
        }
        return chosen == items.first
    }

    func folderMove(_ offset: Int, context: FolderContext) -> Bool {
        if offset < 0, let last = context.today?.order.last, isAtTop(context) {
            todaySelection = last
            return true
        }
        if context.settings.view == .cards { return cardsMove(offset < 0 ? .up : .down, context: context) }
        if context.settings.view == .timeline { return timelineMove(offset < 0 ? .up : .down, context: context) }
        let order = context.visibleItems
        guard !order.isEmpty else { return false }
        if let next = TranscriberListSelection.moved(context.chosen, in: order, by: offset) {
            folderSelection = next
        }
        return true
    }

    /// One arrow move in Cards. At rest the first arrow marks the first card.
    func cardsMove(_ direction: TranscriberTileGridDirection, context: FolderContext) -> Bool {
        let items = context.visibleItems
        guard !items.isEmpty else { return false }
        guard let current = context.chosen.flatMap({ items.firstIndex(of: $0) }) else {
            folderSelection = items.first
            return true
        }
        if let next = MeetingsReadingLayout.gridTarget(current, counts: context.groups.map(\.rows.count),
                                                       columns: context.cardColumns, direction: direction) {
            folderSelection = items[next]
        }
        return true
    }

    /// Left and Right walk the cards of a row. Desk keeps them for its reading area.
    func folderSideArrow(_ direction: TranscriberTileGridDirection, context: FolderContext) -> Bool {
        switch context.settings.view {
        case .cards: return cardsMove(direction, context: context)
        case .timeline: return timelineMove(direction, context: context)
        case .desk: return false
        }
    }

    func handleFolderKey(_ command: TranscriberListCommand, focus: TranscriberKeyRouting.Focus,
                                 context: FolderContext) -> Bool {
        // The whole action tree of the panel costs more than a key that never reads it, so it is
        // built on demand and once per key, on the paths that read it: the open panel and a key
        // that may be an action's shortcut. A plain arrow builds none of it.
        var builtRoot: [TranscriberActionSection]?
        func root() -> [TranscriberActionSection] {
            if let builtRoot { return builtRoot }
            let sections = folderActionSections(context: context)
            builtRoot = sections
            return sections
        }
        if let used = handleOpenSurfaceKey(command, root: root) { return used }
        if folderPathFocused, FolderBrowserLogic.pathKeeps(command) { return false }
        // The resize edge steps between its stops with Up and Down while it holds the keyboard.
        if todayResizeFocused {
            switch command {
            case .moveUp, .moveDown: return false
            default: break
            }
        }
        if context.settings.view == .timeline,
           let handled = handleTimelineKey(command, context: context) { return handled }
        if let handled = handleTodayKey(command, focus: focus, context: context) { return handled }
        switch command {
        case .moveUp: return folderMove(-1, context: context)
        case .moveDown: return folderMove(1, context: context)
        case .activate:
            guard let selection = context.selection else { return false }
            return folderOpen(selection, context: context)
        case .escape:
            return handlePageEscape()
        case .itemMenu:
            guard let selection = context.selection else { return false }
            return TranscriberSecondaryClickRegistry.shared.trigger(itemID: folderGridID(selection))
        case .shortcut(let shortcut):
            if shortcut == MeetingsBottomEdge.askShortcut { controller.showMeetingChatWindow(); return true }
            if focus == .multiLineEditor { return false }
            if shortcut == MeetingsBottomEdge.actionsShortcut { toggleActionPanel(); return true }
            if shortcut == MeetingsBottomEdge.personShortcut, let id = context.selectedMeeting?.id {
                return TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == TranscriberAvatarStack.triggerID(meetingID: id, index: 0) }, in: NSApp.keyWindow)
            }
            if shortcut == FolderBrowserLogic.backShortcut { folderStepBack(); return true }
            if shortcut == FolderBrowserLogic.forwardShortcut { folderStepForward(); return true }
            if shortcut == FolderBrowserLogic.enclosingShortcut { return folderGoEnclosing(context: context) }
            if shortcut == FolderBrowserLogic.openShortcut {
                guard let selection = context.selection else { return false }
                return folderOpen(selection, context: context)
            }
            if shortcut == .leftArrow { return folderSideArrow(.left, context: context) }
            if shortcut == .rightArrow { return folderSideArrow(.right, context: context) }
            if let action = TranscriberActionPanelLogic.action(for: shortcut, in: root()) {
                run(action)
                return true
            }
            return false
        }
    }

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
                if let email = selected.emailAddress { Text(email).foregroundStyle(TranscriberTheme.textSecondary) }
                if meetings.isEmpty { Text("No meetings found.").foregroundStyle(TranscriberTheme.textSecondary) }
                ForEach(meetings) { meeting in
                    Button {
                        if let id = Int64(meeting.sourceID) { controller.showMeetingDocument(id: id) }
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                                Text(meeting.title).font(TranscriberTheme.headline())
                                Text(TranscriberDateFormatting.listDateTime(meeting.date))
                                    .font(TranscriberTheme.caption()).foregroundStyle(TranscriberTheme.textSecondary)
                            }
                            Spacer()
                            TranscriberIcon(.caretRight, size: TranscriberTheme.glyphSmall).foregroundStyle(TranscriberTheme.textSecondary)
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
                            .font(TranscriberTheme.headline())
                            .foregroundStyle(TranscriberTheme.warningText)
                        if duplicates.count == 100 {
                            Text("Showing the first 100 pairs.").font(TranscriberTheme.caption()).foregroundStyle(TranscriberTheme.textSecondary)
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
                    Text("No people found.").foregroundStyle(TranscriberTheme.textSecondary)
                } else {
                    if people.count == 100 {
                        Text("Showing the first 100 people. Search to narrow the list.").font(TranscriberTheme.caption()).foregroundStyle(TranscriberTheme.textSecondary)
                    }
                    LazyVStack(spacing: 0) {
                        ForEach(people, id: \.participantIdentifier) { person in
                            Button { selected = person } label: {
                                HStack {
                                    PeopleMonogram(name: person.displayName)
                                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                                        Text(person.displayName).font(TranscriberTheme.headline())
                                        if let email = person.emailAddress {
                                            Text(email).font(TranscriberTheme.caption()).foregroundStyle(TranscriberTheme.textSecondary)
                                        }
                                    }
                                    Spacer()
                                    TranscriberIcon(.caretRight, size: TranscriberTheme.glyphSmall).foregroundStyle(TranscriberTheme.textSecondary)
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
        .confirmationDialog("Merge these people?", isPresented: Binding(get: { candidate != nil }, set: { if !$0 { candidate = nil } }), titleVisibility: .visible, presenting: candidate) { pair in
            Button("Merge as \(pair.first.displayName)") { Task { await merge(pair, keep: pair.first) } }
            Button("Merge as \(pair.second.displayName)") { Task { await merge(pair, keep: pair.second) } }
            Button("Cancel", role: .cancel) { candidate = nil }
        } message: { pair in
            Text("Choose a name for the merged person. Their meetings and email addresses will be combined. You can undo this from Merged people.")
        }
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

    /// Whether Return runs the next Today card: the card is drawn, it has an action, and neither
    /// the band nor the browser holds a choice.
    static func returnRunsNextCard(chosen: FolderBrowserItem?, todaySelection: MeetingsListItemID?,
                                   isFolded: Bool, action: TodayCardAction) -> Bool {
        chosen == nil && todaySelection == nil && !isFolded && action != .none
    }
}

// MARK: - 11. MERGED BROWSER
extension MeetingsView {
    /// The shared Export page for the document the preview shows: the notes, or the transcript of a
    /// meeting that has none, then the full meeting.
    func exportSections(_ meeting: MeetingRecord) -> [TranscriberActionSection] {
        let current: MeetingExportContent = MeetingsDetailPane.summaryTitle(meeting) == "Transcript" ? .transcript : .notes
        return MeetingExporter.exportSections(currentContent: current) { choice in
            MeetingExporter.export(meeting: meeting, content: choice.content, format: choice.format,
                                   notesOverride: choice.content == .notes
                                       ? MeetingDetailView.notesExportOverride(for: meeting) : nil,
                                   speakerNames: controller.speakerDisplayNames(meetingID: meeting.id))
        }
    }

    @ViewBuilder
    func browserHeader(_ context: FolderContext, width: CGFloat) -> some View {
        // The narrow path ends at the place, so the selected title never folds the places away.
        // A folder chosen below this place, as the enclosing key leaves it chosen, stands at
        // the end of the path while the walk holds no meeting choice, so the part opens it.
        let storedFolder: FolderBrowserItem? = if case .folder = folderSelection { folderSelection } else { nil }
        let crumbs = FolderBrowserLogic.crumbs(location: context.location,
                                               selection: context.isNarrow ? nil : (context.chosen ?? storedFolder),
                                               folders: appState.folders, summaries: context.summaries,
                                               meetings: context.rows)
        let rows = context.location == .library ? context.rows : context.entries.meetings
        let duration = FolderBrowserLogic.recordedLabel(rows.reduce(0) { $0 + $1.durationSeconds }) ?? "0m"
        let meta = "\(FolderBrowserLogic.countLabel(rows.count)) · \(duration)"
        let zoom = TranscriberTheme.zoom.factor
        let inputs = MeetingsHeaderInputs(
            announcements: appState.libraryAnnouncements,
            crumbs: crumbs, meta: meta, isNarrow: context.isNarrow, location: context.location,
            zoomFactor: zoom, summaries: MeetingsSharedArray(context.summaries), rowsCount: context.rows.count)
        MeetingsHeaderShell(inputs: inputs, counterScope: counterScope) { inputs in
            TranscriberPathBar(crumbs: inputs.crumbs, meta: inputs.isNarrow ? "" : inputs.meta,
                               visits: appState.pageVisits,
                               onFocusChange: { folderPathFocused = $0 }, onOpen: openPathPlace,
                               onBack: folderStepBack, onForward: folderStepForward,
                               menuSections: { folderCrumbSections($0, context: context) }) {
                EmptyView()
            }
        }.equatable()
    }

    func personLinks(_ id: Int64) -> [TranscriberPersonLink] {
        (appState.browserPeople[id] ?? []).map { person in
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
    /// The meetings of the place in their date groups. The root lists places alone, so Desk and
    /// Cards take the whole library there.
    func readingGroups(view: FolderBrowserViewMode, location: MeetingsFolderLocation, rows: [FolderMeetingRow],
                       entries: FolderBrowserEntries, sort: FolderSort, now: Date,
                       scope: String = "") -> [MeetingsReadingLayout.Group] {
        guard view != .timeline else { return [] }
        return placeMemory.readingGroups(location == .library ? rows : entries.meetings,
                                         by: view == .desk ? .desk : .cards, sort: sort, now: now,
                                         scope: scope)
    }

    func readingBar(_ context: FolderContext, width: CGFloat) -> some View {
        let isPrivate = appState.privateMode
        return VStack(spacing: 0) {
            MeetingsReadingBar(
                placeholder: folderSearchPlaceholder, query: $titleQuery, isFocused: $titleQueryFocused,
                matchTotal: TranscriberMatchCount.total(matchCounts.values),
                count: FolderBrowserLogic.countLabel(
                    context.settings.view == .timeline
                        ? (context.timeline?.scopedMeetingCount ?? context.visibleItems.count)
                        : context.visibleItems.count), width: width,
                filterSections: readingFilterSections(context), view: context.settings.view,
                onPickView: { setFolderView($0) }
            ) {
                MeetingsAllFoldersButton { controller.openFoldersPage() }
                if let person = personFilter {
                    MeetingsFilterChip(title: person.displayName) { personFilter = nil }
                }
                if selectedFilter != .all {
                    MeetingsFilterChip(title: selectedFilter.label) { selectedFilter = .all }
                }
                if appState.meetingOriginFilter != .all {
                    MeetingsFilterChip(title: appState.meetingOriginFilter.label) {
                        controller.filterMeetings(origin: .all)
                    }
                }
                if isPrivate {
                    TranscriberPrivacyControl(appState: appState, controller: controller)
                }
            }
            .transcriberWindowDragArea()
            .dashboardReachesTopEdge()
            // The bubble of Privacy lies over the note under the bar.
            .zIndex(TranscriberLayer.raised.zIndex)
            if isPrivate {
                TranscriberPrivacyNote()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, TranscriberTheme.spacing16)
                    .padding(.vertical, TranscriberTheme.spacing8)
                    .overlay(alignment: .bottom) { TranscriberDivider(tone: .list) }
            }
        }
    }

    /// Sort, date range, scope, sources, People and Privacy, which the bar keeps behind Filter.
    /// Timeline always stands in time order, so its sort rests and says so.
    func readingFilterSections(_ context: FolderContext) -> [TranscriberActionSection] {
        var sections = context.settings.view == .timeline
            ? [TranscriberActionSection(id: "sort-by", title: "Sort by", actions: [
                TranscriberAction(id: "timeline-sort", title: "Sorted by time", symbol: "clock",
                                  isEnabled: false,
                                  subtitle: "Timeline always shows meetings in time order") {},
            ])]
            : folderSortMenuSections(context.settings.sort)
        sections.append(TranscriberActionSection(id: "date", title: "Date", actions: [
            MeetingsActivityActions.dateRange(availableFilters, current: selectedFilter,
                                              label: { $0.label }) { selectedFilter = $0 },
        ]))
        sections += scopeSections(showsMeetings: true, location: context.location)
        sections.append(TranscriberActionSection(id: "privacy", actions: [
            TranscriberAction(id: "privacy", title: "Privacy", symbol: "eye.slash",
                              mark: appState.privateMode ? .on : .off) {
                controller.setPrivateMode(!appState.privateMode)
            },
        ]))
        return sections
    }

    @ViewBuilder
    func readingList(_ context: FolderContext, width: CGFloat) -> some View {
        if context.settings.view == .timeline {
            timelineList(context, width: width)
        } else if context.groups.isEmpty {
            folderEmptyState(context: context)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            let source = readingSource(context, width: width)
            if context.settings.view == .cards {
                MeetingsCardsGrid(source: source, width: width)
                    .id(pathVisits)
            } else {
                HStack(spacing: 0) {
                    MeetingsDeskList(source: source)
                        .frame(width: MeetingsDeskMetrics.listWidth(page: width, chosenWidth: chosenDeskListWidth))
                        .overlay(alignment: .trailing) {
                            if context.showsPane { deskListDivider(page: width) }
                        }
                        // The edge stands half over the reading area, so the list draws over it
                        // and the whole edge stays grabbable.
                        .zIndex(TranscriberLayer.raised.zIndex)
                    if context.showsPane {
                        TranscriberDivider(orientation: .vertical, tone: .list)
                        readingPane(context)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    }
                }
                .id(pathVisits)
            }
        }
    }

    /// The Desk list's trailing edge. A pull previews the list and the reading area beside it
    /// and the release stores the width in unzoomed points.
    func deskListDivider(page: CGFloat) -> some View {
        let store = TranscriberPanelWidthStore.live
        let factor = TranscriberTheme.zoom.factor
        let shown = MeetingsDeskMetrics.listWidth(page: page, chosenWidth: chosenDeskListWidth)
        return TranscriberPanelWidthDivider(
            value: shown,
            minimum: rem(MeetingsDeskMetrics.listMinimum),
            maximum: MeetingsDeskMetrics.listPullMaximum(page: page, factor: factor),
            standard: MeetingsDeskMetrics.listWidth(page: page),
            label: "Desk list width",
            previewValue: folderRenderState?.previewDeskListWidth == nil ? nil : shown,
            previewHeldY: folderRenderState?.previewHeldY.map { rem($0) },
            onPreview: { drawn in
                deskListWidthPreview = drawn.map { factor > 0 ? $0 / factor : $0 }
            },
            onCommit: { drawn in
                if factor > 0 { store.setWidth(drawn / factor, panel: TranscriberPanelWidthID.meetingsDeskList) }
                deskListWidthPreview = nil
            },
            onReset: {
                store.clear(panel: TranscriberPanelWidthID.meetingsDeskList)
                deskListWidthPreview = nil
            },
            onFocusChange: { focused in chrome.panelResizeFocused = focused })
            .offset(x: rem(TranscriberPaneDividerMetrics.verticalEdgeWidth) / 2)
    }

    func readingSource(_ context: FolderContext, width: CGFloat) -> MeetingsReadingSource {
        // Read here, so a tick draws the rows again.
        _ = readingRevision
        _ = readingMemory.revision
        let records = Dictionary(appState.meetingRows.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let announcements = appState.libraryAnnouncements
        let memory = readingMemory
        let folders = appState.folders
        let entry: (Int64) -> MeetingsReadingMemory.Entry? = { id in
            memory.entry(id: id, known: records[id], announcements: announcements) { controller.meetingToDraw(id: id) }
        }
        let prefetch: ([Int64]) -> Void = { ids in
            for id in ids {
                _ = memory.entry(id: id, known: records[id], announcements: announcements) {
                    controller.meetingToDraw(id: id)
                }
            }
        }
        var markedID: Int64?
        if case .meeting(let id)? = context.today?.selectedCard?.id {
            markedID = id
        } else if case .meeting(let id)? = context.settings.view == .desk ? context.selection : context.chosen {
            markedID = id
        }
        let opensOnClick = MeetingsDeskMetrics.isFolded(page: width)
        return MeetingsReadingSource(
            groups: context.groups, now: context.now, markedID: markedID, matchCounts: matchCounts,
            entry: entry, record: { records[$0] }, prefetch: prefetch,
            links: { personLinks($0) },
            marks: { readingMarks($0, now: context.now) },
            folderName: { id in folders.first { $0.id == id }?.name ?? "Unfiled" },
            menuSections: { id in entry(id).map { meetingSections($0.record) } ?? [] },
            select: { id in
                folderSelection = .meeting(id)
                if opensOnClick { controller.showMeetingDocument(id: id) }
            },
            mark: { folderSelection = .meeting($0) },
            open: { controller.showMeetingDocument(id: $0) },
            drag: appState.folderDrag,
            menuClosed: { titleQueryFocused = true }
        )
    }

    func readingMarks(_ meeting: MeetingRecord, now: Date) -> [TranscriberListAccessory] {
        MeetingsListLogic.accessories(for: meeting, folderName: nil,
                                      recordingIsLive: MeetingsRecordingOwnership.isLive(meeting, liveMeetingID: sessionMeetingID),
                                      isStarting: appState.isMeetingStarting,
                                      isPaused: appState.isMeetingRecordingPaused,
                                      fixedColumns: true)
    }

    /// The chosen meeting. Notes without a summary, decisions or action items, an agenda, a
    /// transcript and an event draw as the preview does.
    @ViewBuilder
    func readingPane(_ context: FolderContext) -> some View {
        if let meeting = context.selectedMeeting,
           let entry = readingMemory.entry(id: meeting.id, known: meeting,
                                           announcements: appState.libraryAnnouncements, read: { meeting },
                                           priority: true),
           entry.notes.hasParts {
            MeetingsReadingArea(
                entry: entry,
                links: personLinks(meeting.id),
                marks: readingMarks(meeting, now: context.now),
                folderName: MeetingsListLogic.folderFact(meeting.folderID, folders: appState.folders),
                searchTerms: TranscriberSearchHighlightLogic.terms(in: titleQuery),
                onCopySummary: { copySummary($0) },
                onToggle: { toggleTask(of: entry.record, line: $0) }
            )
        } else {
            folderPreviewPane(context: context)
        }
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
    /// The two weeks of the place in Timeline: the scoped meetings as records, and the calendar
    /// events of the library scope that the app holds for the Today band.
    func timelineResult(location: MeetingsFolderLocation, entries: FolderBrowserEntries,
                        rows: [FolderMeetingRow], now: Date) -> MeetingsTimeline {
        let scoped = location == .library ? rows : entries.meetings
        let byID = Dictionary(appState.meetingRows.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let meetings = scoped.compactMap { byID[$0.id] }
        let scope = MeetingsListLogic.todayBandScope(at: effectiveFolderLocation, query: titleQuery,
                                                     filtersPerson: personFilter != nil)
        return MeetingsTimelineLayout.build(
            meetings: meetings,
            events: scope == .library ? appState.todayBandEvents : [],
            knownAs: appState.calendarMeetingNames,
            recordingID: appState.recordingMeetingID,
            isStarting: appState.isMeetingStarting && !appState.isMeetingRecording,
            now: now)
    }

    @ViewBuilder
    func timelineList(_ context: FolderContext, width: CGFloat) -> some View {
        if let timeline = context.timeline, timeline.isEmpty, timeline.scopedMeetingCount == 0 {
            folderEmptyState(context: context)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            HStack(spacing: 0) {
                MeetingsTimelineList(
                    source: timelineSource(context, width: width),
                    accessNotice: context.today?.accessNotice,
                    onGrantAccess: { Task { await controller.grantCalendarAccess() } },
                    onDismissAccess: { controller.updateConfig { $0.showCalendarAccessRow = false } },
                    isPullingWidth: meetingsPreviewWidthPreview != nil)
                if context.showsPane {
                    TranscriberDivider(orientation: .vertical, tone: .list)
                    timelinePane(context, width: width)
                        .overlay(alignment: .leading) { timelinePaneDivider(page: width) }
                }
            }
        }
    }

    func timelineSource(_ context: FolderContext, width: CGFloat) -> MeetingsTimelineSource {
        // Read here, so a tick and a landed batch draw the pane again.
        _ = readingRevision
        _ = readingMemory.revision
        let opensOnClick = MeetingsDeskMetrics.isFolded(page: width)
        let chosenID: TodayCardID?
        if let eventID = timelineEventSelection, context.timeline?.card(.event(eventID)) != nil {
            chosenID = .event(eventID)
        } else if case .meeting(let id)? = context.chosen {
            chosenID = .meeting(id)
        } else {
            chosenID = nil
        }
        return MeetingsTimelineSource(
            timeline: context.timeline ?? MeetingsTimeline(
                weeks: [], windowStartHour: 8, windowEndHour: 18),
            now: context.now,
            recordingID: appState.recordingMeetingID,
            isPaused: appState.isMeetingRecordingPaused,
            recordedTime: appState.meetingRecordedTime,
            markedID: context.timelineMarkedID,
            chosenID: chosenID,
            isSearching: personFilter != nil
                || !titleQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            menuSections: { todayMenuSections($0) },
            rowAction: { todayRowAction($0) },
            captureMode: { todayCaptureMode($0) },
            select: { card in
                switch card.id {
                case .meeting(let id):
                    folderSelection = .meeting(id)
                    if opensOnClick { controller.showMeetingDocument(id: id) }
                case .event(let id):
                    browserSelection = nil
                    timelineEventSelection = id
                }
            },
            mark: { card in
                switch card.id {
                case .meeting(let id):
                    folderSelection = .meeting(id)
                case .event(let id):
                    browserSelection = nil
                    timelineEventSelection = id
                }
            },
            open: { controller.showMeetingDocument(id: $0) },
            runRowAction: { card, row in runTodayAction(row.action, for: card) },
            setCaptureMode: { card, mode in setCaptureMode(mode, for: card) },
            menuClosed: { titleQueryFocused = true })
    }

    /// The card the Timeline pane, the bar and the panel act on.
    func timelineMarkedCard(_ context: FolderContext) -> TodayCard? {
        context.timelineMarkedID.flatMap { context.timeline?.card($0) }
    }

    /// The Timeline pane's leading edge. A pull previews the pane and the day rows beside it
    /// and the release stores the width in unzoomed points.
    func timelinePaneDivider(page: CGFloat) -> some View {
        let store = TranscriberPanelWidthStore.live
        let factor = TranscriberTheme.zoom.factor
        let mainLeast = MeetingsDeskMetrics.mainLeastWidth(factor: factor)
        let shown = MeetingsDeskMetrics.previewWidth(
            page: page, factor: factor, chosenWidth: chosenMeetingsPreviewWidth, mainLeast: mainLeast)
        return TranscriberPanelWidthDivider(
            value: shown,
            minimum: rem(MeetingsDeskMetrics.previewMinimum),
            maximum: MeetingsDeskMetrics.previewPullMaximum(page: page, factor: factor, mainLeast: mainLeast),
            standard: MeetingsDeskMetrics.previewWidth(
                page: page, factor: factor, chosenWidth: nil, mainLeast: mainLeast),
            side: .trailing,
            label: "Timeline pane width",
            previewValue: folderRenderState?.previewPaneWidth == nil ? nil : shown,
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

    /// The chosen meeting with its reading parts, an event with the present event preview, and
    /// nothing chosen with the present nothing selected state.
    @ViewBuilder
    func timelinePane(_ context: FolderContext, width: CGFloat) -> some View {
        let factor = TranscriberTheme.zoom.factor
        let paneWidth = MeetingsDeskMetrics.previewWidth(
            page: width, factor: factor, chosenWidth: chosenMeetingsPreviewWidth,
            mainLeast: MeetingsDeskMetrics.mainLeastWidth(factor: factor))
        if let record = context.selectedMeeting,
           let entry = readingMemory.entry(id: record.id, known: record,
                                           announcements: appState.libraryAnnouncements,
                                           read: { record }, priority: true),
           entry.notes.hasParts || !entry.notes.rest.isEmpty {
            MeetingsTimelinePane(
                record: entry.record,
                notes: entry.notes,
                links: personLinks(entry.record.id),
                folderName: MeetingsListLogic.folderFact(entry.record.folderID, folders: appState.folders),
                searchTerms: TranscriberSearchHighlightLogic.terms(in: titleQuery),
                storedWidth: chosenMeetingsPreviewWidth == nil ? nil : paneWidth,
                onToggle: { toggleTask(of: entry.record, line: $0) },
                onOpen: { controller.showMeetingDocument(id: entry.record.id) })
        } else {
            folderPreviewPane(context: context)
                .frame(width: paneWidth)
        }
    }

    /// Return on a Timeline card: a meeting opens, an event runs its primary action. A click on
    /// an event only chooses it, so it never joins by a click.
    func activateTimeline(_ card: TodayCard) {
        if case .meeting(let id) = card.id {
            controller.showMeetingDocument(id: id)
        } else {
            runTodayAction(todayRowAction(card).action, for: card)
        }
    }

    func setTimelineSelection(_ id: TodayCardID) {
        switch id {
        case .meeting(let meetingID):
            folderSelection = .meeting(meetingID)
        case .event(let eventID):
            browserSelection = nil
            timelineEventSelection = eventID
        }
    }

    /// One arrow move in Timeline. At rest the first arrow marks the first card.
    func timelineMove(_ direction: TranscriberTileGridDirection, context: FolderContext) -> Bool {
        guard let timeline = context.timeline else { return false }
        let current: TodayCardID?
        if let eventID = timelineEventSelection, timeline.card(.event(eventID)) != nil {
            current = .event(eventID)
        } else if case .meeting(let id)? = context.chosen {
            current = .meeting(id)
        } else {
            current = nil
        }
        guard let target = MeetingsTimelineLayout.target(in: timeline, current: current, direction: direction)
        else { return true }
        setTimelineSelection(target)
        return true
    }

    /// The keys of Timeline, or nil when the browser handles the command: Command-T still joins
    /// the next meeting from the Today rules, and view shortcuts still switch views.
    func handleTimelineKey(_ command: TranscriberListCommand, context: FolderContext) -> Bool? {
        switch command {
        case .moveUp: return timelineMove(.up, context: context)
        case .moveDown: return timelineMove(.down, context: context)
        case .shortcut(.leftArrow): return timelineMove(.left, context: context)
        case .shortcut(.rightArrow): return timelineMove(.right, context: context)
        case .activate:
            guard let card = timelineMarkedCard(context) else { return nil }
            activateTimeline(card)
            return true
        case .itemMenu:
            guard let id = context.timelineMarkedID else { return false }
            return TranscriberSecondaryClickRegistry.shared.trigger(
                itemID: TodayOverviewBand.menuItemID(id))
        default:
            return nil
        }
    }
}

// MARK: - 12. PRISTINE LIBRARY
extension MeetingsView {
    // MARK: PRISTINE LIBRARY

    /// The empty library draws one merged empty pane under the path. Folder creation stays in
    /// the actions, the total appears once in the footer and no separate preview pane says
    /// Nothing selected.
    func pristineLibraryPage(size: CGSize) -> some View {
        let context = makeFolderContext(width: size.width, height: size.height)
        return VStack(spacing: 0) {
            pristinePathHeader
            meetingStartNotices
            FilingNoticeBar(appState: appState)
            if context.today?.hasContent == true {
                todayBand(context, size: size, maximumHeight: nil)
                    .fixedSize(horizontal: false, vertical: true)
            }
            emptyState(showsModelControl: true).transcriberEmptyPlacement()
        }
        .background(TranscriberTheme.backgroundBase)
        .overlay(alignment: .bottomTrailing) {
            if panel.isOpen {
                TranscriberActionPanelState.overlay(root: pristineActionSections, panel: $panel)
            }
        }
        .transcriberKeyMonitor(isActive: true, editorShortcuts: [MeetingsBottomEdge.askShortcut],
                               fieldTakesSpace: todayTakesSpace(context)) { command, focus in
            if let used = handleOpenSurfaceKey(command, root: { pristineActionSections }) { return used }
            if folderPathFocused, FolderBrowserLogic.pathKeeps(command) { return false }
            if todayResizeFocused, command == .moveUp || command == .moveDown { return false }
            if chrome.panelResizeFocused, command == .shortcut(.leftArrow) || command == .shortcut(.rightArrow) {
                return false
            }
            return handleTodayKey(command, focus: focus, context: context) ?? handlePristineKey(command)
        }
        .onChange(of: pristineBarContent, initial: true) { _, content in
            chrome.bar = content
        }
        .onChange(of: folderFocus) { previous, current in
            if previous != nil && current == nil { endFolderEdit() }
        }
        .onChange(of: chrome.actionsRequest) { _, _ in toggleActionPanel() }
        .onChange(of: chrome.primaryRequest) { _, _ in
            controller.startQuickNoteMeeting(folderID: appState.selectedFolderID)
        }
        .onChange(of: chrome.secondaryRequest) { _, _ in
            controller.importAudioFile(folderID: appState.selectedFolderID)
        }
        .onAppear {
            chrome.bar = pristineBarContent
            openPresetPanel()
        }
    }

    /// The empty library has no row to walk, so its keys are the bar's, the panel's and the
    /// shortcuts the panel lists.
    func handlePristineKey(_ command: TranscriberListCommand) -> Bool {
        if let used = handleOpenSurfaceKey(command, root: { pristineActionSections }) { return used }
        switch command {
        case .escape: return handlePageEscape()
        case .shortcut(let shortcut):
            if shortcut == MeetingsBottomEdge.actionsShortcut { toggleActionPanel(); return true }
            if shortcut == MeetingsBottomEdge.askShortcut { controller.showMeetingChatWindow(); return true }
            guard let action = TranscriberActionPanelLogic.action(for: shortcut, in: pristineActionSections) else { return false }
            run(action)
            return true
        case .moveUp, .moveDown, .activate, .itemMenu: return false
        }
    }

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

    /// The path of an empty library names its place, in the row every other place has.
    var pristinePathHeader: some View {
        let crumbs = FolderBrowserLogic.crumbs(location: pristineLocation, selection: nil, folders: appState.folders,
                                               summaries: [], meetings: [])
            .map { FolderBrowserCrumb(kind: $0.kind, title: $0.title, symbol: $0.symbol, isLocation: $0.isLocation, hasMenu: false) }
        return TranscriberPathBar(crumbs: crumbs, meta: "", visits: appState.pageVisits,
                                  onFocusChange: { folderPathFocused = $0 }, onOpen: openPathPlace,
                                  onBack: folderStepBack, onForward: folderStepForward,
                                  menuSections: { _ in [] }) { EmptyView() }
    }
}

// MARK: - 13. TODAY BAND
extension MeetingsView {
    func todayState(now rawNow: Date, height: CGFloat) -> TodayState? {
        let calendar = Calendar.current
        let now = fixedNow ?? TodayOverviewMemory.minuteStart(rawNow)
        let scope = MeetingsListLogic.todayBandScope(at: effectiveFolderLocation, query: titleQuery,
                                                     filtersPerson: personFilter != nil)
        guard scope != .hidden else { return nil }
        // Unfiled is a place of the browser and no filter of the loaded rows, so its band filters here.
        let meetings = effectiveFolderLocation == .unfiled ? todayOverviews.unfiled(scopedMeetings) : scopedMeetings
        let upcoming = scope.events(appState.todayBandEvents)
        let knownAs = appState.calendarMeetingNames
        let isStarting = appState.isMeetingStarting && !appState.isMeetingRecording
        let key = TodayOverviewMemory.Key(now: now, minute: TodayOverviewMemory.minute(now), meetings: meetings,
                                          upcoming: upcoming, knownAs: knownAs, isStarting: isStarting,
                                          calendar: calendar)
        let overview = todayOverviews.overview(for: key, scope: counterScope) {
            TodayOverviewLogic.overview(meetings: meetings, upcoming: upcoming, knownAs: knownAs, now: now,
                                        calendar: calendar, isStarting: isStarting)
        }
        guard scope.shows(overview) else { return nil }
        let isCompact = TodayBandLayout.isCompact(height: height, factor: TranscriberTheme.zoom.factor)
        let isFolded = appState.config.meetingsTodayFolded
        let storedRows = appState.config.meetingsTodayRows
        let isExpanded = finishedExpandedPreset ?? (finishedExpandedDay == overview.day)
        let order = isFolded ? [] : MeetingsListLogic.order(
            today: overview, groups: [], isFinishedExpanded: isExpanded,
            finishedRowLimit: TodayBandLayout.finishedRowLimit(isCompact: isCompact))
        let selection = [renderSelection, todaySelection].compactMap { $0 }.first { order.contains($0) }
        return TodayState(now: now, overview: overview, isCompact: isCompact, isFolded: isFolded,
                          storedRows: storedRows,
                          isFinishedExpanded: isExpanded,
                          calendarAccess: scope == .library ? appState.calendarAccess : nil,
                          accessNotice: scope == .library ? appState.calendarAccessNotice : nil,
                          order: order, selection: selection)
    }

    /// The band redraws on its own minute schedule so the day line and the live minutes stay
    /// current without rebuilding the list below it.
    @ViewBuilder
    func todayBand(_ context: FolderContext, size: CGSize, maximumHeight: CGFloat?) -> some View {
        if context.today != nil {
            SwiftUI.TimelineView(.everyMinute) { timeline in
                if let today = todayState(now: fixedNow ?? timeline.date, height: size.height) {
                    let zoom = TranscriberTheme.zoom.factor
                    let inputs = MeetingsTodayBandInputs(
                        announcements: appState.libraryAnnouncements,
                        overview: today.overview,
                        now: today.now,
                        selection: today.selection?.todayCardID,
                        columns: TodayOverviewBand.columns(forWidth: size.width / zoom),
                        isCompact: today.isCompact,
                        holdsSecondRow: TodayBandLayout.holdsSecondRow(height: size.height, factor: zoom),
                        isFolded: today.isFolded,
                        storedRows: today.storedRows,
                        isFinishedExpanded: today.isFinishedExpanded,
                        isFinishedDisclosureSelected: today.selection == .todayFinishedToggle,
                        calendarAccess: today.calendarAccess,
                        accessNotice: today.accessNotice,
                        maximumHeight: maximumHeight,
                        isNarrow: context.isNarrow,
                        showsPane: context.showsPane,
                        zoomFactor: zoom)
                    MeetingsTodayBandShell(inputs: inputs, counterScope: counterScope) { inputs in
                        TodayOverviewBand(
                            overview: inputs.overview,
                            now: inputs.now,
                            selection: inputs.selection,
                            recordingID: appState.recordingMeetingID,
                            isPaused: appState.isMeetingRecordingPaused,
                            recordedTime: appState.meetingRecordedTime,
                            columns: inputs.columns,
                            rowAction: { todayRowAction($0) },
                            joinsNext: todayJoinTarget(today) != nil,
                            onNextMeeting: { _ = jumpToNextMeeting(today) },
                            isFinishedExpanded: inputs.isFinishedExpanded,
                            isFinishedDisclosureSelected: inputs.isFinishedDisclosureSelected,
                            captureMode: { todayCaptureMode($0) },
                            onSetCaptureMode: { card, mode in setCaptureMode(mode, for: card) },
                            menuSections: { todayMenuSections($0) },
                            onMenuSelect: { todaySelection = .today($0.id) },
                            onMenuClose: { titleQueryFocused = true },
                            isCompact: inputs.isCompact,
                            holdsSecondRow: inputs.holdsSecondRow,
                            isFolded: inputs.isFolded,
                            storedRows: inputs.storedRows,
                            onToggleFold: { toggleTodayFold(today) },
                            onSetStop: { setTodayStop($0) },
                            onResizeFocus: { todayResizeFocused = $0 },
                            foldedCaptureMode: today.nextUpcoming.flatMap { $0.event }.map { eventCaptureMode($0) },
                            onSelectFoldedCaptureMode: { mode in
                                if let event = today.nextUpcoming?.event { setCaptureMode(mode, for: event) }
                            },
                            foldedModels: today.nextUpcoming.flatMap { $0.event }
                                .flatMap { controller.meetingModelMenu(for: .event($0)) },
                            foldedExplanation: appState.isMeetingRecording
                                ? "\(recordingMeeting?.title ?? "A meeting") is recording. Joining opens the call without transcription."
                                : nil,
                            calendarAccess: inputs.calendarAccess,
                            accessNotice: inputs.accessNotice,
                            onGrantAccess: { Task { await controller.grantCalendarAccess() } },
                            onDismissAccess: { controller.updateConfig { $0.showCalendarAccessRow = false } },
                            onOpenCalendar: { openCalendarPage() },
                            onSelect: { selectToday($0, context: context) },
                            onActivate: { activateToday(.today($0), context: context) },
                            onRunRowAction: { card, row in runTodayAction(row.action, for: card) },
                            onToggleFinished: { toggleFinished(today) },
                            maximumHeight: inputs.maximumHeight
                        )
                    }.equatable()
                }
            }
            .overlay(alignment: .bottom) {
                Rectangle().fill(TranscriberTheme.listHairline).frame(height: TranscriberTheme.hairline)
                    .allowsHitTesting(false)
            }
            // Access given in System Settings shows as soon as the person comes back.
            .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
                guard appState.calendarAccess?.readable == false else { return }
                Task { await controller.calendarAccessDidChange() }
            }
        }
    }

    /// The Calendar button of the Today header and the Calendar row of Actions open the
    /// Calendar page on today, as the sidebar row opens the page itself.
    func openCalendarPage() {
        appState.calendarPageDay = Calendar.current.startOfDay(for: Date())
        appState.selectedTab = .calendar
    }

    func toggleTodayFold(_ today: TodayState) {
        todaySelection = nil
        controller.updateConfig { $0.meetingsTodayFolded = !today.isFolded }
    }

    /// Writes the stop a pull snapped to. Folding keeps the stored row count, so unfolding
    /// returns to the rows the strip stood at before it folded.
    func setTodayStop(_ stop: TodayTimelineStop) {
        todaySelection = nil
        controller.updateConfig { config in
            switch stop {
            case .folded:
                config.meetingsTodayFolded = true
            case .oneRow:
                config.meetingsTodayFolded = false
                config.meetingsTodayRows = 1
            case .twoRows:
                config.meetingsTodayFolded = false
                config.meetingsTodayRows = 2
            }
        }
    }

    /// Opens or closes the finished group and keeps its disclosure selected, so a collapse lands
    /// on the control that closed the rows.
    func toggleFinished(_ today: TodayState) {
        finishedExpandedDay = today.isFinishedExpanded ? nil : today.overview.day
        todaySelection = .todayFinishedToggle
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

    /// A click on a card or a finished row. A narrow page without a preview has nothing to show a
    /// selected meeting in, so the click opens it. The wide page always has one to open. An event is only selected, since opening one
    /// would join or record.
    func selectToday(_ id: TodayCardID, context: FolderContext) {
        todaySelection = .today(id)
        if context.isNarrow, !context.showsPane, case .meeting(let meetingID) = id {
            controller.showMeetingDocument(id: meetingID)
        }
    }

    /// Return or a double click: a meeting opens, an event runs its primary action.
    func activateToday(_ item: MeetingsListItemID, context: FolderContext) {
        guard let today = context.today else { return }
        if item == .todayFinishedToggle { toggleFinished(today); return }
        guard let card = today.overview.cards.first(where: { $0.id == item.todayCardID }) else { return }
        if case .meeting(let id) = card.id {
            controller.showMeetingDocument(id: id)
        } else {
            runTodayAction(todayRowAction(card).action, for: card)
        }
    }

    func todayPrimaryTitle(_ context: FolderContext) -> String? {
        guard let today = context.today, let item = today.selection else { return nil }
        if item == .todayFinishedToggle { return today.isFinishedExpanded ? "Hide finished" : "Show finished" }
        if let event = today.selectedEvent { return eventPrimary(event).label }
        return today.selectedCard.map(ownsRecording) == true ? "Open notes" : "Open meeting"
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

    /// The search field keeps the keyboard, so Space reaches the finished disclosure only here.
    func todayTakesSpace(_ context: FolderContext) -> Bool {
        !panel.isOpen && MeetingsListLogic.takesSpaceFromSearch(selection: context.today?.selection, query: titleQuery)
    }

    /// The keys of the band, or nil when the browser below handles the command: Command-T from
    /// anywhere on the page, and with a stop of the band selected the arrows, Return, Space and
    /// the item menu. Down past the last stop lands on the first row below.
    func handleTodayKey(_ command: TranscriberListCommand, focus: TranscriberKeyRouting.Focus,
                        context: FolderContext) -> Bool? {
        if command == .shortcut(MeetingsBottomEdge.todayShortcut), focus != .multiLineEditor {
            if let today = context.today { return jumpToNextMeeting(today) }
            return joinNextBesideSearch(now: fixedNow ?? Date())
        }
        guard let today = context.today else { return nil }
        guard let selection = today.selection else {
            guard command == .activate, focus != .multiLineEditor,
                  let card = restingReturnCard(context) else { return nil }
            runTodayAction(todayRowAction(card).action, for: card)
            return true
        }
        switch command {
        case .moveUp, .shortcut(.leftArrow):
            return moveToday(-1, from: selection, today: today, context: context)
        case .moveDown, .shortcut(.rightArrow):
            return moveToday(1, from: selection, today: today, context: context)
        case .activate, .shortcut(TranscriberShortcut(" ")):
            switch MeetingsListLogic.activation(for: command, selection: selection) {
            case .toggleFinishedDisclosure: toggleFinished(today)
            case .activateSelection: activateToday(selection, context: context)
            case .none: return nil
            }
            return true
        case .itemMenu:
            guard let card = selection.todayCardID else { return false }
            return TranscriberSecondaryClickRegistry.shared.trigger(itemID: TodayOverviewBand.menuItemID(card))
        default:
            return nil
        }
    }

    func moveToday(_ offset: Int, from selection: MeetingsListItemID, today: TodayState, context: FolderContext) -> Bool {
        guard let index = today.order.firstIndex(of: selection) else { return false }
        let next = index + offset
        if today.order.indices.contains(next) {
            todaySelection = today.order[next]
        } else if offset > 0, let first = context.visibleItems.first {
            folderSelection = first
        }
        return true
    }

    /// The next card, which wears the Return key cap, while Return is still its own: nothing is
    /// chosen in the band or the browser.
    func restingReturnCard(_ context: FolderContext) -> TodayCard? {
        guard let today = context.today, let next = today.nextUpcoming,
              FolderBrowserLogic.returnRunsNextCard(chosen: context.chosen, todaySelection: today.selection,
                                                    isFolded: today.isFolded, action: todayRowAction(next).action)
        else { return nil }
        return next
    }

    /// The event Command-T joins, nil while a meeting records or when the next one has no call.
    func todayJoinTarget(_ today: TodayState) -> TodayCard? {
        TodayFinishedGroupLogic.joinTarget(next: today.nextUpcoming, rowAction: todayRowAction, isRecordingBusy: isRecordingBusy)
    }

    /// Command-T where a search or a person hides the band. The words narrow the list and not the
    /// calendar, so the next meeting is joined all the same. There is no card to select then.
    func joinNextBesideSearch(now: Date) -> Bool? {
        guard let next = TodayFinishedGroupLogic.joinTargetBesideSearch(
            at: effectiveFolderLocation, meetings: scopedMeetings, events: appState.todayBandEvents,
            knownAs: appState.calendarMeetingNames, now: now,
            rowAction: todayRowAction, isRecordingBusy: isRecordingBusy) else { return nil }
        runTodayAction(todayRowAction(next).action, for: next)
        return true
    }

    /// Command-T: one press joins the next meeting. While a meeting records, or when nothing can
    /// be joined, the open band selects the recording or next card, or opens the finished group
    /// on the last one, and the folded band runs the action its line names.
    func jumpToNextMeeting(_ today: TodayState) -> Bool {
        if let next = todayJoinTarget(today) ?? (today.isFolded ? today.nextUpcoming : nil) {
            runTodayAction(todayRowAction(next).action, for: next)
            return true
        }
        guard let target = TodayFinishedGroupLogic.commandTarget(
            overview: today.overview, now: fixedNow ?? Date(), recordingID: appState.recordingMeetingID) else { return false }
        if today.isFolded { controller.updateConfig { $0.meetingsTodayFolded = false } }
        if target.expandsFinished { finishedExpandedDay = today.overview.day }
        todaySelection = .today(target.cardID)
        return true
    }
}

// MARK: - XCODE PREVIEW
#if DEBUG
#Preview("Meetings with the folder browser", traits: .fixedLayout(width: 1225, height: 800)) {
    let library = SampleLibrary.preview { library in
        library.controller.showMeetingsHome(folderID: nil)
    }
    return MeetingsView(appState: library.controller.appState, controller: library.controller)
        .environment(\.meetingsTodayNow, SampleLibrary.base.addingTimeInterval(1_800))
        .environment(\.meetingsFolderBrowserRender, MeetingsFolderBrowserRenderState(view: .desk))
}
#endif

// MARK: - PAGE PARTS
/// The two parts of a page that scrolls as one, so the keyboard can bring either in sight.
private enum MeetingsPagePart: Hashable {
    case today, list
}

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
