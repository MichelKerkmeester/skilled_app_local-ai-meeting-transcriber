// ───────────────────────────────────────────────────────────────
// MODULE: Folders Page
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The Folders page of Meetings: folders open in place in one list with their folders and meetings,
// the same columns at every depth, and the chosen row beside it. It is part of the Meetings view,
// so a meeting keeps the menu, the keys and the dialogs it has on the other pages.
import AppKit
import SwiftUI
import TranscriberCore

// MARK: - 1. METRICS
enum FoldersPageMetrics {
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
        [12, 23].compactMap { Calendar.current.date(bySettingHour: $0, minute: 59, second: 0, of: Date()) }
            .map(FoldersPageText.dateTime)
    }

    /// The room of the faces and the count beside them, in points on screen.
    static var facesWidth: CGFloat {
        rem(TranscriberBrowserMetrics.avatar) * CGFloat(faces + 1) - rem(TranscriberBrowserMetrics.overlap) * CGFloat(faces)
    }
}

/// The words of the rows of the Folders page.
enum FoldersPageText {
    /// A day and its clock time in one value, such as "13.11.2026 16:45". The clock follows
    /// the region of the Mac.
    static func dateTime(_ date: Date) -> String {
        TranscriberDateFormatting.listDateTime(date)
    }
}

