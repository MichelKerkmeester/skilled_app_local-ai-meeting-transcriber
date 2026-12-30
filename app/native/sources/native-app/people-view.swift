// ───────────────────────────────────────────────────────────────
// MODULE: People View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import SwiftUI
import TranscriberCore

// MARK: - 1b. EMPTY PEOPLE STATE
/// The pure decisions of the empty People page: when the collection is truly empty, the two
/// starting points that can produce a transcript, and the optional route to a meeting whose
/// speakers are still unnamed.
enum PeopleEmptyStateLogic {
    static let title = PeopleCopy.Empty.title
    static let detail = PeopleCopy.Empty.detail
    static let unnamedMeetingTitle = PeopleCopy.Empty.unnamedMeetingTitle
    static let commandHelp = PeopleCopy.Empty.commandHelp

    static func isPristine(people: Int, unnamed: Int, loaded: Bool) -> Bool {
        loaded && people == 0 && unnamed == 0
    }

    /// The first meeting whose transcript still holds a generic speaker label that no applied
    /// speaker name resolves, so the empty page only routes where names still need review.
    static func unnamedSpeakerMeeting(in meetings: [MeetingRecord],
                                      speakerNamesByMeeting: [Int64: [String: String]] = [:]) -> Int64? {
        meetings.first { meeting in
            let names = speakerNamesByMeeting[meeting.id] ?? [:]
            return SpeakerNameLayer.transcriptLabels(in: meeting.rawTranscript).contains { label in
                SpeakerNameLayer.isGenericSpeakerLabel(label)
                    && SpeakerNameLayer.displayName(for: label, names: names) == label
            }
        }?.id
    }

    static func emptyStateTitle(voiceMemoryEnabled: Bool) -> String {
        voiceMemoryEnabled ? title : PeopleCopy.Empty.voiceMemoryOffTitle
    }

    static func emptyStateDetail(voiceMemoryEnabled: Bool) -> String {
        voiceMemoryEnabled ? detail : PeopleCopy.Empty.voiceMemoryOffDetail
    }
}

/// Where the person panel stands beside the table. A chosen width in unzoomed points stands
/// above the fluid share inside its limits, and a pull stops where the table keeps its least
/// width, on the pattern every other page panel follows.
enum PeoplePanelLayout {
    /// The least and the most the panel takes when its edge is pulled, in unzoomed points.
    static let paneMinimumWidth: CGFloat = TranscriberBrowserMetrics.compactPreview
    static let paneMaximumWidth: CGFloat = 560

    /// The drawn width of the panel beside the table, a side panel's share of the page.
    static func paneWidth(page: CGFloat, factor: CGFloat, chosenWidth: CGFloat? = nil) -> CGFloat {
        let fluid = TranscriberFluidLength.sidePanel.points(width: page, factor: factor)
        guard let chosenWidth, factor > 0 else { return fluid }
        return TranscriberPanelWidthLogic.resolved(
            stored: chosenWidth, standard: fluid / factor,
            minimum: paneMinimumWidth, maximum: paneMaximumWidth) * factor
    }

    /// The width of the search row, in points as drawn: the whole page in every panel state,
    /// above the table and the panel alike.
    static func searchTableWidth(page: CGFloat) -> CGFloat {
        page
    }

    /// The most width a pull reaches in points as drawn, so the table beside it keeps its
    /// least width while the edge moves.
    static func pullMaximum(page: CGFloat, factor: CGFloat) -> CGFloat {
        let leastList = PersonPanelState.listMinimumWidth * factor
        return max(paneMinimumWidth * factor,
                   min(paneMaximumWidth * factor, max(page - leastList, paneMinimumWidth * factor)))
    }
}

// MARK: - 2. PEOPLE VIEW
/// Everyone with a stored voice as a table: the search bar and its scope on top, the voices nobody
/// named pinned above the people, a panel beside the table for the chosen person, and the action
/// bar. A click or Return opens the person, a double click renames, Space plays the voice, and
/// everything else is in the Command-K panel.
struct PeopleView: View {
    let appState: AppState
    let controller: TranscriberController
    /// The dashboard sidebar the Command-K panel offers to show or hide. Absent outside the
    /// dashboard, so a page drawn on its own lists no sidebar row.
    @Environment(DashboardSidebarPresentation.self) private var dashboardSidebar: DashboardSidebarPresentation?
    /// Shared with the dashboard, which draws the bottom edge of the list.
    let chrome: MeetingsListChrome
    @Environment(\.meetingsListOpenPanel) private var openPanelOnAppear
    @Environment(\.peopleInitialSelection) private var initialSelection
    @Environment(\.peopleInitialEdit) private var initialEdit
    @Environment(\.peopleInitialPanel) private var initialPanel
    @Environment(\.peopleInitialDetailsEdit) private var initialDetailsEdit
    @Environment(\.peopleInitialDetailsChangedWord) private var initialDetailsChangedWord
    @Environment(\.peopleInitialTimelinePeriod) private var initialTimelinePeriod
    @Environment(\.peopleInitialTimelineQuery) private var initialTimelineQuery
    @Environment(\.peopleInitialMonthPickerOpen) private var initialMonthPickerOpen
    @Environment(\.meetingsTodayNow) private var fixedNow
    @Environment(\.peopleInitialHover) private var initialHover
    @Environment(\.peopleInitialFocus) private var initialFocus
    @Environment(\.peopleRenderContent) private var renderContent
    @Environment(\.transcriberPresetSearch) private var presetSearch
    @State var model: PeopleViewModel
    @State private var presentationCatalog = SettingsPresentationCatalog()
    @State private var list = ActivityListModel()
    @State private var search = ""
    @State private var scope: PeopleScope = .everyone
    @State private var sort = PeopleSort.load()
    /// The column widths as a person pulled them, and the ones of a pull that still runs.
    @AppStorage("people.list.columnWidths") private var columnWidths = ""
    @State private var columnDraft: [PeopleSortKey: CGFloat]?
    @FocusState private var searchFocused: Bool
    /// The cell an Edit press opened, whose cursor goes to the end once it is there.
    @State private var endCursorCell: PeopleCell?
    /// Names the window the page stands in.
    @State private var windowModel = TranscriberMenuAnchorModel()
    @FocusState private var cellFocus: PeopleCell?
    /// True while the table is too narrow for its Email column, so an address edit has to be
    /// opened before its field, which only then exists, can take the keyboard.
    @State private var hidesEmailColumn = false
    /// The measured cells of the table, kept between the steps of a window resize.
    @State private var tableWidthMemory = PeopleTableWidthMemory()
    @State private var hoveredRow: String?
    /// Who the panel shows and on which tab.
    @State private var panel = PersonPanelState()
    /// The panel width a pull previews, in unzoomed points, until the release stores it.
    @State private var panelWidthPreview: CGFloat? = nil
    /// True while the panel edge holds the keyboard, so the arrow keys resize it.
    @State private var panelResizeFocused = false
    /// The Timeline jump, its search and the meetings of the span it loaded. Nil is no jump.
    @State private var timelinePeriod: PersonTimelinePeriod? = .thisMonth
    @State private var timelineQuery = ""
    @State private var timelinePickerOpen = false
    @State private var timelineRows: [PersonTimelineRow] = []
    @State private var timelineLoadedKey: String? = nil
    @State private var pageWidth: CGFloat = 0
    @State private var player = SpeakerSamplePlayer()
    @State private var sheets = PeopleSheetFlow()
    @State private var undoFailedBatchID: String?
    @State private var contactNameTarget: PersonWithVoice?
    @State private var forgetTarget: PersonWithVoice?
    @State private var sampleToDelete: PersonVoiceSample?
    @State private var mergeChoice: DuplicateMeetingPeople?
    @State private var confirmForgetAll = false
    @State private var detailsFocusField: PersonDetailsField?
    @State private var detailsFocusToken = 0
    /// The Details row to hand the keyboard back to, and whether a closed row holds it now.
    @State private var detailsReturnField: PersonDetailsField?
    @State private var detailsRowFocused = false
    /// The merge previews of the pair being confirmed, keyed by the person each merge keeps.
    @State private var mergePreviews: [String: PersonDetailsMergePreview] = [:]
    @State private var mergePreviewPairID: String?

    @MainActor
    init(appState: AppState, controller: TranscriberController, chrome: MeetingsListChrome? = nil) {
        self.appState = appState
        self.controller = controller
        self.chrome = chrome ?? MeetingsListChrome()
        _model = State(initialValue: PeopleViewModel(controller: controller))
    }

    private var drafts: PeopleDrafts { appState.peopleDrafts }

    /// The name or email being edited, from its first key until the store has it or Escape.
    /// It lives with the drafts so a refusal that lands after the page went away comes back.
    private var flow: PeopleEditFlow {
        get { drafts.inlineFlow }
        nonmutating set { drafts.inlineFlow = newValue }
    }

    /// The Details form of the panel person while it is open, and the words it opened from.
    private var detailsDraft: PersonDetailsDraft? {
        get { drafts.details }
        nonmutating set { drafts.details = newValue }
    }
    private var detailsInitialDraft: PersonDetailsDraft? {
        get { drafts.detailsInitial }
        nonmutating set { drafts.detailsInitial = newValue }
    }
    private var detailsDraftPersonID: String? {
        get { drafts.detailsPersonID }
        nonmutating set { drafts.detailsPersonID = newValue }
    }
    private var detailsDraftGeneration: ModelDownloadGenerationState {
        get { drafts.detailsGeneration }
        nonmutating set { drafts.detailsGeneration = newValue }
    }
    private var detailsSaving: Bool {
        get { drafts.detailsSaving }
        nonmutating set { drafts.detailsSaving = newValue }
    }

    /// Everything the keyboard, the panel, the table and the bar read from one render.
    private struct ListState {
        let sections: [PeopleListSection]
        let order: [String]
        let selection: String?
        let item: PeopleListItem?
        let root: [TranscriberActionSection]
    }

    private var listState: ListState {
        let filtered = PeopleListLogic.sections(people: model.people, unnamed: model.unnamedVoices, query: search, scope: scope)
        let sections = PeopleTable.sections(filtered, sort: sort)
        let order = PeopleListLogic.order(sections)
        let shown = panel.personID.map(PeopleListLogic.personItemID)
        let selection = PeopleListLogic.effectiveSelection(list.selection ?? shown, order: order)
        let item = PeopleListLogic.item(selection, in: sections)
        return ListState(sections: sections, order: order, selection: selection, item: item, root: actionSections(item))
    }

    /// The name holding the keyboard, or the one an edit was opened on before its field focused.
    private var activeCell: PeopleCell? { cellFocus ?? flow.edit?.cell }

    var body: some View {
        let state = listState
        return dialogs(focusBehaviors(listBehaviors(content(state), state: state)))
            .environment(\.transcriberSettingDefinitions, presentationCatalog.definitions(for: controller))
            .task {
                let fixed = fixedNow
                model.now = { fixed ?? Date() }
                if let renderContent {
                    model.show(renderContent)
                    await Task.yield()
                    list.scrollTarget = initialSelection
                    return
                }
                let destination = appState.peopleDestination
                appState.peopleDestination = nil
                model.linkedParticipant = destination?.person
                await model.reload()
                guard let destination, !Task.isCancelled,
                      let person = model.people.first(where: { $0.personID == destination.person.personID }) else { return }
                await Task.yield()
                let itemID = PeopleListLogic.personItemID(person.personID)
                guard movePanel(to: person.personID, selection: itemID) else { return }
                list.selection = itemID
                list.scrollTarget = list.selection
                searchFocused = false
                cellFocus = PeopleCell(row: person.personID, column: .name)
                panel.open(person.personID)
                if destination.rename { beginRename(person) }
            }
            .task { if renderContent == nil { await model.followNameChanges() } }
            .task(id: panel.personID ?? state.selection) { await follow(state.item) }
            .task(id: panel.personID) { await model.loadPanel(personID: panel.personID) }
            .task(id: timelineKey) { await loadTimelineSpan() }
            .onChange(of: appState.meetingRows) { _, _ in reloadAfterChange() }
            .onChange(of: model.people) { _, _ in
                Task {
                    await model.loadCalibration(margin: appState.config.speakerMatchMargin)
                    await model.loadPanel(personID: panel.personID)
                }
            }
            .onChange(of: list.selection) { _, selection in followPanel(selection) }
            .onChange(of: panel.personID) { old, id in
                if detailsDraftPersonID != id { cancelDetails() }
                if drafts.note?.personID != id { drafts.dropNote() }
                // A first opening keeps the search it opened with, so only a move between
                // people clears it.
                if old != nil {
                    timelineQuery = ""
                    timelinePickerOpen = false
                }
                timelineRows = []
                timelineLoadedKey = nil
            }
            .onChange(of: model.panel) { _, loaded in
                if initialDetailsEdit, detailsDraft == nil,
                   let loaded, loaded.personID == panel.personID {
                    beginDetailsEdit(nil)
                }
            }
            .onChange(of: sort) { _, sort in
                sort.save()
                AccessibilityNotification.Announcement(sort.announcement).post()
            }
            .onChange(of: model.errorMessage) { _, message in
                if let message { AccessibilityNotification.Announcement(message).post() }
            }
            .sheet(item: $sheets.presented, onDismiss: {
                Task { await model.reload() }
                sheets.didDismiss()
            }) { sheet in
                switch sheet {
                case .settings: settingsSheet
                case .review: reviewSheet
                }
            }
    }

