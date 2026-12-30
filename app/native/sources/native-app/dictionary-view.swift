// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import AppKit
import SwiftUI
import TranscriberCore
import UniformTypeIdentifiers

// MARK: - 2. DICTIONARY ROW METRICS
private enum DictionaryRowMetrics {
    /// With less than this left beside the pane, the pane covers the list.
    static let listBesidePane: CGFloat = 400
    static let footerHeight: CGFloat = 28
    static let headerHeight: CGFloat = 32
    static var iconBoxSize: CGFloat { rem(15) }
    static var percentColumnWidth: CGFloat { rem(48) }
    static let percentTextSize: CGFloat = TranscriberStep.text13
}

/// Where the word panel stands beside the list. A chosen width in unzoomed points stands
/// above the fluid share inside its limits, and a pull stops where the list keeps its room,
/// on the pattern every other page panel follows.
enum DictionaryPanelLayout {
    /// The least and the most the panel takes when its edge is pulled, in unzoomed points.
    static let paneMinimumWidth: CGFloat = TranscriberBrowserMetrics.compactPreview
    static let paneMaximumWidth: CGFloat = 560

    /// The drawn width of the panel beside the list, a side panel's share of the page.
    static func paneWidth(page: CGFloat, factor: CGFloat, chosenWidth: CGFloat? = nil) -> CGFloat {
        let fluid = TranscriberFluidLength.sidePanel.points(width: page, factor: factor)
        guard let chosenWidth, factor > 0 else { return fluid }
        return TranscriberPanelWidthLogic.resolved(
            stored: chosenWidth, standard: fluid / factor,
            minimum: paneMinimumWidth, maximum: paneMaximumWidth) * factor
    }

    /// The most width a pull reaches in points as drawn, so the list beside it keeps its
    /// least width while the edge moves.
    static func pullMaximum(page: CGFloat, factor: CGFloat) -> CGFloat {
        let leastList = DictionaryRowMetrics.listBesidePane * factor
        return max(paneMinimumWidth * factor,
                   min(paneMaximumWidth * factor, max(page - leastList, paneMinimumWidth * factor)))
    }
}

// MARK: - 3. DICTIONARY VIEW
/// The dictionary as one row per written word under All words, with a pane beside the list for
/// the chosen word, and the corrections Transcriber suggests under To review. A click or the
/// arrows choose a word, Return opens its edit in the pane, Command-K lists everything a word
/// can do, and Command or Shift clicks mark several words for the bulk bar.
struct DictionaryView: View {
    let appState: AppState
    let controller: TranscriberController
    /// The dashboard sidebar the Command-K panel offers to show or hide. Absent outside the
    /// dashboard, so a page drawn on its own lists no sidebar row.
    @Environment(DashboardSidebarPresentation.self) private var dashboardSidebar: DashboardSidebarPresentation?

    @Environment(\.meetingsListOpenPanel) private var openPanelOnAppear
    @Environment(\.transcriberPresetSearch) private var presetSearch
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @Environment(\.transcriberReducedMotion) private var hostReduceMotion
    /// Reduce Motion as the system, a render host or a forced picture setting states it, so
    /// the pane's entrance follows the same answer the motion helpers read.
    private var reduceMotion: Bool {
        TranscriberMotion.isReduced(host: hostReduceMotion) || systemReduceMotion
    }
    @ObservedObject private var browser = DictionaryBrowserState.shared
    @State private var model = DictionaryPageModel()
    /// An entry of the chosen word. The word it belongs to is looked up, so a regrouping keeps it.
    @State private var selection: UUID?
    @State private var marked: Set<UUID> = []
    @State private var anchor: UUID?
    @State private var scrollTarget: UUID?
    /// The measured cells of the new word row, kept between the steps of a window resize.
    @State private var tableWidthMemory = DictionaryTableWidthMemory()
    @State private var panel = TranscriberActionPanelState()
    /// Whether the pane lies over a list too narrow to stand beside it.
    @State private var isPaneOpen = false
    @State private var isPaneCovering = false
    /// The panel width a pull previews, in unzoomed points, until the release stores it.
    @State private var panelWidthPreview: CGFloat? = nil
    /// True while the panel edge holds the keyboard, so the arrow keys resize it.
    @State private var panelResizeFocused = false
    /// The word whose panel the cross or Esc closed. It stands again with the next choice.
    @State private var paneDismissedFor: UUID? = nil
    /// The pane row a picture holds hovered.
    @State private var panePictureHoveredCell: DictionaryCell?
    @State private var hoveredRow: UUID?
    /// The row whose overflow count a picture holds hovered.
    @State private var overflowHoveredRow: UUID?
    @State private var thresholdTarget: UUID?
    @State private var toast: String?
    @State private var toastGeneration = 0
    @State private var tagEditorTarget: UUID?
    @State private var isAddingTagToMarked = false
    @State private var bulkTagAnchor = TranscriberMenuAnchorModel()
    @State private var deleteTargets: Set<UUID> = []
    /// How often the selection changed, so an undo leaves a person who moved on where they are.
    @State private var selectionMoves = 0
    @State private var isShowingAccessibilityPrompt = false
    @State private var reviewSelection: UUID?
    /// The day the review queue is showing, refreshed at midnight while the page stands open.
    @State private var reviewDay = DictionaryReviewDay.string(for: Date())
    @State private var reviewWritten = ""
    @State private var reviewCategory: CustomWordCategory?
    @State private var reviewFixMatches = true
    @State private var reviewLastFix: DictionaryWordFixReport?
    @State private var reviewEvidences: [String: DictionarySuggestionEvidence] = [:]
    @State private var reviewEvidenceStamp = 0
    @State private var reviewAddRequest = 0
    @State private var reviewDismissRequest = 0
    @State private var reviewDeferRequest = 0
    @State private var reviewPlayToggle = 0
    /// The word whose keyboard-accessible tags panel is open.
    @State private var tagsPanelWordID: UUID?
    /// Explains an active filter that hides the word just added, with a way to clear it.
    @State private var addFilterNotice: String?
    /// Counts the changes of the correction record that the page heard of.
    @State private var recordStamp = 0
    @State private var switchWidth: CGFloat = 0
    @FocusState private var cellFocus: DictionaryCell?
    /// The field a press on a pane row opened, whose cursor goes to the end once it is there.
    @State private var endCursorCell: DictionaryCell?
    /// Names the window the page stands in.
    @State private var windowModel = TranscriberMenuAnchorModel()
    @FocusState private var searchFocused: Bool
    /// The empty page's own control that takes focus back when a cancelled file panel returns.
    @FocusState private var emptyImportFocused: Bool

    /// Everything the keyboard, the panel, the rows and the bar read from one render.
    private struct ListState {
        let words: [CustomWord]
        let index: DictionaryPageIndex
        let shown: [DictionaryGroup]
        let order: [UUID]
        /// The chosen word's id, the first entry of its group.
        let selection: UUID?
        let item: DictionaryGroup?
        let marked: Set<UUID>
        let root: [TranscriberActionSection]
    }

    private var listState: ListState {
        let words = appState.config.customWords
        let index = model.index(of: words)
        let shown = model.shown(index, query: browser.query, category: browser.category, sort: browser.sort)
        let order = shown.map(\.id)
        let chosenGroup = index.group(holding: selection)?.id
        let current = chosenGroup.flatMap { order.contains($0) ? $0 : nil } ?? order.first
        let item = index.group(holding: current)
        let chosen = marked.intersection(order)
        return ListState(words: words, index: index, shown: shown, order: order, selection: current, item: item,
                         marked: chosen,
                         root: actionSections(item: item, marked: chosen, index: index, shown: order))
    }

    /// The ids of the actions the panel lists with `word` chosen, or with words marked. A test
    /// reads them, so no action leaves the page unnoticed.
    func actionIDs(chosen word: UUID?, marked: Set<UUID>) -> [String] {
        let index = model.index(of: appState.config.customWords)
        let sections = actionSections(item: index.group(holding: word), marked: marked, index: index,
                                      shown: index.groups.map(\.id))
        return sections.flatMap(\.actions).map(\.id)
    }

    /// The word edit and the new word row live in the shared browser state, so typed words
    /// survive leaving the page and come back with their reason until Save or Cancel.
    private var draft: DictionaryGroupDraft? {
        get { browser.draft }
        nonmutating set { browser.draft = newValue }
    }
    private var editedEntry: UUID? {
        get { browser.editedEntry }
        nonmutating set { browser.editedEntry = newValue }
    }
    private var shownForm: UUID? {
        get { browser.shownForm }
        nonmutating set { browser.shownForm = newValue }
    }
    private var newDraft: DictionaryEditDraft {
        get { browser.newDraft }
        nonmutating set { browser.newDraft = newValue }
    }
    private var isAdding: Bool {
        get { browser.isAdding }
        nonmutating set { browser.isAdding = newValue }
    }

    private var isEditing: Bool { draft != nil || cellFocus != nil }

    var body: some View {
        let state = listState
        return dialogs(behaviors(content(state), state: state), state: state)
    }

    private func content(_ state: ListState) -> some View {
        GeometryReader { proxy in
            page(state, size: proxy.size)
        }
        .transcriberMenuAnchor(windowModel)
        .onChange(of: cellFocus) { _, cell in
            guard let cell, cell == endCursorCell else { return }
            endCursorCell = nil
            transcriberMoveCursorToEnd(in: windowModel.window)
        }
    }

    private func page(_ state: ListState, size: CGSize) -> some View {
        VStack(spacing: 0) {
            // The action bar is the page's first row, joined to the views under it. While
            // the pane edits it holds no Save or Cancel, so the pair stands once at the head.
            if !state.marked.isEmpty {
                bulkBar(state)
            } else if browser.page == .review {
                reviewBar(state)
            } else {
                TranscriberActionBar(
                    title: DictionaryPageCopy.Page.title,
                    context: barDetail,
                    titleSymbol: DashboardTab.dictionary.barSymbol,
                    toast: toast,
                    primaryLabel: draft == nil ? primaryLabel : nil,
                    onPrimary: {
                        if isEditing { commitEdit() } else { startAdding() }
                    },
                    primaryShortcut: isEditing ? .returnKey : DictionaryShortcuts.add,
                    primaryEscapeHint: isEditing,
                    onAsk: { controller.showMeetingChatWindow() },
                    onActions: togglePanel,
                    editSession: draft == nil ? editSession(state) : nil,
                    onSave: commitEdit,
                    onCancel: cancelEdit,
                    onShowError: { if let cell = cellFocus { cellFocus = cell } }
                )
            }
            // The panel covers the views and the list, so it hangs under the Actions button.
            VStack(spacing: 0) {
                if DictionaryListLogic.showsViewsRow(hasWords: !state.index.groups.isEmpty,
                                                     hasSuggestions: !reviewVisibleSuggestions.isEmpty,
                                                     page: browser.page) {
                    topBar(state, width: size.width)
                }
                switch browser.page {
                case .words: wordsArea(state, width: size.width)
                case .review: reviewArea(width: size.width)
                }
            }
            .overlay {
                if browser.page == .words {
                    let placement = panePlacement(state, width: size.width)
                    if placement.shows, placement.covers {
                        detail(state, coveringWidth: size.width, pageWidth: size.width)
                            .transition(DictionaryPaneMotion.choice(reduceMotion: reduceMotion).anyTransition)
                    }
                }
            }
            .overlay(alignment: .bottomTrailing) {
                if panel.isOpen { panelOverlay(state.root) }
            }
        }
        .background(TranscriberTheme.backgroundBase)
        .environment(\.transcriberPageWidth, size.width)
    }

    /// Save while something is being edited and Add word otherwise, the page's main way in.
    private var primaryLabel: String {
        isEditing ? DictionaryPageCopy.save : DictionaryEmptyCopy.addTitle
    }

    private var barDetail: String? {
        switch appState.dictionaryFileOperation {
        case .importing: return DictionaryPageCopy.Page.importing
        case .exporting: return DictionaryPageCopy.Page.exporting
        case nil: return nil
        }
    }

    private func behaviors(_ view: some View, state: ListState) -> some View {
        view
            .transcriberKeyMonitor(isActive: deleteTargets.isEmpty && !isShowingAccessibilityPrompt
                              && tagEditorTarget == nil && !isAddingTagToMarked && thresholdTarget == nil
                              && tagsPanelWordID == nil,
                              editorShortcuts: [TranscriberEditSession.saveShortcut, MeetingsBottomEdge.askShortcut],
                              takesDelete: browser.page == .review) { command, focus in
                handle(command, focus: focus, state: state)
            }
            .background(
                DictionarySelectAllMonitor(isActive: deleteTargets.isEmpty && !isShowingAccessibilityPrompt
                                           && tagEditorTarget == nil && !isAddingTagToMarked) { focus, fieldIsEmpty in
                    // With the panel open its query field holds the keyboard, so an empty query
                    // lets Command-A mark the words as the panel's key cap says.
                    guard browser.page == .words,
                          DictionaryListLogic.selectAllApplies(focus: focus, fieldIsEmpty: fieldIsEmpty,
                                                               isEditing: isEditing),
                          !state.order.isEmpty else { return false }
                    selectAllShown(state)
                    panel.close()
                    return true
                }
                .frame(width: 0, height: 0)
                .accessibilityHidden(true)
            )
            .onChange(of: state.order) { previous, current in
                if let held = state.index.group(holding: selection)?.id, current.contains(held) { return }
                // The stored choice, not the drawn one, which already fell back to the first row.
                selection = selection.flatMap {
                    TranscriberListSelection.reconciled($0, previousOrder: previous, newOrder: current)
                }
            }
            .onChange(of: browser.sort) { _, sort in
                AccessibilityNotification.Announcement(DictionaryPageCopy.Page.sortedAnnouncement(sort.title)).post()
            }
            .onChange(of: selection) { _, _ in selectionMoves &+= 1 }
            .onChange(of: browser.query.search) { _, _ in selection = nil }
            .onChange(of: state.selection) { _, _ in shownForm = nil }
            .onChange(of: panel.isOpen) { _, open in
                if !open && !isEditing { searchFocused = true }
            }
            .onChange(of: panel.query) { _, _ in panel.selection = nil }
            .onReceive(NotificationCenter.default.publisher(for: .dictionaryCorrectionsChanged)
                .receive(on: DispatchQueue.main)) { _ in recordStamp &+= 1 }
            // A deleted meeting or dictation takes its corrections with it.
            .task(id: [recordStamp, appState.totalMeetingCount, appState.dictationRows.count]) {
                await model.loadSummary(databaseURL: controller.dictationStore.resolvedDatabaseURL)
            }
            .task {
                await refreshReviewDay()
            }
            .task(id: SentenceRequest(ids: state.item?.ids ?? [], stamp: recordStamp,
                                      meetings: appState.totalMeetingCount)) {
                await model.loadSentences(of: state.item?.ids ?? [],
                                          databaseURL: controller.dictationStore.resolvedDatabaseURL)
            }
            .onAppear {
                controller.reconcilePendingDictionaryCorrectionAccessibilityEnable()
                searchFocused = true
                if let presetSearch { browser.query.search = presetSearch }
                applyOpenState()
                restoreOpenDrafts()
                if openPanelOnAppear == .actions { panel.open() }
            }
            .onDisappear {
                panel.close()
                dropUntypedDrafts()
            }
    }

