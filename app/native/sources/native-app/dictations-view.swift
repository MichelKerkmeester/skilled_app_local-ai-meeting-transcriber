// ───────────────────────────────────────────────────────────────
// MODULE: Dictations View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import AVFoundation
import AppKit
import SwiftUI
import TranscriberCore

// MARK: - 1b. EMPTY DICTATIONS STATE
/// The pure state decisions of an empty Dictations page: which cause shows, the exact copy and
/// the gesture instruction built from the configured binding, so the key cap and the spoken
/// sentence always name the same key.
enum DictationsEmptyStateLogic {
    enum State: Equatable {
        case firstTime
        case filteredMiss
        case searching
        case missingMicrophonePermission
        case missingShortcut
    }

    struct Copy: Equatable {
        let title: String
        let detail: String
        let actionTitle: String?
    }

    static var pageTitle: String { DictationsCopy.pageTitle }
    static var footerDetail: String { DictationsCopy.footerDetail }
    static var changeShortcutTitle: String { DictationsCopy.Empty.changeShortcut }
    static var clearSearchTitle: String { DictationsCopy.Empty.clearSearch }
    static var clearFiltersTitle: String { DictationsCopy.Empty.clearFilters }

    static func bindingLabel(for hotkey: HotkeyConfig) -> String {
        guard !hotkey.isCombination, let symbol = HotkeyConfig.symbolLabel(for: hotkey.keyCode) else {
            return hotkey.displayLabel
        }
        let parts = symbol.split(separator: " ", maxSplits: 1)
        guard parts.count == 2 else { return hotkey.displayLabel }
        return "\(parts[1]) \(hotkey.label)"
    }

    static func gesturePrefix(isToggle: Bool) -> String { isToggle ? DictationsCopy.Empty.Gesture.press : DictationsCopy.Empty.Gesture.hold }
    static func gestureSuffix(isToggle: Bool) -> String {
        isToggle ? DictationsCopy.Empty.Gesture.toggleSuffix : DictationsCopy.Empty.Gesture.holdSuffix
    }

    static func gestureInstruction(bindingLabel: String, isToggle: Bool) -> String {
        "\(gesturePrefix(isToggle: isToggle)) \(bindingLabel) \(gestureSuffix(isToggle: isToggle))"
    }

    static func state(hasDictations: Bool, isSearching: Bool, hasFilter: Bool,
                      hasMicrophonePermission: Bool, hasShortcut: Bool) -> State? {
        guard !hasDictations else { return nil }
        if isSearching { return .searching }
        if hasFilter { return .filteredMiss }
        if !hasMicrophonePermission { return .missingMicrophonePermission }
        if !hasShortcut { return .missingShortcut }
        return .firstTime
    }

    /// `query` and `total` word a search that found nothing. A list still paging passes no total.
    static func copy(for state: State, query: String = "", total: Int? = nil) -> Copy {
        switch state {
        case .firstTime:
            return Copy(title: DictationsCopy.Empty.firstTimeTitle,
                        detail: DictationsCopy.Empty.firstTimeDetail,
                        actionTitle: changeShortcutTitle)
        case .filteredMiss:
            return Copy(title: DictationsCopy.Empty.filteredMissTitle,
                        detail: DictationsCopy.Empty.filteredMissDetail,
                        actionTitle: clearFiltersTitle)
        case .searching:
            let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
            let all = total.map { $0 == 1 ? DictationsCopy.Empty.oneDictation : DictationsCopy.Empty.allDictations($0) } ?? DictationsCopy.Empty.everyDictation
            return Copy(title: term.isEmpty ? DictationsCopy.Empty.searchingTitle : DictationsCopy.Empty.noMatchFor(term),
                        detail: DictationsCopy.Empty.clearSearchDetail(all),
                        actionTitle: clearSearchTitle)
        case .missingMicrophonePermission:
            return Copy(title: DictationsCopy.Empty.microphoneTitle,
                        detail: DictationsCopy.Empty.microphoneDetail,
                        actionTitle: DictationsCopy.Empty.openMicrophoneSettings)
        case .missingShortcut:
            return Copy(title: DictationsCopy.Empty.shortcutTitle,
                        detail: DictationsCopy.Empty.shortcutDetail,
                        actionTitle: DictationsCopy.Empty.openShortcuts)
        }
    }
}

// MARK: - 2. DICTATIONS VIEW
/// Every dictation in full as a feed: the search field with its filter chips on top, day
/// headings counting each day, one entry per dictation with its whole text, and the action
/// bar with Copy text on Command C. The newest entry is chosen when the page opens.
struct DictationsView: View {
    let appState: AppState
    let controller: TranscriberController
    /// The dashboard sidebar the Command-K panel offers to show or hide. Absent outside the
    /// dashboard, so a page drawn on its own lists no sidebar row.
    @Environment(DashboardSidebarPresentation.self) private var dashboardSidebar: DashboardSidebarPresentation?
    /// Shared with the dashboard, which draws the bottom edge of the list.
    var chrome = MeetingsListChrome()
    @Environment(\.meetingsListOpenPanel) private var openPanelOnAppear
    @Environment(\.transcriberPresetSearch) private var presetSearch
    @Environment(\.dictationsInitialExpanded) private var initialExpanded
    @State private var selectedFilter: HistoryDateFilter = .all
    @State private var search = ""
    @FocusState private var searchFocused: Bool
    @State private var searchRows: [DictationRecord] = []
    /// How many times the search text occurs in each listed dictation, from the search's own pass.
    @State private var searchMatchCounts: [String: Int] = [:]
    @State private var settledSearchKey: String?
    @State private var searchError: String?
    /// Bumped by Try again, so the failed search runs once more.
    @State private var searchAttempt = 0
    @State private var list = ActivityListModel()
    /// The dictations with kept sound, read once per load and never per draw.
    @State private var soundIDs: Set<Int64> = []
    /// The figures of each day under the filters and search, by its local `yyyy-MM-dd` day.
    @State private var dayFigures: [String: DictationDayFigure] = [:]
    @StateObject private var suggestionModel = NotesSuggestionModel()
    @State private var suggestionEntryID: String?
    @State private var suggestionCanRetry = false
    @State private var showingOriginalIDs: Set<String> = []
    @State private var undoableReplacementID: String?
    @State private var player = DictationAudioPlayer()
    private struct PendingConsent {
        let label: String
        let localConfig: AppConfig?
        let record: DictationRecord
    }
    @State private var pendingConsent: PendingConsent?
    private struct PendingNote {
        let record: DictationRecord
        let folderID: Int64?
    }
    @State private var pendingNote: PendingNote?