    /// The collection is truly empty when nothing has loaded a person or an unnamed voice.
    private var isEmptyCollection: Bool {
        PeopleEmptyStateLogic.isPristine(people: model.people.count, unnamed: model.unnamedVoices.count,
                                         loaded: model.hasLoaded)
    }

    /// The key of the Timeline span now loaded: the person, the jump and the tab together.
    private var timelineKey: String {
        let period: String
        switch timelinePeriod {
        case .thisMonth: period = "this"
        case .lastMonth: period = "last"
        case .lastYear: period = "year"
        case .month(let year, let month): period = "\(year)-\(month)"
        case nil: period = "all"
        }
        return "\(panel.personID ?? "")|\(period)|\(panel.tab == .timeline)|\(model.hasLoaded)"
    }

    private func content(_ state: ListState) -> some View {
        let person = panelPerson
        let factor = TranscriberTheme.zoom.factor
        let chosen = panelWidthPreview
            ?? TranscriberPanelWidthStore.live.storedWidth(panel: TranscriberPanelWidthID.peoplePanel)
        // The widths of this pass come from the measure of this pass, so the search row and
        // the table share one width in every panel state instead of settling a pass behind
        // the panel opening or the window moving.
        return GeometryReader { proxy in
            let measuredWidth = proxy.size.width
            let width = PeoplePanelLayout.paneWidth(page: measuredWidth, factor: factor, chosenWidth: chosen)
            let covers = person != nil
                && PersonPanelState.coversPage(pageWidth: measuredWidth, panelWidth: width, scale: TranscriberTheme.zoom.factor)
            // The search row spans the whole page over the table and the panel, from the
            // table's left text edge to the same inset at the right, where the page bar ends.
            let searchWidth = PeoplePanelLayout.searchTableWidth(page: measuredWidth)
            let searchInset = rem(TranscriberInlineTableMetrics.pageLeading)
            TranscriberListScreen(search: {
                // Nothing is filtered or sorted before a first person exists, and the page is
                // already named by its bar.
                if !isEmptyCollection {
                    searchRow(inset: searchInset)
                        .frame(width: searchWidth, alignment: .leading)
                        .interfaceFact("region", element: "people.searchRow",
                                       semantic: "peopleSearchRow",
                                       container: "people.pageContent")
                }
            }, content: {
                HStack(spacing: 0) {
                    tableColumn(state, panelOpen: person != nil && !covers)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .accessibilityHidden(covers)
                        .interfaceFact("region", element: "people.table",
                                       semantic: "peopleTable",
                                       container: "people.pageContent")
                    if let person, !covers { personPanel(person, width: width) }
                }
            })
            .overlay {
                if let person, covers { personPanel(person, width: measuredWidth) }
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { pageWidth = $0 }
        .transcriberMenuAnchor(windowModel)
        // A long list puts the end of the page out of sight, so an error stays pinned in view.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let message = pinnedErrorMessage {
                TranscriberNotice(style: .failure, message: message)
                    .padding(.horizontal, TranscriberTheme.spacing16)
                    .padding(.vertical, TranscriberTheme.spacing8)
                    .background(TranscriberTheme.backgroundBase)
            }
        }
    }

    // MARK: - 2b. PANEL

    private var panelPerson: PersonWithVoice? {
        guard let id = panel.personID else { return nil }
        return model.people.first { $0.personID == id }
    }

    /// True while the Details form of the person in the panel stands open.
    private var isDetailsEditing: Bool {
        detailsDraft != nil && panel.personID != nil && detailsDraftPersonID == panel.personID
    }

    /// True when a word differs from the stored words, no reason blocks the save and no save
    /// is in flight, so the panel Save stands ready.
    private var detailsSaveReady: Bool {
        guard isDetailsEditing, let draft = detailsDraft, let initial = detailsInitialDraft else { return false }
        return !draft.hasSameWords(as: initial) && draft.errors.isEmpty && !detailsSaving
    }

    private func personPanel(_ person: PersonWithVoice, width: CGFloat? = nil) -> some View {
        let data = model.panel?.personID == person.personID ? model.panel : nil
        let loaded = model.selectedPersonID == person.personID && model.hasLoadedSamples
        return PersonPanelView(
            person: person,
            data: data,
            failed: model.panelFailed,
            tab: $panel.tab,
            samples: loaded ? model.samples : [],
            samplesLoaded: loaded,
            playingSampleID: player.playingSampleID,
            now: fixedNow ?? Date(),
            width: width,
            detailsEditing: isDetailsEditing,
            detailsEditMode: drafts.detailsMode,
            detailsSaveReady: detailsSaveReady,
            detailsDraft: detailsDraft,
            detailsFocusField: detailsFocusField,
            detailsFocusToken: detailsFocusToken,
            detailsReturnField: detailsReturnField,
            onSubmitDetailsRow: { submitDetailsRow() },
            onDetailsRowFocus: { detailsRowFocused = $0 },
            detailsPendingRemovalID: drafts.detailsPendingRemovalID,
            detailsPictureHoveredCustomIndex: drafts.detailsPictureHoveredCustomIndex,
            detailsPictureRemovedCustom: drafts.detailsPictureRemovedCustom,
            detailsPictureRemovedIndex: drafts.detailsPictureRemovedIndex,
            detailsPictureAsk: drafts.detailsPictureAsk,
            onRemoveDetailsCustom: { index in beginDetailsRemoval(index) },
            noteDraft: drafts.note?.personID == person.personID ? drafts.note : nil,
            leavePrompt: drafts.pending.map { PeopleCopy.Leave.prompt(destination: destinationName($0)) },
            onKeepEditing: { drafts.pending = nil },
            onDiscardChanges: { discardAndLeave() },
            onBeginDetailsEdit: { beginDetailsEdit($0) },
            onAddDetailsField: { beginDetailsAddField(in: $0) },
            onDetailsDraftChange: { detailsDraft = $0 },
            onSaveDetails: { saveDetails() },
            onCancelDetails: { cancelDetailsRow() },
            onNoteChange: { note in if let note { drafts.note = note } else { drafts.dropNote() } },
            onSaveNote: { saveNote() },
            onClose: { closePanel() },
            onEdit: { beginRename(person) },
            onRetry: { Task { await model.loadPanel(personID: person.personID) } },
            onTick: { tick($0) },
            onOpenMeeting: { controller.showMeetingDocument(id: $0) },
            onLoadMore: { Task { await model.loadMoreTimeline() } },
            onPlay: { play($0, personID: person.personID) },
            onDelete: { sampleToDelete = $0 },
            onForget: { forgetTarget = person },
            timelinePeriod: $timelinePeriod,
            timelineQuery: $timelineQuery,
            timelinePickerOpen: $timelinePickerOpen,
            timelineRows: timelineLoadedKey == timelineKey ? timelineRows : nil,
            timelineLoaded: timelineLoadedKey == timelineKey)
            .environment(\.transcriberPageWidth, pageWidth)
            .overlay(alignment: .leading) {
                if let width, width < pageWidth - 1 {
                    peoplePanelDivider
                }
            }
    }

    /// The panel's leading edge. A pull previews the panel and the table beside it, and the
    /// release stores the width in unzoomed points under the people panel key.
    private var peoplePanelDivider: some View {
        let store = TranscriberPanelWidthStore.live
        let factor = TranscriberTheme.zoom.factor
        let chosen = panelWidthPreview
            ?? store.storedWidth(panel: TranscriberPanelWidthID.peoplePanel)
        return TranscriberPanelWidthDivider(
            value: PeoplePanelLayout.paneWidth(page: pageWidth, factor: factor, chosenWidth: chosen),
            minimum: rem(PeoplePanelLayout.paneMinimumWidth),
            maximum: PeoplePanelLayout.pullMaximum(page: pageWidth, factor: factor),
            standard: PeoplePanelLayout.paneWidth(page: pageWidth, factor: factor),
            side: .trailing,
            label: PeopleCopy.Panel.panelWidth,
            onPreview: { drawn in
                panelWidthPreview = drawn.map { factor > 0 ? $0 / factor : $0 }
            },
            onCommit: { drawn in
                if factor > 0 { store.setWidth(drawn / factor, panel: TranscriberPanelWidthID.peoplePanel) }
                panelWidthPreview = nil
            },
            onReset: {
                store.clear(panel: TranscriberPanelWidthID.peoplePanel)
                panelWidthPreview = nil
            },
            onFocusChange: { focused in panelResizeFocused = focused })
            .offset(x: -rem(TranscriberPaneDividerMetrics.verticalEdgeWidth) / 2)
    }

    /// Loads the meetings of the Timeline jump standing now, in one store read of its span.
    /// A result that lands after the person or the jump moved is dropped.
    private func loadTimelineSpan() async {
        guard panel.tab == .timeline, let personID = panel.personID, let period = timelinePeriod,
              timelineLoadedKey != timelineKey else { return }
        let key = timelineKey
        let span = period.range(now: fixedNow ?? Date())
        let rows = await model.loadTimelineRange(personID: personID, from: span.from, until: span.until)
        guard key == timelineKey, panel.personID == personID, let rows else { return }
        timelineRows = rows
        timelineLoadedKey = key
    }

    private func closePanel() {
        guard movePanel(to: nil, selection: nil) else { return }
        panel.close()
        if cellFocus == nil { searchFocused = true }
    }

    /// Return on a person row, and Open or Close card.
    private func togglePanel(_ personID: String) {
        if panel.personID == personID {
            closePanel()
        } else if movePanel(to: personID, selection: PeopleListLogic.personItemID(personID)) {
            panel.open(personID)
        }
    }

    /// True when the panel may show `personID`, or close. Changed words of the person in the
    /// panel hold it there, and the page asks first.
    private func movePanel(to personID: String?, selection: String?) -> Bool {
        guard panelPerson != nil, drafts.holdsBack(personID) else { return true }
        drafts.pending = PeopleLeaveTarget(personID: personID, selection: selection)
        AccessibilityNotification.Announcement(PeopleCopy.Leave.title).post()
        return false
    }

    private func destinationName(_ target: PeopleLeaveTarget) -> String? {
        guard let id = target.personID else { return nil }
        return model.people.first { $0.personID == id }?.displayName
    }

    private func discardAndLeave() {
        guard let target = drafts.pending else { return }
        drafts.discardAll()
        if let selection = target.selection { list.selection = selection }
        if let id = target.personID { panel.open(id) } else { closePanel() }
    }

    /// Words kept from an earlier visit bring their person back into the panel.
    private func restoreDrafts() {
        if let id = drafts.changedPersonID {
            panel.open(id)
            panel.tab = drafts.isDetailsChanged ? .details : .card
            list.selection = PeopleListLogic.personItemID(id)
        } else if let open = drafts.inlineFlow.edit {
            list.selection = PeopleListLogic.personItemID(open.cell.row)
            if drafts.inlineFlow.refusal != nil, initialEdit == nil {
                DispatchQueue.main.async { cellFocus = open.cell }
            }
        }
    }