    private struct SentenceRequest: Equatable {
        let ids: Set<UUID>
        let stamp: Int
        let meetings: Int
    }

    private func applyOpenState() {
        let index = model.index(of: appState.config.customWords)
        switch browser.openState {
        case .none:
            break
        case .selected(let id):
            selection = id
            isPaneOpen = true
        case .editing(let id):
            if let group = index.group(holding: id) { startEditing(group) }
        case .adding(let word, let replacement):
            newDraft.word = word
            newDraft.replacement = replacement
            startAdding()
        case .marked(let ids):
            let groups = ids.compactMap { index.group(holding: $0)?.id }
            (marked, selection) = (Set(groups), groups.first)
            anchor = selection
        case .markedClosed(let ids):
            let groups = ids.compactMap { index.group(holding: $0)?.id }
            marked = Set(groups)
            selection = nil
            anchor = groups.first
        case .tagsPanel(let id):
            selection = id
            tagsPanelWordID = index.group(holding: id)?.id
        case .matchPanel(let id):
            selection = id
            thresholdTarget = index.group(holding: id)?.id
        case .hovered(let id):
            hoveredRow = index.group(holding: id)?.id
        case .overflowHovered(let id):
            hoveredRow = index.group(holding: id)?.id
            overflowHoveredRow = hoveredRow
            tagsPanelWordID = hoveredRow
        case .selectedPaneHovered(let id):
            selection = id
            isPaneOpen = true
            panePictureHoveredCell = DictionaryCell(row: id, column: .word)
        }
    }

    // MARK: - 4. VIEWS, SEARCH AND CATEGORIES

    private func topBar(_ state: ListState, width: CGFloat) -> some View {
        let leading = rem(TranscriberInlineTableMetrics.pageLeading)
        let trailing = rem(TranscriberInlineTableMetrics.pageTrailing)
        let isWords = browser.page == .words
        let searchLeast = rem(TranscriberPageBarMetrics.searchMinimum)
        // In the narrowest page the switch takes its own line, so the field keeps its room.
        let ownLine = isWords && switchWidth > 0
            && width - leading - trailing < switchWidth + TranscriberTheme.spacing12 + searchLeast
        let least: CGFloat = !isWords ? switchWidth
            : (ownLine ? searchLeast : switchWidth + TranscriberTheme.spacing12 + searchLeast)
        return VStack(alignment: .leading, spacing: 0) {
            if ownLine {
                viewSwitch(state)
                    .padding(.leading, leading)
                    .padding(.trailing, trailing)
                    .padding(.top, TranscriberTheme.spacing8)
            }
            // The review bar takes the page bar's own inset, so its switch and count stand on
            // the title's edges. The word list keeps its gutter, as its rows do.
            TranscriberPageBar(least: least, inset: isWords ? leading : nil, search: {
                HStack(spacing: TranscriberTheme.spacing12) {
                    if !ownLine { viewSwitch(state) }
                    if isWords {
                        TranscriberSearchField(DictionaryListLogic.searchPlaceholder, text: $browser.query.search,
                                               isFocused: $searchFocused,
                                               accessibilityLabel: DictionaryPageCopy.Page.searchLabel,
                                               accessibilityIdentifier: "dictionary.search", chrome: .boxed,
                                               shortPlaceholder: DictionaryPageCopy.Page.searchShortPlaceholder)
                    } else {
                        Spacer(minLength: 0)
                    }
                }
            }, controls: {
                if isWords {
                    filterChips(state)
                } else {
                    Text(DictionaryReviewCopy.reviewedToday(reviewedTodayCount))
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .monospacedDigit()
                        .transcriberCut(DictionaryReviewCopy.reviewedToday(reviewedTodayCount))
                        .fixedSize()
                        .accessibilityIdentifier("dictionary.review.today")
                }
            })
            // The bar has one inset for both sides, so the right side reaches out to the page's edge.
            .padding(.trailing, isWords ? trailing - leading : 0)
        }
    }

    /// The suggestions the review queue shows on the day it stands at.
    private var reviewVisibleSuggestions: [DictionarySuggestion] {
        DictionaryReviewLogic.visible(appState.config.dictionarySuggestions, today: reviewDay)
    }

    /// Stands at the next day while the page is open, so a suggestion put aside until
    /// tomorrow returns to the queue at midnight without a redraw from anything else.
    private func refreshReviewDay() async {
        while !Task.isCancelled {
            let now = Date()
            if DictionaryReviewDay.isNewDay(reviewDay, at: now) {
                reviewDay = DictionaryReviewDay.string(for: now)
            }
            let wait = DictionaryReviewDay.startOfNextDay(after: now).timeIntervalSince(now)
            try? await Task.sleep(for: .seconds(wait))
        }
    }

    /// The suggestion the review queue has open, the chosen one or the first waiting.
    private var reviewOpenSuggestion: DictionarySuggestion? {
        reviewVisibleSuggestions.first { $0.id == reviewSelection } ?? reviewVisibleSuggestions.first
    }

    /// Whether the open suggestion has a kept recording to play.
    private var reviewOpenPlayable: Bool {
        reviewOpenSuggestion.flatMap { reviewEvidences[$0.observed]?.place?.recordingPath != nil } ?? false
    }

    private var reviewedTodayCount: Int {
        DictionaryReviewLogic.reviewedToday(
            count: appState.config.dictionaryReviewReviewedCount,
            day: appState.config.dictionaryReviewReviewedDay,
            today: reviewDay)
    }

    private func viewSwitch(_ state: ListState) -> some View {
        let words = state.index.groups.count
        let waiting = reviewVisibleSuggestions.count
        return TranscriberSegmentedControl(
            options: DictionaryPageView.allCases,
            selection: Binding(get: { browser.page }, set: { show($0) }),
            accessibilityLabel: DictionaryPageCopy.Page.viewLabel,
            size: .control(.regular),
            title: { "\($0.title) \($0 == .words ? words : waiting)" })
            .fixedSize()
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { switchWidth = $0 }
    }

    private func show(_ page: DictionaryPageView) {
        guard leaveEdit() else { return }
        isPaneOpen = false
        marked = []
        browser.page = page
    }