    private var isSearching: Bool { !search.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    /// Everything a search answers to, so a filter change or a deletion searches again.
    private var searchKey: String {
        [search, appState.dictationFromDate ?? "", appState.dictationToDate ?? "",
         String(describing: appState.dictationOriginFilter), String(describing: appState.dictationApplicationFilter),
         String(appState.dictationRows.count)].joined(separator: "|")
    }

    /// The counts of the rows on screen, none while a new search is still running.
    private var visibleMatchCounts: [String: Int] {
        isSearching && settledSearchKey == searchKey ? searchMatchCounts : [:]
    }

    private var entries: [TimelineEntry] {
        let records = isSearching ? (settledSearchKey == searchKey ? searchRows : []) : appState.dictationRows
        return records.map(TimelineEntry.dictation)
    }

    private var searchPending: Bool { isSearching && settledSearchKey != searchKey }

    private var searchTerms: [String] {
        isSearching ? TranscriberSearchHighlightLogic.terms(in: search) : []
    }

    /// Everything the keyboard, the action panel and the bar read from one render.
    private struct ListState {
        let entries: [TimelineEntry]
        let groups: [ActivityDayGroup]
        let rows: [String: ActivityRow]
        let order: [String]
        let selection: String?
        let root: [TranscriberActionSection]
    }

    private var listState: ListState {
        let entries = entries
        let groups = ActivityListLogic.dayGroups(entries)
        let counts = visibleMatchCounts
        let rows = Dictionary(entries.map { ($0.id, ActivityListLogic.row(for: $0, showsKind: false, matchCount: counts[$0.id],
                                                                        searchTerms: searchTerms)) },
                              uniquingKeysWith: { first, _ in first })
        let order = groups.flatMap { $0.entries.map(\.id) }
        let selection = ActivityListLogic.effectiveSelection(list.selection, order: order)
        let selected: (ActivityRow, TimelineEntry)? = selection.flatMap { id in
            guard let entry = entries.first(where: { $0.id == id }), let row = rows[id] else { return nil }
            return (row, entry)
        }
        return ListState(entries: entries, groups: groups, rows: rows, order: order, selection: selection,
                         root: actionSections(selected))
    }

    var body: some View {
        let state = listState
        return focusBehaviors(listBehaviors(content(state), state: state))
            .task { await controller.refreshFailedDictations() }
            .task(id: "\(searchKey)|\(searchAttempt)") { await runSearch() }
    }

    private func content(_ state: ListState) -> some View {
        TranscriberListScreen(search: {
            // An empty page is named by its bar alone: there is nothing to search yet.
            if hasAnyDictations || isSearching {
                searchRow
                    .transcriberPinnedPageColumn(maxWidth: TranscriberPageGrid.wideColumn, gutter: 0)
            }
        }) {
            if !controller.shownFailedDictations.isEmpty {
                FailedDictationsView(appState: appState, controller: controller)
                    .padding(.horizontal, TranscriberTheme.spacing16)
                    .padding(.vertical, TranscriberTheme.spacing12)
                    .transcriberPinnedPageColumn(maxWidth: TranscriberPageGrid.wideColumn, gutter: 0)
            }
            if searchPending && state.entries.isEmpty {
                ActivityLoadingView(label: DictationsCopy.Search.loadingLabel)
            } else if isSearching, let searchError {
                TranscriberNotice(style: .failure, title: DictationsCopy.Search.failedTitle, message: searchError,
                                  actionTitle: DictationsCopy.Search.retryTitle, action: retrySearch)
                    .padding(TranscriberTheme.spacing16)
                    .transcriberPinnedPageColumn(maxWidth: TranscriberPageGrid.wideColumn, gutter: 0)
                Spacer(minLength: 0)
            } else if state.entries.isEmpty {
                emptyState
            } else {
                listScroll(groups: state.groups, rows: state.rows,
                           selection: ActivityListLogic.effectiveSelection(list.selection, order: state.order))
            }
        }
    }

    /// Whether the library holds any dictation at all: metrics, filters and formatting tips stay
    /// out of an empty page until a first session exists.
    private var hasAnyDictations: Bool {
        !appState.dictationRows.isEmpty || appState.dictationStats.totalSessions > 0
    }

    private var hasActiveFilter: Bool {
        selectedFilter != .all || appState.dictationOriginFilter != .all || appState.dictationApplicationFilter != nil
    }

    /// The microphone permission the empty states read. An unloaded snapshot keeps the first-time
    /// state, and a known denial shows the Microphone settings recovery.
    private var microphoneAuthorized: Bool {
        guard let snapshot = appState.interactionPermissionSnapshot else { return true }
        return snapshot.microphone
    }

    private var hasDictationShortcut: Bool {
        let config = appState.config
        return config.dictationHotkey.isValidDictationShortcut
            && (config.enablePushToTalk || config.isDictationCombinationToggle || config.dictationHotkey.isCombination)
    }

    private var emptyStateKind: DictationsEmptyStateLogic.State {
        // Asked only while the list is empty, so a search or a filter that found nothing says so.
        DictationsEmptyStateLogic.state(hasDictations: false, isSearching: isSearching,
                                        hasFilter: hasActiveFilter, hasMicrophonePermission: microphoneAuthorized,
                                        hasShortcut: hasDictationShortcut) ?? .firstTime
    }

    private func listBehaviors(_ view: some View, state: ListState) -> some View {
        view
            .overlay(alignment: .bottomTrailing) {
                if list.panel.isOpen {
                    TranscriberActionPanelOverlay(
                        pageTitle: list.panel.pageTitle,
                        sections: list.panel.visibleSections(root: state.root),
                        selectedID: list.panel.selectedID(root: state.root),
                        query: Binding(get: { list.panel.query }, set: { list.panel.query = $0 }),
                        onQueryChanged: { list.panel.selection = nil },
                        onRun: { list.run($0) },
                        onDismiss: { list.panel.close() },
                        onBack: { list.panel.back() },
                        listedSections: list.panel.currentSections(root: state.root)
                    )
                }
            }
            .transcriberKeyMonitor(isActive: true, editorShortcuts: [ActivityShortcuts.ask, ActivityShortcuts.copyText]) { command, focus in
                if case .shortcut(let shortcut) = command, shortcut == ActivityShortcuts.ask { list.panel.close(); controller.showMeetingChatWindow(); return true }
                if case .shortcut(let shortcut) = command, shortcut == ActivityShortcuts.copyText {
                    let hasSelection = (NSApp.keyWindow?.fieldEditor(true, for: nil)?.selectedRange.length ?? 0) > 0
                    if DictationFeedLogic.shouldCopyEntry(hasTextSelection: hasSelection),
                       let selection = state.selection {
                        copyEntry(selection, state: state)
                        return true
                    }
                    return false
                }
                if case .shortcut(let shortcut) = command, shortcut == TranscriberShortcut("z", .command),
                   !searchFocused, controller.pendingDeletes.isEmpty, let undoable = undoableReplacementID {
                    undoImprovementByID(undoable, state: state)
                    return true
                }
                return list.handle(command, focus: focus, order: state.order, root: state.root, chrome: chrome, query: $search, restsUnmarked: false) { id in
                    runPrimary(id, state: state) }
            }
            .onChange(of: state.order) { previous, current in
                // A refresh keeps the chosen row. A suggestion whose entry left the list drops its card.
                list.selection = list.selection.flatMap {
                    TranscriberListSelection.reconciled($0, previousOrder: previous, newOrder: current)
                }
                if let suggestionEntryID, !current.contains(suggestionEntryID) {
                    discardSuggestion()
                }
                Task { await loadSoundIDs() }
            }
            .onChange(of: appState.dictationState) { _, state_ in
                if state_ != .idle { player.stop() }
            }
            .onChange(of: barContent(count: state.entries.count, total: appState.filteredDictationStats.totalSessions,
                                      row: state.selection.flatMap { state.rows[$0] },
                                      entry: state.selection.flatMap { id in state.entries.first { $0.id == id } }),
                      initial: true) { _, content in
                chrome.bar = content
            }
            .onChange(of: chrome.primaryRequest) { _, _ in
                if let selection = state.selection { runPrimary(selection, state: state) }
            }
            .onChange(of: chrome.actionsRequest) { _, _ in
                list.togglePanel(chrome: chrome)
            }
            .onChange(of: chrome.hintRequest) { _, _ in
                if let selection = state.selection { list.toggleDetails(selection) }
            }
            .onChange(of: chrome.secondaryRequest) { _, _ in
                if let action = TranscriberActionPanelLogic.action(for: ActivityShortcuts.paste, in: state.root) {
                    list.run(action)
                }
            }
    }

    private func focusBehaviors(_ view: some View) -> some View {
        view
            .onChange(of: list.panel.isOpen) { _, open in
                if !open { searchFocused = true }
            }
            .onChange(of: chrome.chatPanelOpen) { _, open in
                if !open && !list.panel.isOpen { searchFocused = true }
            }
            .onChange(of: search) { _, _ in
                list.selection = nil
            }
            // The first dictation brings the search field, which takes the keyboard as it would
            // on opening the page.
            .onChange(of: hasAnyDictations) { _, has in
                if has { searchFocused = true }
            }
            .onAppear {
                searchFocused = true
                installRowHandlers()
                if let presetSearch { search = presetSearch }
                if let initialExpanded { list.expanded.insert(initialExpanded) }
                switch openPanelOnAppear {
                case .actions: list.togglePanel(chrome: chrome)
                case .chat: chrome.toggleChatPanel()
                case .none: break
                }
            }
            .task { await loadSoundIDs() }
            .onDisappear {
                chrome.chatPanelOpen = false
                list.panel.close()
                player.stop()
            }
            .activityDeleteConfirmation(model: list, controller: controller)
            .transcriberDialog(isPresented: consentBinding, title: DictationsCopy.Consent.hostedTitle,
                               message: DictationsCopy.Consent.improveMessage(pendingConsent?.label), actions: [
                .init(title: DictationsCopy.Consent.useLabel(pendingConsent?.label)) { acceptConsent() },
                .init(title: DictationsCopy.Consent.useLocal, role: .secondary) { declineConsent() },
                .cancel(DictationsCopy.cancel) { pendingConsent = nil },
            ])
            .transcriberDialog(isPresented: noteBinding, title: DictationsCopy.Consent.anotherNoteTitle,
                               message: DictationsCopy.Consent.anotherNoteMessage, actions: [
                .init(title: DictationsCopy.Consent.anotherNote) { confirmPendingNote() },
                .cancel(DictationsCopy.cancel) { pendingNote = nil },
            ])
    }

    private func loadDayFigures(searchText: String, key: String) async {
        // The figures land only while the search they were counted for still stands,
        // so a slow count for the previous words cannot settle on the new search.
        await CurrentStepGate.run(
            stillCurrent: { searchKey == key },
            step: { try? await controller.dictationDayFigures(searchText: searchText) },
            onResult: { figures in
                guard let figures else { return }
                dayFigures = Dictionary(uniqueKeysWithValues: figures.map { ($0.day, $0) })
            })
    }

    private func loadSoundIDs() async {
        let store = controller.dictationAudioStore
        soundIDs = await Task.detached(priority: .utility) { store.presentIDs() }.value
    }

    private func runSearch() async {
        guard isSearching else {
            searchRows = []; searchMatchCounts = [:]; searchError = nil; settledSearchKey = nil
            await loadDayFigures(searchText: "", key: searchKey)
            return
        }
        let key = searchKey
        do {
            try await Task.sleep(for: .milliseconds(150))
            let found = try await controller.searchDictations(text: search, limit: 200)
            await loadDayFigures(searchText: search, key: key)
            try Task.checkCancellation()
            guard key == searchKey else { return }
            searchRows = found.records
            searchMatchCounts = found.matchCounts
            searchError = nil
            settledSearchKey = key
        } catch is CancellationError {
        } catch {
            guard !Task.isCancelled, key == searchKey else { return }
            searchRows = []
            searchError = DictationsCopy.Search.failedMessage
            settledSearchKey = key
        }
    }

    private func retrySearch() {
        searchError = nil
        settledSearchKey = nil
        searchAttempt += 1
    }

    private func clearFilters() {
        if selectedFilter != .all { applyFilter(.all) }
        if appState.dictationOriginFilter != .all { controller.filterDictations(origin: .all) }
        if appState.dictationApplicationFilter != nil { controller.filterDictations(application: nil) }
    }

    // MARK: - 2b. ENTRY ACTIONS

    private var consentBinding: Binding<Bool> {
        Binding(get: { pendingConsent != nil }, set: { if !$0 { pendingConsent = nil } })
    }

    private var noteBinding: Binding<Bool> {
        Binding(get: { pendingNote != nil }, set: { if !$0 { pendingNote = nil } })
    }

    private func installRowHandlers() {
        list.onPlaySound = { entry in togglePlay(entry) }
        list.onImprove = { entry in improve(entry) }
        list.onMakeNote = { entry, folderID in makeNote(entry, folderID: folderID) }
        list.onToggleOriginal = { id in toggleOriginal(id) }
        list.onUndoImprovement = { entry in undoImprovement(entry) }
        list.noteFolderSections = { entry in
            TranscriberFolderSections.sections(idPrefix: "dictation-note", folders: appState.folders, selected: nil) { folderID, _ in
                self.makeNote(entry, folderID: folderID)
            }
        }
    }

    private func record(of entry: TimelineEntry) -> DictationRecord? {
        if case .dictation(let record) = entry { return record }
        return nil
    }

    private func shownText(of record: DictationRecord, entryID: String) -> String {
        if showingOriginalIDs.contains(entryID), let original = record.originalText, !original.isEmpty {
            return original
        }
        return record.rawText
    }

    private func copyEntry(_ id: String, state: ListState) {
        guard let entry = state.entries.first(where: { $0.id == id }), let record = record(of: entry) else { return }
        copyRecord(record, entryID: id)
    }

    private func copyRecord(_ record: DictationRecord, entryID: String) {
        let text = shownText(of: record, entryID: entryID)
        guard !text.isEmpty else { return }
        controller.copyToClipboard(text)
        list.showToast(DictationsCopy.copied)
    }

    private func togglePlay(_ entry: TimelineEntry) {
        guard let record = record(of: entry) else { return }
        let url = controller.dictationAudioStore.presentURL(for: record.id)
        Task {
            let outcome = await player.toggle(dictationID: record.id, url: url, durationSeconds: record.durationSeconds)
            switch outcome {
            case .missing:
                soundIDs.remove(record.id)
                list.showToast(DictationsCopy.Actions.soundMissing)
            case .unreadable:
                list.showToast(DictationsCopy.Actions.soundUnreadable)
            case .ready:
                break
            }
        }
    }

    private func improve(_ entry: TimelineEntry) {
        guard let record = record(of: entry) else { return }
        list.selection = entry.id
        suggestionEntryID = entry.id
        let route = DictationImproveRoute.route(config: controller.config,
                                                localAvailable: controller.dictationImproveLocalAvailable())
        switch route {
        case .send(let configuration):
            suggestionCanRetry = true
            Task { await controller.improveDictation(record, model: suggestionModel, config: configuration) }
        case .needsConsent(let label, let localConfig):
            pendingConsent = PendingConsent(label: label, localConfig: localConfig, record: record)
        case .unavailable:
            suggestionCanRetry = false
            suggestionModel.setRenderState(
                .failed(skillTitle: DictationsCopy.Actions.improveWriting,
                        providerLabel: NotesSuggestionProvider.label(config: controller.config),
                        message: DictationImproveRoute.unavailableMessage),
                blockID: nil)
        }
    }

    private func acceptConsent() {
        guard let pending = pendingConsent else { pendingConsent = nil; return }
        pendingConsent = nil
        controller.setDictationImproveHostedConsent(
            providerBackend: MeetingSummaryBackendOption.resolved(controller.config.meetingSummaryBackend).backend)
        suggestionCanRetry = true
        let configuration = controller.config
        let record = pending.record
        Task { await controller.improveDictation(record, model: suggestionModel, config: configuration) }
    }

    private func declineConsent() {
        guard let pending = pendingConsent else { pendingConsent = nil; return }
        pendingConsent = nil
        switch DictationImproveRoute.afterConsentDeclined(localConfig: pending.localConfig) {
        case .send(let configuration):
            suggestionCanRetry = true
            let record = pending.record
            Task { await controller.improveDictation(record, model: suggestionModel, config: configuration) }
        case .needsConsent, .unavailable:
            suggestionCanRetry = false
            suggestionModel.setRenderState(
                .failed(skillTitle: DictationsCopy.Actions.improveWriting,
                        providerLabel: NotesSuggestionProvider.label(config: controller.config),
                        message: DictationImproveRoute.unavailableMessage),
                blockID: nil)
        }
    }

    private func discardSuggestion() {
        suggestionModel.discard()
        suggestionEntryID = nil
        suggestionCanRetry = false
    }

    private func acceptSuggestion(entry: TimelineEntry) {
        guard let record = record(of: entry), let proposal = suggestionModel.accept() else { return }
        suggestionEntryID = nil
        suggestionCanRetry = false
        if controller.acceptDictationImprovement(recordID: record.id, proposedText: proposal.proposedText,
                                                   expectedText: proposal.originalText) {
            undoableReplacementID = entry.id
            list.showToast(DictationsCopy.Actions.improved)
        } else {
            list.showToast(DictationsCopy.Actions.replacementMismatch)
        }
    }

    private func toggleOriginal(_ id: String) {
        if showingOriginalIDs.contains(id) { showingOriginalIDs.remove(id) } else { showingOriginalIDs.insert(id) }
    }

    private func undoImprovement(_ entry: TimelineEntry) {
        guard let record = record(of: entry) else { return }
        undoImprovement(recordID: record.id, entryID: entry.id)
    }

    private func undoImprovementByID(_ id: String, state: ListState) {
        guard let entry = state.entries.first(where: { $0.id == id }), let record = record(of: entry) else { return }
        undoImprovement(recordID: record.id, entryID: id)
    }

    private func undoImprovement(recordID: Int64, entryID: String) {
        if controller.undoDictationImprovement(recordID: recordID) {
            showingOriginalIDs.remove(entryID)
            if undoableReplacementID == entryID { undoableReplacementID = nil }
            list.showToast(DictationsCopy.Actions.improvementUndone)
        } else {
            list.showToast(DictationsCopy.Actions.noOriginal)
        }
    }

    private func makeNote(_ entry: TimelineEntry, folderID: Int64?) {
        guard let record = record(of: entry) else { return }
        if DictationFeedLogic.needsNoteConfirmation(madeFromIDs: controller.noteMadeFromDictation(record.id) ? [record.id] : [],
                                                     dictationID: record.id) {
            pendingNote = PendingNote(record: record, folderID: folderID)
            return
        }
        performMakeNote(record, folderID: folderID)
    }

    private func confirmPendingNote() {
        guard let note = pendingNote else { pendingNote = nil; return }
        pendingNote = nil
        performMakeNote(note.record, folderID: note.folderID)
    }

    private func performMakeNote(_ record: DictationRecord, folderID: Int64?) {
        if controller.makeNote(from: record, folderID: folderID) != nil {
            list.showToast(DictationsCopy.Actions.noteMade)
        } else {
            list.showToast(DictationsCopy.Actions.noteFailed)
        }
    }

    // MARK: - 3. HEADER

    private var searchRow: some View {
        let counts = visibleMatchCounts
        let shownCount = entries.count
        let searching = isSearching
        return TranscriberSearchBar(
            DictationsCopy.Search.placeholder, text: $search, isFocused: $searchFocused,
            count: searching ? ActivityListLogic.searchCountLabel(matches: counts.values.reduce(0, +), records: shownCount) : nil,
            accessibilityIdentifier: "dictations.search",
            chrome: .search
        ) {
            if !appState.dictationTargetApplications.isEmpty || appState.dictationApplicationFilter != nil {
                TargetApplicationFilterMenu(
                    applications: appState.dictationTargetApplications,
                    selection: appState.dictationApplicationFilter,
                    onSelect: { controller.filterDictations(application: $0) },
                    asScopeChip: true
                )
            }
            dateFilterButton
            if appState.showsDeviceOriginFilter {
                RecordOriginPicker(selection: Binding(
                    get: { appState.dictationOriginFilter },
                    set: { controller.filterDictations(origin: $0) }
                ))
            }
            if appState.config.resolvedOnboardingUseCase.includesVoiceNotes {
                voiceNoteButton
            }
        }
    }

    private var voiceNoteButton: some View {
        let isRecording = appState.isVoiceNoteRecording
        return Button {
            controller.toggleVoiceNoteRecording()
        } label: {
            HStack(spacing: TranscriberTheme.spacing6) {
                TranscriberIcon((isRecording) ? .stop : .microphone, size: TranscriberTheme.glyphSmall, weight: .state)
                    // Filled red belongs to the recording bar; here the glyph alone carries the hue.
                    .foregroundStyle(isRecording ? TranscriberTheme.recordingFill : TranscriberTheme.textPrimary)
                Text(isRecording ? DictationsCopy.VoiceNote.stop : DictationsCopy.VoiceNote.record)
                    .font(TranscriberTheme.captionSemibold())
            }
            .padding(.horizontal, rem(TranscriberControlSize.regular.sidePadding))
        }
        .buttonStyle(.transcriber(isRecording ? .secondary : .primary, size: .regular))
        .disabled(appState.dictationState == .transcribing)
    }

    @ViewBuilder
    private var dateFilterButton: some View {
        TranscriberMenuTrigger(itemID: "dictations.date-filter", title: DictationsCopy.dateRange,
                          sections: [TranscriberActionSection(id: "date-range", actions: availableFilters.map { filter in
                              TranscriberAction(id: "date-\(String(describing: filter))", title: filter.label, symbol: "calendar",
                                           mark: selectedFilter == filter ? .on : .off) { applyFilter(filter) }
                          }, kind: .radio)],
                          keepsSectionTitles: true, help: DictationsCopy.dateRange, variant: .list) {
            // The chip of "All apps" beside it, so the two scopes of one search read alike.
            TranscriberScopeChipLabel(title: selectedFilter.label)
                .transcriberScopeChip()
        }
        .fixedSize()
        .accessibilityLabel(DictationsCopy.dateRange)
        .accessibilityValue(selectedFilter.label)
    }

    // MARK: - 4. LIST

    private func dayKey(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    /// The figures of one day heading. A press opens the word section of Insights.
    private func dayFiguresButton(_ group: ActivityDayGroup) -> some View {
        let figure = dayFigures[dayKey(group.id)]
        let count = figure?.count ?? group.entries.count
        let words = figure?.words ?? group.entries.reduce(0) { sum, entry in
            sum + (record(of: entry)?.wordCount ?? 0)
        }
        let text = DictationFeedLogic.dayFiguresText(count: count, words: words)
        return Button {
            controller.openInsights(section: .words)
        } label: {
            Text(text)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
        }
        .buttonStyle(.transcriber(.quiet))
        .transcriberHelp(DictationsCopy.Actions.wordActivityHelp)
        .accessibilityLabel(text)
        .accessibilityHint(DictationsCopy.Actions.wordActivityHint)
        .padding(.bottom, TranscriberListSectionHeader.prominentBottomInset)
    }

    /// The suggestion card under the entry it belongs to, at the width the text column leaves.
    @ViewBuilder
    private func suggestionCard(for entry: TimelineEntry, width: CGFloat) -> some View {
        if suggestionEntryID == entry.id {
            let cardWidth = min(max(width - rem(DictationFeedMetrics.textLeadingInset)
                                    - 2 * rem(DictationFeedMetrics.entryInset), 0),
                                    rem(DictationFeedMetrics.suggestionCardMaximumWidth))
            switch suggestionModel.state {
            case .idle:
                EmptyView()
            case .pending(let title, let provider):
                NotesSuggestionCard(skillTitle: title, providerLabel: provider, isPending: true,
                                    width: cardWidth, onAccept: {},
                                    onDiscard: { discardSuggestion() })
            case .failed(let title, let provider, let message):
                NotesSuggestionCard(skillTitle: title, providerLabel: provider, errorMessage: message,
                                    width: cardWidth, onAccept: {},
                                    onDiscard: { discardSuggestion() },
                                    onRetry: suggestionCanRetry ? { Task { await suggestionModel.retry() } } : nil)
            case .proposed(let proposal):
                NotesSuggestionCard(skillTitle: proposal.skillTitle, providerLabel: proposal.providerLabel,
                                    proposedText: proposal.proposedText, width: cardWidth,
                                    onAccept: { acceptSuggestion(entry: entry) },
                                    onDiscard: { discardSuggestion() })
            }
        }
    }

    private func listScroll(groups: [ActivityDayGroup], rows: [String: ActivityRow], selection: String?) -> some View {
        // The form and the entry width are measured once here, in unzoomed points, so every
        // row is built in its final form instead of again when its own width arrives.
        GeometryReader { geo in
        let columnWidth = min(geo.size.width, rem(TranscriberPageGrid.wideColumn))
        let rowWidth = max(columnWidth - 2 * TranscriberTheme.spacing16, 0)
        let form = DictationFeedForm.form(width: rowWidth / max(TranscriberTheme.zoom.factor, 0.01))
        let feedOrder = groups.flatMap { $0.entries.map(\.id) }
        return ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(groups) { group in
                        TranscriberListSectionHeader(title: group.header, style: .prominent)
                            .overlay(alignment: .bottomTrailing) { dayFiguresButton(group) }
                            // A heading leaves with its first row, so none stands alone over "More below".
                            .modifier(SidebarWholeRow(room: rem(TranscriberListMetrics.avatarRowHeight)))
                        ForEach(Array(group.entries.enumerated()), id: \.element.id) { index, entry in
                            if let row = rows[entry.id], let record = record(of: entry) {
                                let hasSound = soundIDs.contains(record.id)
                                DictationFeedRowView(
                                    record: record,
                                    timeLabel: ActivityListLogic.alignedTime(row.time),
                                    isChosen: selection == entry.id,
                                    hasSound: hasSound,
                                    isPlaying: player.playingID == record.id,
                                    showsOriginal: showingOriginalIDs.contains(entry.id),
                                    searchTerms: searchTerms,
                                    privacyMode: appState.privateMode,
                                    menuActions: list.actions(
                                        for: row, entry: entry, controller: controller, onOpen: {},
                                        hasSound: hasSound, isPlaying: player.playingID == record.id,
                                        showsDictationActions: true,
                                        showsOriginal: showingOriginalIDs.contains(entry.id),
                                        hasOriginal: record.originalText != nil,
                                        privacyMode: appState.privateMode),
                                    onSelect: { list.selection = entry.id },
                                    onActivate: {
                                        list.selection = entry.id
                                        copyRecord(record, entryID: entry.id)
                                    },
                                    onCopy: { copyRecord(record, entryID: entry.id) },
                                    onTogglePlay: { togglePlay(entry) },
                                    onImprove: { improve(entry) },
                                    onMakeNote: { makeNote(entry, folderID: nil) },
                                    onToggleOriginal: { toggleOriginal(entry.id) },
                                    onUndoImprovement: { undoImprovement(entry) },
                                    onMenuClose: { searchFocused = true },
                                    form: form,
                                    rowWidth: rowWidth,
                                    detail: {
                                        if list.expanded.contains(entry.id) {
                                            ActivityDetailsView(
                                                entry: entry, controller: controller,
                                                soundURL: hasSound ? controller.dictationAudioStore.fileURL(for: record.id) : nil,
                                                soundPlayer: player,
                                                onSoundMissing: {
                                                    soundIDs.remove(record.id)
                                                    list.showToast(DictationsCopy.Actions.soundMissing)
                                                })
                                                .padding(.leading, rem(DictationFeedMetrics.textLeadingInset))
                                                .padding(.trailing, TranscriberTheme.spacing8)
                                        }
                                    },
                                    card: { width in suggestionCard(for: entry, width: width) }
                                )
                                .transcriberListPosition(entry.id, in: feedOrder)
                                .id(entry.id)
                                if index < group.entries.count - 1 {
                                    TranscriberDivider(tone: .list)
                                }
                            }
                        }
                    }
                    if !isSearching && appState.hasMoreDictations {
                        Color.clear
                            .frame(height: 1)
                            .onAppear { controller.loadMoreDictations() }
                    }
                }
                // The plates share the search bar inset, so a plate, its rules, the day
                // figures and the filter buttons all end on the same line.
                .padding(.horizontal, TranscriberTheme.spacing16)
                .padding(.bottom, TranscriberTheme.spacing12)
                .transcriberPageColumn()
            }
            .onChange(of: list.scrollTarget) { _, target in
                guard let target else { return }
                proxy.scrollTo(target)
            }
        }
        }
    }

    private var emptyState: some View {
        let kind = emptyStateKind
        let copy = DictationsEmptyStateLogic.copy(
            for: kind, query: search, total: appState.hasMoreDictations ? nil : appState.dictationRows.count)
        return TranscriberEmptyState(symbol: kind == .searching || kind == .filteredMiss ? "magnifyingglass" : "mic",
                                     title: copy.title, detail: copy.detail) {
            if kind == .firstTime {
                VStack(spacing: TranscriberTheme.spacing12) {
                    gestureRow
                    changeShortcutButton
                }
                .padding(.top, TranscriberTheme.spacing4)
            } else {
                recoveryAction(kind: kind, title: copy.actionTitle)
            }
        }
        .transcriberEmptyPlacement()
    }

    /// The binding the key cap draws, read from the current dictation shortcut settings.
    private var bindingLabel: String {
        DictationsEmptyStateLogic.bindingLabel(for: appState.config.dictationHotkey)
    }

    private var gestureRow: some View {
        let isToggle = appState.config.isDictationCombinationToggle
        return HStack(spacing: TranscriberTheme.spacing8) {
            Text(DictationsEmptyStateLogic.gesturePrefix(isToggle: isToggle))
            TranscriberKeyCap(glyph: bindingLabel, size: .prompt)
            Text(DictationsEmptyStateLogic.gestureSuffix(isToggle: isToggle))
        }
        .font(TranscriberTheme.body())
        .foregroundStyle(TranscriberTheme.textRow)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(DictationsEmptyStateLogic.gestureInstruction(bindingLabel: bindingLabel, isToggle: isToggle))
        .accessibilityIdentifier("dictations.gesture")
    }

    private var changeShortcutButton: some View {
        Button {
            controller.openSettings(.shortcuts, source: "Dictations")
        } label: {
            HStack(spacing: TranscriberTheme.spacing6) {
                TranscriberIcon(.keyboard, size: TranscriberTheme.glyphMedium)
                Text(DictationsEmptyStateLogic.changeShortcutTitle)
                    .font(TranscriberTheme.caption().weight(.semibold))
            }
            .padding(.horizontal, TranscriberTheme.spacing12)
            .frame(minHeight: TranscriberTheme.controlHeight)
        }
        .buttonStyle(.transcriber(.secondary))
        .accessibilityIdentifier("dictations.changeShortcut")
        .accessibilityHint(DictationsCopy.Actions.wordActivityShortcutHint)
    }

    @ViewBuilder
    private func recoveryAction(kind: DictationsEmptyStateLogic.State, title: String?) -> some View {
        if let title {
            Button {
                switch kind {
                case .missingMicrophonePermission: FeaturePermission.microphone.openSettings()
                case .missingShortcut: controller.openSettings(.shortcuts, source: "Dictations")
                case .searching:
                    search = ""
                    searchFocused = true
                case .filteredMiss:
                    clearFilters()
                    searchFocused = true
                case .firstTime: break
                }
            } label: {
                TranscriberButtonLabel(title)
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
        }
    }

    // MARK: - 5. ACTIONS AND BAR

    private func runPrimary(_ id: String, state: ListState) {
        guard let row = state.rows[id], let entry = state.entries.first(where: { $0.id == id }) else { return }
        list.runPrimary(row, entry: entry, controller: controller, onOpen: {})
    }

    private func actionSections(_ selected: (ActivityRow, TimelineEntry)?) -> [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = []
        if let selected {
            let (row, entry) = selected
            let header = ActivityPanelLogic.selectionHeader(row: row, entry: entry) ?? row.title
            let record = record(of: entry)
            sections.append(TranscriberActionSection(id: "dictation", title: header,
                                                actions: list.actions(
                                                    for: row, entry: entry, controller: controller, onOpen: {},
                                                    hasSound: record.map { soundIDs.contains($0.id) } ?? false,
                                                    isPlaying: record.map { player.playingID == $0.id } ?? false,
                                                    showsDictationActions: true,
                                                    showsOriginal: showingOriginalIDs.contains(entry.id),
                                                    hasOriginal: record?.originalText != nil,
                                                    privacyMode: appState.privateMode)))
        }
        sections.append(TranscriberActionSection(id: "screen", title: DictationsCopy.pageTitle,
                                            actions: screenActions(selectedFilter: selectedFilter)))
        sections.append(contentsOf: DashboardSidebarCommand.panelSections(dashboardSidebar, setUpAgain: { controller.showOnboardingAgain() }))
        return sections
    }

    /// The screen-level Dictations commands, with setup grouped one level down under Setup so
    /// App formatting and sync stay reachable without crowding the top-level actions.
    func screenActions(selectedFilter: HistoryDateFilter) -> [TranscriberAction] {
        var actions: [TranscriberAction] = []
        if appState.config.resolvedOnboardingUseCase.includesVoiceNotes {
            let isRecording = appState.isVoiceNoteRecording
            actions.append(TranscriberAction(id: "voice-note", title: isRecording ? DictationsCopy.VoiceNote.stop : DictationsCopy.VoiceNote.record,
                                        symbol: isRecording ? "stop.fill" : "mic.fill",
                                        isEnabled: appState.dictationState != .transcribing) {
                controller.toggleVoiceNoteRecording()
            })
        }
        actions.append(TranscriberAction(id: "ask", title: DictationsCopy.Actions.askAboutDictations, symbol: "bubble.left.and.text.bubble.right",
                                    shortcut: ActivityShortcuts.ask) {
            list.panel.close()
            controller.showMeetingChatWindow()
        })
        actions.append(TranscriberAction(id: "range", title: DictationsCopy.dateRange, symbol: "line.3.horizontal.decrease", children: [
            TranscriberActionSection(id: "range-options", actions: availableFilters.map { filter in
                TranscriberAction(id: "range-\(filter.label)", title: filter.label,
                             symbol: "calendar", mark: selectedFilter == filter ? .on : .off) { applyFilter(filter) }
            }, kind: .radio),
        ]))
        actions.append(TranscriberAction(id: "insights", title: DictationsCopy.Actions.openInsights, symbol: "chart.bar") {
            controller.openInsights(section: .words)
        })
        let formatting = TranscriberAction(id: "formatting", title: DictationScreenLogic.formattingTitle, symbol: "textformat") {
            controller.openDictationFormattingSettings()
        }
        let sync = DashboardICloudSyncAction.make(appState: appState, controller: controller)
        actions.append(TranscriberAction(id: "setup", title: DictationScreenLogic.setupTitle, symbol: "gearshape", children: [
            TranscriberActionSection(id: "setup-commands", actions: [formatting, sync]),
        ]))
        return actions
    }

    private func barContent(count: Int, total: Int, row: ActivityRow?, entry: TimelineEntry?) -> MeetingsActionBarContent {
        if !hasAnyDictations && !isSearching {
            return MeetingsActionBarContent(title: DictationsEmptyStateLogic.pageTitle,
                                            detail: nil,
                                            toast: list.toast,
                                            context: DictationsEmptyStateLogic.footerDetail)
        }
        // The plain total stands in the sidebar, so the bar names a count only while a
        // search or a filter makes it differ from that total.
        var parts: [String] = []
        let filtered = selectedFilter != .all || appState.dictationOriginFilter != .all
            || appState.dictationApplicationFilter != nil
        if ActivityListLogic.showsBarCount(shown: count, total: total, searching: isSearching, filtered: filtered) {
            parts.append(ActivityListLogic.barCountLabel(shown: count, total: total, searching: isSearching))
        }
        if selectedFilter != .all { parts.append(selectedFilter.label) }
        if appState.dictationOriginFilter != .all { parts.append(appState.dictationOriginFilter.label) }
        if let application = appState.dictationApplicationFilter { parts.append(application.name) }
        let pastes = !(row?.text ?? "").isEmpty
        // The whole text already stands in the feed. Command Y only opens a computer use trace.
        let showsTrace = entry.flatMap { record(of: $0) }.map { $0.computerUseTrace != nil } ?? false
        let details = showsTrace ? ActivityActionLogic.detailsHint(for: row, expanded: list.expanded) : nil
        return MeetingsActionBarContent(title: DictationsEmptyStateLogic.pageTitle,
                                        detail: nil,
                                        toast: list.toast,
                                        hintLabel: details,
                                        hintShortcut: details == nil ? nil : ActivityShortcuts.details,
                                        secondaryLabel: pastes ? PasteDestinationLogic.actionTitle(
                                            destinationName: controller.pasteDestinationName()) : nil,
                                        secondaryShortcut: pastes ? ActivityShortcuts.paste : nil,
                                        primaryLabel: pastes ? DictationsCopy.Actions.copyText : nil,
                                        primaryShortcut: ActivityShortcuts.copyText,
                                        context: parts.isEmpty ? nil : parts.joined(separator: " · "))
    }

    /// Build filter options dynamically based on the date range of actual data.
    private var availableFilters: [HistoryDateFilter] {
        var filters: [HistoryDateFilter] = [.all]
        let calendar = Calendar.current
        let now = Date()

        // Check oldest dictation to determine which filters make sense
        let oldestDate: Date? = appState.dictationRows.last.flatMap { MeetingBrowserLogic.parseDate($0.timestamp) }
            ?? appState.dictationRows.first.flatMap { MeetingBrowserLogic.parseDate($0.timestamp) }

        guard let oldest = oldestDate else { return filters }
        let daysSinceOldest = calendar.dateComponents([.day], from: oldest, to: now).day ?? 0

        // Always show "Last 2 days" if data spans more than today
        if daysSinceOldest >= 1 { filters.append(.last2Days) }
        if daysSinceOldest >= 3 { filters.append(.lastWeek) }
        if daysSinceOldest >= 8 { filters.append(.last2Weeks) }
        if daysSinceOldest >= 15 { filters.append(.lastMonth) }
        if daysSinceOldest >= 31 { filters.append(.last3Months) }

        return filters
    }

    private func applyFilter(_ filter: HistoryDateFilter) {
        selectedFilter = filter
        if filter == .all {
            controller.clearDictationFilter()
        } else {
            controller.filterDictations(from: filter.fromDate(), to: nil)
        }
    }
}

/// The activity row the screenshot reference opens folded out, without a press.
private struct DictationsInitialExpandedKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

extension EnvironmentValues {
    var dictationsInitialExpanded: String? {
        get { self[DictationsInitialExpandedKey.self] }
        set { self[DictationsInitialExpandedKey.self] = newValue }
    }
}