    /// An open panel goes with the selection, and closes on a voice nobody named. The id comes
    /// from the item name alone, so a selection made before the first read lands keeps its panel.
    private func followPanel(_ selection: String?) {
        guard let selection, panel.isOpen else { return }
        let personID = selection.hasPrefix("person:") ? String(selection.dropFirst("person:".count)) : nil
        guard movePanel(to: personID, selection: selection) else {
            // The chosen row stays with the person the panel still shows.
            list.selection = drafts.changedPersonID.map(PeopleListLogic.personItemID)
            return
        }
        panel.follow(personID: personID)
    }

    /// A meeting changed, so the counts and the panel read again.
    private func reloadAfterChange() {
        guard renderContent == nil, model.hasLoaded else { return }
        Task {
            await model.reload()
            await model.loadPanel(personID: panel.personID)
        }
    }

    private func tick(_ task: PersonTask) {
        if !PersonPanelLogic.write(task, controller: controller) {
            list.showToast(PeopleCopy.List.taskCouldNotBeTicked)
        }
        Task { await model.loadPanel(personID: panel.personID) }
    }

    /// Command-J and the bar's Ask: about the person in the panel, else about every meeting.
    private func ask() {
        list.panel.close()
        if let person = panelPerson { ask(about: person) } else { controller.showMeetingChatWindow() }
    }

    private func ask(about person: PersonWithVoice) {
        list.panel.close()
        Task {
            guard let ids = await model.meetingIDs(personID: person.personID), !ids.isEmpty else {
                list.showToast(PeopleCopy.List.noMeetingsToAskAbout)
                return
            }
            controller.showMeetingChat(limitedTo: ids)
        }
    }

    private func listBehaviors(_ view: some View, state: ListState) -> some View {
        let bareKeys = PeopleTable.takesBareKeys(query: search, cellFocused: cellFocus != nil)
        return view
            .overlay(alignment: .bottomTrailing) {
                if list.panel.isOpen {
                    TranscriberActionPanelOverlay(
                        pageTitle: list.panel.pageTitle,
                        sections: list.panel.visibleSections(root: state.root),
                        selectedID: list.panel.selectedID(root: state.root),
                        query: Binding(get: { list.panel.query }, set: { list.panel.query = $0 }),
                        onQueryChanged: { list.panel.selection = nil },
                        onRun: { runPanelAction($0) },
                        onDismiss: { list.panel.close() },
                        onBack: { list.panel.back() },
                        listedSections: list.panel.currentSections(root: state.root)
                    )
                }
            }
            .transcriberKeyMonitor(isActive: sheets.presented == nil, editorShortcuts: [PeopleShortcuts.ask, TranscriberEditSession.saveShortcut, PeopleShortcuts.detailsSave],
                              fieldTakesSpace: bareKeys) { command, focus in
                if panelResizeFocused, command == .shortcut(.leftArrow) || command == .shortcut(.rightArrow) {
                    return false
                }
                if case .shortcut(let shortcut) = command, shortcut == PeopleShortcuts.ask { ask(); return true }
                if case .shortcut(let shortcut) = command, shortcut == PeopleShortcuts.detailsSave, isDetailsEditing {
                    saveDetails()
                    return true
                }
                // Return on a sample row plays it and leaves the page open, as a click does.
                if case .activate = command, list.panel.isOpen {
                    let current = list.panel.selectedID(root: state.root)
                    let rows = TranscriberActionPanelLogic.flattened(list.panel.visibleSections(root: state.root))
                    if let row = rows.first(where: { $0.id == current }), row.id.hasPrefix(PeopleListLogic.sampleRowPrefix) {
                        runPanelAction(row)
                        return true
                    }
                }
                if case .shortcut(let shortcut) = command, shortcut == TranscriberEditSession.saveShortcut {
                    if isDetailsEditing {
                        saveDetails()
                        return true
                    }
                    guard activeCell != nil else { return false }
                    commitCell()
                    return true
                }
                // Return in a Details input belongs to that input, and Return or Space on a
                // Details row opens it, not the person chosen in the table.
                if panel.tab == .details, !list.panel.isOpen, !TranscriberMenuPanelHost.shared.isOpen {
                    if case .activate = command {
                        if detailsRowFocused || (isDetailsEditing && focus == .singleLineField && !searchFocused) {
                            return false
                        }
                    }
                    if case .shortcut(let shortcut) = command, detailsRowFocused, shortcut.key == .character(" ") {
                        return false
                    }
                }
                if !list.panel.isOpen && !chrome.chatPanelOpen && !TranscriberContextMenuCoordinator.isAnyOpen {
                    // The question takes Escape and Return as Keep editing.
                    if drafts.pending != nil, cellFocus == nil {
                        switch command {
                        case .escape, .activate:
                            drafts.pending = nil
                            return true
                        default: break
                        }
                    }
                    // Escape in the Details form cancels it, unless a menu over the form takes
                    // the key first and closes itself.
                    if case .escape = command, isDetailsEditing {
                        guard !TranscriberMenuPanelHost.shared.isOpen,
                              !TranscriberDatePanelHost.shared.isOpen else { return false }
                        cancelDetailsRow()
                        return true
                    }
                    // Escape closes the month picker of the Timeline before it closes the panel.
                    if case .escape = command, cellFocus == nil, timelinePickerOpen, panel.tab == .timeline {
                        timelinePickerOpen = false
                        return true
                    }
                    // A refused value stays open after the keyboard left it, and Escape still drops it.
                    if case .escape = command, cellFocus == nil, flow.edit != nil {
                        cancelCell()
                        return true
                    }
                    let outcome = PeopleTable.outcome(for: command, cellFocused: cellFocus != nil,
                                                      selected: Self.selectedRow(state.item), hasQuery: !search.isEmpty,
                                                      hasRows: !state.order.isEmpty, panelOpen: panel.isOpen)
                    switch outcome {
                    case .commitCell: commitCell(); return true
                    case .escapeCell: escapeCell(); return true
                    case .play: play(state.item); return true
                    case .closeCard: closePanel(); return true
                    case .ignore where cellFocus != nil: return false
                    default: break
                    }
                }
                return list.handle(command, focus: focus, order: state.order, root: state.root, chrome: chrome, query: $search, restsUnmarked: true) { _ in
                    runPrimary(state.item) }
            }
            .onChange(of: player.playingSampleID) { _, _ in redrawSamplePage(root: state.root) }
            .onChange(of: state.order) { previous, current in
                // A person who left the list takes the panel with them.
                if let id = panel.personID, model.hasLoaded, !model.people.contains(where: { $0.personID == id }) {
                    // Nothing can be saved for a person who is gone, so their words are
                    // dropped and the page says so.
                    if drafts.changedPersonID == id {
                        list.showToast(PeopleCopy.Leave.discarded(PeopleCopy.List.defaultPersonName))
                        drafts.discardAll()
                    }
                    panel.close()
                }
                // A refresh keeps the chosen row and never chooses one.
                list.selection = list.selection.flatMap {
                    TranscriberListSelection.reconciled($0, previousOrder: previous, newOrder: current)
                }
            }
            .onChange(of: barContent(state), initial: true) { _, content in
                chrome.bar = content
            }
            .onChange(of: chrome.primaryRequest) { _, _ in
                if isDetailsEditing {
                    saveDetails()
                } else if activeCell != nil {
                    commitCell()
                } else if isEmptyCollection {
                    if canStartMeeting { startMeeting() }
                } else {
                    runPrimary(state.item)
                }
            }
            .onChange(of: chrome.askRequest) { _, _ in ask() }
            .onChange(of: chrome.cancelRequest) { _, _ in
                if isDetailsEditing { cancelDetails() } else { cancelCell() }
            }
            .onChange(of: chrome.showErrorRequest) { _, _ in
                if isDetailsEditing, let draft = detailsDraft, let field = draft.firstErrorField {
                    detailsFocusField = field
                    detailsFocusToken += 1
                } else if let refusal = flow.refusal { cellFocus = refusal.edit.cell }
            }
            .onChange(of: chrome.actionsRequest) { _, _ in list.togglePanel(chrome: chrome) }
            .onChange(of: cellFocus) { previous, current in
                focusMoved(from: previous, to: current)
                if let current, current == endCursorCell {
                    endCursorCell = nil
                    transcriberMoveCursorToEnd(in: windowModel.window)
                }
            }
    }

    private func focusBehaviors(_ view: some View) -> some View {
        view
            .onChange(of: list.panel.isOpen) { _, open in
                if !open && cellFocus == nil { searchFocused = true }
            }
            .onChange(of: chrome.chatPanelOpen) { _, open in
                if !open && !list.panel.isOpen && cellFocus == nil { searchFocused = true }
            }
            .onChange(of: search) { _, _ in list.selection = nil }
            .onChange(of: scope) { _, _ in list.selection = nil }
            .onAppear {
                searchFocused = true
                if let presetSearch { search = presetSearch }
                if let initialSelection { list.selection = initialSelection }
                applyInitialState()
                restoreDrafts()
                switch openPanelOnAppear {
                case .actions: list.togglePanel(chrome: chrome)
                case .chat: chrome.toggleChatPanel()
                case .none: break
                }
            }
            .onDisappear {
                // A reference picture's edit is a drawing and never reaches the store.
                if initialEdit == nil {
                    submitEdit()
                } else {
                    drafts.inlineFlow = PeopleEditFlow()
                }
                drafts.dropUnchanged()
                chrome.chatPanelOpen = false
                list.panel.close()
                player.stop()
            }
    }

    /// The panel and the edit a screenshot of the page opens with, so the reference renders show
    /// both without a key press. The app itself opens with neither.
    private func applyInitialState() {
        hoveredRow = initialHover
        if let initialTimelinePeriod { timelinePeriod = initialTimelinePeriod }
        if let initialTimelineQuery { timelineQuery = initialTimelineQuery }
        if initialMonthPickerOpen { timelinePickerOpen = true }
        if let initialPanel, let initialSelection,
           let id = initialSelection.split(separator: ":", maxSplits: 1).last.map(String.init) {
            panel.open(id)
            panel.tab = initialPanel
        }
        if let initialEdit {
            flow = .rendered(TranscriberInlineEdit(cell: PeopleCell(row: initialEdit.personID, column: initialEdit.column),
                                                   original: initialEdit.original, text: initialEdit.text),
                             error: initialEdit.error)
        }
    }

    /// The Actions panel follows the table: a person's samples, meetings and merge candidates load
    /// when the person is selected.
    private func follow(_ item: PeopleListItem?) async {
        let selected: String? = if case .person(let person) = item { person.personID } else { nil }
        let personID = panel.personID ?? selected
        guard personID != model.selectedPersonID else { return }
        await model.select(personID: personID)
    }

    static func selectedRow(_ item: PeopleListItem?) -> PeopleTable.SelectedRow {
        switch item {
        case .person: return .person
        case .voice: return .voice
        case nil: return .none
        }
    }

    // MARK: - 3. TABLE

    private var scopeSections: [TranscriberActionSection] {
        [TranscriberActionSection(id: "people-scope", actions: PeopleScope.allCases.map { option in
            TranscriberAction(id: "people-scope-\(option.rawValue)", title: option.label, symbol: "person.2",
                         mark: scope == option ? .on : .off) { scope = option }
        }, kind: .radio)]
    }

    private func searchRow(inset: CGFloat) -> some View {
        TranscriberPageBar(inset: inset, search: {
            TranscriberSearchField(PeopleCopy.List.searchPlaceholder, text: $search, isFocused: $searchFocused,
                                   accessibilityLabel: PeopleCopy.List.searchLabel,
                                   accessibilityIdentifier: "people.search",
                                   chrome: .search, shortPlaceholder: PeopleCopy.List.searchShort)
                .transcriberPictureState(initialFocus == nil ? nil : .focused)
        }, controls: {
            TranscriberMenuTrigger(itemID: "people.scope", title: PeopleCopy.List.scopeTitle,
                              sections: scopeSections, keepsSectionTitles: true,
                              help: PeopleCopy.List.scopeHelp, variant: .list) {
                TranscriberScopeChipLabel(title: scope.label)
                    .transcriberScopeChip()
            }
        })
        // The bar has one inset for both sides, so the right side reaches out to the page's edge.
        .padding(.trailing, rem(TranscriberInlineTableMetrics.pageTrailing) - inset)
    }