    /// One chip per category with its count, and one for the filters of the Actions panel while
    /// any is on, so a hidden word always has its reason on screen.
    private func filterChips(_ state: ListState) -> some View {
        let chips = Group {
            ForEach(state.index.categoryCounts, id: \.filter) { entry in
                TranscriberChoiceChip(title: entry.filter.title,
                                      isChosen: browser.category == entry.filter, count: entry.count,
                                      gap: TranscriberStep.space4, size: .regular) {
                    browser.category = entry.filter
                }
            }
            if DictionaryListLogic.hasFilters(browser.query) {
                TranscriberChoiceChip(
                    title: DictionaryListLogic.scopeLabel(browser.query, tagCounts: state.index.tagCounts),
                    symbol: .x, isChosen: true, spokenTitle: DictionaryPageCopy.List.clearFilters, gap: TranscriberStep.space4, size: .regular) {
                    browser.query.replacement = .all
                    browser.query.threshold = .all
                    browser.query.tag = .all
                }
                .transcriberOwnStop()
            }
        }
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: TranscriberTheme.spacing4) { chips }
            TranscriberWordFlowLayout(spacing: TranscriberTheme.spacing4) { chips }
        }
        .transcriberChoiceRow(state.index.categoryCounts.map(\.filter), chosen: browser.category) { browser.category = $0 }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(DictionaryPageCopy.WordDetail.category)
    }

    // MARK: - 5. LIST AND PANE

    /// Whether the pane shows at a page width, and whether it covers the page there.
    private struct PanePlacement {
        let shows: Bool
        let covers: Bool
        let paneWidth: CGFloat
    }

    /// The word the pane stands on: the entry of the open draft while one stands, else the list choice.
    private func paneGroup(_ state: ListState) -> DictionaryGroup? {
        if draft != nil { return state.index.group(holding: editedEntry) }
        return state.item
    }

    private func panePlacement(_ state: ListState, width: CGFloat) -> PanePlacement {
        let factor = TranscriberTheme.zoom.factor
        let chosen = panelWidthPreview
            ?? TranscriberPanelWidthStore.live.storedWidth(panel: TranscriberPanelWidthID.dictionaryPanel)
        let paneWidth = DictionaryPanelLayout.paneWidth(page: width, factor: factor, chosenWidth: chosen)
        let covers = width - paneWidth < rem(DictionaryRowMetrics.listBesidePane)
        let group = paneGroup(state)
        let dismissed = draft == nil && (group.map { paneDismissedFor == $0.id } ?? false)
        // The pane opens on a choice, not on the row the list falls back to: a page that opens
        // with nothing chosen shows no pane. An open edit keeps its pane whatever the search shows.
        let chose = selection != nil || draft != nil
        let shows = group != nil && !isAdding && !dismissed && chose
            && (!covers || isPaneOpen || draft != nil)
        return PanePlacement(shows: shows, covers: covers, paneWidth: paneWidth)
    }

    private func wordsArea(_ state: ListState, width: CGFloat) -> some View {
        let placement = panePlacement(state, width: width)
        let covers = placement.covers
        let showsPane = placement.shows
        return HStack(spacing: 0) {
            listColumn(state, width: covers || !showsPane ? width : width - placement.paneWidth,
                       pageWidth: width, selectedPlateID: showsPane ? paneGroup(state)?.id : nil)
            if showsPane && !covers {
                detail(state, coveringWidth: placement.paneWidth, pageWidth: width)
                    .transition(DictionaryPaneMotion.choice(reduceMotion: reduceMotion).anyTransition)
            }
        }
        .onChange(of: covers, initial: true) { _, covering in isPaneCovering = covering }
        .onChange(of: state.selection) { _, _ in
            if paneDismissedFor != nil { paneDismissedFor = nil }
        }
    }

    /// The panel's leading edge. A pull previews the panel and the list beside it, and the
    /// release stores the width in unzoomed points under the dictionary panel key.
    private func dictionaryPanelDivider(pageWidth: CGFloat) -> some View {
        let store = TranscriberPanelWidthStore.live
        let factor = TranscriberTheme.zoom.factor
        let chosen = panelWidthPreview
            ?? store.storedWidth(panel: TranscriberPanelWidthID.dictionaryPanel)
        return TranscriberPanelWidthDivider(
            value: DictionaryPanelLayout.paneWidth(page: pageWidth, factor: factor, chosenWidth: chosen),
            minimum: rem(DictionaryPanelLayout.paneMinimumWidth),
            maximum: DictionaryPanelLayout.pullMaximum(page: pageWidth, factor: factor),
            standard: DictionaryPanelLayout.paneWidth(page: pageWidth, factor: factor),
            side: .trailing,
            label: DictionaryPageCopy.WordDetail.panelWidthLabel,
            onPreview: { drawn in
                panelWidthPreview = drawn.map { factor > 0 ? $0 / factor : $0 }
            },
            onCommit: { drawn in
                if factor > 0 { store.setWidth(drawn / factor, panel: TranscriberPanelWidthID.dictionaryPanel) }
                panelWidthPreview = nil
            },
            onReset: {
                store.clear(panel: TranscriberPanelWidthID.dictionaryPanel)
                panelWidthPreview = nil
            },
            onFocusChange: { focused in panelResizeFocused = focused })
            .offset(x: -rem(TranscriberPaneDividerMetrics.verticalEdgeWidth) / 2)
    }

    @ViewBuilder
    private func detail(_ state: ListState, coveringWidth: CGFloat?, pageWidth: CGFloat) -> some View {
        // An open edit stays on its word, whatever the list chooses under it.
        if let group = paneGroup(state) {
            let count = DictionaryGroups.count(of: group, in: model.counts)
            DictionaryWordDetailView(
                group: group,
                facts: DictionaryPageCopy.facts(count: count, since: model.summary.since,
                                                lastUsed: model.lastUsed(group)),
                sentences: model.sentenceIDs == group.ids ? model.sentences : [],
                draft: $browser.draft,
                shownForm: $browser.shownForm,
                focus: $cellFocus,
                allTags: state.index.tagCounts.map(\.tag),
                coveringWidth: coveringWidth,
                onEdit: { startEditing(group) },
                onSave: commitEdit,
                onCancel: cancelEdit,
                onAddForm: { addForm(to: group) },
                onOpenSentence: openSentence,
                onClose: {
                    guard leaveEdit() else { return }
                    isPaneOpen = false
                    paneDismissedFor = group.id
                },
                onEditField: { cell in startEditing(group, focus: cell) },
                onAddTag: { form, tag in controller.addTag(tag, toCustomWords: [form]) },
                onRemoveTag: { form, tag in controller.removeTag(tag, fromCustomWords: [form]) },
                pictureHoveredCell: panePictureHoveredCell)
                .overlay(alignment: .leading) {
                    if let coveringWidth, coveringWidth < pageWidth - 1 {
                        dictionaryPanelDivider(pageWidth: pageWidth)
                    }
                }
        }
    }

    private func openSentence(_ sentence: DictionarySentence) {
        controller.showMeetingDocument(id: sentence.meetingID)
        if let line = sentence.line {
            appState.meetingSearchTarget = MeetingSearchTarget(meetingID: sentence.meetingID, query: line.text,
                                                               transcriptOnly: true)
        }
    }

    private func listColumn(_ state: ListState, width: CGFloat, pageWidth: CGFloat,
                            selectedPlateID: UUID? = nil) -> some View {
        // The boxes, the header and the search row keep one left edge with and without the pane.
        let gutter = rem(TranscriberInlineTableMetrics.pageLeading)
        let trailing = rem(TranscriberInlineTableMetrics.pageTrailing)
        let markRoom = DictionaryBrowserMetrics.markRoom
        let columns = DictionaryColumns.plan(width: max(width - gutter - trailing - markRoom, 0),
                                             measured: model.measured(state.index, scale: TranscriberTheme.zoom.factor),
                                             gap: TranscriberTheme.spacing16, scale: TranscriberTheme.zoom.factor)
        let tagWidths = model.tagWidths(of: state.index, scale: TranscriberTheme.zoom.factor)
        return VStack(spacing: 0) {
            if state.words.isEmpty && !isAdding {
                emptyState.transcriberEmptyPlacement()
            } else {
                if !state.words.isEmpty {
                    header(columns, state: state)
                        .padding(.leading, gutter - TranscriberTheme.spacing8)
                        .padding(.trailing, trailing - TranscriberTheme.spacing8)
                }
                ScrollViewReader { scroller in
                    SidebarFadingScroll(surface: TranscriberTheme.backgroundBase, cue: .words(leadingInset: gutter),
                                        keepsSystemScroller: true) {
                        LazyVStack(alignment: .leading, spacing: 0) {
                            if isAdding {
                                newWordBlock(state, width: width - gutter - trailing)
                                    .id(DictionaryTable.newRowID)
                            }
                            if let addFilterNotice { addNotice(addFilterNotice) }
                            if state.shown.isEmpty && !isAdding {
                                nothingFound(state)
                                    .frame(maxWidth: .infinity)
                                    .padding(.top, rem(TranscriberEmptyPlacementLogic.minimumTop))
                            } else {
                                ForEach(state.shown) { group in
                                    wordRow(group, state: state, columns: columns, tagWidths: tagWidths,
                                              platesSelection: group.id == selectedPlateID)
                                        .transcriberListPosition(group.id, in: state.order)
                                        .modifier(SidebarWholeRow())
                                        .id(group.id)
                                }
                            }
                        }
                        .padding(.leading, gutter - TranscriberTheme.spacing8)
                        .padding(.trailing, trailing - TranscriberTheme.spacing8)
                        .keepsPlaceThroughZoom()
                    }
                    .onChange(of: scrollTarget) { _, target in
                        guard let target else { return }
                        scroller.scrollTo(target)
                        scrollTarget = nil
                    }
                }
                Text(DictionaryPageCopy.footer(words: state.index.groups.count,
                                               corrections: model.total(of: state.index),
                                               since: model.summary.since))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .monospacedDigit()
                    .transcriberCut(DictionaryPageCopy.footer(words: state.index.groups.count,
                                               corrections: model.total(of: state.index),
                                               since: model.summary.since))
                    .frame(maxWidth: .infinity, minHeight: rem(DictionaryRowMetrics.footerHeight), alignment: .leading)
                    .padding(.leading, gutter)
                    .padding(.trailing, trailing)
                    .padding(.bottom, TranscriberTheme.spacing12)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func header(_ columns: DictionaryColumns, state: ListState) -> some View {
        let mark = DictionaryListLogic.headerMark(shown: state.order, marked: state.marked)
        return HStack(spacing: TranscriberTheme.spacing16) {
            Button {
                toggleHeaderMark(state)
            } label: {
                ZoomedCheckboxStyle.Face(isOn: mark == .on, isMixed: mark == .mixed)
                    .frame(width: DictionaryBrowserMetrics.boxSlotWidth, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.transcriberPlain)
            .disabled(state.order.isEmpty)
            .transcriberHelp(mark == .on ? DictionaryPageCopy.Browser.clearShownMarks
                              : DictionaryPageCopy.Browser.selectShownWords)
            .accessibilityLabel(DictionaryPageCopy.Browser.shownWordsMarked)
            .accessibilityValue(mark == .on ? DictionaryPageCopy.Browser.selected
                                : mark == .mixed ? DictionaryPageCopy.Browser.partlySelected
                                : DictionaryPageCopy.Browser.notSelected)
            headerButton(.word, width: columns.word)
            if let width = columns.category { headerButton(.category, width: width) }
            if let width = columns.heard { headerButton(.heard, width: width) }
            if let width = columns.tags { headerButton(.tags, width: width) }
            headerButton(.corrections, width: columns.corrections, alignment: .trailing)
        }
        .padding(.horizontal, TranscriberTheme.spacing8)
        .frame(maxWidth: .infinity, minHeight: rem(DictionaryRowMetrics.headerHeight), alignment: .leading)
        .overlay(alignment: .bottom) {
            TranscriberDivider(tone: .list)
                .padding(.horizontal, TranscriberTheme.spacing8)
        }
    }

    private func headerButton(_ key: DictionaryGroupSortKey, width: CGFloat,
                              alignment: Alignment = .leading) -> some View {
        let isActive = browser.sort.key == key
        return Button {
            browser.sort = browser.sort.clicked(key)
        } label: {
            HStack(spacing: TranscriberTheme.spacing2) {
                Text(key.title)
                    .transcriberCut(key.title)
                if isActive {
                    TranscriberIcon(browser.sort.ascending ? .arrowUp : .arrowDown, size: TranscriberTheme.glyphMicro)
                        .accessibilityHidden(true)
                }
            }
            .font(TranscriberTheme.metadata())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .frame(width: width, alignment: alignment)
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriberPlain)
        .transcriberHelp(DictionaryPageCopy.Page.sortBy(key.title))
        .accessibilityLabel(DictionaryPageCopy.Page.sortBy(key.title))
        .accessibilityValue(isActive ? key.directionTitle(ascending: browser.sort.ascending) : "")
    }

    private func addNotice(_ notice: String) -> some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            Text(notice)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textRow)
            Button {
                browser.clearFilters()
                addFilterNotice = nil
            } label: {
                TranscriberButtonLabel(DictionaryPageCopy.List.clearFilters, size: .compact)
                    .foregroundStyle(TranscriberTheme.accentText)
            }
            .buttonStyle(.transcriber(.quiet, size: .compact))
        }
        .padding(.horizontal, TranscriberTheme.spacing8)
        .padding(.vertical, TranscriberTheme.spacing6)
    }

    /// A search or filter with no hits, with the one button that brings every word back.
    private func nothingFound(_ state: ListState) -> some View {
        var query = browser.query
        // A chosen category is a filter too, and its button brings every word back.
        if browser.category != .all && !DictionaryListLogic.hasFilters(query) { query.replacement = .plain }
        let copy = DictionaryListLogic.nothingFound(query: query, total: state.index.groups.count)
        let isSearch = !browser.query.search.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return TranscriberEmptyState(symbol: isSearch ? "magnifyingglass" : "line.3.horizontal.decrease",
                                     title: copy.title, detail: copy.detail) {
            Button {
                browser.clearFilters()
                searchFocused = true
            } label: { TranscriberButtonLabel(copy.action) }
                .buttonStyle(.transcriber(.secondary))
        }
    }

    /// Add word leads in the header, so the group offers only the other route, a bordered Import.
    private var emptyState: some View {
        TranscriberEmptyState(symbol: "character.book.closed", title: DictionaryEmptyCopy.title,
                         detail: DictionaryEmptyCopy.detail) {
            Button(action: importDictionary) {
                HStack(spacing: 0) {
                    TranscriberButtonLabel(DictionaryEmptyCopy.importTitle)
                    TranscriberShortcutHint(shortcut: DictionaryShortcuts.importFile)
                        .padding(.trailing, TranscriberTheme.spacing6)
                }
            }
            .buttonStyle(.transcriber(.secondary))
            .focused($emptyImportFocused)
            .disabled(appState.dictionaryFileOperation != nil)
        }
        .accessibilityIdentifier("dictionary.empty")
    }

    /// The new word's fields, what a blank Write as means and why a taken name cannot be saved.
    /// One lit plate holds all of it, so no word row is lit while it shows.
    private func newWordBlock(_ state: ListState, width: CGFloat) -> some View {
        let taken = takenNewWord(in: state.words)
        let isStacked = DictionaryTable.stacksRows(tableWidth: width, scale: TranscriberTheme.zoom.factor)
            || TranscriberPageGrid.isBelow(TranscriberPageGrid.narrowBreakpoint, width: width)
        return VStack(spacing: 0) {
            DictionaryNewWordRow(
                layout: tableWidthMemory.layout(for: state.words, tableWidth: width, scale: TranscriberTheme.zoom.factor),
                leadingInset: 0,
                draft: $browser.newDraft,
                focus: $cellFocus,
                onSubmit: addNewWord,
                onTab: { cell, backwards in moveNewRowFocus(from: cell, backwards: backwards) },
                isWordInvalid: taken != nil,
                allTags: state.index.tagCounts.map(\.tag),
                isStacked: isStacked
            )
            Text(DictionaryListLogic.blankReplacementHint)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textRow)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, TranscriberTheme.spacing16)
                .padding(.top, TranscriberTheme.spacing4)
                .padding(.bottom, TranscriberTheme.spacing8)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let taken {
                DictionaryDuplicateLine(word: taken.word, leadingInset: 0) {
                    openStoredWord(taken)
                }
            }
        }
        .background(TranscriberSelectionPlate(isSelected: true, radius: rem(TranscriberInlineTableMetrics.rowRadius)))
    }

    private func wordRow(_ group: DictionaryGroup, state: ListState, columns: DictionaryColumns,
                         tagWidths: (widths: [[CGFloat]], overflow: CGFloat),
                         platesSelection: Bool = false) -> some View {
        let position = state.index.position(of: group)
        let tags = position.map { state.index.groupTags[$0] } ?? group.tags
        let chipWidths = position.map { tagWidths.widths[$0] } ?? []
        return DictionaryGroupRow(
            group: group,
            count: DictionaryGroups.count(of: group, in: model.counts),
            columns: columns,
            isSelected: state.selection == group.id && !isAdding,
            platesSelection: platesSelection,
            isMarked: state.marked.contains(group.id),
            isHovered: hoveredRow == group.id,
            isOverflowHovered: overflowHoveredRow == group.id,
            searchTerms: TranscriberSearchHighlightLogic.terms(in: browser.query.search),
            tags: tags,
            tagChipWidths: chipWidths,
            tagOverflowWidth: tagWidths.overflow,
            allTags: state.index.tagCounts.map(\.tag),
            isTagEditorPresented: Binding(
                get: { tagEditorTarget == group.id },
                set: { if !$0 { tagEditorTarget = nil } }
            ),
            showsTagsPanel: tagsPanelWordID == group.id,
            tagsPanelSections: { tagPanelSections(for: group) },
            onTagsPanelClose: { if tagsPanelWordID == group.id { tagsPanelWordID = nil } },
            onHover: { hovering in
                if hovering {
                    hoveredRow = group.id
                    if overflowHoveredRow != group.id { overflowHoveredRow = nil }
                } else if hoveredRow == group.id { hoveredRow = nil }
            },
            onClick: { click(group.id, state: state) },
            onToggleMark: { toggleMark(group.id) },
            onToggleMarkFromBox: { toggleMarkFromBox(group.id) },
            onEdit: { startEditing(group) },
            onMore: {
                selection = group.id
                if !panel.isOpen { togglePanel() }
            },
            onAddTag: { controller.addTag($0, toCustomWords: group.ids) },
            onRemoveTag: { controller.removeTag($0, fromCustomWords: group.ids) }
        )
        .modifier(DictionaryMatchPanelHost(
            isPresented: Binding(get: { thresholdTarget == group.id }, set: { if !$0 { thresholdTarget = nil } }),
            threshold: group.entries.first?.matchingThreshold ?? 0,
            onCommit: { setThreshold($0, for: group) }))
        .transcriberItemContextMenu(
            itemID: group.id.uuidString,
            title: group.word,
            sections: [TranscriberActionSection(id: "word", title: group.word, actions: itemActions(group))],
            onSelect: { selection = group.id },
            onClose: { if !isEditing { searchFocused = true } }
        )
    }

    // MARK: - 6. TO REVIEW

    private func reviewArea(width: CGFloat) -> some View {
        DictionaryReviewView(
            suggestions: reviewVisibleSuggestions,
            deferredOnly: reviewVisibleSuggestions.isEmpty && !appState.config.dictionarySuggestions.isEmpty,
            switchesOff: !appState.config.enableDictionaryCorrectionPrompts && !appState.config.enableNearMatchSuggestions,
            words: appState.config.customWords,
            controller: controller,
            databaseURL: controller.dictationStore.resolvedDatabaseURL,
            reduceMotion: reduceMotion,
            playToggle: reviewPlayToggle,
            addRequest: reviewAddRequest,
            dismissRequest: reviewDismissRequest,
            deferRequest: reviewDeferRequest,
            selection: $reviewSelection,
            written: $reviewWritten,
            category: $reviewCategory,
            fixMatches: $reviewFixMatches,
            lastFix: $reviewLastFix,
            evidences: $reviewEvidences,
            evidenceStamp: $reviewEvidenceStamp,
            onTurnSuggestionsOn: { handleDictionaryCorrectionPromptsToggle(true) },
            onTurnNearMatchesOn: { controller.setNearMatchSuggestionsEnabled(true) },
            onMessage: { showToast($0) })
    }

    private func handleDictionaryCorrectionPromptsToggle(_ enabled: Bool) {
        if controller.setDictionaryCorrectionPromptsFromToggle(enabled) == .needsAccessibilityPermission {
            isShowingAccessibilityPrompt = true
        }
    }

    // MARK: - 7. SELECTION AND EDITING

    /// Brings back the word edit or new word row kept from the last visit, with the reason it
    /// could not be saved.
    private func restoreOpenDrafts() {
        guard draft != nil || isAdding else { return }
        browser.page = .words
        if let draft {
            let words = appState.config.customWords
            guard let group = model.index(of: words).group(holding: editedEntry) else {
                clearWordEdit()
                return
            }
            selection = group.id
            isPaneOpen = true
            paneDismissedFor = nil
            if draft != DictionaryGroupDraft(editing: group),
               let problem = draft.problem(replacing: group, in: words) {
                showToast(DictionaryPageCopy.problem(problem))
            }
        } else if isAdding {
            scrollTarget = DictionaryTable.newRowID
            DispatchQueue.main.async {
                if cellFocus == nil { cellFocus = DictionaryCell(row: DictionaryTable.newRowID, column: .word) }
            }
        }
    }

    /// Keeps only drafts that hold typed words when the page goes away.
    private func dropUntypedDrafts() {
        let words = appState.config.customWords
        if let draft, let group = model.index(of: words).group(holding: editedEntry),
           draft == DictionaryGroupDraft(editing: group) {
            clearWordEdit()
        }
        if isAdding, newDraft.word.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
           newDraft.replacement.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
           newDraft.tags.isEmpty {
            browser.newDraft = DictionaryEditDraft(threshold: newDraft.threshold)
            isAdding = false
        }
    }

    /// Drops the open word edit and its entry.
    private func clearWordEdit() {
        browser.draft = nil
        browser.editedEntry = nil
        browser.shownForm = nil
    }

    private func click(_ id: UUID, state: ListState) {
        let flags = NSEvent.modifierFlags
        let next = DictionaryListLogic.clicked(id, command: flags.contains(.command), shift: flags.contains(.shift),
                                               marked: state.marked, anchor: anchor ?? state.selection, order: state.order)
        if draft != nil && state.index.group(holding: editedEntry)?.id != id {
            guard leaveEdit() else { return }
        }
        marked = next.marked
        anchor = next.anchor
        selection = id
        isPaneOpen = next.marked.isEmpty
        if next.marked.isEmpty { paneDismissedFor = nil }
    }

    private func toggleMark(_ id: UUID) {
        if marked.contains(id) { marked.remove(id) } else { marked.insert(id) }
        anchor = id
        selection = id
    }

    /// Presses one row's check box. The press changes no choice, so it opens no pane for the
    /// word it marks and leaves a pane that stands open on its own word.
    private func toggleMarkFromBox(_ id: UUID) {
        marked = DictionaryListLogic.togglingMark(id, in: marked)
        anchor = id
    }

    /// Presses the header check box, which marks or clears the shown words only.
    private func toggleHeaderMark(_ state: ListState) {
        let marking = DictionaryListLogic.headerMark(shown: state.order, marked: marked) != .on
        marked = DictionaryListLogic.headerMarkToggling(shown: state.order, marked: marked)
        if marking { anchor = state.selection }
    }

    private func selectAllShown(_ state: ListState) {
        marked = Set(state.order)
        anchor = state.selection
    }

    /// Opens the edit of one word. A press on one of its panel rows hands that field the
    /// keyboard instead of the word.
    private func startEditing(_ group: DictionaryGroup, focus: DictionaryCell? = nil) {
        guard leaveEdit() else { return }
        panel.close()
        marked = []
        isAdding = false
        paneDismissedFor = nil
        browser.page = .words
        selection = group.id
        scrollTarget = group.id
        editedEntry = group.id
        draft = DictionaryGroupDraft(editing: group)
        isPaneOpen = true
        let target = focus ?? DictionaryWordDetailView.writtenCell
        endCursorCell = target
        DispatchQueue.main.async { cellFocus = target }
    }

    /// Adds an empty heard form to the edit, opening it first, and puts the caret in it. A copy
    /// takes the strength and tags of the word's first form, as Duplicate does.
    private func addForm(to group: DictionaryGroup, copying: CustomWord? = nil) {
        if draft == nil { startEditing(group) }
        let form = DictionaryGroupDraft.Form(
            spelling: copying?.word ?? "",
            threshold: copying?.matchingThreshold ?? Double(DictionaryBrowser.defaultThresholdPercent) / 100,
            tags: copying?.tags ?? [])
        draft?.forms.append(form)
        shownForm = form.id
        DispatchQueue.main.async { cellFocus = DictionaryCell(row: form.id, column: .word) }
    }

    /// Saves the open edit and closes it. False leaves it open, with the reason said.
    @discardableResult
    private func saveEdit() -> Bool {
        let words = appState.config.customWords
        guard let draft, let group = model.index(of: words).group(holding: editedEntry) else {
            clearWordEdit()
            return true
        }
        if draft != DictionaryGroupDraft(editing: group) {
            if let problem = draft.problem(replacing: group, in: words) {
                showToast(DictionaryPageCopy.problem(problem))
                return false
            }
            controller.saveWord(draft, replacing: group)
            selection = draft.forms.first?.id
            showToast(DictionaryPageCopy.Actions.saved(draft.written.trimmingCharacters(in: .whitespacesAndNewlines)))
        }
        clearWordEdit()
        cellFocus = nil
        searchFocused = true
        return true
    }

    /// Leaving a word saves its edit. An edit that cannot be saved stays open with its
    /// draft, its caret and its reason, and the caller stops the move that would leave it.
    @discardableResult
    private func leaveEdit() -> Bool {
        draft == nil || saveEdit()
    }

    /// The reason the open edit cannot be saved, if it cannot. An unchanged edit has none.
    private func draftProblem() -> DictionaryGroupDraft.Problem? {
        guard let draft, let group = model.index(of: appState.config.customWords).group(holding: editedEntry),
              draft != DictionaryGroupDraft(editing: group) else { return nil }
        return draft.problem(replacing: group, in: appState.config.customWords)
    }

    private func commitEdit() {
        if draft != nil {
            saveEdit()
        } else if let cell = cellFocus, cell.row == DictionaryTable.newRowID {
            if cell.column != .threshold { addNewWord() }
        }
    }

    /// The bar's Cancel and Escape: the draft goes and the stored word stays as it was.
    private func cancelEdit() {
        if draft == nil {
            newDraft = DictionaryEditDraft(threshold: newDraft.threshold)
            isAdding = false
        }
        clearWordEdit()
        cellFocus = nil
        searchFocused = true
    }

    /// Escape on the new word row first clears what was typed, then leaves the row.
    private func escapeEdit() {
        if draft == nil && (!newDraft.word.isEmpty || !newDraft.replacement.isEmpty || !newDraft.tags.isEmpty) {
            newDraft = DictionaryEditDraft(threshold: newDraft.threshold)
            return
        }
        cancelEdit()
    }

    // MARK: Duplicates

    /// The stored word the new word row would repeat.
    private func takenNewWord(in words: [CustomWord]) -> CustomWord? {
        isAdding ? DictionaryListLogic.duplicate(of: newDraft.word, in: words) : nil
    }

    /// Closes the row that repeated a word and takes the selection to the stored one.
    private func openStoredWord(_ word: CustomWord) {
        newDraft = DictionaryEditDraft(threshold: newDraft.threshold)
        isAdding = false
        cellFocus = nil
        searchFocused = true
        browser.clearFilters()
        // A turn later, after a cleared search has reset the selection.
        DispatchQueue.main.async {
            selection = word.id
            scrollTarget = model.index(of: appState.config.customWords).group(holding: word.id)?.id
            isPaneOpen = true
        }
    }

    /// The header's draft while the pane or the insertion row is being edited.
    private func editSession(_ state: ListState) -> TranscriberEditSession? {
        if let draft, let group = state.index.group(holding: editedEntry) {
            let problem = draft.problem(replacing: group, in: state.words)
            var isTaken = false
            if case .taken = problem { isTaken = true }
            return .draft(context: group.word, isDirty: draft != DictionaryGroupDraft(editing: group),
                          errorCount: isTaken ? 1 : 0, isValid: problem == nil)
        }
        guard isAdding, cellFocus?.row == DictionaryTable.newRowID else { return nil }
        // Save stays dim until the row holds a word that is not a duplicate.
        let duplicate = takenNewWord(in: state.words) != nil
        return .draft(context: DictionaryReviewCopy.newWord, isDirty: true,
                      errorCount: duplicate ? 1 : 0, isValid: newDraft.canSave && !duplicate)
    }

    /// Tab and Shift-Tab across the fields of the new word row.
    private func moveNewRowFocus(from cell: DictionaryCell, backwards: Bool) -> Bool {
        let next = TranscriberInlineTableFocus.next(from: cell, rows: [DictionaryTable.newRowID],
                                                    columns: [.word, .replacement], backwards: backwards)
        guard let next else { return false }
        cellFocus = next
        return true
    }

    private func startAdding() {
        guard leaveEdit() else { return }
        panel.close()
        marked = []
        browser.page = .words
        isAdding = true
        scrollTarget = DictionaryTable.newRowID
        DispatchQueue.main.async { cellFocus = DictionaryCell(row: DictionaryTable.newRowID, column: .word) }
    }

    /// Adds the new word row's word and keeps the row ready for the next one, as a vocabulary
    /// field in a dictation app does, so many spellings go in one after another.
    private func addNewWord() {
        guard newDraft.canSave else {
            showToast(DictionaryPageCopy.Actions.typeAWordFirst)
            return
        }
        if let taken = DictionaryListLogic.duplicate(of: newDraft.word, in: appState.config.customWords) {
            AccessibilityNotification.Announcement(DictionaryListLogic.duplicateMessage(for: taken.word)).post()
            return
        }
        guard let word = newDraft.committed(original: nil, now: Date()) else { return }
        controller.addCustomWord(word)
        // A new word has no category, so a category chip would hide it at once.
        if !browser.category.matches(nil) { browser.category = .all }
        switch DictionaryBrowser.revealAfterAdd(word: word, query: browser.query,
                                               tagCounts: DictionaryBrowser.tagCounts(in: appState.config.customWords)) {
        case .visible:
            addFilterNotice = nil
            selection = word.id
        case .hidden(let notice):
            addFilterNotice = notice
        }
        showToast(DictionaryPageCopy.Actions.added(word.word))
        newDraft = DictionaryEditDraft(threshold: newDraft.threshold)
        cellFocus = DictionaryCell(row: DictionaryTable.newRowID, column: .word)
    }

    private func openThreshold(_ id: UUID) {
        panel.close()
        selection = id
        thresholdTarget = id
    }

    private func setThreshold(_ value: Double, for group: DictionaryGroup) {
        // An open match panel holds the group it was opened with, so the stored entries decide.
        guard group.entries.first?.matchingThreshold != value else { return }
        controller.setThreshold(value, forCustomWords: group.ids)
    }

    private func showToast(_ text: String) {
        toast = text
        toastGeneration &+= 1
        let generation = toastGeneration
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            if toastGeneration == generation { toast = nil }
        }
    }

    // MARK: - 8. KEYS AND PANEL

    private func handle(_ command: TranscriberListCommand, focus: TranscriberKeyRouting.Focus, state: ListState) -> Bool {
        if panelResizeFocused, command == .shortcut(.leftArrow) || command == .shortcut(.rightArrow) {
            return false
        }
        if TranscriberContextMenuCoordinator.isAnyOpen || TranscriberSearchFieldLogic.isComposing(in: NSApp.keyWindow) {
            return false
        }
        if panel.isOpen { return handlePanel(command, root: state.root) }
        if browser.page == .review, handleReviewKey(command, focus: focus) {
            return true
        }
        if case .shortcut(let shortcut) = command, shortcut == TranscriberEditSession.saveShortcut {
            guard isEditing else { return false }
            commitEdit()
            return true
        }
        if case .shortcut(let shortcut) = command, shortcut == MeetingsBottomEdge.askShortcut {
            controller.showMeetingChatWindow()
            return true
        }
        if command == .escape && !isEditing && isPaneCovering && isPaneOpen {
            isPaneOpen = false
            if let item = state.item { paneDismissedFor = item.id }
            return true
        }
        if command == .escape && !isEditing && !isPaneCovering,
           let item = state.item, paneDismissedFor != item.id, draft == nil {
            paneDismissedFor = item.id
            return true
        }
        // The review view has no rows to move on, so only the page's own keys answer there.
        let hasRows = browser.page == .words && !state.order.isEmpty
        let outcome = DictionaryListLogic.outcome(for: command, cellFocused: isEditing,
                                                  hasMarked: !state.marked.isEmpty,
                                                  hasQuery: !browser.query.search.isEmpty, hasRows: hasRows)
        switch outcome {
        case .moveUp, .moveDown:
            let next = TranscriberInlineTableFocus.row(after: state.selection, in: state.order, by: outcome == .moveUp ? -1 : 1)
            selection = next
            scrollTarget = next
            return true
        case .edit:
            guard let item = state.item else { return false }
            startEditing(item)
            return true
        case .commitCell:
            commitEdit()
            return true
        case .escapeCell:
            escapeEdit()
            return true
        case .clearMarked:
            marked = []
            return true
        case .clearQuery:
            browser.query.search = ""
            return true
        case .toggleActions:
            togglePanel()
            return true
        case .openMatch:
            // The bar's Set match button opens its own choices. A bar that is not drawn leaves the
            // key to the actions, which hold the same choices.
            let itemID = "action-bar.\(DictionaryListLogic.bulkThresholdItemID)"
            if !TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == itemID }, in: NSApp.keyWindow) {
                togglePanel()
            }
            return true
        case .toggleMark:
            guard let current = state.selection else { return false }
            toggleMark(current)
            return true
        case .itemMenu:
            guard let current = state.selection else { return false }
            selection = current
            return TranscriberSecondaryClickRegistry.shared.trigger(itemID: current.uuidString)
        case .action(let shortcut):
            guard let action = TranscriberActionPanelLogic.action(for: shortcut, in: state.root) else { return false }
            run(action)
            return true
        case .ignore:
            return false
        }
    }

    private func handlePanel(_ command: TranscriberListCommand, root: [TranscriberActionSection]) -> Bool {
        switch command {
        case .moveUp, .moveDown:
            panel.move(by: command == .moveUp ? -1 : 1, root: root)
            return true
        case .activate:
            let current = panel.selectedID(root: root)
            if let action = TranscriberActionPanelLogic.flattened(panel.visibleSections(root: root)).first(where: { $0.id == current }) {
                run(action)
            }
            return true
        case .escape:
            panel.back()
            return true
        case .itemMenu:
            return false
        case .shortcut(let shortcut):
            if shortcut == DictionaryShortcuts.actions {
                panel.close()
                return true
            }
            guard let action = TranscriberActionPanelLogic.action(for: shortcut, in: panel.currentSections(root: root)) else { return false }
            run(action)
            return true
        }
    }

    /// The keys of the review queue: arrows move, Return adds, Delete says not a mistake and
    /// Space plays. Keys the outcome ignores fall through to the page rules below.
    private func handleReviewKey(_ command: TranscriberListCommand, focus: TranscriberKeyRouting.Focus) -> Bool {
        let outcome = DictionaryReviewKeyLogic.outcome(
            for: command, fieldFocused: focus == .singleLineField,
            hasSelection: reviewOpenSuggestion != nil, hasPlayable: reviewOpenPlayable)
        switch outcome {
        case .moveUp, .moveDown:
            guard let current = reviewOpenSuggestion else { return false }
            reviewSelection = TranscriberListSelection.moved(
                current.id, in: reviewVisibleSuggestions.map(\.id), by: outcome == .moveUp ? -1 : 1)
            return true
        case .add:
            reviewAddRequest &+= 1
            return true
        case .notMistake:
            reviewDismissRequest &+= 1
            return true
        case .togglePlay:
            reviewPlayToggle &+= 1
            return true
        case .ignore:
            return false
        }
    }

    private func togglePanel() {
        if panel.isOpen {
            panel.close()
            return
        }
        // A refused edit keeps its caret and its reason, so the panel does not open over
        // it and the keyboard does not leave its cells.
        if let problem = draftProblem() {
            showToast(DictionaryPageCopy.problem(problem))
            return
        }
        cellFocus = nil
        panel.open()
    }

    private func run(_ action: TranscriberAction) {
        guard let action = panel.run(action) else { return }
        action.perform()
    }

    private func panelOverlay(_ root: [TranscriberActionSection]) -> some View {
        ZStack(alignment: TranscriberActionBarPlacement.header.panelAlignment) {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture { panel.close() }
                .accessibilityHidden(true)
            TranscriberActionPanel(
                pageTitle: panel.pageTitle,
                sections: panel.visibleSections(root: root),
                selectedID: panel.selectedID(root: root),
                query: $panel.query,
                onBack: { panel.back() },
                listedSections: panel.currentSections(root: root),
                onRun: run
            )
            .transcriberActionPanelInset()
        }
    }

    // MARK: - 9. ACTIONS

    private func actionSections(item: DictionaryGroup?, marked: Set<UUID>, index: DictionaryPageIndex,
                                shown: [UUID]) -> [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = []
        if !marked.isEmpty {
            sections.append(TranscriberActionSection(id: "marked", title: DictionaryPageCopy.Page.selectedCount(marked.count),
                                                     actions: markedActions(marked, cursor: item, index: index, shown: shown)))
        } else if let item, browser.page == .words {
            let actions = itemActions(item)
            sections.append(TranscriberActionSection(id: "word", title: item.word,
                                                actions: actions.filter { $0.role != .destructive }))
            let destructive = actions.filter { $0.role == .destructive }
            if !destructive.isEmpty {
                sections.append(TranscriberActionSection(id: "word-delete", actions: destructive))
            }
        }
        sections.append(contentsOf: screenSections(index: index, shown: shown, marked: marked))
        return sections
    }

    private func presetActions(current: Double?, apply: @escaping (Double) -> Void) -> [TranscriberActionSection] {
        let selected = current.flatMap(DictionaryThresholdPreset.matches)
        return [TranscriberActionSection(id: "threshold-presets", actions: DictionaryThresholdPreset.allCases.map { preset in
            TranscriberAction(id: "threshold-\(preset.id)", title: preset.title,
                         symbol: "gauge.with.dots.needle.50percent",
                         mark: preset == selected ? .on : .off) {
                apply(preset.value)
                showToast(DictionaryPageCopy.Actions.thresholdSet(preset.name, DictionaryListLogic.percentLabel(preset.value)))
            }
        }, kind: .radio)]
    }

    /// The panel actions of one word, offered again on a right click. Tags and Match reach every
    /// heard form of the word, and the pane sets them form by form.
    private func itemActions(_ group: DictionaryGroup) -> [TranscriberAction] {
        let strengths = Set(group.entries.map(\.matchingThreshold))
        var threshold = presetActions(current: strengths.count == 1 ? strengths.first : nil) {
            controller.setThreshold($0, forCustomWords: group.ids)
        }
        threshold.append(TranscriberActionSection(id: "threshold-custom", actions: [
            TranscriberAction(id: "threshold-custom", title: DictionaryPageCopy.Actions.customMatch, symbol: "slider.horizontal.3") {
                openThreshold(group.id)
            },
        ]))
        return [
            TranscriberAction(id: "edit", title: DictionaryPageCopy.Actions.editWord, symbol: "pencil") { startEditing(group) },
            TranscriberAction(id: "tags", title: DictionaryListLogic.tagsActionTitle, symbol: "tag",
                         shortcut: DictionaryShortcuts.tags,
                         children: tagPanelSections(for: group)) {},
            TranscriberAction(id: "threshold", title: DictionaryListLogic.matchTerm,
                         symbol: "gauge.with.dots.needle.50percent",
                         shortcut: DictionaryShortcuts.threshold, children: threshold,
                         subtitle: DictionaryListLogic.matchMenuSubtitle) {},
            // The copy stands in the open edit and is stored only once it is spelled apart.
            TranscriberAction(id: "duplicate", title: DictionaryPageCopy.Actions.duplicate, symbol: "plus.square.on.square",
                              shortcut: DictionaryShortcuts.duplicate) {
                addForm(to: group, copying: group.entries.first)
            },
            TranscriberAction(id: "select", title: DictionaryPageCopy.Actions.select, symbol: "checkmark.circle", shortcut: DictionaryShortcuts.select) {
                toggleMark(group.id)
            },
            TranscriberAction(id: "delete", title: DictionaryPageCopy.Actions.deleteWord, symbol: "trash", shortcut: DictionaryShortcuts.delete,
                         role: .destructive) {
                deleteTargets = [group.id]
            },
        ]
    }

    /// The Tags submenu page: every existing tag with a check mark, then the tag editor.
    private func tagPanelSections(for group: DictionaryGroup) -> [TranscriberActionSection] {
        let word = CustomWord(id: group.id, word: group.word, replacement: nil,
                              tags: group.entries.flatMap(\.tags))
        return DictionaryListLogic.tagsPanelSections(for: word, allTags: allTagNames(), id: "tags-panel", onToggle: { row in
            // A panel that stays open is switched more than once, so the stored words answer.
            let carried = appState.config.customWords.filter { group.ids.contains($0.id) }.flatMap(\.tags)
            if carried.contains(where: { $0.lowercased() == row.title.lowercased() }) {
                controller.removeTag(row.title, fromCustomWords: group.ids)
            } else {
                controller.addTag(row.title, toCustomWords: group.ids)
            }
        }, onAdd: {
            selection = group.id
            tagEditorTarget = group.id
        })
    }

    private func entryIDs(of groups: Set<UUID>, in index: DictionaryPageIndex) -> Set<UUID> {
        groups.reduce(into: Set<UUID>()) { $0.formUnion(index.group(holding: $1)?.ids ?? []) }
    }

    private func markedActions(_ words: Set<UUID>, cursor: DictionaryGroup?, index: DictionaryPageIndex,
                               shown: [UUID]) -> [TranscriberAction] {
        var actions: [TranscriberAction] = []
        let ids = entryIDs(of: words, in: index)
        // The cursor word stays one key from joining or leaving the marks, so the keyboard can
        // build a selection word by word.
        if let cursor {
            let isMarked = words.contains(cursor.id)
            actions.append(TranscriberAction(id: "marked-toggle", title: isMarked ? DictionaryPageCopy.Actions.deselectWord(cursor.word) : DictionaryPageCopy.Actions.selectWord(cursor.word),
                                        symbol: isMarked ? "circle" : "checkmark.circle", shortcut: DictionaryShortcuts.select) {
                toggleMark(cursor.id)
            })
        }
        if words.count < shown.count {
            actions.append(selectAllAction(shown))
        }
        return actions + [
            TranscriberAction(id: "marked-threshold", title: DictionaryListLogic.bulkThresholdLabel(count: words.count),
                         symbol: "gauge.with.dots.needle.50percent",
                         shortcut: DictionaryShortcuts.threshold,
                         children: presetActions(current: nil) { controller.setThreshold($0, forCustomWords: ids) },
                         subtitle: DictionaryListLogic.matchMenuSubtitle) {},
            TranscriberAction(id: "marked-tag", title: DictionaryListLogic.bulkTagLabel(count: words.count), symbol: "tag",
                         shortcut: DictionaryShortcuts.tags,
                         children: addTagSections(existing: allTagNames(), excluding: []) { tag in
                             controller.addTag(tag, toCustomWords: ids)
                             showToast(DictionaryPageCopy.Actions.tagged(words.count, tag))
                         } onNew: { isAddingTagToMarked = true }),
            TranscriberAction(id: "marked-delete", title: DictionaryPageCopy.List.bulkDeleteAction(words.count),
                         symbol: "trash", shortcut: DictionaryShortcuts.delete, role: .destructive) {
                deleteTargets = words
            },
            TranscriberAction(id: "marked-clear", title: DictionaryPageCopy.Actions.clearSelection, symbol: "xmark.circle") { marked = [] },
        ]
    }

    private func allTagNames() -> [String] {
        DictionaryBrowser.tagCounts(in: appState.config.customWords).map(\.tag)
    }

    /// The tag pages of the panel: every existing tag a word does not carry, then a new one.
    private func addTagSections(existing: [String], excluding carried: [String], apply: @escaping (String) -> Void,
                                onNew: @escaping () -> Void) -> [TranscriberActionSection] {
        let taken = Set(carried.map { $0.lowercased() })
        let choices = existing.filter { !taken.contains($0.lowercased()) }.map { tag in
            TranscriberAction(id: DictionaryActionIDs.addTag(tag), title: tag, symbol: "tag") { apply(tag) }
        }
        return (choices.isEmpty ? [] : [TranscriberActionSection(id: "add-tag-existing", actions: choices)]) + [
            TranscriberActionSection(id: "add-tag-create-section", actions: [
                TranscriberAction(id: DictionaryActionIDs.newTag, title: DictionaryPageCopy.Actions.newTag, symbol: "plus", perform: onNew),
            ]),
        ]
    }

    /// The filters and the sort of the list as panel pages: Show, Tag, Threshold, Sort.
    private func filterActions(tagCounts: [DictionaryTagCount]) -> [TranscriberAction] {
        func option(_ id: String, _ title: String, on: Bool, set: @escaping () -> Void) -> TranscriberAction {
            TranscriberAction(id: id, title: title, symbol: "circle", mark: on ? .on : .off, perform: set)
        }
        let shownTag = DictionaryBrowser.displayedTagFilter(browser.query.tag, tagCounts: tagCounts)
        var tags = [
            option(DictionaryActionIDs.tagFilterAll, DictionaryPageCopy.Actions.allTags, on: shownTag == .all) { browser.query.tag = .all },
            option(DictionaryActionIDs.tagFilterUntagged, DictionaryPageCopy.List.untagged, on: shownTag == .untagged) { browser.query.tag = .untagged },
        ]
        tags += tagCounts.map { entry in
            option(DictionaryActionIDs.tagFilter(entry.tag), "\(entry.tag) (\(entry.count))", on: shownTag == .tag(entry.tag)) {
                browser.query.tag = .tag(entry.tag)
            }
        }
        let sorts = DictionaryGroupSortKey.allCases.flatMap { key in
            [key.defaultAscending, !key.defaultAscending].map { ascending in
                let sort = DictionaryGroupSort(key: key, ascending: ascending)
                return option("sort-\(key.rawValue)-\(ascending ? "up" : "down")", sort.title, on: browser.sort == sort) {
                    browser.sort = sort
                }
            }
        }
        return [
            TranscriberAction(id: "show", title: DictionaryPageCopy.Actions.show, symbol: "line.3.horizontal.decrease", children: [
                TranscriberActionSection(id: "show-options", actions: DictionaryReplacementFilter.allCases.map { filter in
                    option("show-\(filter.id)", filter.title, on: browser.query.replacement == filter) { browser.query.replacement = filter }
                }, kind: .radio),
            ]),
            TranscriberAction(id: "filter-tag", title: DictionaryPageCopy.Browser.tagLabel, symbol: "tag", children: [
                TranscriberActionSection(id: "tag-options", actions: tags, kind: .radio),
            ]),
            TranscriberAction(id: "filter-threshold", title: DictionaryPageCopy.Actions.threshold, symbol: "gauge.with.dots.needle.50percent", children: [
                TranscriberActionSection(id: "threshold-options", actions: DictionaryThresholdFilter.allCases.map { filter in
                    option("filter-threshold-\(filter.id)", filter.title, on: browser.query.threshold == filter) {
                        browser.query.threshold = filter
                    }
                }, kind: .radio),
            ]),
            TranscriberAction(id: "sort", title: DictionaryPageCopy.Actions.sort, symbol: "arrow.up.arrow.down", children: [
                TranscriberActionSection(id: "sort-options", actions: sorts, kind: .radio),
            ]),
        ]
    }

    /// Marks every word the search and filters show. Command-A is drawn but answered by the
    /// list's own monitor, because the Edit menu owns the key.
    private func selectAllAction(_ shown: [UUID]) -> TranscriberAction {
        TranscriberAction(id: "select-all", title: DictionaryPageCopy.Actions.selectAllShownWords, symbol: "checkmark.circle.fill",
                     shortcut: DictionaryShortcuts.selectAll, isEnabled: !shown.isEmpty, shortcutIsMenuOwned: true) {
            marked = Set(shown)
        }
    }

    private func screenSections(index: DictionaryPageIndex, shown: [UUID], marked: Set<UUID>) -> [TranscriberActionSection] {
        let busy = appState.dictionaryFileOperation != nil
        let suggestionsOn = appState.config.enableDictionaryCorrectionPrompts
        var main: [TranscriberAction] = [
            TranscriberAction(id: "add", title: DictionaryEmptyCopy.addTitle, symbol: "plus", shortcut: DictionaryShortcuts.add, perform: startAdding),
            MeetingsActivityActions.ask(scope: .meetings) { controller.showMeetingChatWindow() },
        ]
        main.append(contentsOf: filterActions(tagCounts: index.tagCounts))
        if marked.isEmpty {
            main.append(selectAllAction(shown))
        }
        if DictionaryListLogic.hasFilters(browser.query) || browser.category != .all {
            main.append(TranscriberAction(id: "clear-filters", title: DictionaryPageCopy.List.clearFilters, symbol: "line.3.horizontal.decrease") {
                browser.query.replacement = .all
                browser.query.threshold = .all
                browser.query.tag = .all
                browser.category = .all
            })
        }
        let nearMatchesOn = appState.config.enableNearMatchSuggestions
        let files: [TranscriberAction] = [
            TranscriberAction(id: "import", title: DictionaryEmptyCopy.importTitle, symbol: "square.and.arrow.down",
                         shortcut: DictionaryShortcuts.importFile, isEnabled: !busy, perform: importDictionary),
            TranscriberAction(id: "export", title: DictionaryPageCopy.Actions.exportDictionary, symbol: "square.and.arrow.up",
                         shortcut: DictionaryShortcuts.exportFile, isEnabled: !busy && !index.words.isEmpty,
                         perform: exportDictionary),
            TranscriberAction(id: "suggestions", title: suggestionsOn ? DictionaryReviewCopy.turnSuggestionsOff : DictionaryReviewCopy.turnSuggestionsOn,
                         symbol: "text.badge.checkmark") {
                handleDictionaryCorrectionPromptsToggle(!suggestionsOn)
            },
            TranscriberAction(id: "near-matches", title: nearMatchesOn ? DictionaryReviewCopy.turnNearMatchesOff : DictionaryReviewCopy.turnNearMatchesOn,
                         symbol: "magnifyingglass") {
                controller.setNearMatchSuggestionsEnabled(!nearMatchesOn)
            },
        ]
        var sections: [TranscriberActionSection] = [
            TranscriberActionSection(id: "screen", title: DictionaryPageCopy.Page.title, actions: main),
            TranscriberActionSection(id: "dictionary-files", actions: files),
        ]
        if browser.page == .review {
            sections.append(TranscriberActionSection(id: "review", title: DictionaryPageCopy.Actions.review, actions: [
                TranscriberAction(id: "review-add", title: DictionaryReviewCopy.addWord, symbol: "check",
                                  shortcut: .returnKey) {
                    reviewAddRequest &+= 1
                },
                TranscriberAction(id: "review-not-mistake", title: DictionaryReviewCopy.notMistake, symbol: "xmark",
                                  shortcut: TranscriberShortcut(key: .delete)) {
                    reviewDismissRequest &+= 1
                },
                TranscriberAction(id: "review-play", title: DictionaryReviewCopy.play, symbol: "play.fill",
                                  shortcut: TranscriberShortcut(" "), isEnabled: reviewOpenPlayable) {
                    reviewPlayToggle &+= 1
                },
                TranscriberAction(id: "review-later", title: DictionaryReviewCopy.later, symbol: "clock") {
                    reviewDeferRequest &+= 1
                },
            ]))
        }
        return sections + DashboardSidebarCommand.panelSections(dashboardSidebar, setUpAgain: { controller.showOnboardingAgain() })
    }

    // MARK: - 10. BARS

    /// The page bar while a suggestion is open: its three answers with their keys, then the
    /// shared Ask and Actions of every page.
    private func reviewBar(_ state: ListState) -> some View {
        let canAdd = reviewOpenSuggestion != nil
            && !reviewWritten.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return ViewThatFits(in: .horizontal) {
            reviewItemsBar(canAdd: canAdd)
            TranscriberActionBar(
                title: DictionaryPageCopy.Page.title,
                context: barDetail,
                titleSymbol: DashboardTab.dictionary.barSymbol,
                toast: toast,
                onAsk: { controller.showMeetingChatWindow() },
                onActions: togglePanel,
                actionsShortcut: DictionaryShortcuts.actions)
        }
    }

    private func reviewItemsBar(canAdd: Bool) -> some View {
        TranscriberActionBar(
            title: DictionaryPageCopy.Page.title,
            context: barDetail,
            titleSymbol: DashboardTab.dictionary.barSymbol,
            toast: toast,
            itemActions: [
                TranscriberActionBarItem(id: "dictionary.review.add", label: DictionaryReviewCopy.addWord,
                                         kind: .leading, shortcut: .returnKey,
                                         spoken: DictionaryReviewCopy.addWord,
                                         help: DictionaryReviewCopy.addWord, isEnabled: canAdd) {
                    reviewAddRequest &+= 1
                },
                TranscriberActionBarItem(id: "dictionary.review.not-mistake", label: DictionaryReviewCopy.notMistake,
                                         kind: .quiet, shortcut: TranscriberShortcut(key: .delete),
                                         spoken: DictionaryReviewCopy.notMistake,
                                         help: DictionaryReviewCopy.notMistake,
                                         isEnabled: reviewOpenSuggestion != nil) {
                    reviewDismissRequest &+= 1
                },
                TranscriberActionBarItem(id: "dictionary.review.play", label: DictionaryReviewCopy.play,
                                         kind: .quiet, shortcut: TranscriberShortcut(" "),
                                         spoken: DictionaryReviewCopy.playSentence, help: DictionaryReviewCopy.playSentence,
                                         isEnabled: reviewOpenPlayable) {
                    reviewPlayToggle &+= 1
                },
            ],
            onAsk: { controller.showMeetingChatWindow() },
            onActions: togglePanel,
            actionsShortcut: DictionaryShortcuts.actions)
    }

    /// The page's bar while words are marked: the same glyph and name, how many are marked, then what
    /// applies to all of them. A bar that does not fit the page folds its actions into Actions,
    /// where the panel holds the same commands, so nothing runs past the window edge.
    private func bulkBar(_ state: ListState) -> some View {
        let count = state.marked.count
        let ids = entryIDs(of: state.marked, in: state.index)
        return ViewThatFits(in: .horizontal) {
            bulkItemsBar(state, count: count, ids: ids)
            TranscriberActionBar(
                title: DictionaryPageCopy.Page.title,
                context: DictionaryPageCopy.Page.selectedCount(count),
                titleSymbol: DashboardTab.dictionary.barSymbol,
                onAsk: { controller.showMeetingChatWindow() },
                onActions: togglePanel,
                actionsShortcut: DictionaryShortcuts.actions)
        }
        // On the bar rather than the Add tag button, so Command-K's Add tag opens it too.
        .transcriberTagPicker(isPresented: $isAddingTagToMarked, anchor: bulkTagAnchor, alignsTrailing: true, tags: [],
                         allTags: state.index.tagCounts.map(\.tag),
                         onAdd: { tag in controller.addTag(tag, toCustomWords: ids) },
                         onRemove: { _ in })
    }

    private func bulkItemsBar(_ state: ListState, count: Int, ids: Set<UUID>) -> some View {
        TranscriberActionBar(
            title: DictionaryPageCopy.Page.title,
            context: DictionaryPageCopy.Page.selectedCount(count),
            titleSymbol: DashboardTab.dictionary.barSymbol,
            itemActions: [
                TranscriberActionBarItem(id: "dictionary.clear", label: DictionaryPageCopy.Actions.clear, kind: .quiet, shortcut: .escape) {
                    marked = []
                },
                TranscriberActionBarItem(id: "dictionary.delete", label: DictionaryPageCopy.Actions.deleteAction, kind: .destructive,
                                         spoken: DictionaryListLogic.bulkDeleteLabel(count: count)) {
                    deleteTargets = state.marked
                },
                TranscriberActionBarItem(id: "dictionary.tag", label: DictionaryListLogic.addTagTitle,
                                         spoken: DictionaryListLogic.bulkTagLabel(count: count)) {
                    isAddingTagToMarked = true
                },
                TranscriberActionBarItem(id: DictionaryListLogic.bulkThresholdItemID, label: DictionaryListLogic.setMatchTitle,
                                         shortcut: .returnKey,
                                         spoken: DictionaryListLogic.bulkThresholdLabel(count: count),
                                         help: DictionaryListLogic.matchTermExplanation,
                                         choices: presetActions(current: nil) {
                                             controller.setThreshold($0, forCustomWords: ids)
                                         }),
            ],
            onAsk: { controller.showMeetingChatWindow() },
            onActions: togglePanel,
            actionsShortcut: DictionaryShortcuts.actions
        )
    }

    // MARK: - 11. DIALOGS AND FILES

    private func dialogs(_ view: some View, state: ListState) -> some View {
        let forms = entryIDs(of: deleteTargets, in: state.index)
        return view
            .transcriberDialog(isPresented: $isShowingAccessibilityPrompt, title: DictionaryPageCopy.Dialogs.enableAccessibilityTitle,
                               message: DictionaryPageCopy.Dialogs.enableAccessibilityMessage(app: AppIdentity.displayName), actions: [
                .cancel(DictionaryPageCopy.cancel) { controller.cancelDictionaryCorrectionAccessibilityEnableRequest() },
                .init(title: DictionaryPageCopy.Dialogs.enable) { controller.requestDictionaryCorrectionAccessibilityEnable() },
            ])
            .transcriberDialog(
                isPresented: Binding(
                    get: { appState.dictionaryFileMessage != nil },
                    set: { if !$0 { appState.dictionaryFileMessage = nil } }
                ),
                title: DictionaryPageCopy.Page.title,
                message: appState.dictionaryFileMessage ?? "",
                actions: [.init(title: DictionaryPageCopy.close)])
            .transcriberDeleteDialog(
                isPresented: Binding(get: { !deleteTargets.isEmpty }, set: { if !$0 { deleteTargets = [] } }),
                title: DictionaryPageCopy.deleteTitle(words: deleteTargets.count),
                message: DictionaryPageCopy.deleteMessage(words: deleteTargets.count, forms: forms.count),
                confirm: DictionaryPageCopy.deleteWordsAction(deleteTargets.count)
            ) {
                let targets = deleteTargets
                deleteWords(targets, forms: forms,
                            editsOne: targets.contains(state.index.group(holding: editedEntry)?.id ?? UUID()))
            }
    }

    /// An undo brings back the words, the choice the person has not moved on from and the edit
    /// that was open on one of them.
    private func deleteWords(_ targets: Set<UUID>, forms: Set<UUID>, editsOne: Bool) {
        let kept = editsOne ? (draft: browser.draft, entry: browser.editedEntry, form: browser.shownForm) : nil
        if editsOne { clearWordEdit() }
        let chosen = selection
        let wasMarked = marked
        marked.subtract(targets)
        let leftMarked = marked
        let moves = selectionMoves
        // The list itself moves once, off a row that left.
        let own = chosen.map(targets.contains) == true ? 1 : 0
        controller.requestRemoveCustomWords(ids: forms, words: targets.count) {
            if marked == leftMarked { marked = wasMarked }
            guard selectionMoves - moves <= own, browser.draft == nil else { return }
            selection = chosen
            if let kept { (browser.draft, browser.editedEntry, browser.shownForm) = kept }
        }
    }

    private func importDictionary() {
        let panel = NSOpenPanel()
        panel.title = DictionaryPageCopy.Page.importPanelTitle(app: AppIdentity.displayName)
        panel.message = DictionaryPageCopy.Page.importPanelMessage
        panel.prompt = DictionaryPageCopy.Page.importPrompt
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canCreateDirectories = false

        presentFilePanel(panel, onCancel: {
            if appState.config.customWords.isEmpty {
                emptyImportFocused = true
            } else {
                searchFocused = true
            }
        }) { url in
            controller.importDictionary(from: url)
        }
    }

    private func exportDictionary() {
        let panel = NSSavePanel()
        panel.title = DictionaryPageCopy.Page.exportPanelTitle(app: AppIdentity.displayName)
        panel.prompt = DictionaryPageCopy.Page.exportPrompt
        panel.nameFieldStringValue = "transcriber-dictionary.json"
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true

        presentFilePanel(panel) { url in controller.exportDictionary(to: url) }
    }

    private func presentFilePanel(_ panel: NSSavePanel, onCancel: @escaping () -> Void = {},
                                  onPick: @escaping (URL) -> Void) {
        NSApp.activate()
        let finish: (NSApplication.ModalResponse) -> Void = { response in
            guard response == .OK, let url = panel.url else {
                onCancel()
                return
            }
            onPick(url)
        }
        if let window = NSApp.keyWindow ?? NSApp.mainWindow {
            panel.beginSheetModal(for: window, completionHandler: finish)
        } else {
            panel.begin(completionHandler: finish)
        }
    }
}

