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
    /// The least width of the Name column, in unzoomed points, before another column gives way.
    static let nameLeast: CGFloat = 200
    /// The faces a row shows before the count of the others.
    static let faces = 3
    /// The longest words each column holds, which give the column its width.
    static let tasksSample = "99 open"
    static let dateSamples = [FoldersCopy.today, "00.00.0000"]
    static let lengthSamples = ["99h 59m"]

    static var timeSamples: [String] {
        [12, 23].compactMap { Calendar.current.date(bySettingHour: $0, minute: 59, second: 0, of: Date()) }
            .map(FoldersPageText.clock)
    }

    /// The room of the faces and the count beside them, in points on screen.
    static var facesWidth: CGFloat {
        rem(TranscriberBrowserMetrics.avatar) * CGFloat(faces + 1) - rem(TranscriberBrowserMetrics.overlap) * CGFloat(faces)
    }
}

/// The words of the rows of the Folders page.
enum FoldersPageText {
    static func day(_ date: Date, now: Date) -> String {
        Calendar.current.isDate(date, inSameDayAs: now) ? FoldersCopy.today : TranscriberDateFormatting.listDate(date)
    }

    static func clock(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }
}

// MARK: - 2. PAGE INPUTS
/// One render's worth of facts, computed once per body and handed to the parts and the keys.
struct FoldersContext {
    let now: Date
    let rows: [FoldersTree.Row]
    let meetings: [FolderMeetingRow]
    let summaries: [FolderSummary]
    let sort: FolderSort?
    /// The row that wears the plate. Nil at rest.
    let chosen: FoldersTree.Row?
    /// What the preview, the bar and Return act on: the chosen row, else the first one.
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
            VStack(spacing: 0) {
                foldersHeader(context, width: width)
                foldersSearchRow(context)
            }
            .frame(width: width, alignment: .leading)
            .zIndex(TranscriberLayer.raised.zIndex)
        }) {
            FilingNoticeBar(appState: appState)
            meetingStartNotices
            HStack(spacing: 0) {
                foldersList(context)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                if context.plan.showsPreview {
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
        .onChange(of: chrome.primaryRequest) { _, _ in
            if let item = context.selection?.item { activateFolders(item, context: context) }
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
            chrome.bar = foldersBarContent(context)
        }
    }

    // MARK: CONTEXT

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
        let sort = folderBrowserStore.foldersSort
        let filtered = FolderBrowserLogic.filtered(appState.folderBrowserMeetings, people: appState.browserPeople,
                                                   personID: personFilter?.personID)
        let threshold = MeetingBrowserLogic.threshold(for: selectedFilter, now: now, calendar: .current)
        let meetings = filtered.filter { row in
            guard let threshold else { return true }
            return (MeetingBrowserLogic.parseDate(row.startTime) ?? .distantPast) >= threshold
        }
        let (summaries, _) = folderSummaries.summaries(meetings: meetings, folders: appState.folders,
                                                       participants: appState.meetingPeopleByMeeting, now: now)
        let rows = FoldersTree.rows(folders: appState.folders, summaries: summaries, meetings: meetings,
                                    state: state, sort: sort, query: foldersQuery)
        var chosen = state.chosen.flatMap { item in rows.first { $0.item == item } }
        if chosen == nil, !foldersQuery.trimmingCharacters(in: .whitespaces).isEmpty {
            chosen = rows.first { $0.meeting != nil } ?? rows.first
        }
        let selection = chosen ?? rows.first
        var meeting: MeetingRecord?
        if case .meeting(let id)? = selection?.item {
            // The loaded rows and a landed entry only. A record past both loads through the
            // memory's batch, never while the page draws.
            meeting = appState.meetingRows.first { $0.id == id } ?? readingMemory.record(id: id)
        }
        // The plan folds the preview at the standard width, so a chosen width never folds it
        // away and never brings it back. The drawn preview then fits beside the list least
        // width and the room the shown columns need, and waits there for a wider page.
        let standardPreviewWidth = TranscriberFluidLength.sidePanel.points(width: width)
        let widths = foldersColumnWidths()
        let plate = rem(TranscriberPageGrid.listPlateInset)
        let inset = rem(TranscriberInlineTableMetrics.horizontalInset)
        let gap = rem(TranscriberInlineTableMetrics.columnGap)
        // token-exempt(stepValue): the factor counts both plate edges and is no length
        let insets = 2 * (plate + inset)
        let nameLeast = rem(FoldersPageMetrics.nameLeast)
        let plan = FoldersPagePlan.plan(page: width, preview: standardPreviewWidth + TranscriberTheme.hairline,
                                        widths: widths, nameLeast: nameLeast, gap: gap, insets: insets)
        let factor = TranscriberTheme.zoom.factor
        let previewMainLeast = max(MeetingsDeskMetrics.mainLeastWidth(factor: factor),
                                   FoldersPagePlan.needed(columns: plan.columns, widths: widths,
                                                          nameLeast: nameLeast, gap: gap, insets: insets))
        let previewWidth = MeetingsDeskMetrics.previewWidth(page: width, factor: factor,
                                                            chosenWidth: chosenMeetingsPreviewWidth,
                                                            mainLeast: previewMainLeast)
        let table = width - (plan.showsPreview ? previewWidth + TranscriberTheme.hairline : 0) - 2 * plate
        return FoldersContext(now: now, rows: rows, meetings: meetings, summaries: summaries, sort: sort,
                              chosen: chosen, selection: selection, selectedMeeting: meeting,
                              selectedFolder: selection?.folder, plan: plan,
                              layout: foldersLayout(plan: plan, widths: widths, table: table),
                              previewWidth: previewWidth,
                              previewStandardWidth: standardPreviewWidth,
                              previewMainLeast: previewMainLeast)
    }

    /// The width of each column beside Name: the wider of its head and its longest value. The
    /// cells draw flush, so the columns stand close and leave the room to Name and the preview.
    private func foldersColumnWidths() -> [FoldersColumn: CGFloat] {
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
            .people: width(.people, FoldersPageMetrics.facesWidth),
            .date: width(.date, words(FoldersPageMetrics.dateSamples)),
            .time: width(.time, words(FoldersPageMetrics.timeSamples)),
            .length: width(.length, words(FoldersPageMetrics.lengthSamples)),
        ]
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

    // MARK: HEADER

    private func foldersHeader(_ context: FoldersContext, width: CGFloat) -> some View {
        let total = context.meetings.reduce(0) { $0 + $1.durationSeconds }
        let length = FolderBrowserLogic.recordedLabel(total) ?? FoldersCopy.Header.zeroLength
        let facts = FoldersCopy.Header.facts(meetings: FolderBrowserLogic.countLabel(context.meetings.count), length: length)
        return TranscriberPageBar(search: {
            HStack(spacing: TranscriberTheme.spacing12) {
                Button(action: leaveFoldersPage) {
                    TranscriberButtonLabel(FoldersCopy.meetings, leading: .caretLeft)
                }
                // The label padding stands past the bar edge, so the button hangs over the
                // edge by it and its arrow takes the edge with the heading and the search glyph.
                .padding(.leading, -(rem(TranscriberControlSize.regular.sidePadding)
                    + TranscriberTheme.spacing5))
                .buttonStyle(.transcriber(.quiet))
                .help(FoldersCopy.Header.backHelp(FolderBrowserLogic.backShortcut.label))
                .accessibilityIdentifier("folders.back")
                Text(FoldersCopy.allFolders)
                    .font(TranscriberTheme.title2Semibold())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .lineLimit(1)
                    .fixedSize()
                    .accessibilityAddTraits(.isHeader)
                if width / TranscriberTheme.zoom.factor >= MeetingsReadingBar<EmptyView>.countLeavesBelow {
                    Text(facts)
                        .font(TranscriberTheme.callout())
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .lineLimit(1)
                        .fixedSize()
                }
                Spacer(minLength: 0)
            }
        }, controls: {
            if let person = personFilter {
                MeetingsFilterChip(title: person.displayName) { personFilter = nil }
            }
            if selectedFilter != .all {
                MeetingsFilterChip(title: selectedFilter.label) { selectedFilter = .all }
            }
            if appState.privateMode {
                TranscriberPrivacyControl(appState: appState, controller: controller)
            }
            Button { createFolder(parent: nil) } label: {
                TranscriberButtonLabel(FoldersCopy.newFolder, leading: .plus)
            }
            .buttonStyle(.transcriber(.secondary))
            .help(FoldersCopy.Header.createFolderHelp)
            .accessibilityIdentifier("folders.newFolder")
        })
        .transcriberWindowDragArea()
        .dashboardReachesTopEdge()
        .zIndex(TranscriberLayer.raised.zIndex)
    }

    private func foldersSearchRow(_ context: FoldersContext) -> some View {
        VStack(spacing: 0) {
            TranscriberSearchField(FoldersCopy.Header.searchPlaceholder, text: $foldersQuery,
                                   isFocused: $foldersQueryFocused, accessibilityIdentifier: "folders.search",
                                   trailingText: TranscriberMatchCount.total(matchCounts.values))
                .transcriberListSearchBar(dragsWindow: false)
            if appState.privateMode {
                TranscriberPrivacyNote()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, TranscriberTheme.spacing16)
                    .padding(.vertical, TranscriberTheme.spacing8)
                    .overlay(alignment: .bottom) { TranscriberDivider(tone: .list) }
            }
        }
    }

    /// Back to the list of meetings, with the search of this page left behind.
    private func leaveFoldersPage() {
        foldersQuery = ""
        controller.showMeetingsList()
    }

    // MARK: LIST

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
                TranscriberEmptyState(symbol: "magnifyingglass", title: FoldersCopy.List.emptyTitle,
                                      detail: FoldersCopy.List.emptyDetail) {
                    Button { foldersQuery = ""; foldersQueryFocused = true } label: {
                        TranscriberButtonLabel(FoldersCopy.List.clearSearch)
                    }
                    .buttonStyle(.transcriber(.secondary))
                }
                .transcriberEmptyPlacement()
            } else {
                ScrollViewReader { reader in
                    meetingsFadingList(leadingInset: rem(TranscriberPageGrid.listTextInset)) {
                        LazyVStack(alignment: .leading, spacing: 0) {
                            ForEach(context.rows) { row in
                                foldersRow(row, context: context).id(row.item)
                            }
                        }
                        .padding(.horizontal, rem(TranscriberPageGrid.listPlateInset))
                        .padding(.vertical, TranscriberTheme.spacing8)
                        .keepsPlaceThroughZoom()
                    }
                    .focusSection()
                    .onChange(of: context.chosen?.item, initial: true) { _, item in
                        guard let item else { return }
                        Task { @MainActor in reader.scrollTo(item) }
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
                onSelect: { activateFolders(row.item, context: context) },
                onOpen: {}, onToggle: {}, marks: { EmptyView() }, people: { EmptyView() }, editor: EmptyView?.none)
            .folderDropPlate(session: appState.folderDrag) { foldersMemberPlate(row) }
        }
    }

    @ViewBuilder
    private func foldersPlaceRow(_ row: FoldersTree.Row, context: FoldersContext) -> some View {
        let id: Int64? = if case .folder(let value) = row.item { value } else { nil }
        let name = id.flatMap { key in appState.folders.first { $0.id == key }?.name } ?? FoldersCopy.List.unfiled
        let summary = row.folder
        let newest = summary?.newestDate
        let day = newest.map { FoldersPageText.day($0, now: context.now) }
        let content = TranscriberFolderTreeRowContent(
            kind: .folder(isOpen: row.isOpen, symbol: id == nil ? .tray : .folderSimple), depth: row.depth, name: name,
            count: summary?.count ?? 0, date: day ?? "", time: newest.map(FoldersPageText.clock) ?? "",
            length: summary.flatMap { FolderBrowserLogic.recordedLabel($0.totalDuration) } ?? "",
            spoken: FoldersTree.spoken(folder: name, count: summary?.count ?? 0, newest: day, isOpen: row.isOpen,
                                       depth: row.depth))
        let editor = id.flatMap { key in
            folderEdit?.cell == key ? folderNameField(key, height: TranscriberInlineTableMetrics.cellHeight) : nil
        }
        let view = TranscriberFolderTreeRow(
            content: content, layout: context.layout, isSelected: context.chosen?.item == row.item,
            onSelect: { appState.foldersPage.chosen = row.item },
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
        let day = start.map { FoldersPageText.day($0, now: context.now) } ?? ""
        let time = start.map(FoldersPageText.clock) ?? ""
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
            date: day, time: time, length: length ?? "", openTasks: open,
            spoken: FoldersTree.spoken(meeting: meeting.title, marks: MeetingsReadingMarks.spoken(marks), open: open,
                                       people: links.map(\.person.displayName), date: day, time: time, length: length,
                                       depth: row.depth))
        TranscriberFolderTreeRow(
            content: content, layout: context.layout, isSelected: context.chosen?.item == row.item,
            onSelect: { appState.foldersPage.chosen = row.item },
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
                    TranscriberAvatarStack(links: links, meetingID: meeting.id, faces: FoldersPageMetrics.faces)
                }
            },
            editor: EmptyView?.none)
        .transcriberItemContextMenu(
            itemID: folderGridID(.meeting(meeting.id)), title: meeting.title,
            lazySections: { entry.map { meetingSections($0.record) } ?? [] },
            cornerRadius: TranscriberTheme.cornerMedium,
            onSelect: { appState.foldersPage.chosen = row.item },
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
            minimum: rem(MeetingsDeskMetrics.previewMinimum),
            maximum: MeetingsDeskMetrics.previewPullMaximum(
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
        if let meeting = dragged ?? context.selection?.meeting {
            let known = dragged == nil ? context.selectedMeeting
                : appState.meetingRows.first { $0.id == meeting.id } ?? controller.meetingToDraw(id: meeting.id)
            VStack(spacing: 0) {
                foldersReading(meeting, known: known, context: context)
                    .frame(maxHeight: .infinity, alignment: .top)
                Button { controller.showMeetingDocument(id: meeting.id) } label: {
                    TranscriberButtonLabel(meeting.id == appState.recordingMeetingID
                                           ? FoldersCopy.openNotes : FoldersCopy.openMeeting)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.transcriber(.primary))
                .padding(TranscriberTheme.spacing20)
                .accessibilityIdentifier("folders.openMeeting")
            }
            .background(TranscriberTheme.backgroundBase)
        } else if let folder = context.selectedFolder {
            FolderSummaryDetail(summary: folder.drawingNewest { foldersGlyph($0) }, now: context.now) { id in
                controller.showMeetingDocument(id: id)
            }
        } else {
            MeetingsNothingSelected()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(TranscriberTheme.backgroundBase)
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
                onCopySummary: { copySummary($0) },
                onToggle: { toggleTask(of: entry.record, line: $0) }
            )
        } else {
            // The batch is still reading, so the head stands from the light row alone until
            // the entry lands.
            let start = MeetingBrowserLogic.parseDate(meeting.startTime).map {
                "\(TranscriberDateFormatting.listDate($0)) \($0.formatted(date: .omitted, time: .shortened))"
            }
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
            .padding(TranscriberTheme.spacing20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(TranscriberTheme.backgroundBase)
        }
    }

    // MARK: MOVES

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
            appState.foldersPage.chosen = item
            toggleFoldersFolder(item, context: context)
        case .older(let key):
            // The row leaves, so the choice moves to the one before it.
            if let index = context.rows.firstIndex(where: { $0.item == item }), index > 0 {
                appState.foldersPage.chosen = context.rows[index - 1].item
            }
            appState.foldersPage.showsAll.insert(key)
        }
    }

    /// Puts a new folder into the list with its name field open.
    func createFolderOnFoldersPage(_ id: Int64, parent: Int64?, name: String) {
        if !showsFoldersPage { controller.openFoldersPage() }
        foldersQuery = ""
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

    private func foldersActionSections(_ context: FoldersContext) -> [TranscriberActionSection] {
        var own: [TranscriberActionSection] = []
        var export: [TranscriberActionSection] = []
        if let meeting = context.selectedMeeting {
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
                createFolder(parent: nil)
            },
        ])]
        sections += foldersSortSections(context.sort)
        sections.append(TranscriberActionSection(id: "screen", title: FoldersCopy.meetings, actions: screenActions()))
        sections.append(contentsOf: DashboardSidebarCommand.panelSections(dashboardSidebar, setUpAgain: { controller.showOnboardingAgain() }))
        return Self.panelOrder(meeting: own, export: export, page: sections)
    }

    private func foldersPanelOverlay(_ context: FoldersContext, paneWidth: CGFloat) -> some View {
        var title = context.selectedMeeting?.title ?? FoldersCopy.folders
        if case .folder(let id)? = context.selection?.item,
           let folder = appState.folders.first(where: { $0.id == id }) {
            title = folder.name
        }
        return actionPanelOverlay(root: foldersActionSections(context), title: title, paneWidth: paneWidth)
    }

    private func foldersBarContent(_ context: FoldersContext) -> MeetingsActionBarContent {
        let primary: String?
        switch context.selection {
        case nil: primary = nil
        case let row? where row.meeting != nil:
            primary = row.meeting?.id == appState.recordingMeetingID ? FoldersCopy.openNotes : FoldersCopy.openMeeting
        case let row? where row.item.folderKey != nil:
            primary = row.isOpen ? FoldersCopy.Actions.closeFolder : FoldersCopy.Actions.openFolder
        default: primary = FoldersCopy.Actions.showOlder
        }
        var content = MeetingsActionBarContent(title: FoldersCopy.folders, detail: nil, toast: toast, primaryLabel: primary)
        content.asksInWindow = true
        content.showsAsk = false
        return content
    }

    // MARK: KEYS

    private func foldersTypeSelect(_ characters: String, context: FoldersContext) -> Bool {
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
            appState.foldersPage.chosen = context.rows[index].item
        }
        return true
    }

    private func moveFolders(by offset: Int, context: FoldersContext) -> Bool {
        let order = context.rows.map(\.item)
        guard !order.isEmpty else { return false }
        if let next = TranscriberListSelection.moved(context.chosen?.item, in: order, by: offset) {
            appState.foldersPage.chosen = next
        }
        return true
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
            guard let item = context.selection?.item else { return false }
            activateFolders(item, context: context)
            return true
        case .escape:
            if chrome.chatPanelOpen { chrome.chatPanelOpen = false; foldersQueryFocused = true; return true }
            if !foldersQuery.isEmpty { foldersQuery = ""; return true }
            return false
        case .itemMenu:
            guard let item = context.selection?.item.browserItem else { return false }
            return TranscriberSecondaryClickRegistry.shared.trigger(itemID: folderGridID(item))
        case .shortcut(let shortcut):
            if shortcut == MeetingsBottomEdge.askShortcut { controller.showMeetingChatWindow(); return true }
            if focus == .multiLineEditor { return false }
            if shortcut == MeetingsBottomEdge.actionsShortcut { toggleActionPanel(); return true }
            if shortcut == MeetingsBottomEdge.personShortcut, let id = context.selectedMeeting?.id {
                return TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == TranscriberAvatarStack.triggerID(meetingID: id, index: 0) }, in: NSApp.keyWindow)
            }
            if shortcut == FolderBrowserLogic.backShortcut { folderStepBack(); return true }
            if shortcut == FolderBrowserLogic.forwardShortcut { folderStepForward(); return true }
            if shortcut == FolderBrowserLogic.enclosingShortcut {
                guard let parent = context.selection?.parent else { return false }
                appState.foldersPage.chosen = parent
                return true
            }
            if shortcut == FolderBrowserLogic.openShortcut {
                guard let item = context.selection?.item else { return false }
                activateFolders(item, context: context)
                return true
            }
            if shortcut == .leftArrow || shortcut == .rightArrow {
                guard let row = context.chosen else { return false }
                let next = shortcut == .leftArrow
                    ? FoldersTree.left(of: row, state: appState.foldersPage, rows: context.rows)
                    : FoldersTree.right(of: row, state: appState.foldersPage, rows: context.rows)
                guard let next else { return false }
                appState.foldersPage = next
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

// MARK: - 4. WAY IN
/// The labelled way from Meetings to the Folders page.
struct MeetingsAllFoldersButton: View {
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            TranscriberButtonLabel(FoldersCopy.allFolders, leading: .folderSimple)
        }
        .buttonStyle(.transcriber(.quiet))
        .fixedSize()
        .help(FoldersCopy.Actions.openFoldersInOneList)
        .accessibilityIdentifier("meetings.allFolders")
    }
}