    @ViewBuilder
    private func tableColumn(_ state: ListState, panelOpen: Bool) -> some View {
        // A read that failed has no people to show, so the page says so and offers the read again
        // instead of an empty state that would read as a real answer.
        if !model.hasLoaded && model.loadFailed {
            TranscriberEmptyState(symbol: "exclamationmark.triangle", title: PeopleCopy.List.loadFailedTitle,
                                  detail: PeopleCopy.List.loadFailedDetail) {
                Button { Task { await model.reload() } } label: { TranscriberButtonLabel(PeopleCopy.tryAgain) }
                    .buttonStyle(.transcriber(.secondary))
            }
            .padding(.horizontal, TranscriberTheme.spacing24)
            .transcriberEmptyPlacement()
        } else if !model.hasLoaded {
            PeopleLoadingRows(label: PeopleCopy.List.loading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        } else if isEmptyCollection {
            emptyVoices
                .transcriberEmptyPlacement(centre: PeopleViewMetrics.emptyCentre)
        } else if state.sections.isEmpty {
            nothingFound
                .transcriberEmptyPlacement()
        } else {
            table(state, panelOpen: panelOpen)
        }
    }

    /// What the contact bars mean, pinned under the table while the bars show.
    private var footnote: some View {
        Text(PeopleTable.contactFootnote(total: model.recentTotal))
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textRow)
            .transcriberCut(PeopleTable.contactFootnote(total: model.recentTotal), lines: 2)
            .padding(.leading, rem(TranscriberInlineTableMetrics.pageLeading))
            .padding(.trailing, rem(TranscriberInlineTableMetrics.pageTrailing))
            .frame(maxWidth: .infinity, minHeight: rem(TranscriberRowHeight.sidebar.height), alignment: .leading)
            .padding(.bottom, TranscriberTheme.spacing20)
    }

    /// A search or a scope that leaves no row, with the one button that brings everyone back.
    private var nothingFound: some View {
        let copy = PeopleListLogic.nothingFound(query: search, scope: scope)
        return TranscriberEmptyState(symbol: "magnifyingglass", title: copy.title, detail: copy.detail) {
            Button {
                search = ""
                scope = .everyone
                searchFocused = true
            } label: { TranscriberButtonLabel(copy.action) }
                .buttonStyle(.transcriber(.secondary))
        }
        .padding(.horizontal, TranscriberTheme.spacing24)
    }

    private func table(_ state: ListState, panelOpen: Bool) -> some View {
        GeometryReader { proxy in
            let rows = state.sections.flatMap(\.items)
            let editingEmail: (personID: String, text: String)? = flow.edit.flatMap { edit in
                guard edit.cell.column == .email else { return nil }
                return (edit.cell.row, edit.text)
            }
            // The columns stand between the page insets, inside the outer padding and the row
            // chrome inset, so the headings, the rows and their lines share both edges.
            let leading = rem(TranscriberInlineTableMetrics.pageLeading)
            let trailing = rem(TranscriberInlineTableMetrics.pageTrailing)
            let rowInset = rem(TranscriberInlineTableMetrics.horizontalInset)
            let outer = EdgeInsets(top: 0, leading: leading - rowInset, bottom: 0, trailing: trailing - rowInset)
            let tableWidth = max(proxy.size.width - leading - trailing, 0)
            let layout = tableWidthMemory.layout(
                for: rows,
                tableWidth: tableWidth,
                scale: TranscriberTheme.zoom.factor,
                editingEmail: editingEmail,
                panelOpen: panelOpen,
                hidesContact: model.recentTotal == 0)
                .applying(columnDraft ?? TranscriberColumnWidths.read(columnWidths), least: PeopleTable.leastWidths)
            let unnamedCount = state.sections.first { $0.id == "unnamed" }?.items.count ?? 0
            let showsGroupHint = PeopleTable.groupHintFits(
                note: PeopleCopy.List.needsNameNote, title: PeopleCopy.List.needsNameTitle,
                count: unnamedCount, width: proxy.size.width)
            VStack(spacing: 0) {
                // The headings stand above the scroll view, so they never leave and no row shows
                // through them or stops behind them.
                TranscriberTableHeader(layout: layout, spacing: TranscriberTheme.spacing16,
                                  hairlineInset: rem(TranscriberInlineTableMetrics.horizontalInset),
                                  leastWidths: PeopleTable.leastWidths,
                                  onResize: { widths, ended in
                                      columnDraft = ended ? nil : widths
                                      if ended { columnWidths = TranscriberColumnWidths.write(widths) }
                                  },
                                  activeKey: sort.key, ascending: sort.ascending) { key in
                    guard let column = PeopleTable.columns.first(where: { $0.key == key }) else { return }
                    let next = TranscriberInlineTableLayout.headerClick(column, activeKey: sort.key, ascending: sort.ascending)
                    sort = PeopleSort(key: next.key, ascending: next.ascending)
                }
                .padding(outer)
                .padding(.top, TranscriberTheme.spacing4)
                .transcriberPinnedPageColumn(maxWidth: .infinity, gutter: 0)
                // The words under the list start where the columns do.
                tableRows(state, layout: layout, showsGroupHint: showsGroupHint,
                          cueInset: leading, outer: outer)
                if PeopleTable.showsBarFootnote(layout) {
                    footnote
                }
            }
            .onChange(of: layout.shows(.email), initial: true) { _, shows in hidesEmailColumn = !shows }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func tableRows(_ state: ListState, layout: TranscriberTableColumnLayout<PeopleSortKey>,
                           showsGroupHint: Bool, cueInset: CGFloat, outer: EdgeInsets) -> some View {
        let chosen = ActivityListLogic.chosenRow(list.selection, order: state.order, query: search)
        return ScrollViewReader { scroller in
            SidebarFadingScroll(surface: TranscriberTheme.backgroundBase, cue: .words(leadingInset: cueInset),
                                keepsSystemScroller: true, bottomInset: TranscriberTheme.spacing12) {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(state.sections) { section in
                        TranscriberTableGroupHeader(title: PeopleTable.groupTitle(section), count: section.items.count,
                                               note: section.id == "unnamed" && showsGroupHint
                                                ? PeopleCopy.List.needsNameNote : nil,
                                               style: .plain)
                            .modifier(SidebarWholeRow())
                        ForEach(section.items) { item in
                            tableRow(item, selected: chosen == item.id || isShown(item), layout: layout)
                                .transcriberListPosition(item.id, in: state.order)
                                .modifier(SidebarWholeRow(keepsDrawn: activeCell.map {
                                    PeopleListLogic.personItemID($0.row) == item.id
                                } ?? false))
                                .id(item.id)
                        }
                        if section.id == "unnamed" && model.unnamedTruncated {
                            Text(PeopleCopy.List.unnamedLimit(PeopleViewModel.unnamedVoiceLimit))
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textRow)
                                .padding(.horizontal, TranscriberTheme.spacing16)
                                .padding(.vertical, TranscriberTheme.spacing8)
                                .modifier(SidebarWholeRow())
                        }
                    }
                }
                .padding(outer)
                .padding(.bottom, TranscriberTheme.spacing12)
            }
            .contentMargins(.horizontal, 0, for: .scrollContent)
            .onChange(of: list.scrollTarget) { _, target in
                guard let target else { return }
                scroller.scrollTo(target)
            }
        }
    }

    @ViewBuilder
    private func tableRow(_ item: PeopleListItem, selected: Bool, layout: TranscriberTableColumnLayout<PeopleSortKey>) -> some View {
        let actions = itemActions(item)
        let title: String = switch item {
        case .person(let person): person.displayName
        case .voice(let voice): voice.speakerLabel
        }
        Group {
            switch item {
            case .person(let person):
                PeopleTableRow(
                    person: person,
                    layout: layout,
                    isSelected: selected,
                    isHovered: hoveredRow == item.id,
                    isPlaying: isPlaying(item),
                    recentTotal: model.recentTotal,
                    now: fixedNow ?? Date(),
                    focus: $cellFocus,
                    isEditing: flow.edit?.cell == PeopleCell(row: person.personID, column: .name),
                    name: cellText(of: person, column: .name),
                    nameError: flow.message(for: PeopleCell(row: person.personID, column: .name)),
                    isEditingEmail: flow.edit?.cell == PeopleCell(row: person.personID, column: .email),
                    email: cellText(of: person, column: .email),
                    emailError: flow.message(for: PeopleCell(row: person.personID, column: .email)),
                    searchTerms: TranscriberSearchHighlightLogic.terms(in: search),
                    searchQuery: search,
                    isKeyboardFocused: initialFocus == item.id,
                    onHover: { hovering in hover(item.id, hovering) },
                    onClick: { click(item.id) },
                    onRename: { beginRename(person) },
                    onEditEmail: { beginEditEmail(person) },
                    onPlay: { list.selection = item.id; play(item) },
                    onSubmit: commitCell,
                    onTab: { moveFocus(from: $0, backwards: $1) }
                )
            case .voice(let voice):
                PeopleVoiceTableRow(
                    voice: voice,
                    layout: layout,
                    isSelected: selected,
                    isHovered: hoveredRow == item.id,
                    isPlaying: isPlaying(item),
                    now: fixedNow ?? Date(),
                    isKeyboardFocused: initialFocus == item.id,
                    onHover: { hovering in hover(item.id, hovering) },
                    onClick: { click(item.id) },
                    onOpenMeeting: { controller.showMeetingDocument(id: voice.meetingID) },
                    onPlay: { list.selection = item.id; play(item) }
                )
            }
        }
        .transcriberItemContextMenu(
            itemID: item.id,
            title: title,
            sections: actions.isEmpty ? [] : [TranscriberActionSection(id: "person", title: title, actions: actions)],
            isEnabled: !actions.isEmpty,
            onSelect: { list.selection = item.id },
            onClose: { if cellFocus == nil { searchFocused = true } }
        )
    }

    private func isShown(_ item: PeopleListItem) -> Bool {
        guard case .person(let person) = item else { return false }
        return panel.personID == person.personID
    }

    private func hover(_ id: String, _ hovering: Bool) {
        if hovering { hoveredRow = id } else if hoveredRow == id { hoveredRow = nil }
    }

    /// A click selects the row and opens its person. A click on another row's plain parts leaves
    /// the name being edited, which then saves as leaving any cell does.
    private func click(_ id: String) {
        let person = model.people.first(where: { PeopleListLogic.personItemID($0.personID) == id })
        // A click back on the person in the panel answers the question with Keep editing.
        if let person, person.personID == panel.personID { drafts.pending = nil }
        if movePanel(to: person?.personID, selection: id) {
            list.selection = id
            if let person { panel.open(person.personID) } else { panel.close() }
        }
        DispatchQueue.main.async {
            if let current = cellFocus, PeopleListLogic.personItemID(current.row) != id {
                cellFocus = nil
                searchFocused = true
            }
        }
    }

    // MARK: - 4. EDITING

    /// The stored value of one editable cell: the name, or the email the row shows.
    private func storedText(of person: PersonWithVoice, column: PeopleSortKey) -> String {
        column == .email ? (person.email ?? "") : person.displayName
    }

    /// The binding of one editable cell: the edit's text while it is the cell being edited, the
    /// stored value otherwise. The first change opens an edit from the stored value.
    private func cellText(of person: PersonWithVoice, column: PeopleSortKey) -> Binding<String> {
        let cell = PeopleCell(row: person.personID, column: column)
        return Binding(
            get: {
                if let edit = flow.edit, edit.cell == cell { return edit.text }
                return storedText(of: person, column: column)
            },
            set: { value in
                if flow.edit?.cell != cell {
                    // A value that cannot be saved keeps its field rather than give way to this one.
                    if case .refused = submitEdit() { return }
                    flow.begin(cell, original: storedText(of: person, column: column))
                }
                flow.type(value)
            }
        )
    }

    /// Edit email, from a double click, the Actions panel or a right click: the email takes the
    /// caret.
    private func beginEditEmail(_ person: PersonWithVoice) {
        begin(.email, of: person)
    }