// MARK: - 12. WORD ROW
/// One written word as one row: its check box, the word, its category, the spellings it is
/// heard as, its tags as chips and how often it was corrected. The box heads every row, so
/// marking a word changes no column.
struct DictionaryGroupRow: View {
    let group: DictionaryGroup
    let count: Int
    let columns: DictionaryColumns
    let isSelected: Bool
    /// True draws the selected plate, which stands only while the pane is open.
    var platesSelection = true
    let isMarked: Bool
    let isHovered: Bool
    /// True holds the overflow count in its hovered face, as a picture asks.
    var isOverflowHovered = false
    /// The search text, tinted wherever it appears in the word and its heard forms.
    var searchTerms: [String] = []
    /// The tags of every form, which the tag panel and editor work on.
    let tags: [String]
    /// The measured chip widths of `tags`, in step with them, set once by the page model.
    var tagChipWidths: [CGFloat] = []
    /// The room the overflow count keeps, measured once with the chip widths.
    var tagOverflowWidth: CGFloat = 0
    let allTags: [String]
    @Binding var isTagEditorPresented: Bool
    var showsTagsPanel = false
    var tagsPanelSections: () -> [TranscriberActionSection] = { [] }
    var onTagsPanelClose: () -> Void = {}
    let onHover: (Bool) -> Void
    let onClick: () -> Void
    let onToggleMark: () -> Void
    /// The check box press, which changes no choice and so opens no pane.
    var onToggleMarkFromBox: (() -> Void)? = nil
    let onEdit: () -> Void
    let onMore: () -> Void
    let onAddTag: (String) -> Void
    let onRemoveTag: (String) -> Void
    @State private var rowAnchor = TranscriberMenuAnchorModel()
    @State private var overflowHovered = false

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing16) {
            DictionarySelectionToggle(isOn: isMarked, label: DictionaryPageCopy.Actions.selectWord(group.word), action: onToggleMark)
                .allowsHitTesting(false)
            cell(group.word, width: columns.word, weight: .medium, ink: TranscriberTheme.textPrimary)
            if let width = columns.category {
                cell(group.category?.title ?? DictionaryPageCopy.noCategory, width: width,
                     ink: TranscriberTheme.textTertiary)
            }
            if let width = columns.heard {
                cell(group.heardText, width: width, ink: TranscriberTheme.textPrimary)
            }
            if let width = columns.tags {
                rowTagsCell(width: width)
            }
            Text("\(count)")
                .font(TranscriberTheme.font(size: TranscriberListMetrics.titleSize))
                .foregroundStyle(count == 0 ? TranscriberTheme.textTertiary : TranscriberTheme.textRow)
                .monospacedDigit()
                .transcriberCut("\(count)")
                .frame(width: columns.corrections, alignment: .trailing)
        }
        .padding(.horizontal, TranscriberTheme.spacing8)
        .frame(maxWidth: .infinity, minHeight: rem(TranscriberRowHeight.twoLine.height), alignment: .leading)
        // The cursor takes the selected plate, a marked word the lighter hover plate.
        .background(TranscriberSelectionPlate(isSelected: isSelected && platesSelection, isHovering: isHovered || isMarked,
                                         radius: rem(TranscriberInlineTableMetrics.rowRadius)))
        .overlay(alignment: .bottom) {
            if !(isSelected && platesSelection) {
                TranscriberDivider(tone: .list)
                    .padding(.horizontal, TranscriberTheme.spacing8)
            }
        }
        .contentShape(Rectangle())
        // A click in the box toggles that word alone and keeps the other marks.
        .simultaneousGesture(SpatialTapGesture().onEnded {
            if DictionaryListLogic.clickHitsMark(x: $0.location.x, inset: TranscriberTheme.spacing8,
                                                 boxWidth: DictionaryBrowserMetrics.boxSlotWidth,
                                                 spacing: TranscriberTheme.spacing16) {
                (onToggleMarkFromBox ?? onToggleMark)()
            } else {
                onClick()
            }
        })
        .onHover(perform: onHover)
        .transcriberMenuAnchor(rowAnchor)
        .transcriberTagPicker(isPresented: $isTagEditorPresented, anchor: rowAnchor, attachesAnchor: false,
                              tags: tags, allTags: allTags, onAdd: onAddTag, onRemove: onRemoveTag)
        // A turn later the anchors have their frames, also for a page that opens on the panel.
        .onChange(of: showsTagsPanel, initial: true) { _, shows in
            if shows { DispatchQueue.main.async { presentTagsPanel() } }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(DictionaryPageCopy.rowLabel(word: group.word, category: group.category,
                                                        heard: group.heard.map(\.word), tags: tags, count: count))
        .accessibilityValue(isMarked ? DictionaryPageCopy.Row.marked : (isSelected ? DictionaryPageCopy.Row.focused : ""))
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction(.default, onClick)
        .accessibilityAction(named: DictionaryPageCopy.Actions.editWord, onEdit)
        .accessibilityAction(named: isMarked ? DictionaryPageCopy.Actions.deselect : DictionaryPageCopy.Actions.select, onToggleMark)
        .accessibilityAction(named: DictionaryPageCopy.Row.moreActions, onMore)
    }

    private func cell(_ text: String, width: CGFloat, weight: Font.Weight = .regular, ink: Color) -> some View {
        var attributed = TranscriberSearchHighlightLogic.attributed(text, terms: searchTerms)
        for range in attributed.runs.compactMap({ $0.backgroundColor == nil ? $0.range : nil }) {
            attributed[range].foregroundColor = ink
        }
        return Text(attributed)
            .font(TranscriberTheme.font(size: TranscriberListMetrics.titleSize, weight: weight))
            .lineLimit(1)
            .truncationMode(.tail)
            .frame(width: width, alignment: .leading)
            .transcriberHelp(text)
    }

    /// The word's tags as flat badges, as drawn. Whole chips stand to the column width and the
    /// rest behind their count, and a word without tags leaves the cell empty. The count takes
    /// its hover plate under the pointer, with the full names in the cell help.
    private func rowTagsCell(width: CGFloat) -> some View {
        let widths = tagChipWidths.count == tags.count
            ? tagChipWidths : tags.map(DictionaryColumns.tagChipWidth)
        let shown = DictionaryListLogic.fittedTagCount(chipWidths: widths, columnWidth: width,
                                                       overflowWidth: tagOverflowWidth,
                                                       spacing: TranscriberTheme.spacing4)
        let countHovered = overflowHovered || isOverflowHovered
        return HStack(spacing: TranscriberTheme.spacing4) {
            ForEach(Array(tags.prefix(shown).enumerated()), id: \.element) { _, tag in
                TranscriberBadge(text: tag)
                    .fixedSize()
            }
            if shown < tags.count {
                Text(DictionaryPageCopy.Table.moreTags(tags.count - shown))
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(countHovered ? TranscriberTheme.textPrimary : TranscriberTheme.textLabel)
                    .transcriberCut(DictionaryPageCopy.Table.moreTags(tags.count - shown))
                    .padding(.horizontal, TranscriberTheme.spacing4)
                    .padding(.vertical, TranscriberTheme.spacing2)
                    .background(countHovered ? TranscriberTheme.backgroundHover : Color.clear,
                                in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                    .onHover { hovering in overflowHovered = hovering }
            }
        }
        .frame(width: width, alignment: .leading)
        .transcriberHelp(tags.isEmpty ? "" : DictionaryPageCopy.Table.tags(tags.joined(separator: ", ")))
        .accessibilityHidden(true)
    }

    /// The word's tags on the shared Menu panel, under the row. The host gives the keyboard back
    /// as it closes.
    private func presentTagsPanel() {
        let sections = tagsPanelSections()
        TranscriberMenuPanelHost.shared.present(
            TranscriberMenuPanelRequest(title: DictionaryPageCopy.List.tagsFor(group.word), sections: sections,
                                        variant: .list, onClose: onTagsPanelClose),
            anchor: rowAnchor.listAnchor(), parent: rowAnchor.window)
    }
}