/// The width of each column beside Name: the wider of its head and its longest value. The
/// cells draw flush, so the columns stand close and leave the room to Name and the preview.
enum FoldersPageColumns {
    static func widths() -> [FoldersColumn: CGFloat] {
        func words(_ values: [String]) -> CGFloat {
            values.map {
                TranscriberTableMeasurement.textWidth($0, size: TranscriberInlineTableMetrics.headerLabelSize,
                                                      weight: .medium)
            }.max() ?? 0
        }
        func width(_ column: FoldersColumn, _ value: CGFloat) -> CGFloat {
            let arrow = column.sortKey == nil ? 0 : TranscriberTheme.spacing4 + TranscriberTheme.glyphSmall
            return ceil(max(words([column.title]) + arrow, value))
        }
        return [
            .tasks: width(.tasks, words([FoldersPageMetrics.tasksSample]) + 2 * TranscriberTheme.spacing6),
            // The faces keep a full gap before the date values begin.
            .people: width(.people, FoldersPageMetrics.facesWidth + TranscriberTheme.spacing16
                + TranscriberTheme.spacing32),
            .dateTime: width(.dateTime, words(FoldersPageMetrics.dateTimeSamples)
                + TranscriberTheme.spacing32 * 2 + TranscriberTheme.spacing16),
            .length: width(.length, words(FoldersPageMetrics.lengthSamples)),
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
    var query = ""
    var state = FoldersPageState()
    var nowMinute = Date(timeIntervalSinceReferenceDate: 800_000_000)
    var calendarAccessNotice: CalendarAccessNotice? = nil
    var totalMeetingCount = 0
    var readingRevision = 0
    var libraryAnnouncements = 0
    var timeZoneIdentifier = TimeZone.current.identifier

    /// Equality over the values the content reads. Loaded records compare by
    /// the fields the content uses, never by their transcript or notes:
    /// those words are megabytes, and a changed note lands through the
    /// reading revision and the library announcements instead.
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
              lhs.query == rhs.query,
              lhs.state == rhs.state,
              lhs.nowMinute == rhs.nowMinute,
              lhs.calendarAccessNotice == rhs.calendarAccessNotice,
              lhs.totalMeetingCount == rhs.totalMeetingCount,
              lhs.readingRevision == rhs.readingRevision,
              lhs.libraryAnnouncements == rhs.libraryAnnouncements,
              lhs.timeZoneIdentifier == rhs.timeZoneIdentifier
        else { return false }
        return lhs.meetingRows.map(Self.lightRecord) == rhs.meetingRows.map(Self.lightRecord)
    }

    private struct LightRecord: Equatable {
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
    }

    private static func lightRecord(_ record: MeetingRecord) -> LightRecord {
        LightRecord(id: record.id, title: record.title, startTime: record.startTime,
                    durationSeconds: record.durationSeconds, folderID: record.folderID,
                    calendarEventID: record.calendarEventID,
                    calendarOccurrence: record.calendarOccurrence,
                    status: record.status, source: record.source, pauses: record.pauses)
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
}

/// The content kept between draws, keyed by its input. A width step hands
/// back the kept content. A real change builds it once and replaces it.
@MainActor
final class FoldersContentCacheBox {
    private(set) var input: FoldersContentInput?
    private(set) var content: FoldersContent?

    func content(for input: FoldersContentInput,
                 build: () -> FoldersContent) -> FoldersContent {
        if self.input == input, let content { return content }
        let built = build()
        self.input = input
        self.content = built
        return built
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
    /// The week strip: its choice, its day columns and its live card.
    let weekChoice: MeetingsWeekChoice
    let weekDays: [MeetingsWeekDay]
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
    /// The cache key of the chosen folder's panel read, nil without one.
    let panelStatsKey: String?
}

// MARK: - 3. PAGE
extension MeetingsView {
    var showsFoldersPage: Bool { appState.meetingsNavigationState == .folders }

    var foldersPage: some View {
        let request = matchCountRequest(for: foldersQuery)
        return pageAlerts(GeometryReader { proxy in
            foldersContent(size: proxy.size)
        }, importsInto: appState.selectedFolderID)
        .onDisappear { chrome.chatPanelOpen = false }
        .task(id: request.key) { await refreshMatchCounts(request) }
    }

    private func foldersContent(size: CGSize) -> some View {
        let width = size.width
        let context = makeFoldersContext(width: width)
        return TranscriberListScreen(search: {
            EmptyView()
        }) {
            FilingNoticeBar(appState: appState)
            meetingStartNotices
            // The week timeline keeps the whole page width. The panel stands under it,
            // beside the search row and the list.
            VStack(spacing: 0) {
                meetingsWeekTimeline(context)
                calendarAccessLine(context)
                HStack(spacing: 0) {
                    VStack(spacing: 0) {
                        if context.showsLibraryWelcome {
                            foldersLibraryWelcome()
                        } else {
                            foldersToolsRow(context, width: width)
                            foldersList(context)
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    if appState.foldersPage.panelOpen && !context.panelCovers {
                        TranscriberDivider(orientation: .vertical, tone: .list)
                        FolderDragPreview(session: appState.folderDrag) { held in
                            foldersPreview(context, held: held)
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
                            foldersPreview(context, held: held)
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
            if panel.isOpen { foldersPanelOverlay(context, paneWidth: width) }
        }
        .transcriberKeyMonitor(
            isActive: true,
            editorShortcuts: [MeetingsBottomEdge.askShortcut],
            takesSideArrows: foldersQuery.isEmpty && !panel.isOpen && !chrome.panelResizeFocused,
            onTypeSelect: { characters in
                guard !panel.isOpen else { return false }
                return foldersTypeSelect(characters, context: context)
            }
        ) { command, focus in
            if chrome.panelResizeFocused, command == .shortcut(.leftArrow) || command == .shortcut(.rightArrow) {
                return false
            }
            return handleFoldersKey(command, focus: focus, context: context)
        }
        .onChange(of: foldersBarContent(context), initial: true) { _, content in chrome.bar = content }
        .onChange(of: chrome.backRequest) { _, _ in leaveFoldersPage() }
        .onChange(of: chrome.primaryRequest) { _, _ in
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
        .onChange(of: chrome.secondaryRequest) { _, _ in
            if context.chosenWeekCard != nil {
                runBarAction(id: "add-folder", in: foldersActionSections(context))
                return
            }
            if movableFolder(in: context) != nil {
                runBarAction(id: "folder-move", in: foldersActionSections(context))
                return
            }
            let targeted = context.selectedMeeting
                ?? context.rows.first(where: { $0.meeting != nil })?.meeting
                    .flatMap { row in appState.meetingRows.first { $0.id == row.id } }
            guard targeted != nil else {
                showToast("Select a meeting to move it")
                return
            }
            runBarMove(in: foldersActionSections(context))
        }
        .onChange(of: chrome.actionsRequest) { _, _ in toggleActionPanel() }
        .onChange(of: context.rows.compactMap { $0.meeting?.id }, initial: true) { _, order in
            chrome.meetingOrder = order
        }
        .onChange(of: folderFocus) { previous, current in
            if previous != nil && current == nil { endFolderEdit() }
        }
        .onChange(of: chrome.chatPanelOpen) { _, open in
            if !open && !panel.isOpen { foldersQueryFocused = true }
        }
        .onAppear {
            chrome.showsPeople = false
            foldersQueryFocused = !chrome.chatPanelOpen
            if let presetSearch { foldersQuery = presetSearch }
            openPresetPanel()
            seedFirstUse()
            applyRenderPreset()
            chrome.bar = foldersBarContent(context)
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
        if folderBrowserStore.foldersSort == nil {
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
            storedSort: folderBrowserStore.foldersSort,
            selectedFilter: selectedFilter,
            personFilterID: personFilter?.personID,
            query: foldersQuery,
            state: appState.foldersPage,
            nowMinute: now,
            calendarAccessNotice: appState.calendarAccessNotice,
            totalMeetingCount: appState.totalMeetingCount,
            readingRevision: readingRevision,
            libraryAnnouncements: appState.libraryAnnouncements,
            timeZoneIdentifier: TimeZone.current.identifier)
    }

    /// The content of the page from one input: the filtered meetings, their
    /// summaries and rows, the week blocks with their folder colours and
    /// names, and every meeting as a record for the series matching.
    private func buildFoldersContent(_ input: FoldersContentInput) -> FoldersContent {
        PerformanceCounters.count(.foldersContentBuild)
        let now = input.nowMinute
        let state = input.state
        let sort = input.storedSort ?? FolderSort(key: .name, ascending: true)
        let meetings = foldersFilteredMeetings(now: now)
        let (summaries, _) = folderSummaries.summaries(
            meetings: meetings, folders: input.folders,
            participants: input.meetingPeopleByMeeting, now: now)
        let rows = FoldersTree.rows(
            folders: input.folders, summaries: summaries, meetings: meetings,
            state: state, sort: sort, query: input.query, scope: state.scope)
        var chosen = state.chosen.flatMap { item in rows.first { $0.item == item } }
        if chosen == nil, !input.query.trimmingCharacters(in: .whitespaces).isEmpty {
            chosen = rows.first { $0.meeting != nil } ?? rows.first
        }
        let selection = chosen ?? rows.first
        let weekEvents = MeetingsWeekLogic.events(
            meetings: input.meetingRows,
            lightRows: input.folderBrowserMeetings,
            recordingID: input.recordingID,
            upcoming: input.todayBandEvents,
            knownAs: input.calendarMeetingNames, now: now)
        let busyDays = MeetingsWeekLogic.busyDays(weekEvents)
        let opening = MeetingsWeekLogic.openingWeek(now: now, busyDays: busyDays)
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
        var seriesByID: [Int64: MeetingRecord] = [:]
        seriesByID.reserveCapacity(
            input.folderBrowserMeetings.count + input.meetingRows.count)
        for row in input.folderBrowserMeetings { seriesByID[row.id] = row.asRecord }
        for record in input.meetingRows { seriesByID[record.id] = record }
        let seriesRecords = Array(seriesByID.values)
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
        let chosenWeekCard = state.chosenWeekEvent.flatMap { key in
            weekEvents.first { card in
                if case .event(let eventKey) = card.id { return eventKey == key }
                return false
            }
        }
        // The key of the folder panel read walks every meeting, so it is made here
        // with the content and never on a width step.
        var panelStatsKey: String?
        if selection?.folder != nil {
            let root = selection?.item.folderKey ?? nil
            panelStatsKey = FolderPanelLogic.statsKey(
                root: root,
                subtree: FolderPanelLogic.subtreeMeetings(
                    root: root, folders: input.folders, meetings: meetings),
                folders: input.folders,
                peopleByMeeting: input.meetingPeopleByMeeting,
                upcoming: input.todayBandEvents,
                seriesMeetings: seriesRecords,
                knownAs: input.calendarMeetingNames,
                personFilterID: input.personFilterID,
                readingRevision: input.readingRevision,
                libraryAnnouncements: input.libraryAnnouncements,
                day: now)
        }
        return FoldersContent(
            meetings: meetings, summaries: summaries, rows: rows,
            chosen: chosen, selection: selection, panelStatsKey: panelStatsKey,
            selectedFolder: selection?.folder, sort: sort,
            storedSort: input.storedSort, scope: state.scope,
            weekEvents: weekEvents, busyDays: busyDays, opening: opening,
            weekFolderColours: weekFolderColours,
            weekFolderNames: weekFolderNames,
            liveWeekCard: weekEvents.first { $0.kind == .live },
            chosenWeekCard: chosenWeekCard,
            showsLibraryWelcome: FoldersLibraryWelcomeLogic.shows(
                totalMeetingCount: input.totalMeetingCount,
                folderCount: input.folders.count,
                scope: state.scope, query: input.query),
            calendarAccessNotice: input.calendarAccessNotice,
            seriesRecords: seriesRecords)
    }

    private func makeFoldersContext(width: CGFloat) -> FoldersContext {
        // Read here, so a landed batch redraws the counts and the preview with it.
        let _ = readingMemory.revision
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
        let input = foldersContentInput(now: now)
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
        let previewWidth = MeetingsPaneMetrics.previewWidth(page: width, factor: factor,
                                                            chosenWidth: chosenMeetingsPreviewWidth,
                                                            mainLeast: previewMainLeast)
        let table = width - (state.panelOpen && !panelCovers
            ? previewWidth + TranscriberTheme.hairline : 0) - 2 * plate
        // The week choice stands outside the content: an arrow step rebuilds
        // only the day columns of the content it already holds.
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
        // Read on each draw and never kept: a record past the loaded list lands
        // through the memory after the content was built, and a loaded one changes
        // its notes without changing the content.
        var selectedMeeting: MeetingRecord?
        if case .meeting(let id)? = content.selection?.item {
            selectedMeeting = appState.meetingRows.first { $0.id == id }
                ?? readingMemory.record(id: id)
        }
        return FoldersContext(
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
            weekDays: MeetingsWeekLogic.days(content.weekEvents, of: shownWeek),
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
            panelStatsKey: content.panelStatsKey)
    }

    private func foldersColumnWidths() -> [FoldersColumn: CGFloat] {
        FoldersPageColumns.widths()
    }

    /// Name takes what the other columns leave.
    private func foldersLayout(plan: FoldersPagePlan, widths: [FoldersColumn: CGFloat],
                               table: CGFloat) -> TranscriberTableColumnLayout<FoldersColumn> {
        let gaps = CGFloat(plan.columns.count - 1) * rem(TranscriberInlineTableMetrics.columnGap)
        let others = plan.columns.reduce(0) { $0 + (widths[$1] ?? 0) }
        var shown = widths.filter { plan.columns.contains($0.key) }
        shown[.name] = max(table - others - gaps - 2 * rem(TranscriberInlineTableMetrics.horizontalInset), 0)
        let columns = plan.columns.map {
            TranscriberTableColumn(key: $0, title: $0.title, minWidth: 0, sortStyle: $0.sortKey.map {
                $0 == .name ? .text : $0 == .lastMeeting ? .date : .number
            }, alignsTrailing: $0 != .name,
                // The head of a flush column ends where its values end.
                headerInset: $0 == .name ? 0 : -TranscriberInlineTableMetrics.cellInset)
        }
        return TranscriberTableColumnLayout(columns: columns, widths: shown)
    }

    // MARK: WEEK TIMELINE

    private func meetingsWeekTimeline(_ context: FoldersContext) -> some View {
        MeetingsWeekTimeline<AnyView>(
            days: context.weekDays, weekStart: context.weekChoice.weekStart, now: context.now,
            today: Calendar.current.startOfDay(for: context.now),
            firstBusyDay: context.weekChoice.firstBusyDay,
            pageWidth: context.widthUnzoomed, folderColours: context.weekFolderColours,
            folderNames: context.weekFolderNames,
            chosenCardID: context.chosenWeekCard?.id
                ?? (context.chosen.flatMap { row in
                    if case .meeting(let id) = row.item { return TodayCardID.meeting(id) }
                    return nil
                }),
            hasComing: context.weekChoice.hasComing,
            isFolded: appState.config.meetingsTodayFolded,
            hidesEmptyDays: context.hidesEmptyDays,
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
        )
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
                    .lineLimit(1)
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
                                .foregroundStyle(TranscriberTheme.textSecondary)
                                .accessibilityHidden(true)
                            Text(mode.mode.label)
                                .font(TranscriberTheme.captionMedium())
                                .foregroundStyle(TranscriberTheme.textPrimary)
                            TranscriberIcon(.caretDown, size: TranscriberTheme.glyphSmall)
                                .foregroundStyle(TranscriberTheme.textTertiary)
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
                TranscriberSearchField(placeholder, text: $foldersQuery,
                                       isFocused: $foldersQueryFocused, accessibilityIdentifier: "folders.search",
                                       chrome: .search,
                                       trailingText: TranscriberMatchCount.total(matchCounts.values))
                    .frame(maxWidth: .infinity)
                if (context.widthUnzoomed - (appState.foldersPage.panelOpen
                        ? (context.previewWidth + TranscriberTheme.hairline) / TranscriberTheme.zoom.factor : 0))
                    >= FoldersPageMetrics.countLeavesBelow {
                    Text(facts)
                        .font(TranscriberTheme.callout())
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .lineLimit(1)
                        .fixedSize()
                }
                if let person = personFilter {
                    MeetingsFilterChip(title: person.displayName) { personFilter = nil }
                }
                if selectedFilter != .all {
                    MeetingsFilterChip(title: selectedFilter.label) { selectedFilter = .all }
                }
                TranscriberMenuTrigger(itemID: "meetings.filter", title: MeetingsCopy.Controls.filterMeetings,
                                       sections: foldersFilterSections(context),
                                       keepsSectionTitles: true,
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
                .help(FoldersCopy.Header.createFolderHelp)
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
        let count = summary?.count ?? context.meetings.count
        let total = summary?.totalDuration ?? context.meetings.reduce(0) { $0 + $1.durationSeconds }
        let length = FolderBrowserLogic.recordedLabel(total) ?? FoldersCopy.Header.zeroLength
        return FoldersCopy.Header.facts(meetings: FolderBrowserLogic.countLabel(count), length: length)
    }

    /// The Filter menu of the one page: the sort, the date range, the scope with its
    /// activity, sources and People, and Privacy.
    private func foldersFilterSections(_ context: FoldersContext) -> [TranscriberActionSection] {
        var sections = foldersSortSections(context.storedSort)
        sections.append(TranscriberActionSection(id: "date", title: "Date", actions: [
            MeetingsActivityActions.dateRange(availableFilters, current: selectedFilter,
                                              label: { $0.label }) { selectedFilter = $0 },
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
    private func foldersList(_ context: FoldersContext) -> some View {
        VStack(spacing: 0) {
            TranscriberTableHeader(
                layout: context.layout,
                hairlineInset: -rem(TranscriberPageGrid.listPlateInset),
                activeKey: FoldersColumn.allCases.first { $0.sortKey != nil && $0.sortKey == context.sort?.key },
                ascending: context.sort?.ascending ?? false,
                onSort: { column in
                    guard let key = column.sortKey else { return }
                    setFoldersSort(FolderBrowserLogic.headerClick(key, current: context.sort ?? FolderSort(key: key, ascending: !key.defaultAscending)))
                }
            )
            // The leading inset is three points narrower, so the Name heading stands on the
            // title row edge. The trailing inset keeps the Length heading on the Length edge.
            .padding(.leading, rem(TranscriberPageGrid.listPlateInset) - TranscriberTheme.spacing3)
            .padding(.trailing, rem(TranscriberPageGrid.listPlateInset))
            if context.rows.isEmpty {
                // An empty folder, a search and a filter each name their own cause and way out.
                if appState.privateMode {
                    TranscriberPrivacyNote()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, TranscriberTheme.spacing8)
                        .padding(.leading, rem(TranscriberPageGrid.listTextInset))
                }
                foldersEmptyState(context)
            } else {
                ScrollViewReader { reader in
                    meetingsFadingList(leadingInset: rem(TranscriberPageGrid.listTextInset)) {
                        LazyVStack(alignment: .leading, spacing: 0) {
                            Color.clear.frame(height: 0).id(FoldersPageMetrics.listTop)
                            // Quiet statements stand inside the list, on the text
                            // line of the names, and scroll away with the rows.
                            if appState.privateMode {
                                TranscriberPrivacyNote()
                                    .padding(.top, TranscriberTheme.spacing8)
                                    .padding(.bottom, TranscriberTheme.spacing6)
                                    .padding(.leading, rem(TranscriberPageGrid.listTextInset)
                                        - rem(TranscriberPageGrid.listPlateInset))
                            }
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
        case .unfiled, .folder:
            foldersPlaceRow(row, context: context)
        case .meeting:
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

    @ViewBuilder
    private func foldersPlaceRow(_ row: FoldersTree.Row, context: FoldersContext) -> some View {
        let id: Int64? = if case .folder(let value) = row.item { value } else { nil }
        let name = id.flatMap { key in appState.folders.first { $0.id == key }?.name } ?? FoldersCopy.List.unfiled
        let summary = row.folder
        let newest = summary?.newestDate
        let stamp = newest.map(FoldersPageText.dateTime)
        let content = TranscriberFolderTreeRowContent(
            kind: .folder(isOpen: row.isOpen, symbol: id == nil ? .tray : .folderSimple), depth: row.depth, name: name,
            count: summary?.count ?? 0, dateTime: stamp ?? "",
            length: summary.flatMap { FolderBrowserLogic.recordedLabel($0.totalDuration) } ?? "",
            spoken: FoldersTree.spoken(folder: name, count: summary?.count ?? 0, newest: stamp, isOpen: row.isOpen,
                                       depth: row.depth))
        let editor = id.flatMap { key in
            folderEdit?.cell == key ? folderNameField(key, height: TranscriberInlineTableMetrics.cellHeight) : nil
        }
        let view = TranscriberFolderTreeRow(
            content: content, layout: context.layout, isSelected: context.chosen?.item == row.item,
            forceHover: folderRenderState?.hoveredItem == row.item,
            onSelect: { chooseFromList(row.item) },
            onOpen: { activateFolders(row.item, context: context) },
            onToggle: { toggleFoldersFolder(row.item, context: context) },
            marks: { EmptyView() }, people: { EmptyView() }, editor: editor,
            drop: appState.folderDrag.spotMark(FolderDropSpot(surface: .page, folderID: id)))
        if editor != nil {
            view
        } else {
            managedFolder(id.map(FolderBrowserItem.folder) ?? .unfiled) { view }
                .folderDropPlate(session: appState.folderDrag) { foldersDropPlate(folderID: id) }
        }
    }

    @ViewBuilder
    private func foldersMeetingRow(_ row: FoldersTree.Row, meeting: FolderMeetingRow,
                                   context: FoldersContext) -> some View {
        // Read here, so a tick draws the counts again.
        let _ = readingRevision
        let entry = readingMemory.loadedEntry(
            id: meeting.id, known: appState.meetingRows.first { $0.id == meeting.id },
            announcements: appState.libraryAnnouncements)
        let marks = entry.map { readingMarks($0.record, now: context.now) } ?? []
        let links = personLinks(meeting.id)
        let start = MeetingBrowserLogic.parseDate(meeting.startTime)
        let stamp = start.map(FoldersPageText.dateTime) ?? ""
        let length = MeetingsListFormatting.recordingLength(meeting.durationSeconds)
        let open = entry?.notes.openCount ?? 0
        let matches = matchCounts[meeting.id] ?? 0
        let glyph: TranscriberListIcon = entry.map {
            MeetingsListLogic.namedGlyph(for: $0.record,
                                         recordingIsLive: MeetingsRecordingOwnership.isLive(
                                             $0.record, liveMeetingID: sessionMeetingID),
                                         isStarting: appState.isMeetingStarting,
                                         isPaused: appState.isMeetingRecordingPaused)
        } ?? .symbol("waveform")
        let content = TranscriberFolderTreeRowContent(
            kind: .meeting(glyph: glyph), depth: row.depth, name: meeting.title,
            dateTime: stamp, length: length ?? "", openTasks: open,
            spoken: FoldersTree.spoken(meeting: meeting.title, marks: MeetingsReadingMarks.spoken(marks), open: open,
                                       people: links.map(\.person.displayName), dateTime: stamp, length: length,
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
                        .font(TranscriberTheme.metadata())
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
        .transcriberItemContextMenu(
            itemID: folderGridID(.meeting(meeting.id)), title: meeting.title,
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
                              onOpenFolder: { id in scopeToFolder(id) },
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
                    .help(rowAction.label)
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
                                        .foregroundStyle(TranscriberTheme.textSecondary)
                                        .accessibilityHidden(true)
                                    Text(mode.label)
                                        .font(TranscriberTheme.captionMedium())
                                        .foregroundStyle(TranscriberTheme.textPrimary)
                                    TranscriberIcon(.caretDown, size: TranscriberTheme.glyphSmall)
                                        .foregroundStyle(TranscriberTheme.textTertiary)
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
                            comingLabelledLine(.users, peopleLine)
                        }
                        if let folderName {
                            comingLabelledLine(.folderSimple, folderName)
                        }
                    }
                }
                if let lastSummary {
                    TranscriberDetailSection(title: CalendarCopy.DetailPane.lastTime) {
                        Text(lastSummary)
                            .font(TranscriberTheme.callout())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                            .help(lastSummary)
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
                                    .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall), compresses: false))
                                    .help(task.isDone ? CalendarCopy.Shared.markNotDone : CalendarCopy.Shared.markDone)
                                    .accessibilityLabel(CalendarCopy.Shared.taskToggleLabel(isDone: task.isDone, title: task.title))
                                    Text(task.title)
                                        .font(TranscriberTheme.caption())
                                        .foregroundStyle(task.isDone ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary)
                                        .lineLimit(2)
                                        .truncationMode(.tail)
                                        .help(task.title)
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

    /// One labelled fact line of the coming panel: its glyph and its words whole, as the
    /// Calendar panel writes its people and folder lines.
    private func comingLabelledLine(_ symbol: TranscriberPhosphorName, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
            TranscriberIcon(symbol, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textTertiary)
                .accessibilityHidden(true)
            Text(text)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .lineLimit(1)
                .truncationMode(.tail)
                .help(text)
            Spacer(minLength: 0)
        }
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
        case .meeting(let id):
            controller.showMeetingDocument(id: id)
        case .unfiled, .folder:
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
                availableFilters, current: selectedFilter, label: { $0.label }) {
                selectedFilter = $0
            },
            weekFoldAction(),
            weekHideEmptyDaysAction(),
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
           !context.rows.contains(where: { $0.meeting != nil }) {
            content.primaryEnabled = false
            content.secondaryEnabled = false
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
            case .unfiled: return FoldersCopy.List.unfiled
            case .folder(let id): return appState.folders.first { $0.id == id }?.name ?? ""
            case .meeting: return row.meeting?.title ?? ""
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
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                clockText(at: timeline.date)
            }
        }
    }

    @ViewBuilder
    private func clockText(at now: Date) -> some View {
        if let clock = TodayLiveClockLogic.clock(recorded: recorded, start: start,
                                                 now: now, isPaused: isPaused) {
            Text(clock)
                .font(TranscriberTheme.metadata())
                .monospacedDigit()
                .foregroundStyle(TranscriberTheme.textSecondary)
        }
    }
}

// MARK: - 5. FILTER CHIP
/// A set filter with the cross that clears it.
struct MeetingsFilterChip: View {
    let title: String
    let onClear: () -> Void

    var body: some View {
        Button(action: onClear) {
            HStack(spacing: TranscriberTheme.spacing6) {
                TranscriberScopeChipLabel(title: title)
                TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textSecondary)
            }
            .padding(.horizontal, TranscriberTheme.spacing10)
            .transcriberTriggerChrome(.chip)
            .fixedSize()
        }
        .transcriberTriggerPress()
        .help(MeetingsCopy.Controls.removeFilter(title))
        .accessibilityLabel(MeetingsCopy.Controls.removeFilter(title))
    }
}