    /// Opens the field of one cell and hands it the keyboard. The row draws words until then, so
    /// the edit opens first. False while another cell holds a value that cannot be saved.
    @discardableResult
    private func openCell(_ cell: PeopleCell, of person: PersonWithVoice) -> Bool {
        guard flow.edit?.cell != cell else { return true }
        if case .refused = submitEdit() { return false }
        flow.begin(cell, original: storedText(of: person, column: cell.column))
        return true
    }

    private func begin(_ column: PeopleSortKey, of person: PersonWithVoice) {
        let cell = PeopleCell(row: person.personID, column: column)
        list.panel.close()
        list.selection = PeopleListLogic.personItemID(person.personID)
        list.scrollTarget = list.selection
        guard openCell(cell, of: person) else { return }
        endCursorCell = cell
        DispatchQueue.main.async { cellFocus = cell }
    }

    /// A double click, Command-R or Edit: the name takes the caret. A name Contacts owns shows
    /// where to change it instead.
    private func beginRename(_ person: PersonWithVoice) {
        if person.namedByContacts {
            contactNameTarget = person
            return
        }
        begin(.name, of: person)
    }

    /// Runs whenever the keyboard moves between names, or out of the table: the value it left saves
    /// and the one it entered opens an edit from its stored value. A value that cannot be saved
    /// stays open with the reason, and takes the keyboard back from another field.
    private func focusMoved(from previous: PeopleCell?, to current: PeopleCell?) {
        if let open = flow.edit, open.cell != current, case .refused = submitEdit(), current != nil {
            DispatchQueue.main.async { cellFocus = open.cell }
            return
        }
        guard let current else { return }
        list.selection = PeopleListLogic.personItemID(current.row)
        if let person = model.people.first(where: { $0.personID == current.row }) {
            flow.begin(current, original: storedText(of: person, column: current.column))
        }
    }

    /// Sends the open value to the store, or says under its field why it cannot be saved. The field
    /// stays until the store has the value.
    @discardableResult
    private func submitEdit() -> PeopleEditFlow.Step {
        guard let open = flow.edit else { return .closed }
        let step = flow.submit()
        switch step {
        case .closed, .saving: break
        case .refused(let message): AccessibilityNotification.Announcement(message).post()
        case .save(let value): store(open, value: value)
        }
        return step
    }

    private func store(_ open: PeopleEditFlow.Edit, value: String) {
        let personID = open.cell.row
        let isEmail = open.cell.column == .email
        Task {
            let failure = isEmail ? await model.setEmail(personID: personID, to: value)
                : await model.rename(personID: personID, to: value)
            if let failure {
                if flow.failed(open, message: failure) {
                    AccessibilityNotification.Announcement(failure).post()
                    if let focused = cellFocus, focused != open.cell { cellFocus = open.cell }
                } else {
                    list.showToast(failure)
                }
                return
            }
            if flow.stored(open, value: value), cellFocus == open.cell {
                leaveCell(open.cell)
            }
            list.showToast(isEmail
                ? (value.isEmpty ? PeopleCopy.List.emailCleared : PeopleCopy.List.emailSet(value))
                : PeopleCopy.List.renameToast(value))
        }
    }

    /// The keyboard leaves the field and stays on the same person's row, instead of dropping back
    /// to the search field.
    private func leaveCell(_ cell: PeopleCell) {
        list.selection = PeopleListLogic.personItemID(cell.row)
        cellFocus = nil
        searchFocused = false
    }

    /// Return or Save: the field closes once the store has the value.
    private func commitCell() {
        guard let cell = activeCell else { return }
        switch submitEdit() {
        case .closed: leaveCell(cell)
        case .refused: cellFocus = cell
        case .saving, .save: break
        }
    }

    /// Escape in a name: typed text goes back first, a second Escape leaves the name with the
    /// keyboard still on the same person.
    private func escapeCell() {
        guard let cell = activeCell else { return }
        if let open = flow.edit, open.cell == cell, open.escape == .revert {
            flow.revert()
            return
        }
        flow.close()
        leaveCell(cell)
    }

    /// The bar's Cancel: the saved value comes back and the keyboard returns to the same person in
    /// one step, as a second Escape would leave it.
    private func cancelCell() {
        guard let cell = activeCell else { return }
        flow.close()
        leaveCell(cell)
    }

    /// Tab and Shift-Tab: the next name or email the table can edit, skipping names Contacts owns.
    private func moveFocus(from cell: PeopleCell, backwards: Bool) -> Bool {
        let people = listState.sections.flatMap(\.items).compactMap { item -> PersonWithVoice? in
            if case .person(let person) = item { return person }
            return nil
        }
        let locked = Set(people.filter(\.namedByContacts).map(\.personID))
        var from = cell
        while let next = TranscriberInlineTableFocus.next(from: from, rows: people.map(\.personID),
                                                     columns: PeopleTable.editableColumns, backwards: backwards) {
            if next.column == .name, locked.contains(next.row) {
                from = next
                continue
            }
            list.scrollTarget = PeopleListLogic.personItemID(next.row)
            if let person = people.first(where: { $0.personID == next.row }), openCell(next, of: person) {
                DispatchQueue.main.async { cellFocus = next }
            }
            return true
        }
        return false
    }

    /// Choosing a merge candidate reads what each choice would keep of their typed details,
    /// before the confirmation names what is not carried over.
    func chooseMerge(_ pair: DuplicateMeetingPeople) {
        mergeChoice = pair
        mergePreviewPairID = pair.id
        mergePreviews = [:]
        guard let first = pair.first.personID, let second = pair.second.personID else { return }
        Task {
            let firstPreview = await model.detailsMergePreview(targetID: first, sourceID: second)
            let secondPreview = await model.detailsMergePreview(targetID: second, sourceID: first)
            guard mergePreviewPairID == pair.id else { return }
            var loaded: [String: PersonDetailsMergePreview] = [:]
            if let firstPreview { loaded[first] = firstPreview }
            if let secondPreview { loaded[second] = secondPreview }
            mergePreviews = loaded
        }
    }

    /// The words of the merge confirmation, with the typed details each choice leaves behind.
    static func mergeMessage(pair: DuplicateMeetingPeople,
                             previews: [String: PersonDetailsMergePreview]) -> String {
        var message = PeopleCopy.Dialog.mergeBase(contact: pair.evidence.hasPrefix("contact:"),
                                                   evidence: pair.evidence)
        for kept in [pair.first, pair.second] {
            guard let keptID = kept.personID, let preview = previews[keptID] else { continue }
            let lines = PersonDetailsLogic.mergeDetailLines(keptName: kept.displayName, preview: preview)
            if !lines.isEmpty {
                message += "\n\n" + lines.joined(separator: "\n")
            }
        }
        return message
    }

    // MARK: - 5. DETAILS EDITING

    /// Opens the Details draft of the panel person from its stored words. A draft already
    /// open for this person keeps its words.
    private func ensureDetailsDraft() -> Bool {
        guard let person = panelPerson,
              let data = model.panel, data.personID == person.personID else { return false }
        if detailsDraftPersonID != person.personID {
            let stored = PersonDetailsDraft(details: data.details)
            var draft = stored
            if initialDetailsChangedWord, !draft.languages.contains("German") {
                draft.languages.append("German")
            }
            detailsDraft = draft
            detailsInitialDraft = stored
            detailsDraftPersonID = person.personID
            _ = detailsDraftGeneration.begin()
            detailsSaving = false
            drafts.detailsMode = .full
        }
        panel.tab = .details
        return true
    }

    /// Opens the Details form of the panel person and hands `field` the keyboard. With no
    /// field the whole form opens. With one, that row alone opens in place.
    func beginDetailsEdit(_ field: PersonDetailsField?) {
        guard ensureDetailsDraft() else { return }
        detailsReturnField = nil
        if let field {
            if case .customIndex(let index) = field {
                let resolved = detailsDraft?.customFields.indices.contains(index) == true
                    ? PersonDetailsField.custom(detailsDraft!.customFields[index].id) : nil
                drafts.detailsMode = resolved.map(PersonDetailsEditMode.inline) ?? .full
                detailsFocusField = resolved
            } else {
                drafts.detailsMode = .inline(field)
                detailsFocusField = field
            }
        } else {
            drafts.detailsMode = .full
            detailsFocusField = nil
        }
        detailsFocusToken += 1
    }

    /// Add field: one empty own field added in its group. From the reading tab it opens in
    /// place in that group. In the whole form it stands among its rows at once.
    func beginDetailsAddField(in group: PersonDetailsGroup) {
        detailsReturnField = nil
        let wasFull = isDetailsEditing && drafts.detailsMode == .full
        guard ensureDetailsDraft() else { return }
        guard var draft = detailsDraft else { return }
        var custom = PersonDetailsDraft.Custom()
        custom.group = group
        draft.customFields.append(custom)
        detailsDraft = draft
        drafts.detailsMode = wasFull ? .full : .inline(.custom(custom.id))
        detailsFocusField = .custom(custom.id)
        detailsFocusToken += 1
    }

    /// The trash of a reading own field: the whole form opens on it with its removal asked.
    func beginDetailsRemoval(_ index: Int) {
        guard ensureDetailsDraft() else { return }
        drafts.detailsMode = .full
        if let draft = detailsDraft, draft.customFields.indices.contains(index) {
            drafts.detailsPendingRemovalID = draft.customFields[index].id
            detailsFocusField = .custom(draft.customFields[index].id)
        }
        detailsFocusToken += 1
    }

    /// Return in a row opened in place: a changed form is saved, an untouched one closes.
    private func submitDetailsRow() {
        guard !detailsSaving, let draft = detailsDraft, let initial = detailsInitialDraft else { return }
        if draft.hasSameWords(as: initial) {
            cancelDetailsRow()
        } else {
            saveDetails()
        }
    }

    /// Escape and the Cancel of a form: the row that was open takes the keyboard back.
    private func cancelDetailsRow() {
        if case .inline(let field) = drafts.detailsMode {
            if case .custom(let id) = field {
                detailsReturnField = detailsInitialDraft.flatMap { _ in
                    detailsDraft?.customFields.firstIndex { $0.id == id }.map(PersonDetailsField.customIndex)
                }
            } else {
                detailsReturnField = field
            }
        }
        cancelDetails()
    }

    /// Save and Command-Return: every typed field in one write, or the reasons under the
    /// fields that refuse it and the form stays open.
    func saveDetails() {
        guard isDetailsEditing, !detailsSaving,
              let draft = detailsDraft, let personID = detailsDraftPersonID else { return }
        switch draft.outcome(today: fixedNow ?? Date()) {
        case .refused(let failures):
            detailsDraft?.errors = failures
            if let first = draft.firstErrorField, failures[first.errorKey] != nil {
                AccessibilityNotification.Announcement(failures[first.errorKey] ?? "").post()
            }
        case .saved(let details):
            detailsSaving = true
            let token = detailsDraftGeneration.current ?? detailsDraftGeneration.begin()
            let savedDraft = draft
            let savedPersonID = personID
            let savedPersonName = panelPerson?.personID == personID ? panelPerson?.displayName : nil
            Task {
                // The result lands only while this draft still stands, so a save that
                // ends after another person was chosen leaves that draft untouched.
                var failureText: String?
                let landed = await CurrentStepGate.run(
                    stillCurrent: {
                        detailsDraftGeneration.current == token
                            && detailsDraftPersonID == savedPersonID
                    },
                    step: {
                        let failure = await model.saveDetails(personID: savedPersonID, details: details)
                        failureText = failure
                        return failure
                    },
                    onResult: { failure in
                        if let failure {
                            if var draft = detailsDraft {
                                draft.errors[PersonDetailsField.save.errorKey] = failure
                                detailsDraft = draft
                            }
                            AccessibilityNotification.Announcement(failure).post()
                        } else {
                            drafts.detailsDidSave(savedDraft)
                            list.showToast(PeopleCopy.List.detailsSaved)
                        }
                    })
                guard !landed else {
                    detailsSaving = false
                    return
                }
                // The form of that person is gone, so a failure is said here or never.
                if let failureText {
                    let text = PeopleCopy.List.detailsNotSaved(name: savedPersonName ?? PeopleCopy.List.defaultPersonName,
                                                             reason: failureText)
                    list.showToast(text)
                }
            }
        }
    }