// MARK: - 12b. MATCH CELL
/// The Match cell: a meter, the exact percent and the band at rest. A click or Return opens the
/// slider with its presets. While the cell holds the keyboard the left and right arrows step the
/// threshold by one point.
struct DictionaryMatchCell: View {
    let showsMeter: Bool
    var showsBand = true
    let threshold: Double
    let focus: FocusState<DictionaryCell?>.Binding
    let focusValue: DictionaryCell
    let isRowHovered: Bool
    @Binding var isPresented: Bool
    let onStep: (Int) -> Void
    let onSet: (Double) -> Void
    let onOpen: () -> Void
    let onTab: (Bool) -> Bool
    @State private var focusModality = TranscriberFocusModality.shared
    @AccessibilityFocusState private var axFocused: Bool

    private var isFocused: Bool { focus.wrappedValue == focusValue }
    private var showsKeyboardFocus: Bool {
        TranscriberFocusModalityLogic.showsFocusRing(
            isFocused: isFocused,
            keyboardNavigation: focusModality.lastInput == .keyboard
        )
    }

    var body: some View {
        let spec = DictionaryTable.matchSpec(threshold: threshold, showsMeter: showsMeter)
        HStack(spacing: TranscriberTheme.spacing6) {
            if spec.showsMeter {
                TranscriberInlineMeter(progress: DictionaryTable.meterProgress(threshold))
            }
            Text(spec.percent)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .monospacedDigit()
                .transcriberCut(spec.percent)
                .fixedSize()
            HStack(spacing: TranscriberTheme.spacing4) {
                if showsBand {
                    // Never cut: the column drops the meter and then the word before it runs short.
                    // Left to share the line, a short word gets half of it and ends in dots.
                    Text(spec.band)
                        .font(TranscriberTheme.metadata())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(spec.band)
                        .fixedSize()
                }
                // The value opens its panel, and the caret says so at rest.
                TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textRow)
                    .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .transcriberInlineCell(isPresented
            ? .open : TranscriberInlineCellState(isFocused: showsKeyboardFocus, isRowHovered: isRowHovered))
        .accessibilityFocused($axFocused)
        .transcriberPersonGivenFocus(isFocused: isFocused, clearFocus: { focus.wrappedValue = nil },
                                     axFocused: { axFocused })
        .focusEffectDisabled()
        .focused(focus, equals: focusValue)
        .onTapGesture { onOpen() }
        .transcriberPointer()
        .onKeyPress(.leftArrow) {
            onStep(-1)
            return .handled
        }
        .onKeyPress(.rightArrow) {
            onStep(1)
            return .handled
        }
        .onKeyPress(keys: [.tab, KeyEquivalent("\u{19}")]) { press in
            let backwards = press.key == KeyEquivalent("\u{19}") || press.modifiers.contains(.shift)
            return onTab(backwards) ? .handled : .ignored
        }
        .modifier(DictionaryMatchPanelHost(isPresented: $isPresented, threshold: threshold, onCommit: onSet))
        // A narrow column draws the percent alone, so the help names the band with it.
        .transcriberHelp(showsBand ? DictionaryListLogic.matchTermExplanation
              : DictionaryPageCopy.Match.help(percent: spec.percent, band: spec.band))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(DictionaryPageCopy.List.matchTerm)
        .accessibilityValue("\(spec.percent), \(spec.band)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: onStep(1)
            case .decrement: onStep(-1)
            @unknown default: break
            }
        }
        .accessibilityAction(.default, onOpen)
    }
}

// MARK: - 12c. TAGS CELL
/// A word's Tags cell: removable chips with a trailing add while they stand whole in the column,
/// otherwise one count trigger that opens the full names in the keyboard-accessible panel.
struct DictionaryTagsCell: View {
    let tags: [String]
    /// The room of the column, or nil for a cell that is not in a table.
    var columnWidth: CGFloat? = nil
    let showsAdd: Bool
    /// True while the panel the count trigger opens shows.
    var isOpen = false
    /// False where the cell stands on the value edge of a panel and takes no table inset.
    var isInset = true
    let onOpen: () -> Void
    var onRemove: (String) -> Void = { _ in }

    var body: some View {
        Group {
            switch DictionaryListLogic.tagCell(tags: tags, columnWidth: columnWidth) {
            case .countButton:
                TranscriberTagGroup(tags: tags.map { TranscriberTagGroup.Tag(id: $0, label: $0) }, isOpen: isOpen,
                                    onOpen: onOpen)
                    .transcriberHelp(tags.joined(separator: ", "))
            case .chips(let shown):
                TranscriberTagGroup(
                    title: tags.isEmpty ? DictionaryPageCopy.Row.noTags : DictionaryPageCopy.WordDetail.tags(tags.joined(separator: ", ")),
                    tags: shown.map { TranscriberTagGroup.Tag(id: $0, label: $0) },
                    style: .removable,
                    onRemove: { onRemove($0.label) },
                    onAdd: showsAdd ? onOpen : nil,
                    showsAdd: showsAdd,
                    visibleLimit: columnWidth == nil ? nil : DictionaryListLogic.visibleTagLimit
                )
            }
        }
        .padding(.horizontal, isInset ? rem(TranscriberInlineTableMetrics.cellInset) : 0)
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipped()
    }
}