    /// Cancel and Escape: the stored words come back by dropping the draft.
    func cancelDetails() {
        drafts.dropDetails()
    }

    /// The Card note save: one field through the store, then the panel reads again.
    func saveNote() {
        guard let open = drafts.note else { return }
        let name = model.people.first { $0.personID == open.personID }?.displayName
        Task {
            let failure = await drafts.saveNote { await model.saveNote(personID: $0, note: $1) }
            guard let failure else { return }
            if drafts.note?.personID == open.personID {
                AccessibilityNotification.Announcement(failure).post()
            } else {
                // The field of that person is gone, so the failure is said here or never.
                list.showToast(PeopleCopy.List.noteNotSaved(name: name ?? PeopleCopy.List.defaultPersonName,
                                                            reason: failure))
            }
        }
    }

    // MARK: - 6. PLAYBACK

    /// The sample each person's row last started, so only that row shows Stop.
    @State private var playingSample: [String: Int64] = [:]

    /// Space or the play button: the row's voice plays, or stops when it is already playing. A
    /// person plays the newest sample, an unnamed voice its own.
    private func play(_ item: PeopleListItem?) {
        switch item {
        case .person(let person):
            if let id = playingSample[person.personID], player.playingSampleID == id {
                player.stop()
                return
            }
            Task { @MainActor in
                guard let sample = await model.firstSample(personID: person.personID) else {
                    list.showToast(PeopleCopy.List.noVoiceSampleToPlay)
                    return
                }
                playingSample[person.personID] = sample.id
                start(sampleID: sample.id, meetingID: sample.meetingID, recordingURL: sample.recordingURL, start: sample.sampleStart, end: sample.sampleEnd)
            }
        case .voice(let voice):
            if player.playingSampleID == voice.id {
                player.stop()
                return
            }
            start(sampleID: voice.id, meetingID: voice.meetingID, recordingURL: voice.recordingURL, start: voice.sampleStart, end: voice.sampleEnd)
        case nil:
            break
        }
    }

    private func samplePage(of personID: String, samples: [PersonVoiceSample]) -> [TranscriberActionSection] {
        let rows = PeopleListLogic.sampleRows(samples, playingID: player.playingSampleID)
        return [TranscriberActionSection(id: "play-sample-options", actions: rows.map { row in
            TranscriberAction(id: row.id, title: row.title, symbol: row.isPlaying ? "stop.fill" : "play.fill",
                         isEnabled: row.note == nil, subtitle: row.note) {
                play(row.sample, personID: personID)
            }
        }, staysOpen: true)]
    }

    /// A sample row leaves its page open, so samples can be compared. Every other row runs as
    /// the panel runs it.
    private func runPanelAction(_ action: TranscriberAction) {
        guard action.id.hasPrefix(PeopleListLogic.sampleRowPrefix) else {
            list.run(action)
            return
        }
        if action.isEnabled { action.perform() }
    }

    /// The open sample page is drawn again as playback starts or ends, with its cursor kept, in
    /// the menu of a right click and in the Actions panel.
    private func redrawSamplePage(root: [TranscriberActionSection]) {
        let menu = TranscriberMenuPanelHost.shared
        if menu.currentPageTitle == PeopleListLogic.playSamplePageTitle, let personID = model.selectedPersonID {
            menu.showPage(title: PeopleListLogic.playSamplePageTitle,
                          sections: samplePage(of: personID, samples: model.samples))
        }
        guard list.panel.isOpen, list.panel.pageTitle == PeopleListLogic.playSamplePageTitle,
              let personID = model.selectedPersonID else { return }
        let cursor = list.panel.selectedID(root: root)
        list.panel.back()
        list.panel.openPage(title: PeopleListLogic.playSamplePageTitle,
                            sections: samplePage(of: personID, samples: model.samples))
        list.panel.selection = cursor
    }

    /// One chosen sample of a person plays, or stops when it is the one already playing.
    private func play(_ sample: PersonVoiceSample, personID: String) {
        if player.playingSampleID == sample.id {
            player.stop()
            return
        }
        playingSample[personID] = sample.id
        start(sampleID: sample.id, meetingID: sample.meetingID, recordingURL: sample.recordingURL, start: sample.sampleStart, end: sample.sampleEnd)
    }

    private func start(sampleID: Int64, meetingID: Int64, recordingURL: URL?, start: Double?, end: Double?) {
        Task { @MainActor in
            let result = await player.play(
                sampleID: sampleID, recordingURL: recordingURL, start: start, end: end,
                hold: controller.meetingAudioHold(for: meetingID))
            // The player only says what the kept file allowed, so the bar explains a refusal.
            if let note = Self.playbackNote(result) { list.showToast(note) }
        }
    }

    static func playbackNote(_ result: SpeakerSamplePlayback) -> String? {
        switch result {
        case .ready, .superseded: return nil
        case .missingRecording: return PeopleCopy.List.missingRecordingNote
        case .unreadableRecording: return PeopleCopy.List.unreadableRecordingNote
        case .emptyRange: return PeopleCopy.List.emptyRangeNote
        case .couldNotStart: return PeopleCopy.List.couldNotStartNote
        }
    }

    // MARK: - 7. ACTIONS AND BAR

    /// Return: a person's panel opens or closes, and an unnamed voice opens its meeting, where its
    /// speaker label is named.
    private func runPrimary(_ item: PeopleListItem?) {
        switch item {
        case .person(let person):
            togglePanel(person.personID)
        case .voice(let voice):
            controller.showMeetingDocument(id: voice.meetingID)
        case nil:
            break
        }
    }

    private func actionSections(_ item: PeopleListItem?) -> [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = []
        func appendRowSection(id: String, title: String, actions: [TranscriberAction]) {
            let normal = actions.filter { $0.role != .destructive }
            let destructive = actions.filter { $0.role == .destructive }
            if !normal.isEmpty { sections.append(TranscriberActionSection(id: id, title: title, actions: normal)) }
            if !destructive.isEmpty { sections.append(TranscriberActionSection(id: id + "-delete", actions: destructive)) }
        }
        switch item {
        case .person(let person):
            appendRowSection(id: "person", title: person.displayName, actions: itemActions(.person(person)))
        case .voice(let voice):
            appendRowSection(id: "voice", title: voice.speakerLabel, actions: itemActions(.voice(voice)))
        case nil:
            break
        }
        let screen = screenActions()
        let normalScreen = screen.filter { $0.role != .destructive }
        let destructiveScreen = screen.filter { $0.role == .destructive }
        sections.append(TranscriberActionSection(id: "screen", title: PeopleCopy.people, actions: normalScreen))
        if !destructiveScreen.isEmpty {
            sections.append(TranscriberActionSection(id: "people-delete", actions: destructiveScreen))
        }
        sections.append(contentsOf: DashboardSidebarCommand.panelSections(dashboardSidebar, setUpAgain: { controller.showOnboardingAgain() }))
        return sections
    }

    /// The panel actions of one row, offered again on a right click.
    func itemActions(_ item: PeopleListItem) -> [TranscriberAction] {
        switch item {
        case .voice(let voice):
            return [
                TranscriberAction(id: "name-voice", title: PeopleCopy.List.nameVoice, symbol: "person.crop.circle.badge.questionmark",
                             shortcut: PeopleShortcuts.primary) {
                    controller.showMeetingDocument(id: voice.meetingID)
                },
                TranscriberAction(id: "play", title: isPlaying(item) ? PeopleCopy.List.stopSample : PeopleCopy.List.playSample,
                             symbol: "play.fill", shortcut: PeopleShortcuts.play) {
                    play(item)
                },
            ]
        case .person(let person):
            let isSelected = model.selectedPersonID == person.personID
            let samples = isSelected ? model.samples : []
            let meetings = isSelected ? model.meetings : []
            let candidates = isSelected ? model.mergeCandidates : []
            let isPlaying = isPlaying(item)
            let isShown = panel.personID == person.personID
            var actions = [
                TranscriberAction(id: "open-card", title: isShown ? PeopleCopy.List.closeCard : PeopleListLogic.openCardTitle,
                             symbol: "person.crop.rectangle", shortcut: PeopleShortcuts.primary) {
                    togglePanel(person.personID)
                },
                TranscriberAction(id: "ask-person", title: PeopleListLogic.askTitle(person.displayName),
                             symbol: "bubble.left.and.text.bubble.right",
                             shortcut: isShown ? PeopleShortcuts.ask : nil) {
                    ask(about: person)
                },
                TranscriberAction(id: "rename", title: PeopleCopy.List.rename,
                             symbol: "pencil", shortcut: PeopleShortcuts.rename,
                             subtitle: PeopleTable.renameSubtitle(for: person)) {
                    beginRename(person)
                },
                TranscriberAction(id: "edit-email", title: PeopleTable.editEmailTitle,
                             symbol: "envelope", subtitle: PeopleTable.editEmailSubtitle) {
                    beginEditEmail(person)
                },
                TranscriberAction(id: "play", title: isPlaying ? PeopleCopy.List.stopSample : PeopleCopy.List.playSample,
                             symbol: "play.fill", shortcut: PeopleShortcuts.play, isEnabled: person.sampleCount > 0) {
                    play(item)
                },
                TranscriberAction(id: "merge", title: PeopleCopy.List.mergeWith, symbol: "person.2", shortcut: PeopleShortcuts.merge,
                             isEnabled: !candidates.isEmpty,
                             children: [TranscriberActionSection(id: "merge-options", actions: candidates.map { pair in
                                 let other = pair.first.personID == person.personID ? pair.second : pair.first
                                 return TranscriberAction(id: "merge-\(pair.id)", title: other.displayName, symbol: "person.crop.circle") {
                                     chooseMerge(pair)
                                 }
                             })],
                             subtitle: PeopleTable.mergeDisabledReason(candidateCount: candidates.count)) {
                },
            ]
            // Every kept sample can be heard before one is deleted, not only the newest. The row
            // stands directly under "Play sample".
            if samples.count > 1, let index = actions.firstIndex(where: { $0.id == "play" }) {
                actions.insert(TranscriberAction(id: "play-samples", title: PeopleListLogic.playSampleTitle,
                                            symbol: "waveform",
                                            children: samplePage(of: person.personID, samples: samples)),
                               at: index + 1)
            }
            if !meetings.isEmpty {
                actions.append(TranscriberAction(id: "meetings", title: PeopleCopy.List.openAMeeting, symbol: "doc.text",
                                            children: [TranscriberActionSection(id: "meeting-options", actions: meetings.map { meeting in
                                                TranscriberAction(id: "meeting-\(meeting.id)", title: meeting.title, symbol: "doc.text") {
                                                    controller.showMeetingDocument(id: meeting.id)
                                                }
                                            })]))
            }
            if !samples.isEmpty {
                actions.append(TranscriberAction(id: "delete-sample", title: PeopleTable.deleteSampleTitle,
                                            symbol: "trash", role: .destructive,
                                            children: [TranscriberActionSection(id: "sample-options", actions: samples.map { sample in
                                                TranscriberAction(id: "sample-\(sample.id)",
                                                             title: PeopleListLogic.sampleTitle(sample),
                                                             symbol: "waveform", role: .destructive) {
                                                    sampleToDelete = sample
                                                }
                                            })]))
            }
            actions.append(TranscriberAction(id: "forget", title: PeopleTable.forgetVoiceTitle,
                                        symbol: "trash", shortcut: PeopleShortcuts.forget,
                                        role: .destructive) {
                forgetTarget = person
            })
            return actions
        }
    }