// MARK: - 13. NEW WORD ROW
/// The row pinned above the first word: an always-ready field for the next word and its
/// replacement. Return adds the word and keeps the row ready, Shift-Command-N focuses it.
struct DictionaryNewWordRow: View {
    let layout: TranscriberTableColumnLayout<DictionarySortKey>
    let leadingInset: CGFloat
    @Binding var draft: DictionaryEditDraft
    let focus: FocusState<DictionaryCell?>.Binding
    let onSubmit: () -> Void
    let onTab: (DictionaryCell, Bool) -> Bool
    var isWordInvalid = false
    var allTags: [String] = []
    /// True on a narrow page, where each field takes the full width under its own label.
    var isStacked = false
    @State private var isMatchPresented = false

    private func cell(_ column: DictionarySortKey) -> DictionaryCell {
        DictionaryCell(row: DictionaryTable.newRowID, column: column)
    }

    var body: some View {
        fields
            .accessibilityElement(children: .contain)
            .accessibilityLabel(DictionaryReviewCopy.newWord)
    }

    /// The fields of both forms in one container, so a zoom or a narrower window moves each field
    /// instead of building it anew. Only the stacked form names its fields, only a row's columns
    /// hold the date badge.
    private var fields: some View {
        let gap = rem(TranscriberInlineTableMetrics.columnGap)
        let columns: [DictionarySortKey] = isStacked ? [.word, .replacement, .threshold, .tags]
            : layout.columns.map(\.key)
        // Stacked fields start at the plate's own text line.
        let inset = isStacked ? TranscriberInlineTableMetrics.horizontalInset + TranscriberInlineTableMetrics.cellInset
            : TranscriberInlineTableMetrics.horizontalInset
        return TranscriberTableRowLayout(spacing: gap) {
            if !isStacked && leadingInset > 0 {
                Color.clear.frame(width: max(leadingInset - gap, 0), height: 1)
            }
            ForEach(columns, id: \.self) { column in
                if isStacked, column == .word || column == .replacement {
                    stackedLabel(column.title)
                        .transcriberTableRowPlace(labelPlace(of: column))
                }
                let place = rowPlace(of: column)
                cellView(column)
                    .frame(width: isStacked ? nil : layout.width(column), alignment: .leading)
                    .frame(maxWidth: place.fills ? .infinity : nil, alignment: .leading)
                    .transcriberTableRowPlace(place)
            }
        }
        .padding(.horizontal, rem(inset))
        .padding(.top, isStacked ? TranscriberTheme.spacing12 : 0)
        .padding(.bottom, isStacked ? TranscriberTheme.spacing4 : 0)
        .frame(maxWidth: .infinity, minHeight: isStacked ? nil : rem(TranscriberInlineTableMetrics.rowHeight),
               alignment: .leading)
    }

    private func labelPlace(of column: DictionarySortKey) -> TranscriberTableRowPlace {
        column == .word ? TranscriberTableRowPlace(line: 0)
            : TranscriberTableRowPlace(line: 2, above: TranscriberTheme.spacing8)
    }