    func screenActions() -> [TranscriberAction] {
        var actions = [
            TranscriberAction(id: "ask", title: PeopleCopy.List.askAboutMeetings, symbol: "bubble.left.and.text.bubble.right",
                         shortcut: panel.isOpen ? nil : PeopleShortcuts.ask) {
                list.panel.close()
                controller.showMeetingChatWindow()
            },
            TranscriberAction(id: "review", title: PeopleCopy.List.reviewOlderMeetings, symbol: "waveform.badge.magnifyingglass") {
                sheets.open(.review)
            },
            TranscriberAction(id: "settings", title: PeopleCopy.List.voiceSettings, symbol: "slider.horizontal.3") {
                sheets.open(.settings)
            },
        ]
        actions.append(TranscriberAction(id: "forget-all", title: PeopleCopy.List.forgetAllVoicesAction, symbol: "trash", role: .destructive,
                                    isEnabled: !ForgetAllVoicesButton.isDisabled(loadFailed: model.loadFailed,
                                                                                 peopleEmpty: model.people.isEmpty,
                                                                                 unnamedEmpty: model.unnamedVoices.isEmpty)) {
            confirmForgetAll = true
        })
        return actions
    }

    private func isPlaying(_ item: PeopleListItem?) -> Bool {
        guard let id = player.playingSampleID else { return false }
        switch item {
        case .voice(let voice): return id == voice.id
        case .person(let person): return id == playingSample[person.personID]
        case nil: return false
        }
    }

    private func barContent(_ state: ListState) -> MeetingsActionBarContent {
        let item = state.item
        let editing = activeCell != nil
        if isEmptyCollection {
            return MeetingsActionBarContent(title: PeopleCopy.people,
                                            detail: nil,
                                            toast: list.toast,
                                            primaryLabel: canStartMeeting ? TranscriberCreationActions.newMeetingTitle : nil,
                                            // The window's Command-N starts it, so bare Return records nothing.
                                            primaryShortcut: TranscriberCreationActions.newMeetingShortcut)
        }
        let editingName: String = {
            if let cell = activeCell, let person = model.people.first(where: { $0.personID == cell.row }) {
                return person.displayName
            }
            return ""
        }()
        let totals = barTotals(state)
        if editing {
            let cell = activeCell
            let open = flow.edit.flatMap { $0.cell == cell ? $0 : nil }
            let failed = cell.map { flow.message(for: $0) != nil } == true && flow.refusal?.canRetry == false
            let isBlankName = cell?.column == .name
                && open?.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true
            return MeetingsActionBarContent(title: PeopleCopy.people,
                                            detail: nil,
                                            toast: list.toast,
                                            primaryLabel: nil,
                                            editSession: .draft(
                                                context: PeopleListLogic.editingContext(
                                                    name: editingName.isEmpty ? nil : editingName,
                                                    email: cell?.column == .email),
                                                isDirty: open?.isChanged ?? false,
                                                isSaving: open != nil && flow.isSaving,
                                                errorCount: failed ? 1 : 0,
                                                isValid: !isBlankName))
        }
        // The Details form carries its Save and Cancel in the panel, so the bar holds none
        // beside it while the form stands open. Its keys still save and cancel here.
        // With a person open, Ask is about them and the panel itself shows what Return would.
        let shown = panelPerson
        return MeetingsActionBarContent(title: PeopleCopy.people,
                                        detail: nil,
                                        toast: list.toast,
                                        primaryLabel: shown == nil ? PeopleListLogic.primaryLabel(for: item) : nil,
                                        context: totals,
                                        askLabel: shown.map { PeopleListLogic.askTitle($0.displayName) })
    }

    /// The totals after the page name, or how many of them a search or a scope leaves. Nothing
    /// until the first read, which would count nobody.
    private func barTotals(_ state: ListState) -> String? {
        guard model.hasLoaded else { return nil }
        guard !search.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || scope != .everyone else {
            return PeopleListLogic.compactBarDetail(people: model.people.count, unnamed: model.unnamedVoices.count)
        }
        func shown(_ id: String) -> Int { state.sections.first { $0.id == id }?.items.count ?? 0 }
        return PeopleListLogic.filteredBarDetail(shownPeople: shown("voices"), people: model.people.count,
                                                 shownUnnamed: shown("unnamed"))
    }

    // MARK: - 8. DIALOGS

    private func dialogs(_ view: some View) -> some View {
        view
            .alert(PeopleCopy.Dialog.contactNameTitle(contactNameTarget?.displayName ?? PeopleCopy.Dialog.contactNameDefault),
                   isPresented: Binding(
                get: { contactNameTarget != nil }, set: { if !$0 { contactNameTarget = nil } }
            )) {
                Button(PeopleCopy.ok, role: .cancel) {}
            } message: {
                Text(PeopleCopy.Dialog.contactNameMessage(app: AppIdentity.displayName))
            }
            .transcriberDeleteDialog(
                isPresented: Binding(get: { forgetTarget != nil }, set: { if !$0 { forgetTarget = nil } }),
                title: PeopleCopy.Dialog.forgetVoiceTitle(forgetTarget?.displayName ?? PeopleCopy.Dialog.forgetVoiceDefaultName),
                message: PeopleCopy.Dialog.forgetVoiceMessage,
                confirm: PeopleCopy.forgetVoice
            ) {
                guard let person = forgetTarget else { return }
                player.stop()
                Task {
                    if await model.forgetVoices(personID: person.personID) {
                        list.showToast(PeopleCopy.List.voiceForgotten)
                    }
                }
            }
            .transcriberDeleteDialog(
                isPresented: Binding(get: { sampleToDelete != nil }, set: { if !$0 { sampleToDelete = nil } }),
                title: PeopleCopy.Dialog.deleteSampleTitle,
                message: PeopleCopy.Dialog.deleteSampleMessage,
                confirm: PeopleCopy.deleteSample
            ) {
                guard let sample = sampleToDelete else { return }
                if player.playingSampleID == sample.id { player.stop() }
                Task { await deleteSample(sample.id) }
            }
            .confirmationDialog(PeopleCopy.Dialog.mergeTitle, isPresented: Binding(
                get: { mergeChoice != nil }, set: { if !$0 { mergeChoice = nil } }
            ), titleVisibility: .visible, presenting: mergeChoice) { pair in
                ForEach([pair.first, pair.second], id: \.participantIdentifier) { keep in
                    Button(PeopleCopy.Dialog.mergeAs(keep.displayName)) {
                        guard let target = keep.personID,
                              let source = (pair.first.personID == target ? pair.second : pair.first).personID else { return }
                        Task {
                            let failure = await model.merge(targetID: target, sourceID: source)
                            if failure == nil { list.selection = PeopleListLogic.personItemID(target) }
                            list.showToast(failure ?? PeopleCopy.List.merged)
                        }
                    }
                }
                Button(PeopleCopy.cancel, role: .cancel) {}
            } message: { pair in
                Text(Self.mergeMessage(pair: pair,
                                       previews: mergePreviewPairID == pair.id ? mergePreviews : [:]))
            }
            .transcriberDeleteDialog(
                isPresented: $confirmForgetAll,
                title: PeopleCopy.Dialog.forgetAllTitle,
                message: PeopleCopy.Dialog.forgetAllMessage,
                confirm: PeopleCopy.forgetAllVoices
            ) {
                player.stop()
                Task { await model.forgetAllVoices() }
            }
    }

    // MARK: - 9. VOICE SETTINGS SHEET

    /// The switches, the review of older meetings, the calibration and the stored voice data, as the
    /// page drew them below the list before it became a list.
    private var settingsSheet: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            ScrollView {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing24) {
                    speakerNamesSection
                    reviewSection
                    calibrationSection
                    voiceDataSection
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            HStack {
                Spacer()
                Button { sheets.close() } label: { PeopleActionLabel(PeopleCopy.done) }
                    .buttonStyle(.transcriber(.primary))
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(TranscriberTheme.spacing24)
        .modifier(PeopleSettingsSheetFrame())
        .background(TranscriberTheme.backgroundBase)
        .environment(\.transcriberSettingDefinitions, presentationCatalog.definitions(for: controller))
    }

    // MARK: - 10. SECTIONS

    /// The speaker name switches live in Settings only, so this row names them and opens that page.
    private var speakerNamesSection: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            SettingsSectionHeading(title: PeopleCopy.Settings.speakerNames)
            PeopleCard {
                SettingsRow(
                    label: PeopleViewModel.switches.map(\.label).joined(separator: ", "),
                    description: PeopleCopy.Settings.switchesInSettings,
                    controlWidth: nil
                ) {
                    Button {
                        sheets.close()
                        controller.openSettings(.pane(.meetings), source: "People")
                    } label: { PeopleActionLabel(PeopleCopy.Settings.openSettings) }
                        .buttonStyle(.transcriber(.secondary))
                }
            }
        }
    }

    private var canStartMeeting: Bool { !appState.isMeetingRecording && !appState.isMeetingStarting }

    private func startMeeting() {
        controller.startQuickNoteMeeting(folderID: nil)
    }

    private var emptyVoices: some View {
        let voiceMemory = appState.config.speakerVoiceMemoryEnabled
        return TranscriberEmptyState(symbol: DashboardTab.people.sidebarIcon,
                                     title: PeopleEmptyStateLogic.emptyStateTitle(voiceMemoryEnabled: voiceMemory),
                                     detail: PeopleEmptyStateLogic.emptyStateDetail(voiceMemoryEnabled: voiceMemory)) {
            // Starting a meeting is the bar's action, so the group offers the other way in.
            Button {
                controller.importAudioFile(folderID: nil)
            } label: {
                TranscriberButtonLabel(TranscriberCreationActions.importAudioTitle)
            }
            .buttonStyle(.transcriber(.secondary))
            .accessibilityHint(PeopleCopy.Settings.importTranscriptHint)
            if let meetingID = PeopleEmptyStateLogic.unnamedSpeakerMeeting(
                in: appState.meetingRows,
                speakerNamesByMeeting: model.speakerNamesByMeeting
            ) {
                Button {
                    controller.showMeetingDocument(id: meetingID)
                } label: {
                    TranscriberButtonLabel(PeopleEmptyStateLogic.unnamedMeetingTitle)
                }
                .buttonStyle(.transcriber(.secondary))
                .accessibilityHint(PeopleCopy.Settings.unnamedSpeakersHint)
            }
        }
        .transcriberHelp(PeopleEmptyStateLogic.commandHelp)
        .padding(.horizontal, TranscriberTheme.spacing24)
    }

    private var reviewSection: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            SettingsSectionHeading(title: PeopleCopy.Settings.olderMeetings)
            PeopleCard {
                SettingsRow(
                    label: PeopleCopy.Settings.reviewOlderMeetings,
                    description: MeetingPeopleCopy.SpeakerBackfillReviewCopy.detail,
                    controlWidth: nil
                ) {
                    Button { sheets.open(.review) } label: { PeopleActionLabel(PeopleCopy.Settings.reviewButton) }
                        .buttonStyle(.transcriber(.secondary))
                }
                if lastReview != nil {
                    TranscriberDivider()
                    lastReviewRow
                }
            }
        }
    }

    /// A failed undo speaks for its own review only, so a later review's row starts without it.
    static func showsUndoFailure(failedBatchID: String?, shownBatchID: String?) -> Bool {
        guard let failedBatchID else { return false }
        return failedBatchID == shownBatchID
    }

    /// A review outlives its sheet, so the page offers its undo where the review started.
    @ViewBuilder
    private var lastReviewRow: some View {
        SettingsRow(
            label: PeopleCopy.Settings.undoLastReview,
            description: PeopleCopy.Settings.undoLastReviewDetail,
            controlWidth: nil
        ) {
            Button {
                undoFailedBatchID = nil
                let batchID = lastReview?.report.batchID
                Task {
                    let undone = await SpeakerBackfillLastReviews.shared.undo(
                        for: lastReviewDatabaseURL,
                        config: controller.config
                    )
                    if undone {
                        await model.reload()
                    } else {
                        undoFailedBatchID = batchID
                    }
                }
            } label: {
                PeopleActionLabel(PeopleCopy.Settings.undo)
            }
            .buttonStyle(.transcriber(.destructive))
        }
        if Self.showsUndoFailure(failedBatchID: undoFailedBatchID, shownBatchID: lastReview?.report.batchID) {
            PeopleErrorLine(message: PeopleCopy.Settings.undoFailed)
                .padding(.bottom, TranscriberTheme.spacing4)
        }
    }

    private var calibrationSection: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            SettingsSectionHeading(title: PeopleCopy.Settings.calibration)
            PeopleCard {
                switch model.calibrationCard {
                case .table(let summary):
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                        SettingsNote(PeopleCopy.Settings.calibrationSummary(samples: summary.sampleCount,
                                                                            meetings: summary.meetingCount))
                        calibrationGrid(summary.rows)
                        SettingsNote(PeopleCopy.Settings.currentThresholdNote)
                    }
                case .loading:
                    ProgressView()
                        .transcriberSpinner()
                case .failed:
                    SettingsNote(PeopleViewModel.emptyCalibrationNote(failed: true))
                case .tooFew:
                    SettingsNote(PeopleViewModel.emptyCalibrationNote(failed: false))
                }
            }
        }
    }

    /// The destructive action closes the page in its own card, with what it deletes in view.
    private var voiceDataSection: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            SettingsSectionHeading(title: PeopleCopy.Settings.voiceData)
            PeopleCard {
                SettingsRow(
                    label: PeopleCopy.Settings.storedVoices,
                    description: PeopleCopy.Settings.storedVoicesDescription,
                    controlWidth: nil
                ) {
                    ForgetAllVoicesButton(model: model)
                }
            }
        }
    }

    private var reviewSheet: some View {
        // Every phase of the review ends in its own footer, so the sheet adds no button.
        PeopleReviewSheetFrame {
            SpeakerBackfillReviewView(controller: controller, onCancel: { sheets.close() })
        }
        .background(TranscriberTheme.backgroundBase)
    }

    // MARK: - 11. HELPERS

    // The undo a page offers belongs to the last review filed for this database, because a
    // newer finished review replaces the entry the earlier one left.
    private var lastReview: SpeakerBackfillLastReviews.Entry? {
        SpeakerBackfillLastReviews.shared.entry(for: lastReviewDatabaseURL)
    }

    private var lastReviewDatabaseURL: URL {
        controller.speakerIdentityStore.resolvedDatabaseURL
    }

    private func deleteSample(_ id: Int64) async {
        if await model.deleteSample(id: id) {
            controller.noteDeleted(MeetingsCopy.Shared.voiceSampleDeleted)
        } else {
            controller.noteDeleteFailed(MeetingsCopy.Shared.voiceSampleNotDeleted,
                                        stays: MeetingsCopy.Shared.voiceSampleStays) {
                Task { await deleteSample(id) }
            }
        }
        // The deleted seconds leave the measured share, so the card reads again.
        await model.loadPanel(personID: panel.personID)
    }

    /// A failed first read already speaks inside the Voices card, so the pinned notice skips it.
    private var pinnedErrorMessage: String? {
        guard let message = model.errorMessage else { return nil }
        if model.selectedPerson == nil && !model.hasLoaded && model.loadFailed { return nil }
        return message
    }

    private func calibrationGrid(_ rows: [SpeakerThresholdCalibration.Row]) -> some View {
        Grid(alignment: .trailing, horizontalSpacing: TranscriberTheme.spacing24, verticalSpacing: TranscriberTheme.spacing4) {
            GridRow {
                headerCell(PeopleCopy.Settings.thresholdHeader)
                    .gridColumnAlignment(.leading)
                headerCell(PeopleCopy.Settings.rightHeader)
                headerCell(PeopleCopy.Settings.wrongHeader)
                headerCell(PeopleCopy.Settings.noNameHeader)
                Color.clear
                    .frame(width: 1, height: 1)
                    .gridColumnAlignment(.leading)
            }
            ForEach(rows, id: \.threshold) { row in
                calibrationRow(row)
            }
        }
    }

    private func calibrationRow(_ row: SpeakerThresholdCalibration.Row) -> some View {
        let current = abs(row.threshold - Float(appState.config.speakerAutoNameSimilarity)) <= 0.001
        return GridRow {
            calibrationCell(String(format: "%.2f", row.threshold), current: current)
            calibrationCell(percent(row.rightRate), current: current)
            calibrationCell(percent(row.wrongRate), current: current)
            calibrationCell(percent(row.unnamedRate), current: current)
            // A current row also carries a word, so the state does not rely on hue alone.
            Text(current ? PeopleCopy.Settings.current : "")
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.accentText)
                .accessibilityHidden(!current)
        }
    }

    private func headerCell(_ text: String) -> some View {
        Text(text)
            .font(TranscriberTheme.captionMedium())
            .foregroundStyle(TranscriberTheme.textTertiary)
    }

    private func calibrationCell(_ text: String, current: Bool) -> some View {
        Text(text)
            .font(TranscriberTheme.callout())
            .foregroundStyle(current ? TranscriberTheme.accentText : TranscriberTheme.textPrimary)
            .monospacedDigit()
    }

    private func percent(_ rate: Double) -> String {
        "\(Int((rate * 100).rounded())) %"
    }
}