    /// Stacked, each text field takes a whole line under its label, and Match and Tags share the last.
    private func rowPlace(of column: DictionarySortKey) -> TranscriberTableRowPlace {
        guard isStacked else { return TranscriberTableRowPlace() }
        switch column {
        case .word:
            return TranscriberTableRowPlace(line: 1, fills: true, above: TranscriberTheme.spacing4)
        case .replacement:
            return TranscriberTableRowPlace(line: 3, fills: true, above: TranscriberTheme.spacing4)
        case .threshold:
            return TranscriberTableRowPlace(line: 4, above: TranscriberTheme.spacing8)
        case .tags, .addedAt:
            return TranscriberTableRowPlace(line: 4, fills: true)
        }
    }

    private func stackedLabel(_ title: String) -> some View {
        Text(title)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .accessibilityHidden(true)
    }

    // The empty row keeps its fields' hairline and dark well at rest, so it reads as fields to type
    // into on the lit plate.
    private var wordField: some View {
        TranscriberInlineTextCell(placeholder: DictionaryReviewCopy.newWord, text: $draft.word, focus: focus, focusValue: cell(.word),
                             isRowHovered: true, isInvalid: isWordInvalid,
                             font: TranscriberTheme.font(size: TranscriberListMetrics.titleSize, weight: .medium),
                             accessibilityLabel: DictionaryPageCopy.Row.newWordHeardAs,
                             onSubmit: onSubmit, onTab: { onTab(cell(.word), $0) })
            .background(TranscriberTheme.backgroundBase, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
    }

    private var replacementField: some View {
        TranscriberInlineTextCell(placeholder: DictionaryPageCopy.Row.writeAs, text: $draft.replacement, focus: focus,
                             focusValue: cell(.replacement), isRowHovered: true,
                             accessibilityLabel: DictionaryPageCopy.Row.newWordWriteAs,
                             onSubmit: onSubmit, onTab: { onTab(cell(.replacement), $0) })
            .background(TranscriberTheme.backgroundBase, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
    }

    /// The new word's match, with the same panel as the words below it.
    private func matchButton(showsBand: Bool) -> some View {
        let spec = DictionaryTable.matchSpec(threshold: draft.threshold, showsMeter: false)
        return Button { isMatchPresented = true } label: {
            TranscriberButtonLabel(showsBand ? "\(spec.percent) \(spec.band)" : spec.percent, size: .compact,
                                   trailing: .caretDown)
        }
        .buttonStyle(.transcriber(.secondary, size: .compact))
        .fixedSize()
        .modifier(DictionaryMatchPanelHost(isPresented: $isMatchPresented, threshold: draft.threshold,
                                           onCommit: { draft.threshold = $0 }))
        .transcriberHelp(DictionaryListLogic.createRowMatchHelp)
        .accessibilityLabel(DictionaryPageCopy.Match.accessibilityLabel(spec.percent, spec.band))
    }

    @ViewBuilder
    private func cellView(_ column: DictionarySortKey) -> some View {
        switch column {
        case .word:
            wordField
        case .replacement:
            HStack(spacing: 0) {
                if !isStacked {
                    TranscriberIcon(.arrowRight, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .frame(width: DictionaryBrowserMetrics.arrowGutterWidth, alignment: .leading)
                        .accessibilityHidden(true)
                }
                replacementField
            }
        case .threshold:
            matchButton(showsBand: isStacked || DictionaryTable.fits(.band, columnWidth: layout.width(.threshold)))
        case .tags:
            DictionaryDraftTagsCell(tags: $draft.tags, allTags: allTags)
        case .addedAt:
            TranscriberBadge(text: DictionaryListLogic.newRowBadge)
                .padding(.horizontal, rem(TranscriberInlineTableMetrics.cellInset))
        }
    }
}

/// The new word's tags, held in the draft until the word is added.
private struct DictionaryDraftTagsCell: View {
    @Binding var tags: [String]
    let allTags: [String]
    @State private var isAdding = false
    @State private var anchor = TranscriberMenuAnchorModel()

    var body: some View {
        Group {
            if tags.isEmpty {
                Button {
                    isAdding = true
                } label: {
                    HStack(spacing: TranscriberTheme.spacing4) {
                        TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
                            .accessibilityHidden(true)
                        Text(DictionaryListLogic.addTagTitle)
                    }
                    .font(TranscriberTheme.captionMedium())
                    .padding(.horizontal, TranscriberTheme.spacing8)
                }
                .buttonStyle(.transcriber(.quiet, size: .compact))
                .fixedSize()
            } else {
                DictionaryTagsCell(tags: tags, showsAdd: true, onOpen: { isAdding = true },
                                   onRemove: { tag in tags.removeAll { $0 == tag } })
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .transcriberTagPicker(isPresented: $isAdding, anchor: anchor, tags: tags, allTags: allTags,
                         onAdd: { tag in
                             if !tags.contains(where: { $0.lowercased() == tag.lowercased() }) { tags.append(tag) }
                         },
                         onRemove: { tag in tags.removeAll { $0 == tag } })
    }
}

// MARK: - 13b. DUPLICATE LINE
/// Why a new or renamed word cannot be saved, under its row, with the way to the stored one.
private struct DictionaryDuplicateLine: View {
    let word: String
    let leadingInset: CGFloat
    let onOpen: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
            TranscriberIcon(.warning, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.destructiveText)
                .accessibilityHidden(true)
            Text(DictionaryListLogic.duplicateMessage(for: word))
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.destructiveText)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: onOpen) {
                TranscriberButtonLabel(DictionaryListLogic.openWordTitle, size: .compact)
            }
            .buttonStyle(.transcriber(.secondary, size: .compact))
            .fixedSize()
        }
        .padding(.leading, leadingInset + rem(TranscriberInlineTableMetrics.horizontalInset)
            + rem(TranscriberInlineTableMetrics.cellInset))
        .padding(.trailing, rem(TranscriberInlineTableMetrics.horizontalInset))
        .padding(.bottom, TranscriberTheme.spacing6)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - 14. MATCH PANEL
/// The value a match panel holds while it is open. It is saved once as the panel closes, or at once
/// on a preset, so a drag is one change to the dictionary instead of one per step.
@MainActor
@Observable
final class DictionaryMatchDraft {
    private(set) var value: Double
    var percentText: String

    init(_ value: Double) {
        let clamped = Self.clamp(value)
        self.value = clamped
        percentText = Self.percentString(for: clamped)
    }

    func set(_ value: Double) {
        self.value = Self.clamp(value)
        percentText = Self.percentString(for: self.value)
    }

    /// Reads a percent typed but not yet submitted. Text that is no number goes back to the value.
    @discardableResult
    func settle() -> Double {
        let typed = percentText
            .replacingOccurrences(of: "%", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        set(Double(typed).map { $0 / 100 } ?? value)
        return value
    }

    static func clamp(_ value: Double) -> Double {
        min(max(value, CustomWord.thresholdRange.lowerBound), CustomWord.thresholdRange.upperBound)
    }

    private static func percentString(for value: Double) -> String {
        "\(Int((value * 100).rounded()))"
    }
}

/// Opens the match panel on the app's floating panel surface under the view it is attached to.
private struct DictionaryMatchPanelHost: ViewModifier {
    @Binding var isPresented: Bool
    let threshold: Double
    let onCommit: (Double) -> Void
    @State private var anchor = TranscriberMenuAnchorModel()
    @State private var draft: DictionaryMatchDraft?

    func body(content: Content) -> some View {
        content
            .transcriberMenuAnchor(anchor)
            .onChange(of: isPresented, initial: true) { _, show in
                if show {
                    // A turn later the anchor has its frame, also for a row that was just scrolled in.
                    DispatchQueue.main.async { present() }
                } else if let draft {
                    self.draft = nil
                    onCommit(draft.settle())
                    TranscriberCustomPanelHost.shared.close(notify: false)
                }
            }
    }

    private func present() {
        guard isPresented, draft == nil else { return }
        let draft = DictionaryMatchDraft(threshold)
        self.draft = draft
        TranscriberCustomPanelHost.shared.present(width: DictionaryMatchPanel.width,
                                                  anchor: anchor.listAnchor(), parent: anchor.window,
                                                  onDismiss: {
            // Saved here as well, for a row that scrolled out of the list under its open panel.
            self.draft = nil
            onCommit(draft.settle())
            isPresented = false
        }) {
            DictionaryMatchPanel(draft: draft, onCommit: onCommit)
        }
    }
}

/// The match panel: the exact percent as a field, the slider and the three presets.
private struct DictionaryMatchPanel: View {
    /// In points at 100 percent. The panel surface applies the zoom.
    static let width: CGFloat = 288

    @Bindable var draft: DictionaryMatchDraft
    let onCommit: (Double) -> Void
    @FocusState private var percentFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            HStack {
                Text(DictionaryPageCopy.Match.thresholdTitle)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                Spacer()
                HStack(spacing: TranscriberTheme.spacing4) {
                    TextField("", text: $draft.percentText)
                        .textFieldStyle(.plain)
                        .focused($percentFocused)
                        .transcriberField(DictionaryPageCopy.Match.percentPlaceholder, value: draft.percentText, isFocused: percentFocused,
                                     font: .system(size: TranscriberTheme.textSize(DictionaryRowMetrics.percentTextSize), weight: .medium, design: .monospaced),
                                     accessibilityLabel: DictionaryPageCopy.Match.percentLabel, chrome: .bare)
                        .dictionaryFieldWell()
                        .frame(width: DictionaryRowMetrics.percentColumnWidth)
                        .onSubmit { onCommit(draft.settle()) }
                    Text(DictionaryPageCopy.Match.percentSign)
                        .font(TranscriberTheme.captionMedium())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                }
            }

            TranscriberSlider(
                value: Binding(
                    get: { draft.value },
                    set: { draft.set($0) }
                ),
                in: CustomWord.thresholdRange,
                marks: DictionaryThresholdPreset.allCases.map { TranscriberSliderMark(value: $0.value, title: $0.name) },
                label: DictionaryPageCopy.Match.sliderLabel,
                valueLabel: { "\(DictionaryListLogic.percentLabel($0)), \(DictionaryListLogic.bandChip(for: $0))" },
                step: 0.01,
                trackWidth: 200
            )

            HStack(spacing: TranscriberTheme.spacing6) {
                ForEach(DictionaryThresholdPreset.allCases.reversed()) { preset in
                    let isOn = DictionaryThresholdPreset.matches(draft.value) == preset
                    Button {
                        draft.set(preset.value)
                        onCommit(draft.value)
                    } label: {
                        TranscriberButtonLabel("\(preset.name) \(Int((preset.value * 100).rounded()))", size: .compact)
                    }
                    .buttonStyle(.transcriber(isOn ? .primary : .secondary, size: .compact))
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }

            Text(DictionaryPageCopy.Match.panelHelp)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textRow)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(TranscriberTheme.spacing16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - 17. FIELD WELL
extension View {
    /// The resting box of a text field in the Dictionary: the raised fill and the strong field
    /// edge, drawn the same whether the field is focused or not. Raycast marks focus with the
    /// caret alone, so a bare field gets this box instead of the boxed chrome's focus ring.
    func dictionaryFieldWell() -> some View {
        padding(.horizontal, TranscriberTheme.spacing8)
            .frame(minHeight: TranscriberTheme.controlHeight)
            .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            .overlay {
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                    .strokeBorder(TranscriberTheme.borderStrong, lineWidth: TranscriberTheme.hairline)
                    .allowsHitTesting(false)
            }
    }
}

// MARK: - 18. SELECT ALL MONITOR
/// Answers Command-A for the list before the Edit menu does. The shared key monitor leaves every
/// menu-owned key alone, so this one runs only on this screen and only where Select All could
/// not select any text: the handler decides from what holds the keyboard and whether the focused
/// one-line field is empty, and an unused press goes on to the menu unchanged.
struct DictionarySelectAllMonitor: NSViewRepresentable {
    var isActive: Bool
    var handler: (TranscriberKeyRouting.Focus, Bool) -> Bool

    func makeNSView(context: Context) -> MonitorView {
        let view = MonitorView()
        view.configuration = (isActive, handler)
        return view
    }

    func updateNSView(_ view: MonitorView, context: Context) {
        view.configuration = (isActive, handler)
    }

    static func dismantleNSView(_ view: MonitorView, coordinator: ()) {
        view.removeMonitor()
    }

    final class MonitorView: NSView {
        var configuration: (isActive: Bool, handler: (TranscriberKeyRouting.Focus, Bool) -> Bool)?
        private var monitor: Any?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            removeMonitor()
            guard window != nil else { return }
            monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                guard let self else { return event }
                return MainActor.assumeIsolated { self.handle(event) ? nil : event }
            }
        }

        func removeMonitor() {
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
        }

        @MainActor
        private func handle(_ event: NSEvent) -> Bool {
            guard let configuration, configuration.isActive,
                  let window, event.window === window, window.attachedSheet == nil,
                  let shortcut = TranscriberShortcut(keyCode: event.keyCode, characters: event.charactersIgnoringModifiers,
                                                flags: event.modifierFlags),
                  shortcut == DictionaryShortcuts.selectAll else { return false }
            let responder = window.firstResponder
            let fieldIsEmpty = (responder as? NSTextView)?.string.isEmpty ?? true
            return configuration.handler(TranscriberKeyRouting.focus(of: responder), fieldIsEmpty)
        }
    }
}

// MARK: - XCODE PREVIEW
#if DEBUG
#Preview("Dictionary", traits: .fixedLayout(width: 1225, height: 800)) {
    let library = SampleLibrary.preview { _ in
        DictionaryBrowserState.shared.query = DictionaryQuery()
        DictionaryBrowserState.shared.openState = .none
    }
    return DictionaryView(appState: library.controller.appState, controller: library.controller)
}
#endif

// MARK: - DICTIONARY VIEW METRICS
/// Unzoomed lengths for the dictionary page's row rhythm. The theme applies the
/// window zoom when it reads a length.
private enum DictionaryViewMetrics {
    static var rowSpacing: CGFloat { rem(TranscriberStep.space10) }
    static var rowHorizontalInset: CGFloat { rem(TranscriberStep.space10) }
}