// MARK: - 12. PAGE PIECES

/// The two sheets the People panel opens.
enum PeopleSheet: String, Identifiable {
    case settings, review
    var id: String { rawValue }
}

/// Presents one People sheet at a time. Asking for another sheet while one is up closes the
/// first and presents the second only after the dismissal finished, because swapping the item
/// of a presented sheet in place is not reliable.
struct PeopleSheetFlow: Equatable {
    var presented: PeopleSheet?
    private(set) var pending: PeopleSheet?

    mutating func open(_ sheet: PeopleSheet) {
        guard presented != sheet else { return }
        if presented == nil {
            presented = sheet
        } else {
            pending = sheet
            presented = nil
        }
    }

    mutating func close() {
        pending = nil
        presented = nil
    }

    /// Called once the sheet has gone; presents the one that was waiting.
    mutating func didDismiss() {
        guard presented == nil, let next = pending else { return }
        pending = nil
        presented = next
    }
}

/// The minimum and ideal sizes of the People sheets, capped to the window that presents them and to
/// the screen. The bases are in unzoomed points.
@MainActor
private enum PeopleSheetSize {
    static func minimum(window: CGSize?) -> CGSize { capped(CGSize(width: 480, height: 420), window: window) }
    static func ideal(window: CGSize?) -> CGSize { capped(CGSize(width: 560, height: 520), window: window) }

    private static func capped(_ base: CGSize, window: CGSize?) -> CGSize {
        TranscriberZoomWindowSizing.sheetContentSize(base: base, factor: TranscriberTheme.zoom.factor,
                                                screen: NSScreen.main?.visibleFrame.size, presenting: window)
    }
}

/// Reads the window in a body of its own. The closure that makes a sheet is no body, so a size read
/// there would stay as it was when the sheet opened.
private struct PeopleSettingsSheetFrame: ViewModifier {
    @PresentingWindowSize private var window

    func body(content: Content) -> some View {
        let minimum = PeopleSheetSize.minimum(window: window), ideal = PeopleSheetSize.ideal(window: window)
        content.frame(minWidth: minimum.width, idealWidth: ideal.width,
                      minHeight: minimum.height, idealHeight: ideal.height)
    }
}

/// The review sheet is as high as its content, so one meeting leaves no empty room and a long list
/// stops at the ideal height with its header and footer in view.
private struct PeopleReviewSheetFrame<Content: View>: View {
    @ViewBuilder let content: Content
    @PresentingWindowSize private var window

    var body: some View {
        let largest = PeopleReviewSheetLayout.largest(ideal: PeopleSheetSize.ideal(window: window), presenting: window)
        PeopleReviewSheetLayout(width: largest.width,
                                minimumHeight: rem(PeopleReviewSheetLayout.minimumHeight),
                                maximumHeight: largest.height) {
            content
        }
    }
}

/// The review sheet: as high as its content between a least and a largest height. A list inside it
/// that is longer scrolls, because it is offered the largest height and no more.
struct PeopleReviewSheetLayout: Layout {
    /// The height of the approved Review board, in points at 100 percent.
    static let minimumHeight: CGFloat = 156
    /// What a window smaller than the sheet still gives it, in points.
    static let leastRoom = CGSize(width: 480, height: 420)

    let width: CGFloat
    let minimumHeight: CGFloat
    let maximumHeight: CGFloat

    /// The ideal size, less where the window that presents the sheet is smaller.
    static func largest(ideal: CGSize, presenting: CGSize?) -> CGSize {
        guard let presenting else { return ideal }
        return CGSize(width: min(ideal.width, max(presenting.width, leastRoom.width)),
                      height: min(ideal.height, max(presenting.height, leastRoom.height)))
    }

    static func height(content: CGFloat, minimum: CGFloat, maximum: CGFloat) -> CGFloat {
        max(min(content, maximum), min(minimum, maximum))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let content = subviews.first?.sizeThatFits(ProposedViewSize(width: width, height: nil)).height ?? 0
        return CGSize(width: width, height: Self.height(content: content, minimum: minimumHeight, maximum: maximumHeight))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, anchor: .topLeading,
                              proposal: ProposedViewSize(width: bounds.width, height: bounds.height))
    }
}

/// Rows in the shape of the list after a short wait, so a quick read shows none and nothing blinks.
private struct PeopleLoadingRows: View {
    let label: String
    @State private var isShown = false

    var body: some View {
        TranscriberSkeletonRows(count: 5, height: .double, label: label)
            .opacity(isShown ? 1 : 0)
            .task {
                try? await Task.sleep(for: .milliseconds(300))
                isShown = true
            }
    }
}

/// The card every People section sits in, the same recipe as a Settings card.
struct PeopleCard<Content: View>: View {
    var inset: CGFloat = TranscriberTheme.spacing16
    @ViewBuilder let content: Content

    var body: some View {
        TranscriberCard(style: .inset, inset: inset) {
            VStack(alignment: .leading, spacing: 0) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// A compact page action. The fixed width lines the actions of a card up on one edge.
struct PeopleActionLabel: View {
    static var width: CGFloat { rem(128) }
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(TranscriberTheme.captionMedium())
            .transcriberCut(title)
            .padding(.horizontal, TranscriberTheme.spacing12)
            .frame(minWidth: Self.width, minHeight: TranscriberTheme.controlHeight)
    }
}

/// Initials in a neutral circle, so a long list has a shape to scan by.
struct PeopleMonogram: View {
    // token-exempt(stepValue): the monogram circle keeps its measured drawn diameter
    static var size: CGFloat { rem(32) }
    /// The person page header pairs the circle with a section title, so it uses the larger size.
    static var headerSize: CGFloat { rem(48) }
    let name: String
    var size: CGFloat = Self.size

    var body: some View {
        Text(initials)
            .font(size > Self.size ? TranscriberTheme.headline() : TranscriberTheme.captionMedium())
            .foregroundStyle(TranscriberTheme.textTertiary)
            // Two wide letters shrink a little rather than end in dots.
            .transcriberCut(initials)
            .minimumScaleFactor(0.7)
            .frame(width: size, height: size)
            .background(TranscriberTheme.surfacePrimary, in: Circle())
            .overlay { Circle().strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline) }
            .accessibilityHidden(true)
    }

    /// The first letter of the first two words; a name that is only an address or a number
    /// gives its first letter or digit.
    private var initials: String {
        let words = name.split(whereSeparator: { $0.isWhitespace })
        let letters = words.prefix(2).compactMap { word in word.first(where: { $0.isLetter || $0.isNumber }) }
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }
}

/// An error line with an icon, so the state does not rest on its color.
struct PeopleErrorLine: View {
    let message: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
            TranscriberIcon(.warning, size: TranscriberTheme.glyphSmall, weight: .state)
                .accessibilityHidden(true)
            Text(message)
                .font(TranscriberTheme.captionMedium())
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(TranscriberTheme.destructiveText)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - XCODE PREVIEW
#if DEBUG
#Preview("People", traits: .fixedLayout(width: 1225, height: 800)) {
    let library = SampleLibrary.preview()
    return PeopleView(appState: library.controller.appState, controller: library.controller)
}
#endif

// MARK: - PEOPLE VIEW METRICS
/// Where the approved People board stands its empty group, as a share of the free height.
private enum PeopleViewMetrics {
    /// The room the search glyph takes before its field.
    static var searchGlyphRoom: CGFloat { rem(26) }
    /// The narrowest search row that holds both chips with their words and a field of 120.
    static let searchChipsMinimumWidth: CGFloat = 400
    static let emptyCentre: CGFloat = 0.34
}
