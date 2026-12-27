// ───────────────────────────────────────────────────────────────
// MODULE: Models View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import FluidAudio
import Foundation
import TranscriberCore
import SwiftUI

struct ModelDownloadGenerationState: Equatable {
    private(set) var current: UUID?

    mutating func begin() -> UUID {
        let generation = UUID()
        current = generation
        return generation
    }

    func contains(_ generation: UUID) -> Bool {
        current == generation
    }

    @discardableResult
    mutating func clear(_ generation: UUID) -> Bool {
        guard current == generation else { return false }
        current = nil
        return true
    }
}

/// Runs one handed-in step and takes its result only while the choice it was made for
/// still stands, checked again when the step ends. True when the result was taken.
enum CurrentStepGate {
    @discardableResult
    @MainActor
    static func run<T>(stillCurrent: @MainActor () -> Bool,
                       step: @MainActor () async throws -> T,
                       onResult: @MainActor (T) -> Void) async rethrows -> Bool {
        let result = try await step()
        guard stillCurrent() else { return false }
        onResult(result)
        return true
    }
}

struct ModelsView: View {
    let appState: AppState
    let controller: TranscriberController
    /// Keeps the counts of one test's page apart from pages other tests draw at the same time.
    private let counterScope: String
    var pageQuery: Binding<String>? = nil
    /// The settings that match the page's query, listed under the matching models at this width.
    var settingsMatches: SettingsSectionMatches? = nil
    /// The dashboard sidebar the Command-K panel offers to show or hide. Absent outside the
    /// dashboard, so a page drawn on its own lists no sidebar row.
    @Environment(DashboardSidebarPresentation.self) private var dashboardSidebar: DashboardSidebarPresentation?

    private var nemotron35UpdateAvailable: Bool {
        get { appState.modelLibrary.nemotron35UpdateAvailable }
        nonmutating set { appState.modelLibrary.nemotron35UpdateAvailable = newValue }
    }
    private var downloadingModels: Set<String> {
        get { appState.modelLibrary.downloadingModels }
        nonmutating set { appState.modelLibrary.downloadingModels = newValue }
    }
    private var downloadProgress: [String: Double] {
        get { appState.modelLibrary.downloadProgress }
        nonmutating set { appState.modelLibrary.downloadProgress = newValue }
    }
    private var downloadMessages: [String: String] {
        get { appState.modelLibrary.downloadMessages }
        nonmutating set { appState.modelLibrary.downloadMessages = newValue }
    }
    private var downloadSnapshots: [String: ModelDownloadProgress] {
        get { appState.modelLibrary.downloadSnapshots }
        nonmutating set { appState.modelLibrary.downloadSnapshots = newValue }
    }
    private var downloadGenerations: [String: UUID] {
        get { appState.modelLibrary.downloadGenerations }
        nonmutating set { appState.modelLibrary.downloadGenerations = newValue }
    }
    private var downloadedModels: Set<String> {
        get { appState.modelLibrary.downloadedModels }
        nonmutating set { appState.modelLibrary.downloadedModels = newValue }
    }
    private var downloadTasks: [String: Task<Void, Never>] {
        get { appState.modelLibrary.downloadTasks }
        nonmutating set { appState.modelLibrary.downloadTasks = newValue }
    }
    @State private var modelToDelete: BackendOption?
    @State private var selectedParakeetModel: String
    @State private var selectedWhisperModel: String
    @State private var selectedBodhanCoreModel: String
    @State private var selectedBodhanFlexModel: String
    @State private var appleSpeechLanguageOptions: [AppleSpeechLanguageOption] = [.system]
    private var isLiveCaptionModelDownloaded: Bool {
        get { appState.modelLibrary.isLiveCaptionModelDownloaded }
        nonmutating set { appState.modelLibrary.isLiveCaptionModelDownloaded = newValue }
    }
    private var isDownloadingLiveCaptionModel: Bool {
        get { appState.modelLibrary.isDownloadingLiveCaptionModel }
        nonmutating set { appState.modelLibrary.isDownloadingLiveCaptionModel = newValue }
    }
    private var isCancellingLiveCaptionModelDownload: Bool {
        get { appState.modelLibrary.isCancellingLiveCaptionModelDownload }
        nonmutating set { appState.modelLibrary.isCancellingLiveCaptionModelDownload = newValue }
    }
    private var liveCaptionDownloadProgress: Double {
        get { appState.modelLibrary.liveCaptionDownloadProgress }
        nonmutating set { appState.modelLibrary.liveCaptionDownloadProgress = newValue }
    }
    private var liveCaptionDownloadTask: Task<Void, Never>? {
        get { appState.modelLibrary.liveCaptionDownloadTask }
        nonmutating set { appState.modelLibrary.liveCaptionDownloadTask = newValue }
    }
    private var liveCaptionDownloadGeneration: ModelDownloadGenerationState {
        get { appState.modelLibrary.liveCaptionDownloadGeneration }
        nonmutating set { appState.modelLibrary.liveCaptionDownloadGeneration = newValue }
    }
    @State private var showDeleteLiveCaptionModelConfirmation = false
    /// The details width a pull stands at, in unzoomed points, until the release stores it.
    @State private var detailsWidthPreview: CGFloat? = nil
    /// True while the details edge holds the keyboard, so a page monitor leaves the side arrows to it.
    @State private var detailsResizeFocused = false

    /// The details width the page follows: the pull's width while held, else the stored one.
    private var chosenDetailsWidth: CGFloat? {
        detailsWidthPreview
            ?? TranscriberPanelWidthStore.live.storedWidth(panel: TranscriberPanelWidthID.modelsDetails)
    }

    // Post-processor state
    private var downloadingPostProcModels: Set<String> {
        get { appState.modelLibrary.downloadingPostProcModels }
        nonmutating set { appState.modelLibrary.downloadingPostProcModels = newValue }
    }
    private var downloadProgressPostProc: [String: Double] {
        get { appState.modelLibrary.downloadProgressPostProc }
        nonmutating set { appState.modelLibrary.downloadProgressPostProc = newValue }
    }
    private var downloadedPostProcModels: Set<String> {
        get { appState.modelLibrary.downloadedPostProcModels }
        nonmutating set { appState.modelLibrary.downloadedPostProcModels = newValue }
    }
    private var downloadTasksPostProc: [String: Task<Void, Never>] {
        get { appState.modelLibrary.downloadTasksPostProc }
        nonmutating set { appState.modelLibrary.downloadTasksPostProc = newValue }
    }
    @State private var postProcModelToDelete: PostProcessorOption?
    @State private var postProcModelToUpdate: PostProcessorOption?
    @State private var nemotronToUpdate: BackendOption?
    @State private var bodhanVariantToDownload: BackendOption?

    // Cotypist
    @ObservedObject private var cotypist = CotypistSetup.shared
    @State private var cotypistModelToDelete: CotypistModel?

    // List
    @State private var list = ActivityListModel()
    /// The list owns no chat composer; the shared key handling still asks for one.
    @State private var chrome = MeetingsListChrome()
    /// The words of a section drawn on its own, where no page holds a search field for it.
    @State private var ownQuery = ""
    /// The words the list filters by: the page's one field where the Settings page holds it.
    private var query: String {
        get { queryBinding.wrappedValue }
        nonmutating set { queryBinding.wrappedValue = newValue }
    }
    private var queryBinding: Binding<String> { pageQuery ?? $ownQuery }
    /// Whether the full list stands. A search, a model another page asked for and a tour step
    /// that points at a row open it as well, so nothing that lands here loses its row.
    private var effectiveAllModels: Bool {
        if let preview = renderPreview.showsAllModels { return preview }
        var tourPointsAtRow = false
        if let target = appState.activeFeatureTourTarget {
            let rowTargets: Set<FeatureTourTarget> = [.appleSpeechCard, .parakeetFamilyCard, .bodhanFlexCard,
                                                      .experimentalModels, .streamingModels, .cleanupModels, .modelLibrary]
            tourPointsAtRow = rowTargets.contains(target)
        }
        return ModelsPageLayout.allModelsStand(
            showsAllModels: showsAllModels, queryIsEmpty: query.isEmpty,
            hasInitialSelection: initialSelection != nil, previewsDetails: renderPreview.showsDetails,
            tourPointsAtRow: tourPointsAtRow)
    }
    /// Whether the four job cards stand.
    private var isJobsMode: Bool { !effectiveAllModels }
    /// The comparison of two models stands over the job cards. A picture
    /// holds its own state of the comparison.
    private var effectiveCompare: Bool { showsModelsCompare || renderPreview.comparePreview != nil }
    /// The stored choice of every job, read from the one config.
    private var jobSnapshot: ModelsJobSnapshot { ModelsJobSnapshot.from(config: appState.config) }
    /// The measured runs the bars read. A picture holds its own invented runs.
    private var jobSpeedRuns: [String: [ModelSpeedRun]] {
        renderPreview.speedRuns ?? ModelSpeedStore.shared.runsByModel
    }
    /// The accuracy records the bars read. A picture holds its own invented records.
    private var jobAccuracyRecords: [ModelAccuracyRecord] {
        renderPreview.accuracyRecords ?? ModelAccuracyCatalog.published
    }
    /// The open job card, where a picture opens another.
    private var effectiveOpenJob: ModelsJob? { renderPreview.openJob ?? openJob }
    /// Whether the jobs details stand open as their own view in a picture.
    private var effectiveJobsDetails: Bool { jobsShowsDetails || renderPreview.jobDetails }
    @State private var scope: ModelsCategory?
    /// A row the next scroll brings to the middle of the list rather than just into view.
    @State private var pendingCenteredScroll: String?
    /// The details stand open as their own view. Only a page too narrow for the pane reads it.
    @State private var showsDetails = false
    /// The details are on screen in place of the list, so the category chip stands on their way back.
    @State private var detailsReplaceList = false
    /// The full list stands over the job cards. A search also opens it.
    @State private var showsAllModels = false
    /// The comparison of two models stands over the job cards.
    @State private var showsModelsCompare = false
    /// The job card that stands open. One card stands open at a time.
    @State private var openJob: ModelsJob? = .meetings
    /// The jobs whose table shows every row past the first four.
    @State private var expandedJobs: Set<ModelsJob> = []
    /// The details of the jobs page stand open as their own view, on a narrow page.
    @State private var jobsShowsDetails = false
    @Environment(\.modelsListInitialSelection) private var initialSelection
    @Environment(\.modelsRenderPreview) private var renderPreview
    @Environment(\.settingsKeyOwner) private var keyOwner

    init(appState: AppState, controller: TranscriberController, counterScope: String = "") {
        self.appState = appState
        self.controller = controller
        self.counterScope = counterScope

        let active = appState.selectedBackend
        _selectedParakeetModel = State(initialValue: BackendOption.parakeetFamily.contains(active) ? active.model : BackendOption.parakeetUnified.model)
        _selectedWhisperModel = State(initialValue: BackendOption.whisperFamily.contains(active) ? active.model : BackendOption.whisperSmall.model)
        let bodhan = BodhanModel(rawValue: active.model)
        _selectedBodhanCoreModel = State(initialValue: bodhan?.isCore == true ? active.model : BodhanModel.coreInt8.rawValue)
        _selectedBodhanFlexModel = State(initialValue: bodhan?.isCore == false ? active.model : BodhanModel.flexInt8.rawValue)
    }

    @State private var presentationCatalog = SettingsPresentationCatalog()

    var body: some View {
        settingsContent.environment(\.transcriberSettingDefinitions, presentationCatalog.definitions(for: controller))
    }

    /// The Models page is a section of the Settings page, whose one search field filters the list.
    /// The category menu stands above the list, or on the line of the way back while the details
    /// take the list's place. A section drawn on its own brings its own field.
    private var settingsContent: some View {
        SettingsPageLayout(
            search: SettingsPageSearch(placeholder: ModelsCopy.searchModelsPlaceholder, accessibilityLabel: ModelsCopy.searchModelsLabel,
                                       identifier: "models.search", text: queryBinding,
                                       scope: effectiveAllModels && !effectiveCompare && !detailsReplaceList ? AnyView(scopeMenu()) : nil)
        ) {
            modelsPage
        }
    }

    // MARK: - 1. LIST AND PANE

    /// Everything the keyboard, the panel, the pane and the bar read from one render.
    private struct ListState {
        let entries: [ModelsListEntry]
        let sections: [ModelsListLogic.Section]
        let order: [String]
        let selection: String?
        let entry: ModelsListEntry?
        let root: [TranscriberActionSection]
    }

    private var listState: ListState {
        let entries = listEntries
        let sections = ModelsListLogic.sections(entries, query: query, scope: scope)
        let order = ModelsListLogic.order(sections)
        let selection = list.selection.flatMap { order.contains($0) ? $0 : nil } ?? order.first
        let entry = ModelsListLogic.entry(selection, in: sections)
        return ListState(entries: entries, sections: sections, order: order, selection: selection, entry: entry,
                         root: actionSections(entry))
    }

    private var modelsPage: some View {
        dialogs(pageContent)
    }

    @ViewBuilder
    private var pageContent: some View {
        if effectiveCompare {
            comparePage
        } else if isJobsMode {
            jobsPage
        } else {
            listPageContent
        }
    }

    /// The comparison of two models on one minute of a saved recording.
    /// Use writes the final model of Meetings only, through the one setter.
    private var comparePage: some View {
        ModelsCompareView(appState: appState, controller: controller,
                          offered: ModelsCompareModel.offered(from: jobRows(.meetings)),
                          inUse: compareInUseModel,
                          onUseModel: { controller.setDefaultFinalModel(.local($0)) },
                          onExit: { showsModelsCompare = false },
                          preview: renderPreview.comparePreview)
    }

    /// The model the Meetings job uses, as a choice of the comparison.
    private var compareInUseModel: ModelsCompareModel? {
        let offered = ModelsCompareModel.offered(from: jobRows(.meetings))
        let snapshot = jobSnapshot
        let final: MeetingFinalModel? = snapshot.liveProducesFinalTranscript
            ? snapshot.liveFinalModel
            : MeetingFinalModel(id: snapshot.meetingsModelID)
        guard case .local(let option) = final else { return nil }
        return offered.first { $0.option == option } ?? offered.first { $0.option.model == option.model }
    }

    private var listPageContent: some View {
        let state = listState
        let definitions = presentationCatalog.definitions(for: controller)
        let catalogRevision = presentationCatalog.rebuildCount
        let chipSettings = rowChipSettings(from: definitions)
        let columnWidths = ModelsListRowLayout.columnWidths(for: state.entries)
        let cotypistStates = cotypistModelStates
        let cotypistProgress = cotypistDownloadProgress
        let queryWords = query
        let parakeetSelection = selectedParakeetModel
        let whisperSelection = selectedWhisperModel
        let bodhanCoreSelection = selectedBodhanCoreModel
        let bodhanFlexSelection = selectedBodhanFlexModel
        let speechLanguages = appleSpeechLanguageOptions
        let rowsHoldDetails = detailsReplaceList
        let settingsMatchesBox = settingsMatches.map(ModelsSettingsMatchesBox.init)
        let paneInputs = state.entry.map { entry in
            ModelsPaneInputs(
                entry: entry,
                selectedParakeetModel: parakeetSelection,
                selectedWhisperModel: whisperSelection,
                selectedBodhanCoreModel: bodhanCoreSelection,
                selectedBodhanFlexModel: bodhanFlexSelection,
                appleSpeechLanguageOptions: speechLanguages,
                detailsReplaceList: rowsHoldDetails,
                cotypistStates: cotypistStates,
                cotypistProgress: cotypistProgress,
                catalogRevision: catalogRevision
            )
        }
        func makeListInputs(width: CGFloat, opensDetails: Bool, factor: CGFloat) -> ModelsListInputs {
            listInputs(
                state: state, listWidth: width, opensDetails: opensDetails, factor: factor,
                query: queryWords, columnWidths: columnWidths, chipSettings: chipSettings,
                selectedParakeetModel: parakeetSelection, selectedWhisperModel: whisperSelection,
                selectedBodhanCoreModel: bodhanCoreSelection, selectedBodhanFlexModel: bodhanFlexSelection,
                cotypistStates: cotypistStates, settingsMatchesBox: settingsMatchesBox,
                catalogRevision: catalogRevision
            )
        }
        return GeometryReader { proxy in
            let factor = TranscriberTheme.zoom.factor
            let chosen = chosenDetailsWidth
            let beside = ModelsPageLayout.showsPaneBeside(width: proxy.size.width, factor: factor, chosenWidth: chosen)
            let replacesList = !beside && showsDetails && state.entry != nil && !state.sections.isEmpty
            Group {
                if state.sections.isEmpty {
                    noResults
                } else if beside {
                    HStack(spacing: 0) {
                        listColumn(makeListInputs(
                            width: ModelsPageLayout.listWidth(proxy.size.width, factor: factor, chosenWidth: chosen),
                            opensDetails: false, factor: factor))
                        Rectangle().fill(TranscriberTheme.listHairline).frame(width: 1).accessibilityHidden(true)
                        pane(state.entry, inputs: paneInputs,
                             leading: TranscriberFluidLength.columnGap.points(width: proxy.size.width))
                            .frame(width: ModelsPageLayout.paneWidth(proxy.size.width, factor: factor, chosenWidth: chosen))
                            .overlay(alignment: .leading) {
                                modelsDetailsDivider(pageWidth: proxy.size.width, factor: factor)
                            }
                    }
                } else if showsDetails, let entry = state.entry {
                    details(entry, inputs: paneInputs)
                } else {
                    listColumn(makeListInputs(width: proxy.size.width, opensDetails: true, factor: factor))
                }
            }
            .frame(maxWidth: rem(TranscriberPageGrid.wideColumn))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .preference(key: SettingsSectionMatchesNothingKey.self, value: !query.isEmpty && state.sections.isEmpty)
            .onChange(of: replacesList, initial: true) { _, replaces in detailsReplaceList = replaces }
            .transcriberKeyMonitor(isActive: keyOwner == .section,
                              takesSideArrows: !beside && query.isEmpty && !detailsResizeFocused) { command, focus in
                if detailsResizeFocused, command == .shortcut(.leftArrow) || command == .shortcut(.rightArrow) {
                    return false
                }
                return handle(command, focus: focus, state: state, beside: beside)
            }
        }
        .background(TranscriberTheme.backgroundBase)
        .settingsSectionActions(state.root)
        .settingsSectionBar(sectionBar(state))
        .onChange(of: state.order) { previous, current in
            list.selection = TranscriberListSelection.reconciled(state.selection, previousOrder: previous, newOrder: current)
        }
        .onChange(of: query) { _, words in
            list.selection = nil
            // A search is a question to the list, so a narrow page goes back to it.
            if !words.isEmpty {
                showsDetails = false
                // A search typed on the job page opens the full list with its results.
                showsAllModels = true
            }
        }
        .onChange(of: scope) { _, chosen in
            list.selection = nil
            if chosen != nil { showsDetails = false }
        }
        .onChange(of: state.selection) { _, selection in
            // The section list and a Settings search open Models on a category; the selected
            // row keeps that category in step, so returning to the page shows the same model.
            guard let entry = ModelsListLogic.entry(selection, in: state.sections),
                  appState.selectedModelsCategory != entry.category else { return }
            appState.selectedModelsCategory = entry.category
        }
        .onChange(of: appState.selectedModelsCategory) { _, category in open(category) }
        .task(id: ModelsTourScrollRequest(target: activeFeatureTourTarget, category: appState.selectedModelsCategory)) {
            let request = ModelsTourScrollRequest(target: activeFeatureTourTarget, category: appState.selectedModelsCategory)
            guard let target = request.scrollTarget,
                  let id = ModelsListLogic.entryID(for: target, entries: listEntries) else { return }
            await Task.yield()
            guard !Task.isCancelled else { return }
            scope = nil
            query = ""
            list.selection = id
            list.scrollTarget = id
            pendingCenteredScroll = id
            // This step points at a field of the pane, the others point at a row.
            showsDetails = target == .bodhanFlexCard
        }
        .task { await controller.medASRTerms.refresh() }
        .onAppear {
            controller.refreshSettingsModelAvailability(force: true)
            syncSelectionsFromActiveBackend()
            checkNemotron35Update()
            controller.checkCleanupModelUpdates()
            loadAppleSpeechLanguageOptions()
            // Words already in the field are what the person asked for, so appearing keeps them.
            if query.isEmpty { open(appState.selectedModelsCategory) }
            if !renderPreview.query.isEmpty { query = renderPreview.query }
            if let chosen = renderPreview.scope { scope = chosen }
            if let kind = initialSelection,
               let entry = listEntries.first(where: { $0.kind == kind && $0.category == appState.selectedModelsCategory }) {
                list.selection = entry.id
                list.scrollTarget = entry.id
                pendingCenteredScroll = entry.id
                showsDetails = renderPreview.showsDetails
            }
            revealRequestedModel()
        }
        .onChange(of: ModelsRevealRequest.shared.pending) { _, pending in
            if pending != nil { revealRequestedModel() }
        }
        .onChange(of: appState.modelLibrary.downloadedModels) { _, _ in
            checkNemotron35Update()
        }
        .onChange(of: appState.selectedBackend.model) { _, _ in
            syncSelectionsFromActiveBackend()
        }
    }

    /// Opens the full list, on one model where the caller names it.
    private func showAllModelsMode(selection entryID: String? = nil) {
        showsAllModels = true
        jobsShowsDetails = false
        if let entryID { list.selection = entryID }
    }

    /// Goes back to the four job cards, clearing the search that would hold the full
    /// list open over them.
    private func showJobs() {
        showsAllModels = false
        jobsShowsDetails = false
        query = ""
    }

    /// Selects the first model of a category, unless the selected one already belongs to it.
    private func open(_ category: ModelsCategory) {
        let state = listState
        if state.entry?.category == category { return }
        if scope != nil, scope != category { scope = nil }
        let sections = ModelsListLogic.sections(listEntries, query: "", scope: nil)
        guard let id = ModelsListLogic.firstEntryID(in: category, sections: sections) else { return }
        if !query.isEmpty { query = "" }
        list.selection = id
        list.scrollTarget = id
        pendingCenteredScroll = id
    }

    /// Selects the model another page asked for, its family's variant included, with the search
    /// and the scope cleared so its row is listed.
    private func revealRequestedModel() {
        let category = appState.selectedModelsCategory
        guard let modelID = ModelsRevealRequest.shared.take(for: category) else { return }
        // The model another page asked for stands in the full list, so open it there.
        showsAllModels = true
        switch ModelsListLogic.family(of: modelID) {
        case .parakeet: selectedParakeetModel = modelID
        case .whisper: selectedWhisperModel = modelID
        case .bodhanCore, .bodhanFlex: selectBodhanVariant(modelID)
        case nil: break
        }
        scope = nil
        query = ""
        // Clearing the search or the scope drops the selection on the next update, so choose after it.
        DispatchQueue.main.async {
            guard let id = ModelsListLogic.revealEntryID(modelID: modelID, category: category,
                                                         entries: listEntries) else { return }
            list.selection = id
            list.scrollTarget = id
            pendingCenteredScroll = id
            // The other page sent the person here for the buttons of this model.
            showsDetails = true
        }
    }

    /// The keys of the list and, on a narrow page, of the details that take its place.
    private func handle(_ command: TranscriberListCommand, focus: TranscriberKeyRouting.Focus,
                        state: ListState, beside: Bool) -> Bool {
        // The Settings page owns the Actions key. The page has no chat composer of its own,
        // so Ask goes where the Ask button of the Settings bar goes.
        if command == .shortcut(MeetingsBottomEdge.actionsShortcut) { return false }
        if command == .shortcut(MeetingsBottomEdge.askShortcut) {
            controller.showMeetingChatWindowIndex()
            return true
        }
        if beside || !showsDetails, !TranscriberContextMenuCoordinator.isAnyOpen, let settingsMatches,
           let step = settingsMatches.step(for: command, onLastRow: state.selection == state.order.last) {
            switch step {
            case .move(let index): settingsMatches.cursor.wrappedValue = index
            case .open(let index): settingsMatches.open(index)
            case .leave: return false
            }
            return true
        }
        if !beside, !TranscriberContextMenuCoordinator.isAnyOpen,
           let move = ModelsPageLayout.move(for: command, showsDetails: showsDetails, hasSelection: state.entry != nil,
                                            hasQuery: !query.isEmpty) {
            if move == .open, let entry = state.entry { openDetails(entry) } else { showsDetails = false }
            return true
        }
        return list.handle(command, focus: focus, order: state.order, root: state.root, chrome: chrome,
                           query: queryBinding) { _ in runPrimary(state.entry) }
    }

    private func openDetails(_ entry: ModelsListEntry) {
        list.selection = entry.id
        showsDetails = true
    }

    /// The details as their own view: the way back stays above them while they scroll, with the
    /// category chip at the far end of its line.
    private func details(_ entry: ModelsListEntry, inputs: ModelsPaneInputs?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: TranscriberTheme.spacing8) {
                Button { showsDetails = false } label: {
                    HStack(spacing: TranscriberTheme.spacing6) {
                        TranscriberIcon(.caretLeft, size: TranscriberTheme.glyphSmall)
                            .accessibilityHidden(true)
                        Text(ModelsCopy.allModels)
                            .font(TranscriberTheme.captionMedium())
                            .lineLimit(1)
                    }
                    .padding(.horizontal, TranscriberTheme.spacing10)
                }
                .buttonStyle(.transcriber(.quiet, size: .regular))
                .help(ModelsCopy.List.backToListHelp)
                .accessibilityIdentifier("models.details.back")
                Spacer(minLength: 0)
                scopeMenu()
            }
            // The caret stands on the pane's text line and the chip ends on it, 16 points from
            // each edge.
            .padding(.leading, TranscriberTheme.spacing6)
            .padding(.trailing, TranscriberTheme.spacing16)
            .padding(.vertical, TranscriberTheme.spacing8)
            .background(TranscriberTheme.backgroundBase)
            Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1).accessibilityHidden(true)
            pane(entry, inputs: inputs)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    /// No model for this search and category, over the whole page and without an empty pane.
    private var noResults: some View {
        TranscriberEmptyState(symbol: "magnifyingglass", title: ModelsCopy.List.noMatchingModels,
                              detail: scope == nil ? ModelsCopy.List.noMatchingDetailAll
                                  : ModelsCopy.List.noMatchingDetailScope) {
            if !query.isEmpty {
                Button { query = "" } label: { TranscriberButtonLabel(ModelsCopy.List.clearSearch) }
                    .buttonStyle(.transcriber(.secondary, size: .regular))
            }
            if scope != nil {
                Button { scope = nil } label: { TranscriberButtonLabel(ModelsCopy.List.showAllCategoriesButton) }
                    .buttonStyle(.transcriber(.secondary, size: .regular))
            }
        }
        .padding(.horizontal, rem(TranscriberPageGrid.gutter))
        .transcriberEmptyPlacement()
    }

    /// The category chip.
    private func scopeMenu() -> some View {
        var rows: [TranscriberAction] = [
            TranscriberAction(id: "category-all", title: ModelsCopy.allCategories, symbol: "square.grid.2x2",
                         mark: scope == nil ? .on : .off) { scope = nil },
        ]
        for category in visibleCategories {
            rows.append(TranscriberAction(id: "category-\(category.rawValue)", title: category.title, symbol: "square.grid.2x2",
                                     mark: scope == category ? .on : .off) { scope = category })
        }
        let sections = [TranscriberActionSection(id: "models-categories", actions: rows, kind: .radio)]
        return TranscriberMenuTrigger(itemID: "models.scope", title: "Category, \(scope?.title ?? ModelsCopy.allCategories)",
                                 sections: sections, keepsSectionTitles: true,
                                 help: ModelsCopy.List.showEveryCategoryHelp, variant: .list) {
            TranscriberScopeChipLabel(title: scope?.title ?? ModelsCopy.allCategories)
                .transcriberScopeChip()
        }
        .accessibilityLabel("Category, \(scope?.title ?? ModelsCopy.allCategories)")
        .accessibilityIdentifier("models.scope")
    }

    /// Cotypist shows only in builds that bundle it, from the availability the Settings check
    /// keeps; the open category always shows, so a link to it never lands on nothing.
    private var visibleCategories: [ModelsCategory] {
        ModelsCategory.allCases.filter {
            $0 != .cotypist || appState.settingsModelAvailability.cotypistAvailable || appState.selectedModelsCategory == .cotypist
        }
    }

    /// The settings definitions snapshots a Models row needs for its chip values.
    private func rowChipSettings(from definitions: [TranscriberSetting]) -> [String: ModelsRowChipResolver.SettingState] {
        var settings: [String: ModelsRowChipResolver.SettingState] = [:]
        for id in ModelsRowChipResolver.settingControlIDs {
            guard let definition = definitions.first(where: { $0.id == id }) else { continue }
            let snapshot = definition.snapshot(config: appState.config, source: .manualUI)
            settings[id] = ModelsRowChipResolver.SettingState(
                current: snapshot.current,
                choices: snapshot.choices.map { ModelsRowChipResolver.Choice(id: $0.id, label: $0.label) },
                unavailableIDs: Set(snapshot.unavailable.keys)
            )
        }
        return settings
    }

    /// The chips a row draws, with its current setting values and selected variant.
    private func rowChips(
        for entry: ModelsListEntry,
        settings: [String: ModelsRowChipResolver.SettingState]
    ) -> [ModelsRowChipResolver.Chip] {
        let option = entry.option ?? ModelsRowChipResolver.resolvedOption(for: entry)
        var context = ModelsRowChipResolver.Context(settings: settings)
        if let option {
            if option.backend == BackendOption.bodhanFlex.backend {
                let isCore = BodhanModel(rawValue: option.model)?.isCore ?? true
                context.selectedBodhanModel = isCore ? selectedBodhanCoreModel : selectedBodhanFlexModel
            }
            // Read after the variant is known, so a download of the selected variant also holds
            // the Precision chip.
            context.isDownloading = downloadingModels.contains(option.model)
                || (context.selectedBodhanModel.map { downloadingModels.contains($0) } ?? false)
            context.incompatibilityReason = option.incompatibilityReason()
        }
        return ModelsRowChipResolver.chips(for: entry, option: option, context: context)
    }

    /// The Bodhan variant a precision chip selects, mirroring the pane's Pickers. A variant on
    /// disk selects at once; a missing one waits for the download confirmation before it starts.
    private func chooseBodhanVariant(_ model: String) {
        guard let option = BackendOption.bodhanFamily.first(where: { $0.model == model }) else { return }
        let current = BodhanModel(rawValue: model)?.isCore == true ? selectedBodhanCoreModel : selectedBodhanFlexModel
        switch ModelsRowChipResolver.precisionChoice(for: model, currentSelection: current,
                                                     downloaded: downloadedModels) {
        case .unchanged:
            break
        case .select(let model):
            selectBodhanVariant(model)
        case .confirmDownload:
            bodhanVariantToDownload = option
        }
    }

    private func selectBodhanVariant(_ model: String) {
        if BodhanModel(rawValue: model)?.isCore == true {
            selectedBodhanCoreModel = model
        } else {
            selectedBodhanFlexModel = model
        }
    }

    /// The cotypist states the rows and the pane read. Cotypist publishes through ObservableObject,
    /// so its values reach the shells as inputs.
    private var cotypistModelStates: [CotypistModel: CotypistSetup.ModelState] {
        Dictionary(uniqueKeysWithValues: CotypistModel.allCases.map { model in
            (model, cotypist.state(of: model))
        })
    }

    private var cotypistDownloadProgress: [CotypistModel: ModelsCotypistProgress] {
        cotypist.downloadSnapshots.mapValues { ModelsCotypistProgress($0) }
    }

    private func listInputs(
        state: ListState,
        listWidth: CGFloat,
        opensDetails: Bool,
        factor: CGFloat,
        query: String,
        columnWidths: ModelsListColumnWidths,
        chipSettings: [String: ModelsRowChipResolver.SettingState],
        selectedParakeetModel: String,
        selectedWhisperModel: String,
        selectedBodhanCoreModel: String,
        selectedBodhanFlexModel: String,
        cotypistStates: [CotypistModel: CotypistSetup.ModelState],
        settingsMatchesBox: ModelsSettingsMatchesBox?,
        catalogRevision: Int
    ) -> ModelsListInputs {
        // Below the page's list minimum a two word state takes two lines and the name keeps the rest.
        let compact = listWidth < TranscriberPageGrid.mainListMinimum * factor
        let markWidth = columnWidths.mark
        // The room the rows get: the list less its own inset and a scroll bar that always shows.
        let scrollBar = systemScrollBarWidth
        let rowsWidth = listWidth - 2 * TranscriberTheme.spacing6 - scrollBar
        func showsBadge(_ entry: ModelsListEntry) -> Bool {
            isRecommended(entry) && ModelsRecommendedLogic.repeatsInRow(
                title: entry.title, width: listWidth / factor)
        }
        let recommendedIDs = Set(state.entries.filter(showsBadge).map(\.id))
        func nameWidth(_ entry: ModelsListEntry, mark: CGFloat?) -> CGFloat {
            ModelsNameLayout.columnWidth(listWidth: rowsWidth, markWidth: mark, size: entry.size,
                                         showsRecommended: recommendedIDs.contains(entry.id),
                                         hasChips: !rowChips(for: entry, settings: chipSettings).isEmpty,
                                         hasCaret: opensDetails)
        }
        let showsMakers = ModelsListRowLayout.showsMakerColumn(listWidth: listWidth, factor: factor)
        let wideNames: [String: CGFloat]? = compact
            ? Dictionary(uniqueKeysWithValues: state.entries.map { entry in
                (entry.id, nameWidth(entry, mark: markWidth))
            })
            : nil
        // The names say what the marks say, so the marks leave before a word of a name is cut.
        let showsMarks = !compact || state.entries.allSatisfy { entry in
            ModelsNameLayout.wordsFit(entry.title, width: wideNames?[entry.id] ?? 0,
                                      measure: ModelsNameLayout.textWidth)
        }
        let nameWidths: [String: CGFloat]?
        if let wideNames {
            nameWidths = showsMarks ? wideNames : Dictionary(uniqueKeysWithValues: state.entries.map { entry in
                (entry.id, nameWidth(entry, mark: nil))
            })
        } else {
            nameWidths = nil
        }
        let listMatches = settingsMatchesBox?.matches
        return ModelsListInputs(
            entries: state.entries, sections: state.sections, order: state.order, selection: state.selection,
            query: query, opensDetails: opensDetails, compact: compact, showsMakers: showsMakers,
            showsMarks: showsMarks, recommendedIDs: recommendedIDs, nameWidths: nameWidths,
            markWidth: markWidth,
            makerWidth: showsMakers ? columnWidths.maker : nil,
            sizeWidth: showsMakers ? columnWidths.size : nil,
            chipSettings: chipSettings,
            selectedParakeetModel: selectedParakeetModel,
            selectedWhisperModel: selectedWhisperModel,
            selectedBodhanCoreModel: selectedBodhanCoreModel,
            selectedBodhanFlexModel: selectedBodhanFlexModel,
            cotypistStates: cotypistStates,
            settingsMatches: settingsMatchesBox,
            settingsMatchCursor: listMatches?.cursor.wrappedValue,
            settingsMatchTargetID: listMatches?.targetID,
            settingsMatchWidth: settingsMatchesBox.map { _ in listWidth - 2 * TranscriberTheme.spacing16 },
            catalogRevision: catalogRevision
        )
    }

    private func listColumn(_ inputs: ModelsListInputs) -> some View {
        ModelsListShell(inputs: inputs, counterScope: counterScope) { inputs in
            listContent(inputs)
        }
        .equatable()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func listContent(_ inputs: ModelsListInputs) -> some View {
        let terms = TranscriberSearchHighlightLogic.terms(in: inputs.query)
        return ScrollViewReader { proxy in
            SidebarFadingScroll(surface: TranscriberTheme.backgroundBase,
                                cue: .words(leadingInset: TranscriberTheme.spacing16),
                                keepsSystemScroller: true,
                                // The matching settings draw whatever the cue covers, so it
                                // stands only over a list of models alone.
                                cuesAbove: inputs.settingsMatches == nil) {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(inputs.sections.enumerated()), id: \.element.id) { index, section in
                        TranscriberListSectionHeader(title: section.title, style: .prominent, showsDivider: index > 0)
                            // A heading and its rule leave with the first row, so none stands alone over "More below".
                            .modifier(SidebarWholeRow(room: section.entries.first.map {
                                ModelsListRowLayout.drawnHeight($0, makerWidth: inputs.makerWidth,
                                                                nameWidth: inputs.nameWidths?[$0.id])
                            } ?? 0))
                        ForEach(section.entries) { entry in
                            let actions = entryActions(entry)
                            ModelsListRow(entry: entry,
                                          isSelected: inputs.selection == entry.id && inputs.settingsMatchCursor == nil,
                                          primaryLabel: primaryAction(for: entry)?.title,
                                          chips: rowChips(for: entry, settings: inputs.chipSettings),
                                          controller: controller,
                                          onChooseBodhanVariant: { model in chooseBodhanVariant(model) },
                                          onSelect: {
                                              list.selection = entry.id
                                              // The next arrow then scrolls, also back to the old target.
                                              list.scrollTarget = nil
                                          },
                                          onActivate: {
                                              list.selection = entry.id
                                              runPrimary(entry)
                                          },
                                          showsRecommended: inputs.recommendedIDs.contains(entry.id),
                                          searchTerms: terms,
                                          onShowDetails: inputs.opensDetails ? { openDetails(entry) } : nil,
                                          compact: inputs.compact,
                                          markWidth: inputs.markWidth,
                                          showsGlyph: inputs.showsMarks,
                                          nameWidth: inputs.nameWidths?[entry.id],
                                          makerWidth: inputs.makerWidth,
                                          sizeWidth: inputs.sizeWidth)
                            .transcriberItemContextMenu(
                                itemID: entry.id,
                                title: entry.title,
                                sections: actions.isEmpty ? [] : [TranscriberActionSection(id: "model", title: entry.title, actions: actions)],
                                isEnabled: !actions.isEmpty,
                                onSelect: { list.selection = entry.id }
                            )
                            .id(entry.id)
                            // The tour's ring stands outside what it measures, so it measures the
                            // row drawn in a little and closes inside the window.
                            .background {
                                Color.clear
                                    .padding(.horizontal, TranscriberTheme.spacing4)
                                    .featureTourTarget(tourTarget(for: entry, in: inputs.entries))
                            }
                            // A row the window would cut waits until it stands whole.
                            .modifier(SidebarWholeRow())
                        }
                    }
                    if let matches = inputs.settingsMatches?.matches {
                        matches.content(inputs.settingsMatchWidth ?? 0)
                            .padding(.horizontal, TranscriberTheme.spacing10)
                    }
                }
                .padding(.horizontal, TranscriberTheme.spacing6)
                .padding(.top, TranscriberTheme.spacing4)
                .padding(.bottom, TranscriberTheme.spacing12)
            }
            .onChange(of: ModelsListPosition(selection: list.selection, target: list.scrollTarget)) { previous, position in
                guard let target = position.target, target != previous.target else { return }
                // Arrow keys move the list as little as they must; a jump to a category or a
                // tour step brings its row to the middle.
                if pendingCenteredScroll == target {
                    proxy.scrollTo(target, anchor: .center)
                } else {
                    show(target, from: previous.selection, in: inputs.order, with: proxy)
                }
                pendingCenteredScroll = nil
            }
            .onChange(of: inputs.settingsMatchTargetID) { _, target in
                if let target {
                    proxy.scrollTo(target)
                } else if let row = inputs.selection {
                    // Back from the settings under the list, so from below.
                    show(row, from: row, in: inputs.order, with: proxy)
                }
            }
            // A model picked with the pointer takes the keys back from the settings.
            .onChange(of: list.selection) { inputs.settingsMatches?.matches.cursor.wrappedValue = nil }
            .onAppear {
                // The first row needs no scroll, which would cut the heading above it. Any other
                // rests mid list, clear of both fades.
                guard let target = list.scrollTarget ?? inputs.selection, target != inputs.order.first else { return }
                proxy.scrollTo(target, anchor: .center)
            }
        }
    }

    /// Brings the chosen row into view and keeps it clear of the cue over the list.
    private func show(_ target: String, from previous: String?, in order: [String], with proxy: ScrollViewProxy) {
        let reveal = ModelsListLogic.reveal(target, from: previous, in: order)
        guard reveal.id != target else { return proxy.scrollTo(target, anchor: reveal.anchor) }
        // The row itself first, for one that is far off, then the row before it for the room.
        proxy.scrollTo(target)
        DispatchQueue.main.async { proxy.scrollTo(reveal.id) }
    }

    /// The tour steps that point at a model now point at its row: the step's card shows in the
    /// pane once the row is selected.
    private func tourTarget(for entry: ModelsListEntry, in entries: [ModelsListEntry]) -> FeatureTourTarget? {
        for target in [FeatureTourTarget.appleSpeechCard, .parakeetFamilyCard, .experimentalModels, .streamingModels, .cleanupModels]
        where ModelsListLogic.entryID(for: target, entries: entries) == entry.id {
            return target
        }
        return nil
    }

    /// The width a scroll bar that always shows takes from its column.
    private var systemScrollBarWidth: CGFloat {
        NSScroller.preferredScrollerStyle == .legacy
            ? NSScroller.scrollerWidth(for: .regular, scrollerStyle: .legacy) : 0
    }

    /// The details of `entry` in the column its caller sizes.
    @ViewBuilder
    private func pane(_ entry: ModelsListEntry?, inputs: ModelsPaneInputs?,
                      leading: CGFloat = TranscriberTheme.spacing16) -> some View {
        if let entry, let inputs {
            ModelsPaneColumn(leading: leading) {
                ModelsPaneShell(inputs: inputs, counterScope: counterScope) { inputs in
                    paneContent(inputs)
                }
                .equatable()
            }
            .id(entry.id)
        } else {
            Color.clear.frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func paneContent(_ inputs: ModelsPaneInputs) -> some View {
        let entry = inputs.entry
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            paneHeader(entry).modifier(SidebarWholeRow())
            // Above the facts and fields, so the cause and Retry download need no scroll.
            if let message = paneFailureMessage(entry) { downloadStoppedNotice(message) }
            if case .hosted(let model) = entry.kind,
               model.uses.contains(where: { $0.settingID == appState.meetingModels.consentSettingID }) {
                MistralConsentNotice(onConfirm: controller.confirmHostedSetting,
                                     onCancel: { appState.meetingModels.consentSettingID = nil })
            }
            paneBody(entry)
        }
    }

    /// The name takes the pane's width. The Recommended badge follows it when both fit on one
    /// line, and otherwise the word joins the line under the name, so no badge breaks a name.
    /// That line wraps between two facts rather than cut a word.
    @ViewBuilder
    private func paneHeader(_ entry: ModelsListEntry) -> some View {
        if isRecommended(entry) {
            ViewThatFits(in: .horizontal) {
                wrappingPaneHeader(entry, showsBadge: true)
                wrappingPaneHeader(entry, showsRecommended: true)
            }
        } else {
            wrappingPaneHeader(entry)
        }
    }

    private func paneTitleInk(_ entry: ModelsListEntry) -> Color {
        entry.status == .incompatible || entry.status == .unavailable
            ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary
    }

    /// The shared pane header's face with a second line for its subtitle, which the shared one
    /// holds to a single line. The badge stands after the name, or the word in the line under it.
    private func wrappingPaneHeader(_ entry: ModelsListEntry, showsRecommended: Bool = false,
                                    showsBadge: Bool = false) -> some View {
        HStack(alignment: .center, spacing: TranscriberTheme.spacing10) {
            ModelsGlyph(logo: entry.logo, title: entry.title, size: ModelsViewMetrics.paneGlyph)
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: TranscriberTheme.spacing8) {
                    Text(entry.title)
                        .font(TranscriberTheme.paneTitle())
                        .foregroundStyle(paneTitleInk(entry))
                        .lineLimit(2)
                        .paneLineBox(15)
                        .accessibilityAddTraits(.isHeader)
                    if showsBadge {
                        TranscriberBadge(text: ModelsRecommendedLogic.title, tone: .neutral,
                                    neutralInk: TranscriberTheme.textSecondary)
                            .fixedSize()
                    }
                }
                .padding(.bottom, TranscriberTheme.spacing2)
                ModelsPaneSubtitle(
                    facts: ModelsListLogic.paneSubtitleFacts(entry, showsRecommended: showsRecommended),
                    place: ModelsListLogic.panePlace(entry))
                    .paneLineBox(12)
            }
        }
    }

    private func isRecommended(_ entry: ModelsListEntry) -> Bool {
        switch entry.kind {
        case .backend(let model), .liveBackend(let model):
            return BackendOption.all.first { $0.model == model }?.recommended ?? false
        case .cotypist(let raw):
            return CotypistModel(rawValue: raw)?.isRecommended ?? false
        default:
            return false
        }
    }

    /// The full language name Apple Speech resolves for its System choice or a chosen locale.
    private var resolvedAppleSpeechLanguageName: String {
        let identifier = appState.config.resolvedAppleSpeechLanguage
        if identifier == AppleSpeechLanguageOption.systemIdentifier {
            let locale = Locale.current
            return locale.localizedString(forIdentifier: locale.identifier) ?? locale.identifier
        }
        return appleSpeechLanguageOptions.first { $0.id == identifier }?.label
            ?? Locale.current.localizedString(forIdentifier: identifier) ?? identifier
    }

    /// Size and state between two hairlines, as the People pane draws its facts. `statusText`
    /// replaces the word of a model that is on this Mac and not in use here.
    private func paneFacts(_ entry: ModelsListEntry, statusText: String? = nil, extra: [(String, String)] = []) -> some View {
        let ownWord = entry.status == .downloaded || entry.status == .available
        let state = ownWord ? statusText ?? entry.status.paneLabel : entry.status.paneLabel
        return ModelsPaneFacts(rows: [(ModelsCopy.Pane.sizeLabel, ModelsDownloadLogic.sizeText(entry.size)), (ModelsCopy.Pane.statusLabel, state)] + extra)
    }

    @ViewBuilder
    private func paneBody(_ entry: ModelsListEntry, showsActionButtons: Bool = true,
                          jobFacts: JobPaneFacts? = nil) -> some View {
        switch entry.kind {
        case .backend(let model):
            if let option = BackendOption.all.first(where: { $0.model == model }) {
                dictationCard(option, entry: entry, showsActionButtons: showsActionButtons, jobFacts: jobFacts)
            }
        case .family(let family):
            switch family {
            case .parakeet:
                familyCard(
                    entry: entry,
                    subtitle: ModelsCopy.Pane.parakeetSubtitle,
                    defaultBadge: ModelsCopy.Pane.parakeetDefaultBadge,
                    selection: $selectedParakeetModel,
                    options: BackendOption.compatibleOptions(BackendOption.parakeetFamily),
                    showsActionButtons: showsActionButtons,
                    jobFacts: jobFacts
                )
                .id(FeatureTourTarget.parakeetFamilyCard.rawValue)
            case .whisper:
                familyCard(
                    entry: entry,
                    subtitle: ModelsCopy.Pane.whisperSubtitle,
                    defaultBadge: ModelsCopy.Pane.whisperDefaultBadge,
                    selection: $selectedWhisperModel,
                    options: BackendOption.compatibleOptions(BackendOption.whisperFamily),
                    showsActionButtons: showsActionButtons,
                    jobFacts: jobFacts
                )
            case .bodhanCore:
                bodhanCard(entry: entry, selection: $selectedBodhanCoreModel, isCore: true,
                           showsActionButtons: showsActionButtons, jobFacts: jobFacts)
            case .bodhanFlex:
                bodhanCard(entry: entry, selection: $selectedBodhanFlexModel, isCore: false,
                           showsActionButtons: showsActionButtons, jobFacts: jobFacts)
                    .id(FeatureTourTarget.bodhanFlexCard.rawValue)
            }
        case .liveBackend(let model):
            if let option = BackendOption.all.first(where: { $0.model == model }) {
                liveBackendCard(option, entry: entry, showsActionButtons: showsActionButtons, jobFacts: jobFacts)
            }
        case .liveCaption:
            liveCaptionModelCard(entry: entry, showsActionButtons: showsActionButtons, jobFacts: jobFacts)
        case .hosted(let model):
            hostedCard(model, entry: entry, showsActionButtons: showsActionButtons, jobFacts: jobFacts)
        case .gemma(let raw, let forQuill):
            if let model = Gemma4LiteRTModel(rawValue: raw) {
                gemmaCleanupModelCard(model, entry: entry, forQuill: forQuill)
            }
        case .postProcessor(let id):
            if let option = PostProcessorOption.all.first(where: { $0.id == id }) {
                postProcModelCard(option, entry: entry)
            }
        case .cotypist(let raw):
            if let model = CotypistModel(rawValue: raw) {
                cotypistModelCard(model, entry: entry)
            }
        case .comingSoon(let model):
            if let option = BackendOption.comingSoon.first(where: { $0.model == model }) {
                ModelsPaneText(option.description, muted: true)
                paneFacts(entry)
                ModelsPaneText(ModelsCopy.Pane.comingSoon, muted: true)
            }
        case .unavailableDownload(let model):
            if let option = BackendOption.incompatibleDownloadedOptions(downloadedModels).first(where: { $0.model == model }) {
                ModelsPaneText(option.incompatibilityReason() ?? ModelsCopy.Pane.thisMacCannotRun, muted: true)
                paneFacts(entry)
                HStack(spacing: TranscriberTheme.spacing8) {
                    modelDeleteButton("Delete \(option.label)") { modelToDelete = option }
                        .disabled(!controller.canModifyModelFiles || appState.pendingModelFileOperations[option.model] != nil)
                }
                modelOperationFailure(for: option.model)
            }
        }
    }

    /// A hosted model has no size and no files: its state, what it is used for and the button that
    /// connects or uses it. The line under its name says where the audio goes.
    private func hostedCard(_ model: ModelsHostedModel, entry: ModelsListEntry,
                            showsActionButtons: Bool = true, jobFacts: JobPaneFacts? = nil) -> some View {
        let used = ModelsHostedLogic.uses(of: model, config: appState.config)
        let buttons = hostedButtons(model)
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            ModelsPaneText(entry.summary)
            if let jobFacts {
                ModelsJobFactsGrid(facts: jobFacts, variantText: nil, hasVariantControl: false) { EmptyView() }
            } else {
                ModelsPaneFacts(rows: [
                    (ModelsCopy.Pane.statusLabel, entry.status.paneLabel),
                    (ModelsCopy.Pane.usedForLabel, ModelsHostedLogic.usedForValue(used)),
                ])
            }
            // The plain word Use says what it sets before it is pressed.
            if let first = buttons.first, first.title == ModelsHostedLogic.useTitle, let use = first.use {
                ModelsPaneText("Use sets it for \(use.purpose).", muted: true)
            }
            if showsActionButtons {
                inspectorActionGroups(buttons.enumerated().map { index, button in
                    ModelsInspectorButton(id: button.id, title: button.title, prominent: index == 0,
                                          isEnabled: button.isEnabled, reason: button.reason,
                                          perform: { runHosted(button, entryID: entry.id) })
                })
            }
        }
        .modelFormGroup()
    }

    /// A dictation model with its own card: Apple Speech, Phonon, MedASR, Cohere and the
    /// experimental models.
    @ViewBuilder
    private func dictationCard(_ option: BackendOption, entry: ModelsListEntry,
                               showsActionButtons: Bool = true, jobFacts: JobPaneFacts? = nil) -> some View {
        if entry.isExperimental, !appState.selectedPostProcessorBackend.isCompatible(with: option) {
            modelCard(
                option: option,
                entry: entry,
                downloadedLabel: ModelsCopy.Pane.usedForCleanup,
                activationDisabledReason: ModelsCopy.Pane.unavailableGemmaCleanup,
                showsActionButtons: showsActionButtons,
                jobFacts: jobFacts
            )
        } else if option.isSystemManaged {
            modelCard(option: option, entry: entry, downloadedLabel: ModelsCopy.available,
                      showsActionButtons: showsActionButtons, jobFacts: jobFacts)
                .id(FeatureTourTarget.appleSpeechCard.rawValue)
        } else {
            modelCard(option: option, entry: entry, showsActionButtons: showsActionButtons, jobFacts: jobFacts)
        }
    }

    /// A Live meetings model: Apple Speech or a streaming backend, set active as the live
    /// caption backend rather than as the dictation model.
    @ViewBuilder
    private func liveBackendCard(_ option: BackendOption, entry: ModelsListEntry,
                                 showsActionButtons: Bool = true, jobFacts: JobPaneFacts? = nil) -> some View {
        if let liveBackend = liveCaptionBackend(for: option) {
            modelCard(
                option: option,
                entry: entry,
                isActive: isLiveBackendActive(liveBackend),
                onSetActive: { setLiveBackend(liveBackend) },
                description: option.isSystemManaged
                    ? ModelsCopy.Pane.liveBackendDescription
                    : nil,
                downloadedLabel: option.isSystemManaged ? ModelsCopy.available : ModelsCopy.downloaded,
                showsActionButtons: showsActionButtons,
                jobFacts: jobFacts
            )
        }
    }

    private func liveCaptionBackend(for option: BackendOption) -> MeetingLiveCaptionBackend? {
        option.isSystemManaged ? .appleSpeech : MeetingLiveCaptionBackend(rawValue: option.backend)
    }

    private func isLiveBackendActive(_ backend: MeetingLiveCaptionBackend) -> Bool {
        appState.config.enableLiveStreamingPartials && appState.config.resolvedMeetingLiveCaptionBackend == backend
    }

    private func setLiveBackend(_ backend: MeetingLiveCaptionBackend) {
        controller.updateConfig {
            $0.meetingLiveCaptionBackend = backend.rawValue
            $0.enableLiveStreamingPartials = true
        }
    }

    /// The summary services a person can choose, as the Meetings settings offer them.
    private var summaryOptions: [MeetingSummaryBackendOption] {
        MeetingSummaryBackendOption.selectable(
            config: appState.config,
            selected: appState.selectedMeetingSummaryBackend,
            claudeCodeAvailable: appState.settingsModelAvailability.claudeCodeAvailable)
    }

    /// The choices of one job, in table order.
    private func jobRows(_ job: ModelsJob) -> [ModelsJobRow] {
        ModelsJobsLogic.rows(entries: listEntries, job: job, snapshot: jobSnapshot,
                             summaryOptions: summaryOptions, config: appState.config)
    }

    private func jobIsExpanded(_ job: ModelsJob) -> Bool {
        expandedJobs.contains(job) || (renderPreview.showsAllJobRows && effectiveOpenJob == job)
    }

    private func visibleJobRows(_ job: ModelsJob) -> [ModelsJobRow] {
        ModelsJobsLogic.visibleRows(jobRows(job), expanded: jobIsExpanded(job))
    }

    /// The row the pane shows: a picture choice first, then the chosen row, then the model in use.
    private func selectedJobRow(_ job: ModelsJob) -> ModelsJobRow? {
        let rows = jobRows(job)
        if job == effectiveOpenJob, let kind = renderPreview.jobSelectionKind,
           let row = rows.first(where: { $0.entry?.kind == kind }) { return row }
        if let selection = list.selection,
           let row = rows.first(where: { $0.id == selection || $0.entry?.id == selection }) { return row }
        return rows.first(where: { ModelsJobsLogic.isInUse($0, job: job, snapshot: jobSnapshot) }) ?? rows.first
    }

    private func selectJobRow(_ row: ModelsJobRow, job: ModelsJob, opensDetails: Bool) {
        list.selection = row.id
        if opensDetails { jobsShowsDetails = true }
    }

    /// Whether the browsed variant of a row stands ready to take this job: downloaded
    /// or built in, compatible, and clear of the cleanup block on experimental models.
    private func canUseLocally(_ entry: ModelsListEntry, job: ModelsJob) -> Bool {
        guard let option = browsedOption(for: entry), option.incompatibilityReason() == nil,
              !downloadingModels.contains(option.model),
              downloadedModels.contains(option.model) || option.isSystemManaged else { return false }
        if job == .dictation, entry.isExperimental,
           !appState.selectedPostProcessorBackend.isCompatible(with: option) { return false }
        return true
    }

    /// Opens one card and closes the others, with the model in use chosen in the pane.
    private func toggleJob(_ job: ModelsJob) {
        if renderPreview.openJob == nil, openJob == job {
            openJob = nil
            return
        }
        openJob = job
        let rows = jobRows(job)
        if let row = rows.first(where: { ModelsJobsLogic.isInUse($0, job: job, snapshot: jobSnapshot) }) ?? rows.first {
            list.selection = row.id
        }
    }

    /// The variant a family row browses, or the option a backend row names.
    private func browsedOption(for entry: ModelsListEntry) -> BackendOption? {
        switch entry.kind {
        case .backend(let model), .liveBackend(let model):
            return BackendOption.all.first { $0.model == model }
        case .family(let family):
            let (options, selection) = familyOptions(family)
            return options.first { $0.model == selection.wrappedValue } ?? options.first
        default:
            return nil
        }
    }

    /// The model a row scores belong to: the browsed variant of a family, else the row model.
    private func scoreModelID(for row: ModelsJobRow) -> String? {
        guard let entry = row.entry else { return nil }
        if case .family = entry.kind { return browsedOption(for: entry)?.model }
        return row.scoreModelID
    }

    private func meetingsBlocked(_ job: ModelsJob) -> Bool {
        job == .meetings && ModelsJobsLogic.meetingsBlockedByLiveCaptions(jobSnapshot)
    }

    /// The hosted use a job asks for: the file model for meetings and dictation, realtime for live.
    private func hostedJobUse(_ model: ModelsHostedModel, job: ModelsJob) -> ModelsHostedUse? {
        switch (model, job) {
        case (.file, .meetings): return .finalTranscript
        case (.file, .dictation): return .dictation
        case (.realtime, .liveCaptions): return .liveText
        default: return nil
        }
    }

    /// What a hosted row offers this job: Connect while no key stands, else Use through the
    /// same consent question the settings choice waits for.
    private func hostedJobAction(_ entry: ModelsListEntry, job: ModelsJob) -> (title: String, isEnabled: Bool, perform: () -> Void)? {
        guard case .hosted(let model) = entry.kind, let use = hostedJobUse(model, job: job) else { return nil }
        if !hasMistralKey || mistralConnectionFailed {
            return (ModelsCopy.connect, true, { controller.showMistralConnection() })
        }
        let button = ModelsHostedButton(id: "set-active", title: ModelsHostedLogic.useTitle, use: use)
        return (ModelsHostedLogic.useTitle, !appState.privateMode, { [entry] in runHosted(button, entryID: entry.id) })
    }

    /// Giving a model to its job, through the one stored choice of that job.
    private func jobUsePerform(_ entry: ModelsListEntry, job: ModelsJob) -> (() -> Void)? {
        if case .hosted = entry.kind {
            return hostedJobAction(entry, job: job).map { $0.perform }
        }
        switch job {
        case .meetings:
            guard let option = browsedOption(for: entry) else { return nil }
            return { controller.setDefaultFinalModel(.local(option)) }
        case .dictation:
            guard let option = browsedOption(for: entry) else { return nil }
            return { controller.selectBackend(option) }
        case .liveCaptions:
            switch entry.kind {
            case .liveBackend:
                guard let option = browsedOption(for: entry), let backend = liveCaptionBackend(for: option) else { return nil }
                return { setLiveBackend(backend) }
            case .liveCaption:
                return { setLiveBackend(.parakeetRealtimeEOU) }
            default:
                return nil
            }
        case .summaries:
            return nil
        }
    }

    /// The one action of a table row, in the short words the last column speaks.
    private struct JobRowAction {
        let title: String
        let isEnabled: Bool
        let perform: () -> Void
    }

    private func jobTableAction(_ row: ModelsJobRow, job: ModelsJob) -> JobRowAction? {
        if ModelsJobsLogic.isInUse(row, job: job, snapshot: jobSnapshot) { return nil }
        let blocked = meetingsBlocked(job)
        switch row {
        case .off:
            return JobRowAction(title: ModelsCopy.use, isEnabled: !blocked) { controller.setDefaultLiveModel(.off) }
        case .summary(let provider, _):
            return JobRowAction(title: ModelsCopy.use, isEnabled: !blocked) { controller.selectMeetingSummaryBackend(provider) }
        case .entry(let entry):
            if case .hosted = entry.kind {
                guard let hosted = hostedJobAction(entry, job: job) else { return nil }
                return JobRowAction(title: hosted.title, isEnabled: hosted.isEnabled && !blocked, perform: hosted.perform)
            }
            let actions = entryActions(entry)
            if let update = actions.first(where: { $0.id == "update" }) {
                return JobRowAction(title: ModelsCopy.update, isEnabled: update.isEnabled && !blocked, perform: update.perform)
            }
            if case .downloading(let fraction) = entry.status,
               let pause = actions.first(where: { $0.id == "pause" }) {
                return JobRowAction(title: ModelsDownloadLogic.percentText(fraction: fraction),
                                    isEnabled: pause.isEnabled, perform: pause.perform)
            }
            if canUseLocally(entry, job: job), let perform = jobUsePerform(entry, job: job) {
                // A family row whose browsed variant already drives dictation offers no set
                // active action of its own, so the job Use stands on the variant itself.
                return JobRowAction(title: ModelsCopy.use, isEnabled: !blocked, perform: perform)
            }
            if let setActive = actions.first(where: { $0.id == "set-active" }) {
                let perform = jobUsePerform(entry, job: job) ?? setActive.perform
                return JobRowAction(title: ModelsCopy.use, isEnabled: setActive.isEnabled && !blocked, perform: perform)
            }
            if let download = actions.first(where: { $0.id == "download" }) {
                let title: String
                switch entry.status {
                case .paused: title = ModelsCopy.resume
                case .failed: title = ModelsCopy.retry
                default: title = ModelsCopy.download
                }
                return JobRowAction(title: title, isEnabled: download.isEnabled, perform: download.perform)
            }
            if let pause = actions.first(where: { $0.id == "pause" }) {
                return JobRowAction(title: ModelsCopy.pause, isEnabled: pause.isEnabled, perform: pause.perform)
            }
            return nil
        }
    }

    /// The actions of the pane foot and the Command-K panel for one row: Use for this job
    /// where the row can take the job, and every other action as the list offers it.
    private func jobRowCommandActions(_ row: ModelsJobRow, job: ModelsJob) -> [TranscriberAction] {
        let blocked = meetingsBlocked(job)
        switch row {
        case .off:
            let inUse = ModelsJobsLogic.isInUse(row, job: job, snapshot: jobSnapshot)
            return inUse ? [] : [TranscriberAction(id: "set-active", title: job.useTitle, symbol: "checkmark.circle",
                                                    shortcut: ModelsShortcuts.setActive) {
                controller.setDefaultLiveModel(.off)
            }]
        case .summary(let provider, _):
            let inUse = ModelsJobsLogic.isInUse(row, job: job, snapshot: jobSnapshot)
            return inUse ? [] : [TranscriberAction(id: "set-active", title: job.useTitle, symbol: "checkmark.circle",
                                                    shortcut: ModelsShortcuts.setActive) {
                controller.selectMeetingSummaryBackend(provider)
            }]
        case .entry(let entry):
            if case .hosted = entry.kind {
                guard let hosted = hostedJobAction(entry, job: job) else { return [] }
                let title = hosted.title == ModelsHostedLogic.connectTitle ? ModelsCopy.connect : job.useTitle
                return [TranscriberAction(id: "set-active", title: title, symbol: "checkmark.circle",
                                          shortcut: hosted.title == ModelsCopy.use ? ModelsShortcuts.setActive : nil,
                                          isEnabled: hosted.isEnabled && !blocked, perform: hosted.perform)]
            }
            var actions = entryActions(entry).map { action in
                if action.id == "set-active" {
                    let perform = jobUsePerform(entry, job: job) ?? action.perform
                    return TranscriberAction(id: action.id, title: job.useTitle, symbol: action.symbol,
                                             shortcut: ModelsShortcuts.setActive,
                                             isEnabled: action.isEnabled && !blocked, perform: perform)
                }
                return action
            }
            let inUse = ModelsJobsLogic.isInUse(row, job: job, snapshot: jobSnapshot)
            if !inUse, !actions.contains(where: { $0.id == "set-active" }),
               canUseLocally(entry, job: job), let perform = jobUsePerform(entry, job: job) {
                actions.insert(TranscriberAction(id: "set-active", title: job.useTitle, symbol: "checkmark.circle",
                                                 shortcut: ModelsShortcuts.setActive,
                                                 isEnabled: !blocked, perform: perform), at: 0)
            }
            return actions
        }
    }

    /// The buttons at the foot of the jobs pane. Delete stands only where a delete action does.
    private func jobPaneButtons(_ row: ModelsJobRow, job: ModelsJob) -> [ModelsInspectorButton] {
        // The variant choice stands in the card field, so it draws no pane button.
        jobRowCommandActions(row, job: job).filter { $0.id != "variant" }.map { action in
            let title = action.id == "delete" ? ModelsCopy.delete : action.title
            let prominent = ["set-active", "update", "download", "pause", "connect"].contains(action.id)
            return ModelsInspectorButton(id: action.id, title: title, prominent: prominent,
                                         isEnabled: action.isEnabled, perform: action.perform)
        }
    }

    /// The effect line of one row: what a switch changes and what stays.
    private func jobEffectLine(_ row: ModelsJobRow, job: ModelsJob) -> String {
        let candidateID: String?
        switch row {
        case .off: candidateID = MeetingLiveModel.offID
        case .summary(let provider, _): candidateID = provider.backend
        case .entry(let entry):
            if case .hosted(let model) = entry.kind {
                candidateID = model.modelID
            } else if case .family = entry.kind {
                candidateID = browsedOption(for: entry)?.model ?? entry.option?.model
            } else if case .liveCaption = entry.kind {
                candidateID = MeetingLiveCaptionBackend.parakeetRealtimeEOU.rawValue
            } else if case .liveBackend(let model) = entry.kind {
                let option = BackendOption.all.first { $0.model == model }
                candidateID = option.flatMap { liveCaptionBackend(for: $0)?.rawValue } ?? option?.backend
            } else {
                candidateID = entry.option?.model ?? row.scoreModelID
            }
        }
        return ModelsJobsLogic.effectLine(job: job, candidateModelID: candidateID,
                                          candidateName: row.title, snapshot: jobSnapshot)
    }

    private func runJobPrimary(_ job: ModelsJob) {
        guard let row = selectedJobRow(job) else { return }
        if let action = jobTableAction(row, job: job) {
            if action.isEnabled {
                action.perform()
            } else {
                list.showToast(jobEffectLine(row, job: job))
            }
        } else {
            list.showToast("\(row.title) is in use for \(job.title)")
        }
    }

    /// The bar of the settings page over the jobs: the way to every model.
    private func jobsSectionBar() -> SettingsSectionBar {
        ModelsListLogic.sectionBar(count: ModelsCopy.Jobs.fourJobs, primaryLabel: ModelsCopy.allModels, secondaryLabel: nil,
                                   toast: list.toast) { command in
            if command == .primary {
                let entryID = effectiveOpenJob.flatMap { selectedJobRow($0)?.entry?.id }
                showAllModelsMode(selection: entryID)
            }
        }
    }

    /// The Command-K actions of the jobs page: the chosen row, every job card and the screen.
    private func jobsRootActions() -> [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = []
        if let job = effectiveOpenJob, let row = selectedJobRow(job) {
            let actions = jobRowCommandActions(row, job: job)
            if !actions.isEmpty {
                sections.append(TranscriberActionSection(id: "model", title: row.title, actions: actions))
            }
        }
        sections.append(TranscriberActionSection(id: "jobs", title: ModelsCopy.jobs, actions: ModelsJob.allCases.map { job in
            TranscriberAction(id: "open-\(job.rawValue)", title: "Open \(job.title)", symbol: "square.grid.2x2",
                              isChosen: effectiveOpenJob == job) { openJob = job }
        }))
        sections.append(TranscriberActionSection(id: "screen", title: ModelsCopy.models, actions: screenActions()))
        sections.append(contentsOf: DashboardSidebarCommand.panelSections(dashboardSidebar, setUpAgain: { controller.showOnboardingAgain() }))
        return sections
    }

    /// The keys of the jobs page: movement through the rows of the open card, the side arrows
    /// to the details on a narrow page, and the list keys for the rest.
    private func handleJobs(_ command: TranscriberListCommand, focus: TranscriberKeyRouting.Focus,
                            beside: Bool) -> Bool {
        if command == .shortcut(MeetingsBottomEdge.actionsShortcut) { return false }
        if command == .shortcut(MeetingsBottomEdge.askShortcut) {
            controller.showMeetingChatWindowIndex()
            return true
        }
        if !beside, !TranscriberContextMenuCoordinator.isAnyOpen,
           let move = ModelsPageLayout.move(for: command, showsDetails: effectiveJobsDetails,
                                            hasSelection: effectiveOpenJob.flatMap(selectedJobRow) != nil,
                                            hasQuery: !query.isEmpty) {
            jobsShowsDetails = move == .open
            return true
        }
        guard let job = effectiveOpenJob else { return false }
        let order = visibleJobRows(job).map(\.id)
        return list.handle(command, focus: focus, order: order, root: jobsRootActions(), chrome: chrome,
                           query: queryBinding) { _ in runJobPrimary(job) }
    }

    /// The details pane's leading edge. A pull previews the pane and the list beside it and the
    /// release stores the width in unzoomed points.
    private func modelsDetailsDivider(pageWidth: CGFloat, factor: CGFloat) -> some View {
        let store = TranscriberPanelWidthStore.live
        return TranscriberPanelWidthDivider(
            value: ModelsPageLayout.paneWidth(pageWidth, factor: factor, chosenWidth: chosenDetailsWidth),
            minimum: rem(ModelsPageLayout.paneMinimumWidth),
            maximum: rem(ModelsPageLayout.paneMaximumWidth),
            standard: ModelsPageLayout.paneWidth(pageWidth, factor: factor),
            side: .trailing,
            label: ModelsCopy.Jobs.detailsWidth,
            onPreview: { drawn in
                detailsWidthPreview = drawn.map { factor > 0 ? $0 / factor : $0 }
            },
            onCommit: { drawn in
                if factor > 0 { store.setWidth(drawn / factor, panel: TranscriberPanelWidthID.modelsDetails) }
                detailsWidthPreview = nil
            },
            onReset: {
                store.clear(panel: TranscriberPanelWidthID.modelsDetails)
                detailsWidthPreview = nil
            },
            onFocusChange: { detailsResizeFocused = $0 })
            .offset(x: -rem(TranscriberPaneDividerMetrics.verticalEdgeWidth) / 2)
    }

    private var jobsPage: some View {
        GeometryReader { proxy in
            let factor = TranscriberTheme.zoom.factor
            let chosen = chosenDetailsWidth
            let beside = ModelsPageLayout.showsPaneBeside(width: proxy.size.width, factor: factor, chosenWidth: chosen)
            let selected = effectiveOpenJob.flatMap(selectedJobRow)
            let replacesList = !beside && effectiveJobsDetails && selected != nil
            Group {
                if replacesList, let job = effectiveOpenJob, let row = selected {
                    jobDetails(row, job: job)
                } else if beside {
                    HStack(spacing: 0) {
                        jobsList(width: ModelsPageLayout.listWidth(proxy.size.width, factor: factor, chosenWidth: chosen), opensDetails: false)
                        Rectangle().fill(TranscriberTheme.listHairline).frame(width: 1).accessibilityHidden(true)
                        Group {
                            if let job = effectiveOpenJob, let row = selected {
                                jobPane(row, job: job,
                                        leading: TranscriberFluidLength.columnGap.points(width: proxy.size.width))
                                .id(row.id)
                            } else {
                                Color.clear.frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                        }
                        .frame(width: ModelsPageLayout.paneWidth(proxy.size.width, factor: factor, chosenWidth: chosen))
                        .overlay(alignment: .leading) {
                            modelsDetailsDivider(pageWidth: proxy.size.width, factor: factor)
                        }
                    }
                } else {
                    jobsList(width: proxy.size.width, opensDetails: true)
                }
            }
            .frame(maxWidth: rem(TranscriberPageGrid.wideColumn))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .transcriberKeyMonitor(isActive: keyOwner == .section,
                              takesSideArrows: !beside && query.isEmpty && !detailsResizeFocused) { command, focus in
                if detailsResizeFocused, command == .shortcut(.leftArrow) || command == .shortcut(.rightArrow) {
                    return false
                }
                return handleJobs(command, focus: focus, beside: beside)
            }
        }
        .background(TranscriberTheme.backgroundBase)
        .settingsSectionActions(jobsRootActions())
        .settingsSectionBar(jobsSectionBar())
        .onChange(of: query) { _, words in
            // A search typed on the job page opens the full list with its results.
            if !words.isEmpty { showsAllModels = true }
        }
        .onChange(of: appState.selectedBackend.model) { _, _ in
            syncSelectionsFromActiveBackend()
        }
        .onChange(of: ModelsRevealRequest.shared.pending) { _, pending in
            if pending != nil { revealRequestedModel() }
        }
        .task { await controller.medASRTerms.refresh() }
        .onAppear {
            controller.refreshSettingsModelAvailability(force: true)
            syncSelectionsFromActiveBackend()
            checkNemotron35Update()
            controller.checkCleanupModelUpdates()
            loadAppleSpeechLanguageOptions()
            revealRequestedModel()
        }
    }

    /// The four cards under the page bar over the whole width their caller gives them. The bar
    /// stands outside the scroll, so the title stays over the cards while they move under it.
    private func jobsList(width: CGFloat, opensDetails: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            TranscriberPageBar(title: ModelsCopy.models) { }
            ScrollView {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                    ForEach(ModelsJob.allCases) { job in
                        jobCard(job, compactScores: width < rem(ModelsJobsMetrics.compactWidth), opensDetails: opensDetails)
                    }
                }
                .padding(.horizontal, TranscriberTheme.spacing20)
                .padding(.top, TranscriberTheme.spacing12)
                .padding(.bottom, TranscriberTheme.spacing12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    /// The details as their own view on a narrow page, with the way back to the cards.
    private func jobDetails(_ row: ModelsJobRow, job: ModelsJob) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: TranscriberTheme.spacing8) {
                Button { jobsShowsDetails = false } label: {
                    HStack(spacing: TranscriberTheme.spacing6) {
                        TranscriberIcon(.caretLeft, size: TranscriberTheme.glyphSmall)
                            .accessibilityHidden(true)
                        Text(ModelsCopy.jobs)
                            .font(TranscriberTheme.captionMedium())
                            .lineLimit(1)
                    }
                    .padding(.horizontal, TranscriberTheme.spacing10)
                }
                .buttonStyle(.transcriber(.quiet, size: .regular))
                .help(ModelsCopy.Jobs.backToJobCardsHelp)
                .accessibilityIdentifier("models.jobs.back")
                Spacer(minLength: 0)
            }
            .padding(.leading, TranscriberTheme.spacing6)
            .padding(.vertical, TranscriberTheme.spacing8)
            .background(TranscriberTheme.backgroundBase)
            Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1).accessibilityHidden(true)
            jobPane(row, job: job, leading: TranscriberTheme.spacing16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    /// One job card: its name, its help, the model in use at the right and, while open, its table.
    private func jobCard(_ job: ModelsJob, compactScores: Bool, opensDetails: Bool) -> some View {
        let isOpen = effectiveOpenJob == job
        let rows = jobRows(job)
        let visible = ModelsJobsLogic.visibleRows(rows, expanded: jobIsExpanded(job))
        let more = ModelsJobsLogic.moreCount(rows, expanded: jobIsExpanded(job))
        let failed = rows.contains { $0.entry?.status == .failed }
        return TranscriberCard(style: .inset, inset: TranscriberTheme.spacing16) {
            VStack(alignment: .leading, spacing: 0) {
                Button { toggleJob(job) } label: {
                    HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                        VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                            Text(job.title)
                                .font(TranscriberTheme.headline())
                                .foregroundStyle(TranscriberTheme.textPrimary)
                            Text(job.help)
                                .font(TranscriberTheme.metadata())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                            if failed {
                                Text(ModelsCopy.List.statusFailed)
                                    .font(TranscriberTheme.metadata())
                                    .foregroundStyle(TranscriberTheme.destructiveText)
                            }
                        }
                        Spacer(minLength: TranscriberTheme.spacing12)
                        Text(jobSnapshot.assignedLabel(for: job))
                            .font(TranscriberTheme.captionMedium())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .multilineTextAlignment(.trailing)
                            .lineLimit(1)
                            .help(jobSnapshot.assignedLabel(for: job))
                        TranscriberIcon(isOpen ? .caretDown : .caretRight, size: TranscriberTheme.glyphSmall)
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .accessibilityHidden(true)
                    }
                    .frame(maxWidth: .infinity, minHeight: rem(TranscriberRowHeight.list.height), alignment: .leading)
                    .contentShape(Rectangle())
                    .modifier(SidebarRowFeedback(isSelected: false))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(job.title), \(jobSnapshot.assignedLabel(for: job)), \(isOpen ? "open" : "closed")")
                .accessibilityIdentifier("models.job.\(job.rawValue)")
                if isOpen {
                    jobTable(job, rows: rows, visible: visible, more: more,
                             compactScores: compactScores, opensDetails: opensDetails)
                }
            }
        }
    }

    /// The table of the open job: its choices with their scores and their one action each.
    private func jobTable(_ job: ModelsJob, rows: [ModelsJobRow], visible: [ModelsJobRow], more: Int,
                          compactScores: Bool, opensDetails: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if meetingsBlocked(job) {
                Text(jobEffectLine(visible.first { $0.entry != nil } ?? ModelsJobRow.off, job: job))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, TranscriberTheme.spacing8)
            }
            if rows.isEmpty {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                    Text(ModelsCopy.Jobs.noModelForJob)
                        .font(TranscriberTheme.body())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                    Button { showAllModelsMode() } label: { TranscriberButtonLabel(ModelsCopy.allModels) }
                        .buttonStyle(.transcriber(.secondary, size: .regular))
                }
                .padding(.top, TranscriberTheme.spacing12)
            } else {
                // A column without one figure leaves the table, so no empty column reads as broken.
                let showsSpeed = visible.contains { jobSpeedBar($0) != nil }
                let showsAccuracy = visible.contains { jobAccuracyBar($0) != nil }
                let actionWidth = jobActionColumnWidth(job: job, visible: visible)
                Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1)
                    .accessibilityHidden(true)
                    .padding(.top, TranscriberTheme.spacing8)
                if !compactScores {
                    HStack(spacing: TranscriberTheme.spacing8) {
                        Text(ModelsCopy.Pane.modelColumn).frame(maxWidth: .infinity, alignment: .leading)
                        if showsSpeed {
                            Text(ModelsCopy.Pane.speed).frame(width: rem(ModelsJobsMetrics.scoreColumn), alignment: .leading)
                        }
                        if showsAccuracy {
                            Text(ModelsCopy.Pane.accuracy).frame(width: rem(ModelsJobsMetrics.scoreColumn), alignment: .leading)
                        }
                        Text(job.actionColumnTitle)
                            .frame(width: actionWidth, alignment: .trailing)
                    }
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .padding(.vertical, TranscriberTheme.spacing6)
                }
                ForEach(visible) { row in
                    jobRow(row, job: job, compactScores: compactScores, showsSpeed: showsSpeed, showsAccuracy: showsAccuracy,
                           actionWidth: actionWidth, opensDetails: opensDetails)
                }
                HStack(spacing: TranscriberTheme.spacing8) {
                    if job == .meetings {
                        Button { showsModelsCompare = true } label: {
                            TranscriberButtonLabel(ModelsCopy.Jobs.compareTwoOnRecording, leading: .waveform)
                        }
                        .buttonStyle(.transcriber(.quiet, size: .regular))
                        .accessibilityIdentifier("models.compare.open")
                    }
                    Spacer(minLength: 0)
                    if more > 0 {
                        Button { expandedJobs.insert(job) } label: {
                            HStack(spacing: TranscriberTheme.spacing4) {
                                Text("\(more) more models")
                                    .font(TranscriberTheme.captionMedium())
                                    .lineLimit(1)
                                TranscriberIcon(.caretRight, size: TranscriberTheme.glyphSmall)
                                    .accessibilityHidden(true)
                            }
                        }
                        .buttonStyle(.transcriber(.quiet, size: .regular))
                        .accessibilityIdentifier("models.jobs.more.\(job.rawValue)")
                    } else if jobIsExpanded(job), rows.count > ModelsJobsLogic.visibleRowLimit {
                        Button { expandedJobs.remove(job) } label: {
                            Text(ModelsCopy.Jobs.showFewer)
                                .font(TranscriberTheme.captionMedium())
                                .lineLimit(1)
                        }
                        .buttonStyle(.transcriber(.quiet, size: .regular))
                        .accessibilityIdentifier("models.jobs.fewer.\(job.rawValue)")
                    }
                }
                .padding(.top, TranscriberTheme.spacing8)
            }
        }
    }

    /// The speed bar of one row, from the finished runs on this Mac.
    private func jobSpeedBar(_ row: ModelsJobRow) -> Int? {
        scoreModelID(for: row).flatMap { ModelSpeedLogic.bar(runsByModel: jobSpeedRuns, modelID: $0) }
    }

    /// The accuracy bar of one row, from its published record where one stands.
    private func jobAccuracyBar(_ row: ModelsJobRow) -> Int? {
        let record = scoreModelID(for: row).flatMap {
            ModelAccuracyLogic.record(forModelID: $0, variant: $0, in: jobAccuracyRecords)
                ?? ModelAccuracyLogic.record(forModelID: $0, in: jobAccuracyRecords)
        }
        return record.flatMap(ModelAccuracyLogic.barValue(of:))
    }

    /// The width of the action column: as wide as its widest button, so the model
    /// column keeps the room its longest line needs on one line.
    private func jobActionColumnWidth(job: ModelsJob, visible: [ModelsJobRow]) -> CGFloat {
        func textWidth(_ text: String, font: NSFont) -> CGFloat {
            ceil((text as NSString).size(withAttributes: [.font: font]).width)
        }
        let buttonFont = TranscriberTheme.nativeCaptionMedium
        let headFont = TranscriberTheme.nativeFont(size: TranscriberStep.text11, weight: .medium)
        let sideRoom = 2 * rem(TranscriberControlSize.regular.sidePadding) + 2
        var widest = textWidth(job.actionColumnTitle, font: headFont)
        for row in visible {
            if ModelsJobsLogic.isInUse(row, job: job, snapshot: jobSnapshot) {
                widest = max(widest, textWidth(ModelsCopy.inUse, font: buttonFont))
            } else if let action = jobTableAction(row, job: job) {
                widest = max(widest, textWidth(action.title, font: buttonFont) + sideRoom)
            }
        }
        return widest
    }

    /// One table row: the name block that chooses, the two score columns and the action.
    /// Only the plate of the chosen row reaches out past the text edge.
    private func jobRow(_ row: ModelsJobRow, job: ModelsJob, compactScores: Bool, showsSpeed: Bool, showsAccuracy: Bool,
                        actionWidth: CGFloat, opensDetails: Bool) -> some View {
        let isSelected = selectedJobRow(job)?.id == row.id
        let speedBar = jobSpeedBar(row)
        let accuracyBar = jobAccuracyBar(row)
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                Button { selectJobRow(row, job: job, opensDetails: opensDetails) } label: {
                    HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                        jobRowName(row, isSelected: isSelected)
                        if !compactScores {
                            if showsSpeed {
                                jobScoreCell(bar: speedBar)
                                    .frame(width: rem(ModelsJobsMetrics.scoreColumn), alignment: .leading)
                            }
                            if showsAccuracy {
                                jobScoreCell(bar: accuracyBar)
                                    .frame(width: rem(ModelsJobsMetrics.scoreColumn), alignment: .leading)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .modifier(SidebarRowFeedback(isSelected: isSelected))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(jobRowAccessibilityLabel(row, job: job, speedBar: speedBar, accuracyBar: accuracyBar))
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
                .accessibilityIdentifier("models.jobs.row.\(row.id)")
                jobRowActionCell(row, job: job, actionWidth: actionWidth)
            }
            if compactScores {
                HStack(spacing: TranscriberTheme.spacing16) {
                    jobScoreMini(label: ModelsCopy.Pane.speed, bar: speedBar)
                    jobScoreMini(label: ModelsCopy.Pane.accuracy, bar: accuracyBar)
                }
                .padding(.leading, TranscriberTheme.spacing8)
            }
        }
        .padding(.vertical, TranscriberTheme.spacing6)
        .frame(minHeight: rem(TranscriberRowHeight.twoLine.height), alignment: .leading)
        .background {
            if isSelected {
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                    .fill(TranscriberTheme.surfaceSelected)
                    .padding(.horizontal, -TranscriberTheme.spacing8)
            }
        }
        .transcriberItemContextMenu(
            itemID: row.id,
            title: row.title,
            sections: jobRowCommandActions(row, job: job).isEmpty
                ? [] : [TranscriberActionSection(id: "model", title: row.title,
                                                 actions: jobRowCommandActions(row, job: job))],
            isEnabled: !jobRowCommandActions(row, job: job).isEmpty,
            onSelect: { selectJobRow(row, job: job, opensDetails: false) })
    }

    /// The name and its line under it. Either ends in an ellipsis where the column
    /// is too narrow, with its whole text in the tooltip.
    private func jobRowName(_ row: ModelsJobRow, isSelected: Bool) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
            Text(row.title)
                .font(TranscriberTheme.captionSemibold())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .lineLimit(1)
                .help(row.title)
            if let subtitle = row.subtitle {
                Text(subtitle)
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .lineLimit(1)
                    .help(subtitle)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// One score column of a row: the segmented bar and its number, or nothing.
    private func jobScoreCell(bar: Int?) -> some View {
        Group {
            if let bar {
                HStack(spacing: TranscriberTheme.spacing8) {
                    ModelsScoreBar(value: bar)
                    Text("\(bar)")
                        .font(TranscriberTheme.metadata())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .monospacedDigit()
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .frame(width: rem(ModelsJobsMetrics.scoreValueWidth), alignment: .trailing)
                }
            } else {
                Color.clear.frame(height: TranscriberTheme.spacing16)
            }
        }
        .accessibilityHidden(true)
    }

    private func jobScoreMini(label: String, bar: Int?) -> some View {
        Group {
            if let bar {
                HStack(spacing: TranscriberTheme.spacing6) {
                    Text(label)
                    ModelsScoreBar(value: bar).frame(width: rem(ModelsJobsMetrics.scoreColumn))
                    Text("\(bar)").monospacedDigit()
                }
            } else {
                Text("\(label): no figure")
            }
        }
        .font(TranscriberTheme.caption())
        .foregroundStyle(TranscriberTheme.textTertiary)
        .accessibilityHidden(true)
    }

    /// The last column: In use as text, else the one button the row offers.
    @ViewBuilder
    private func jobRowActionCell(_ row: ModelsJobRow, job: ModelsJob, actionWidth: CGFloat) -> some View {
        if ModelsJobsLogic.isInUse(row, job: job, snapshot: jobSnapshot) {
            Text(ModelsCopy.inUse)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .frame(width: actionWidth, alignment: .trailing)
                .lineLimit(1)
        } else if let action = jobTableAction(row, job: job) {
            Button(action: action.perform) {
                TranscriberButtonLabel(action.title, size: .regular)
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
            .disabled(!action.isEnabled)
            .frame(width: actionWidth, alignment: .trailing)
            .accessibilityLabel("\(action.title) \(row.title) for \(job.title)")
            .accessibilityIdentifier("models.jobs.action.\(row.id)")
        } else {
            Color.clear.frame(width: actionWidth)
        }
    }

    private func jobRowAccessibilityLabel(_ row: ModelsJobRow, job: ModelsJob, speedBar: Int?, accuracyBar: Int?) -> String {
        let state = ModelsJobsLogic.isInUse(row, job: job, snapshot: jobSnapshot)
            ? "in use for \(job.title)" : (row.entry?.status.chipLabel ?? ModelsCopy.Jobs.notInUse)
        return ModelsJobsLogic.rowAccessibilityLabel(title: row.title, subtitle: row.subtitle,
                                                     state: state, speedBar: speedBar, accuracyBar: accuracyBar)
    }

    /// The pane of the jobs page: the scrolling present card without its buttons and the
    /// scores, with the effect line and this job's buttons pinned at its foot.
    private func jobPane(_ row: ModelsJobRow, job: ModelsJob, leading: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ModelsPaneColumn(leading: leading) {
                jobPaneScrollContent(row, job: job)
            }
            jobPaneFoot(row, job: job, leading: leading)
        }
    }

    @ViewBuilder
    private func jobPaneScrollContent(_ row: ModelsJobRow, job: ModelsJob) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            switch row {
            case .entry(let entry):
                paneHeader(entry).modifier(SidebarWholeRow())
                if let message = paneFailureMessage(entry) { downloadStoppedNotice(message) }
                if case .hosted(let model) = entry.kind,
                   hostedJobUse(model, job: job)?.settingID == appState.meetingModels.consentSettingID
                       || model.uses.contains(where: { $0.settingID == appState.meetingModels.consentSettingID }) {
                    MistralConsentNotice(onConfirm: controller.confirmHostedSetting,
                                         onCancel: { appState.meetingModels.consentSettingID = nil })
                }
                paneBody(entry, showsActionButtons: false, jobFacts: jobFacts(for: row, job: job))
            case .off:
                jobSimplePaneHeader(title: row.title, subtitle: job.title)
                ModelsPaneText(ModelsCopy.Pane.noLiveText)
                ModelsJobFactsGrid(facts: JobPaneFacts(status: ModelsJobsLogic.statusWord(row, job: job, snapshot: jobSnapshot),
                                                      size: nil,
                                                      usedFor: ModelsJobsLogic.usedForValue(row, snapshot: jobSnapshot),
                                                      extraLabel: nil, extraValue: nil),
                                   variantText: nil, hasVariantControl: false) { EmptyView() }
            case .summary(let provider, _):
                jobSimplePaneHeader(title: row.title, subtitle: provider.label)
                ModelsPaneText(ModelsCopy.Pane.summaryProviderText)
                ModelsJobFactsGrid(facts: JobPaneFacts(status: ModelsJobsLogic.statusWord(row, job: job, snapshot: jobSnapshot),
                                                      size: nil,
                                                      usedFor: ModelsJobsLogic.usedForValue(row, snapshot: jobSnapshot),
                                                      extraLabel: ModelsCopy.Pane.textGoesTo,
                                                      extraValue: provider == .gemmaMLX ? ModelsCopy.Pane.thisMac : provider.label),
                                   variantText: nil, hasVariantControl: false) { EmptyView() }
            }
            jobScoresSection(row, job: job)
        }
    }

    /// The facts of one entry in the pane of its job: its state for this job, its size,
    /// the jobs it already serves and its one extra fact where a card keeps one.
    private func jobFacts(for row: ModelsJobRow, job: ModelsJob) -> JobPaneFacts {
        var size: String? = nil
        var extra: (String, String)? = nil
        if case .entry(let entry) = row {
            let text = ModelsDownloadLogic.sizeText(entry.size)
            size = text.isEmpty ? nil : text
            if case .liveCaption = entry.kind { extra = (ModelsCopy.Chips.language, ModelsCopy.Pane.english) }
        }
        return JobPaneFacts(status: ModelsJobsLogic.statusWord(row, job: job, snapshot: jobSnapshot),
                            size: size,
                            usedFor: ModelsJobsLogic.usedForValue(row, snapshot: jobSnapshot),
                            extraLabel: extra?.0, extraValue: extra?.1)
    }

    /// The foot of the pane: what a switch changes directly over the buttons of this
    /// job, side by side at one width, the destructive action at the right.
    private func jobPaneFoot(_ row: ModelsJobRow, job: ModelsJob, leading: CGFloat) -> some View {
        let buttons = jobPaneButtons(row, job: job)
        let ordered = buttons.filter { ModelsInspectorLayout.group(for: $0.id) != ModelsInspectorLayout.destructiveGroup }
            + buttons.filter { ModelsInspectorLayout.group(for: $0.id) == ModelsInspectorLayout.destructiveGroup }
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            Text(jobEffectLine(row, job: job))
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            if !ordered.isEmpty {
                HStack(spacing: TranscriberTheme.spacing8) {
                    ForEach(ordered) { button in
                        if ModelsInspectorLayout.group(for: button.id) == ModelsInspectorLayout.destructiveGroup {
                            Button(action: button.perform) {
                                Text(ModelsCopy.delete)
                                    .font(TranscriberTheme.captionMedium())
                                    .lineLimit(1)
                                    .padding(.horizontal, TranscriberTheme.spacing10)
                                    .frame(maxWidth: .infinity)
                                    .frame(minHeight: rem(TranscriberControlSize.regular.height))
                            }
                            .buttonStyle(.transcriber(.destructive, size: .regular))
                            .disabled(!button.isEnabled)
                            .help(button.title)
                        } else {
                            Button(action: button.perform) {
                                TranscriberButtonLabel(button.title, size: .regular)
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.transcriber(button.prominent ? .primary : .secondary, size: .regular))
                            .disabled(!button.isEnabled)
                            .help(button.title)
                        }
                    }
                }
            }
        }
        .padding(.leading, leading)
        .padding(.trailing, TranscriberTheme.spacing16)
        .padding(.top, TranscriberTheme.spacing12)
        .padding(.bottom, TranscriberTheme.spacing16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func jobSimplePaneHeader(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
            Text(title)
                .font(TranscriberTheme.paneTitle())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(subtitle)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textSecondary)
        }
    }

    /// Speed from the runs of this Mac and accuracy from a published record. A model
    /// without either proves it by saying so, in place of a bar.
    private func jobScoresSection(_ row: ModelsJobRow, job: ModelsJob) -> some View {
        let modelID = scoreModelID(for: row)
        let runs = modelID.flatMap { jobSpeedRuns[$0] } ?? []
        let speedBar = modelID.flatMap { ModelSpeedLogic.bar(runsByModel: jobSpeedRuns, modelID: $0) }
        let accuracyBar = jobAccuracyBar(row)
        let record = modelID.flatMap {
            ModelAccuracyLogic.record(forModelID: $0, variant: $0, in: jobAccuracyRecords)
                ?? ModelAccuracyLogic.record(forModelID: $0, in: jobAccuracyRecords)
        }
        var hosted = false
        if case .entry(let entry) = row, case .hosted = entry.kind { hosted = true }
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            HStack(spacing: TranscriberTheme.spacing8) {
                Text(ModelsCopy.Pane.modelScores)
                    .font(TranscriberTheme.captionSemibold())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                Spacer(minLength: 0)
                Text(ModelsCopy.Pane.outOf100)
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }
            jobScorePaneRow(label: ModelsCopy.Pane.speed, bar: speedBar,
                            word: speedBar.map(ModelsJobsLogic.speedWord),
                            emptyText: hosted || modelID == nil ? ModelsCopy.Pane.noMeasuredSpeed
                                : ModelSpeedLogic.notMeasuredLine(runs))
            jobScorePaneRow(label: ModelsCopy.Pane.accuracy, bar: accuracyBar,
                            word: accuracyBar.map(ModelsJobsLogic.accuracyWord),
                            emptyText: record?.sourceLine ?? ModelsCopy.Pane.noPublishedFigure)
        }
        .padding(.vertical, TranscriberTheme.spacing12)
        .overlay(alignment: .bottom) { Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1) }
    }

    private func jobScorePaneRow(label: String, bar: Int?, word: String?, emptyText: String) -> some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            Text(label)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .frame(width: rem(ModelsJobsMetrics.scoreLabelColumn), alignment: .leading)
            if let bar {
                ModelsScoreBar(value: bar)
                Text("\(bar)")
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .monospacedDigit()
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    .frame(width: rem(ModelsJobsMetrics.scoreValueWidth), alignment: .trailing)
                if let word {
                    Text(word)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .lineLimit(1)
                }
            } else {
                Text(emptyText)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(bar.map { "\(label) \($0) out of 100" } ?? "\(label): \(emptyText)")
    }

    // MARK: - 2. ENTRIES

    /// Every model the page lists, read from the model library and the settings availability the
    /// controller keeps. Nothing here reads model files.
    private var listEntries: [ModelsListEntry] {
        var entries: [ModelsListEntry] = []
        func backendEntry(_ option: BackendOption, _ category: ModelsCategory, kind: ModelsListEntry.Kind,
                          title: String? = nil, isActive: Bool? = nil, experimental: Bool = false) -> ModelsListEntry {
            ModelsListEntry(category: category, kind: kind, title: title ?? option.label, size: option.sizeLabel,
                            logo: logoForBackend(option), summary: option.description,
                            status: backendStatus(option, isActive: isActive ?? (appState.selectedBackend == option)),
                            isExperimental: experimental, option: option)
        }

        // Dictation
        for option in BackendOption.compatibleOptions(BackendOption.systemManaged) {
            entries.append(backendEntry(option, .dictation, kind: .backend(option.model)))
        }
        // A family row shows the variant in use when there is one, so the list always marks the
        // active dictation model. The pane's facts follow the variant being browsed.
        let parakeet = BackendOption.compatibleOptions(BackendOption.parakeetFamily)
        if let selected = parakeet.first(where: { $0 == appState.selectedBackend })
            ?? parakeet.first(where: { $0.model == selectedParakeetModel }) ?? parakeet.first {
            entries.append(backendEntry(selected, .dictation, kind: .family(.parakeet), title: ModelsCopy.Pane.parakeetFamilyTitle))
        }
        let whisper = BackendOption.compatibleOptions(BackendOption.whisperFamily)
        if let selected = whisper.first(where: { $0 == appState.selectedBackend })
            ?? whisper.first(where: { $0.model == selectedWhisperModel }) ?? whisper.first {
            entries.append(backendEntry(selected, .dictation, kind: .family(.whisper), title: ModelsCopy.Pane.whisperFamilyTitle))
        }
        for option in [BackendOption.phonon25, .medASR, .cohereTranscribe] where option.isCompatible() {
            entries.append(backendEntry(option, .dictation, kind: .backend(option.model)))
        }
        for isCore in [true, false] {
            let variants = BackendOption.compatibleOptions(BackendOption.bodhanFamily).filter { BodhanModel(rawValue: $0.model)?.isCore == isCore }
            let selection = isCore ? selectedBodhanCoreModel : selectedBodhanFlexModel
            if let selected = variants.first(where: { $0 == appState.selectedBackend })
                ?? variants.first(where: { $0.model == selection }) ?? variants.first {
                entries.append(backendEntry(selected, .dictation, kind: .family(isCore ? .bodhanCore : .bodhanFlex),
                                            title: isCore ? ModelsCopy.Pane.bodhanCoreTitle : ModelsCopy.Pane.bodhanFlexTitle))
            }
        }
        entries.append(hostedEntry(.file))
        for option in BackendOption.compatibleOptions(BackendOption.experimental) {
            entries.append(backendEntry(option, .dictation, kind: .backend(option.model), experimental: true))
        }
        for option in BackendOption.comingSoon {
            entries.append(ModelsListEntry(category: .dictation, kind: .comingSoon(option.model), title: option.label,
                                           size: option.sizeLabel, logo: logoForBackend(option), summary: option.description,
                                           status: .unavailable))
        }
        for option in BackendOption.incompatibleDownloadedOptions(downloadedModels) {
            entries.append(ModelsListEntry(category: .dictation, kind: .unavailableDownload(option.model), title: option.label,
                                           size: option.sizeLabel, logo: logoForBackend(option), summary: option.description,
                                           status: .incompatible))
        }

        // Live meetings
        if BackendOption.systemManaged.contains(.appleSpeechAnalyzer) {
            let option = BackendOption.appleSpeechAnalyzer
            entries.append(backendEntry(option, .streaming, kind: .liveBackend(option.model),
                                        isActive: isLiveBackendActive(.appleSpeech)))
        }
        for option in BackendOption.compatibleOptions(BackendOption.streaming) {
            if let backend = MeetingLiveCaptionBackend(rawValue: option.backend) {
                entries.append(backendEntry(option, .streaming, kind: .liveBackend(option.model),
                                            isActive: isLiveBackendActive(backend)))
            }
        }
        entries.append(ModelsListEntry(
            category: .streaming, kind: .liveCaption, title: MeetingLiveCaptionModelStore.label,
            size: MeetingLiveCaptionModelStore.sizeLabel, logo: "nvidia-logo",
            summary: ModelsCopy.Pane.liveCaptionSummary,
            status: ModelsListLogic.status(
                isActive: isLiveCaptionModelDownloaded && isLiveBackendActive(.parakeetRealtimeEOU),
                isDownloaded: isLiveCaptionModelDownloaded,
                isDownloading: isDownloadingLiveCaptionModel,
                progress: downloadSnapshots[MeetingLiveCaptionModelStore.modelID]?.fractionCompleted ?? liveCaptionDownloadProgress,
                stoppedPhase: stoppedPhase(for: MeetingLiveCaptionModelStore.modelID))
        ))
        entries.append(hostedEntry(.realtime))

        // Cleanup: installed models with an update come first, so the action is easy to find.
        let updatable = PostProcessorOption.all.filter {
            downloadedPostProcModels.contains($0.id) && appState.modelLibrary.cleanupModelUpdates[$0.id] != nil
        }
        let gemmaModels = Gemma4LiteRTModel.allCases.filter { BackendOption.gemma4LiteRT($0).isCompatible() }
        for option in updatable { entries.append(postProcessorEntry(option)) }
        for model in gemmaModels { entries.append(gemmaEntry(model, forQuill: false)) }
        for option in PostProcessorOption.all where !updatable.contains(option) {
            entries.append(postProcessorEntry(option))
        }

        // Quill
        for model in Gemma4LiteRTModel.generalPurpose where BackendOption.gemma4LiteRT(model).isCompatible() {
            entries.append(gemmaEntry(model, forQuill: true))
        }

        // Cotypist
        if visibleCategories.contains(.cotypist) {
            for model in CotypistModel.allCases {
                entries.append(cotypistEntry(model))
            }
        }
        return entries
    }

    private func hostedEntry(_ model: ModelsHostedModel) -> ModelsListEntry {
        let status = ModelsHostedLogic.status(
            hasKey: hasMistralKey, connectionFailed: mistralConnectionFailed, isPrivateMode: appState.privateMode,
            isInUse: !ModelsHostedLogic.uses(of: model, config: appState.config).isEmpty)
        // No size, as nothing is downloaded, and no logo of its maker is bundled.
        return ModelsListEntry(category: model.category, kind: .hosted(model), title: model.title, size: "",
                               logo: nil, summary: model.summary, status: status)
    }

    private var hasMistralKey: Bool {
        !appState.config.mistralAPIKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var mistralConnectionFailed: Bool {
        if case .failed = appState.meetingModels.connection { return true }
        return false
    }

    private func hostedButtons(_ model: ModelsHostedModel) -> [ModelsHostedButton] {
        ModelsHostedLogic.buttons(for: model, hasKey: hasMistralKey, connectionFailed: mistralConnectionFailed,
                                  isPrivateMode: appState.privateMode,
                                  used: ModelsHostedLogic.uses(of: model, config: appState.config))
    }

    /// Connect opens the connection in Settings. Use goes the way a Settings choice goes, so the
    /// first use of a hosted model asks before any audio leaves this Mac.
    private func runHosted(_ button: ModelsHostedButton, entryID: String) {
        guard let use = button.use else { return controller.showMistralConnection() }
        controller.applyHostedSetting(id: use.settingID) {
            switch use {
            case .finalTranscript: controller.setDefaultFinalModel(.mistral)
            case .liveText: controller.setDefaultLiveModel(.backend(.mistralRealtime))
            case .dictation: controller.selectDictationProvider(.mistral)
            }
        }
        // The question waits in the details, so they come forward to ask it.
        if appState.meetingModels.consentSettingID == use.settingID {
            list.selection = entryID
            showsDetails = true
        }
    }

    /// A family row's entry restated for the variant the pane is showing, so its facts name that
    /// variant's size and state while the list row keeps the variant in use.
    private func variantEntry(_ entry: ModelsListEntry, _ option: BackendOption) -> ModelsListEntry {
        ModelsListEntry(category: entry.category, kind: entry.kind, title: entry.title, size: option.sizeLabel,
                        logo: entry.logo, summary: option.description,
                        status: backendStatus(option, isActive: appState.selectedBackend == option),
                        isExperimental: entry.isExperimental, option: option)
    }

    private func backendStatus(_ option: BackendOption, isActive: Bool) -> ModelsListStatus {
        ModelsListLogic.status(
            isActive: isActive,
            isDownloaded: downloadedModels.contains(option.model),
            isDownloading: downloadingModels.contains(option.model),
            progress: downloadSnapshots[option.model]?.fractionCompleted ?? downloadProgress[option.model] ?? 0,
            hasUpdate: option.backend == BackendOption.nemotron35Multilingual.backend && nemotron35UpdateAvailable,
            isIncompatible: option.incompatibilityReason() != nil,
            isSystemManaged: option.isSystemManaged,
            stoppedPhase: stoppedPhase(for: option.model)
        )
    }

    /// What the last download of a model left behind when it did not finish.
    private func stoppedPhase(for modelID: String) -> ModelDownloadPhase? {
        ModelsDownloadLogic.stoppedPhase(snapshot: downloadSnapshots[modelID]?.phase, message: downloadMessages[modelID])
    }

    /// The one title of a model's download, resume or retry, wherever the action stands.
    private func downloadTitle(for modelID: String, size: String) -> String {
        ModelsDownloadLogic.startTitle(stopped: stoppedPhase(for: modelID), size: size)
    }

    private func isGemmaActive(_ model: Gemma4LiteRTModel, forQuill: Bool) -> Bool {
        forQuill
            ? appState.config.quilBackend == TranscriptCleanupBackendOption.gemma4LiteRT.backend && appState.config.quilModel == model.repoID
            : appState.selectedPostProcessorBackend == .gemma4LiteRT && appState.config.postProcessorGemmaModel == model.repoID
    }

    private func gemmaEntry(_ model: Gemma4LiteRTModel, forQuill: Bool) -> ModelsListEntry {
        let option = BackendOption.gemma4LiteRT(model)
        return ModelsListEntry(
            category: forQuill ? .quill : .postProcessing, kind: .gemma(model.rawValue, forQuill: forQuill),
            title: model.label, size: model.sizeLabel,
            logo: model.isCleanupOnly ? "app_icon" : "google-logo",
            summary: forQuill ? ModelsCopy.Pane.gemmaQuillSummary : ModelsCopy.Pane.gemmaCleanupSummary,
            status: backendStatus(option, isActive: isGemmaActive(model, forQuill: forQuill))
        )
    }

    private func isPostProcessorActive(_ option: PostProcessorOption) -> Bool {
        appState.selectedPostProcessorBackend == .local && appState.activePostProcessor.id == option.id
    }

    private func postProcessorEntry(_ option: PostProcessorOption) -> ModelsListEntry {
        let isDownloaded = downloadedPostProcModels.contains(option.id)
        let isDownloading = downloadingPostProcModels.contains(option.id)
        var status = ModelsListLogic.status(
            isActive: isPostProcessorActive(option),
            isDownloaded: isDownloaded,
            isDownloading: isDownloading,
            progress: downloadSnapshots[option.id]?.fractionCompleted ?? downloadProgressPostProc[option.id] ?? 0,
            hasUpdate: appState.modelLibrary.cleanupModelUpdates[option.id] != nil,
            stoppedPhase: stoppedPhase(for: option.id)
        )
        if status == .download && !option.isDownloadable { status = .unavailable }
        return ModelsListEntry(category: .postProcessing, kind: .postProcessor(option.id), title: option.label,
                               size: option.sizeLabel, logo: option.logoResourceName, summary: option.description,
                               status: status)
    }

    private func cotypistEntry(_ model: CotypistModel) -> ModelsListEntry {
        let state = cotypist.state(of: model)
        let status: ModelsListStatus
        switch state {
        case .downloading(let fraction): status = .downloading(fraction)
        case .ready: status = appState.config.cotypistModel == model ? .active : .downloaded
        case .missing: status = .download
        case .failed: status = .failed
        case .unavailable: status = .unavailable
        }
        return ModelsListEntry(category: .cotypist, kind: .cotypist(model.rawValue), title: model.label,
                               size: model.sizeLabel, logo: model.logo, summary: model.summary, status: status)
    }

    // MARK: - 3. ACTIONS AND BAR

    private func actionSections(_ entry: ModelsListEntry?) -> [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = []
        if let entry {
            sections.append(TranscriberActionSection(id: "model", title: entry.title, actions: entryActions(entry)))
        }
        sections.append(TranscriberActionSection(id: "screen", title: ModelsCopy.models, actions: screenActions()))
        sections.append(contentsOf: DashboardSidebarCommand.panelSections(dashboardSidebar, setUpAgain: { controller.showOnboardingAgain() }))
        return sections
    }

    /// Return: the first of update, set active, download and pause the model offers. Pause stays
    /// the Return action while the download summary keeps it on Return.
    private func primaryAction(for entry: ModelsListEntry?) -> TranscriberAction? {
        guard let entry else { return nil }
        let actions = entryActions(entry)
        for id in ["update", "set-active", "connect", "download", "pause"] {
            if let action = actions.first(where: { $0.id == id && $0.isEnabled }) { return action }
        }
        return nil
    }

    private func runPrimary(_ entry: ModelsListEntry?) {
        if let action = primaryAction(for: entry) {
            action.perform()
        } else if let entry {
            let isActive = entry.status == .active || entry.status == .activeUpdate || entry.status == .inUse
            list.showToast(entry.status == .privacy ? MistralAccess.privateModeReason
                : isActive ? "\(entry.title) is active" : "Nothing to do for \(entry.title)")
        }
    }

    /// The panel actions of one model, offered again on a right click. Each runs the same flow as
    /// the pane's button with that name.
    private func entryActions(_ entry: ModelsListEntry) -> [TranscriberAction] {
        switch entry.kind {
        case .backend(let model):
            guard let option = BackendOption.all.first(where: { $0.model == model }) else { return [] }
            let blocked = entry.isExperimental && !appState.selectedPostProcessorBackend.isCompatible(with: option)
            return backendActions(option, isActive: appState.selectedBackend == option,
                                  disabledReason: blocked ? ModelsCopy.Pane.unavailableGemmaCleanupShort : nil)
        case .family(let family):
            let (options, selection) = familyOptions(family)
            guard let selected = options.first(where: { $0.model == selection.wrappedValue }) ?? options.first else { return [] }
            var actions = backendActions(selected, isActive: appState.selectedBackend == selected)
            if options.count > 1 {
                actions.append(TranscriberAction(
                    id: "variant", title: ModelsCopy.Dialogs.chooseVariant, symbol: "square.stack",
                    isEnabled: !downloadingModels.contains(selected.model),
                    children: [TranscriberActionSection(id: "variants", actions: options.map { option in
                        TranscriberAction(id: "variant-\(option.model)", title: variantTitle(option, family: family),
                                     symbol: "circle", isChosen: option.model == selected.model,
                                     subtitle: option.maker) {
                            selection.wrappedValue = option.model
                        }
                    })]))
            }
            return actions
        case .liveBackend(let model):
            guard let option = BackendOption.all.first(where: { $0.model == model }),
                  let backend = liveCaptionBackend(for: option) else { return [] }
            return backendActions(option, isActive: isLiveBackendActive(backend), onSetActive: { setLiveBackend(backend) })
        case .liveCaption:
            return liveCaptionActions()
        case .gemma(let raw, let forQuill):
            guard let model = Gemma4LiteRTModel(rawValue: raw) else { return [] }
            let option = BackendOption.gemma4LiteRT(model)
            let compatible = forQuill || TranscriptCleanupBackendOption.gemma4LiteRT.isCompatible(with: appState.selectedBackend)
            return backendActions(option, isActive: isGemmaActive(model, forQuill: forQuill),
                                  title: forQuill ? ModelsCopy.Pane.useForQuill : ModelsCopy.Pane.useForCleanup,
                                  disabledReason: compatible ? nil : ModelsCopy.Pane.unavailableGemmaDictation) {
                if forQuill {
                    selectQuillModel(backend: .gemma4LiteRT, model: model.repoID)
                } else {
                    controller.selectGemma4PostProcessor(model)
                }
            }
        case .hosted(let model):
            return hostedButtons(model).map { button in
                TranscriberAction(id: button.id, title: button.title,
                                  symbol: button.use == nil ? "link" : "checkmark.circle",
                                  shortcut: button.id == "set-active" ? ModelsShortcuts.setActive : nil,
                                  isEnabled: button.isEnabled) { runHosted(button, entryID: entry.id) }
            }
        case .postProcessor(let id):
            guard let option = PostProcessorOption.all.first(where: { $0.id == id }) else { return [] }
            return postProcessorActions(option)
        case .cotypist(let raw):
            guard let model = CotypistModel(rawValue: raw) else { return [] }
            return cotypistActions(model)
        case .comingSoon:
            return []
        case .unavailableDownload(let model):
            guard let option = BackendOption.incompatibleDownloadedOptions(downloadedModels).first(where: { $0.model == model }) else { return [] }
            return [deleteAction(ModelsCopy.deleteEllipsis, enabled: controller.canModifyModelFiles
                                    && canDeleteModel(option)
                                    && appState.pendingModelFileOperations[option.model] == nil) { modelToDelete = option }]
        }
    }

    private func familyOptions(_ family: ModelsFamily) -> ([BackendOption], Binding<String>) {
        switch family {
        case .parakeet: return (BackendOption.compatibleOptions(BackendOption.parakeetFamily), $selectedParakeetModel)
        case .whisper: return (BackendOption.compatibleOptions(BackendOption.whisperFamily), $selectedWhisperModel)
        case .bodhanCore, .bodhanFlex:
            let isCore = family == .bodhanCore
            let options = BackendOption.compatibleOptions(BackendOption.bodhanFamily).filter { BodhanModel(rawValue: $0.model)?.isCore == isCore }
            return (options, isCore ? $selectedBodhanCoreModel : $selectedBodhanFlexModel)
        }
    }

    private func variantTitle(_ option: BackendOption, family: ModelsFamily) -> String {
        switch family {
        case .bodhanCore, .bodhanFlex: return BodhanModel(rawValue: option.model)?.tierName ?? option.label
        case .parakeet, .whisper: return option.label
        }
    }

    private func deleteAction(_ title: String, enabled: Bool, perform: @escaping () -> Void) -> TranscriberAction {
        TranscriberAction(id: "delete", title: title, symbol: "trash", shortcut: ModelsShortcuts.delete, role: .destructive,
                     isEnabled: enabled, perform: perform)
    }

    private func pauseAction(cancelling: Bool, perform: @escaping () -> Void) -> TranscriberAction {
        TranscriberAction(id: "pause", title: ModelsDownloadLogic.pauseTitle(cancelling: cancelling), symbol: "pause.circle",
                     isEnabled: !cancelling, perform: perform)
    }

    private func setActiveAction(_ title: String, enabled: Bool, perform: @escaping () -> Void) -> TranscriberAction {
        TranscriberAction(id: "set-active", title: title, symbol: "checkmark.circle", shortcut: ModelsShortcuts.setActive,
                     isEnabled: enabled, perform: perform)
    }

    /// The card actions of a downloadable transcription model, in the order the card offers them.
    private func backendActions(
        _ option: BackendOption,
        isActive: Bool,
        title: String = ModelsCopy.Pane.setActive,
        disabledReason: String? = nil,
        onSetActive: (() -> Void)? = nil
    ) -> [TranscriberAction] {
        guard appState.pendingModelFileOperations[option.model] == nil else { return [] }
        let incompatibility = option.incompatibilityReason()
        if downloadingModels.contains(option.model) {
            return [pauseAction(cancelling: appState.modelLibrary.cancellingDownloads.contains(option.model)) { cancelDownload(option) }]
        }
        guard downloadedModels.contains(option.model) else {
            return [TranscriberAction(id: "download", title: downloadTitle(for: option.model, size: option.sizeLabel),
                                 symbol: "arrow.down.circle",
                                 isEnabled: incompatibility == nil) { startDownload(option) }]
        }
        var actions: [TranscriberAction] = []
        if option.backend == BackendOption.nemotron35Multilingual.backend, nemotron35UpdateAvailable {
            actions.append(TranscriberAction(id: "update", title: ModelsCopy.update, symbol: "arrow.triangle.2.circlepath",
                                        isEnabled: incompatibility == nil && controller.canModifyModelFiles) {
                nemotronToUpdate = option
            })
        }
        if !isActive {
            actions.append(setActiveAction(title, enabled: (incompatibility ?? disabledReason) == nil) {
                if let onSetActive { onSetActive() } else { controller.selectBackend(option) }
            })
        }
        if !option.isSystemManaged {
            actions.append(deleteAction(ModelsCopy.deleteEllipsis, enabled: controller.canModifyModelFiles && canDeleteModel(option)) {
                modelToDelete = option
            })
        }
        return actions
    }

    private func postProcessorActions(_ option: PostProcessorOption) -> [TranscriberAction] {
        guard appState.pendingModelFileOperations[option.id] == nil else { return [] }
        if downloadingPostProcModels.contains(option.id) {
            return [pauseAction(cancelling: appState.modelLibrary.cancellingDownloads.contains(option.id)) { cancelPostProcDownload(option) }]
        }
        guard downloadedPostProcModels.contains(option.id) else {
            guard option.isDownloadable else { return [] }
            return [TranscriberAction(id: "download", title: downloadTitle(for: option.id, size: option.sizeLabel),
                                      symbol: "arrow.down.circle") { startPostProcDownload(option) }]
        }
        var actions: [TranscriberAction] = []
        let update = appState.modelLibrary.cleanupModelUpdates[option.id]
        let notice = update.map { _ in
            ModelsUpdateNoticeLogic.notice(modelName: option.label, installedBuild: ModelsCopy.Pane.legacyBuild,
                                           activeFeature: ModelsCopy.Pane.cleanupFeature, updateActivates: isPostProcessorActive(option))
        }
        if update != nil, let notice {
            actions.append(TranscriberAction(id: "update", title: notice.updateTitle, symbol: "arrow.triangle.2.circlepath",
                                        isEnabled: controller.canModifyModelFiles) { postProcModelToUpdate = option })
        }
        if !isPostProcessorActive(option) {
            actions.append(setActiveAction(notice?.alternativeTitle ?? ModelsCopy.Pane.useForCleanup, enabled: true) {
                controller.selectPostProcessor(option)
            })
        }
        actions.append(deleteAction(ModelsCopy.deleteEllipsis, enabled: true) { postProcModelToDelete = option })
        return actions
    }

    private func liveCaptionActions() -> [TranscriberAction] {
        let modelID = MeetingLiveCaptionModelStore.modelID
        guard appState.pendingModelFileOperations[modelID] == nil else { return [] }
        if isDownloadingLiveCaptionModel {
            return [pauseAction(cancelling: isCancellingLiveCaptionModelDownload) { pauseLiveCaptionModelDownload() }]
        }
        guard isLiveCaptionModelDownloaded else {
            return [TranscriberAction(id: "download", title: downloadTitle(for: modelID, size: MeetingLiveCaptionModelStore.sizeLabel),
                                      symbol: "arrow.down.circle") { startLiveCaptionModelDownload() }]
        }
        var actions: [TranscriberAction] = []
        if !isLiveBackendActive(.parakeetRealtimeEOU) {
            actions.append(setActiveAction(ModelsCopy.Pane.setActive, enabled: true) { setLiveBackend(.parakeetRealtimeEOU) })
        }
        actions.append(deleteAction(ModelsCopy.deleteEllipsis, enabled: controller.canModifyModelFiles) {
            showDeleteLiveCaptionModelConfirmation = true
        })
        return actions
    }

    private func cotypistActions(_ model: CotypistModel) -> [TranscriberAction] {
        switch cotypist.state(of: model) {
        case .downloading:
            return [pauseAction(cancelling: false) { cotypist.cancelDownload(model) }]
        case .ready:
            guard appState.config.cotypistModel != model else { return [] }
            return [
                setActiveAction(ModelsCopy.Pane.useForCotypist, enabled: true) {
                    controller.setSettingFromUI("cotypist_model", value: model.rawValue)
                },
                deleteAction(ModelsCopy.deleteEllipsis, enabled: true) { cotypistModelToDelete = model },
            ]
        case .missing, .failed:
            return [TranscriberAction(id: "download", title: cotypistDownloadTitle(model),
                                      symbol: "arrow.down.circle") { cotypist.download(model) }]
        case .unavailable:
            return []
        }
    }

    private func cotypistDownloadTitle(_ model: CotypistModel) -> String {
        var stopped: ModelDownloadPhase?
        if case .failed = cotypist.state(of: model) { stopped = .failed }
        return ModelsDownloadLogic.startTitle(stopped: stopped, size: model.sizeLabel)
    }

    private func screenActions() -> [TranscriberAction] {
        [
            TranscriberAction(id: "models-mode", title: effectiveAllModels ? ModelsCopy.Dialogs.showJobs : ModelsCopy.allModels,
                              symbol: effectiveAllModels ? "square.grid.2x2" : "list.bullet") {
                if effectiveAllModels { showJobs() } else { showAllModelsMode() }
            },
            MeetingsActivityActions.ask(scope: .meetings) { controller.showMeetingChatWindowIndex() },
            TranscriberAction(id: "scope", title: ModelsCopy.Dialogs.showCategory, symbol: "line.3.horizontal.decrease.circle",
                         children: [TranscriberActionSection(id: "scopes", actions:
                            [TranscriberAction(id: "scope-all", title: ModelsCopy.allCategories, symbol: "circle", isChosen: scope == nil) { scope = nil }]
                            + visibleCategories.map { category in
                                TranscriberAction(id: "scope-\(category.rawValue)", title: category.title,
                                             symbol: "circle", isChosen: scope == category) { scope = category }
                            })]),
            TranscriberAction(id: "check-updates", title: ModelsCopy.Dialogs.checkForUpdates, symbol: "arrow.clockwise") {
                controller.checkCleanupModelUpdates(force: true)
                checkNemotron35Update()
                list.showToast(ModelsCopy.Dialogs.checkingForUpdates)
            },
        ]
    }

    /// What the Settings page draws in its one bar for this list: the model count, Return's action
    /// and, when Return updates, Set active with its own key.
    private func sectionBar(_ state: ListState) -> SettingsSectionBar {
        let primary = primaryAction(for: state.entry)
        let setActive = primary?.id == "update" ? setActiveChoice(for: state.entry) : nil
        return ModelsListLogic.sectionBar(
            count: ModelsListLogic.countLabel(state.sections.flatMap(\.entries), of: state.entries.count,
                                              isFiltered: scope != nil || !query.allSatisfy(\.isWhitespace)),
            primaryLabel: primary?.title,
            // The way back to the jobs stands where no set active button needs the place.
            secondaryLabel: setActive?.title ?? ModelsCopy.jobs,
            toast: list.toast,
            perform: run
        )
    }

    private func setActiveChoice(for entry: ModelsListEntry?) -> TranscriberAction? {
        entry.flatMap { entryActions($0).first { $0.id == "set-active" && $0.isEnabled } }
    }

    /// A press on the page's bar. It reads the list as it is now, since an equal bar is not sent again.
    private func run(_ command: SettingsSectionBar.Command) {
        switch command {
        case .primary:
            runPrimary(listState.entry)
        case .secondary:
            if let choice = setActiveChoice(for: listState.entry) {
                choice.perform()
            } else {
                showJobs()
            }
        case .toastAction, .cancel:
            break
        }
    }

    // MARK: - 4. DIALOGS

    /// The confirmations every delete and update waits for.
    private func dialogs(_ content: some View) -> some View {
        let sharedConfirmation = modelDeleteConfirmation
        return content
        .alert(
            sharedConfirmation?.title ?? "Delete \"\(modelToDelete?.label ?? "")\"?",
            isPresented: Binding(
                get: { modelToDelete != nil },
                set: { if !$0 { modelToDelete = nil } }
            )
        ) {
            Button(ModelsCopy.cancel, role: .cancel) {
                modelToDelete = nil
            }
            Button(sharedConfirmation?.confirmLabel ?? ModelsCopy.delete, role: .destructive) {
                guard let option = modelToDelete, canDeleteModel(option) else {
                    modelToDelete = nil
                    return
                }
                deleteModel(option)
                modelToDelete = nil
            }
            .disabled(modelToDelete.map { !canDeleteModel($0) } ?? true)
        } message: {
            Text(sharedConfirmation?.message
                 ?? ModelsCopy.Dialogs.deleteFilesAgain)
        }
        .alert(
            "Delete \"\(postProcModelToDelete?.label ?? "")\"?",
            isPresented: Binding(
                get: { postProcModelToDelete != nil },
                set: { if !$0 { postProcModelToDelete = nil } }
            )
        ) {
            Button(ModelsCopy.cancel, role: .cancel) {
                postProcModelToDelete = nil
            }
            Button(ModelsCopy.delete, role: .destructive) {
                guard let option = postProcModelToDelete else { return }
                deletePostProcModel(option)
                postProcModelToDelete = nil
            }
        } message: {
            Text(postProcessorDeleteMessage)
        }
        .alert(
            postProcessorUpdateTitle,
            isPresented: Binding(
                get: { postProcModelToUpdate != nil },
                set: { if !$0 { postProcModelToUpdate = nil } }
            )
        ) {
            Button(ModelsCopy.cancel, role: .cancel) {
                postProcModelToUpdate = nil
            }
            Button(ModelsCopy.update) {
                guard let option = postProcModelToUpdate else { return }
                startPostProcDownload(option)
                postProcModelToUpdate = nil
            }
        } message: {
            Text(postProcessorUpdateMessage)
        }
        .alert(
            "Update \(nemotronToUpdate?.label ?? "")?",
            isPresented: Binding(
                get: { nemotronToUpdate != nil },
                set: { if !$0 { nemotronToUpdate = nil } }
            )
        ) {
            Button(ModelsCopy.cancel, role: .cancel) {
                nemotronToUpdate = nil
            }
            Button(ModelsCopy.update, role: .destructive) {
                guard let option = nemotronToUpdate else { return }
                updateNemotron35(option)
                nemotronToUpdate = nil
            }
        } message: {
            Text(ModelsCopy.Dialogs.nemotronUpdateMessage)
        }
        .alert(
            "Download \(bodhanVariantToDownload?.label ?? ModelsCopy.Dialogs.variantWord)?",
            isPresented: Binding(
                get: { bodhanVariantToDownload != nil },
                set: { if !$0 { bodhanVariantToDownload = nil } }
            )
        ) {
            Button(ModelsCopy.cancel, role: .cancel) {
                bodhanVariantToDownload = nil
            }
            Button(ModelsCopy.download) {
                guard let option = bodhanVariantToDownload else { return }
                selectBodhanVariant(option.model)
                startDownload(option)
                bodhanVariantToDownload = nil
            }
        } message: {
            Text(ModelsRowChipResolver.variantDownloadMessage(label: bodhanVariantToDownload?.label,
                                                              size: bodhanVariantToDownload?.sizeLabel))
        }
        .alert(
            "Delete \"\(MeetingLiveCaptionModelStore.label)\"?",
            isPresented: $showDeleteLiveCaptionModelConfirmation
        ) {
            Button(ModelsCopy.cancel, role: .cancel) {}
            Button(ModelsCopy.delete, role: .destructive) {
                deleteLiveCaptionModel()
            }
        } message: {
            Text(ModelsCopy.Dialogs.liveCaptionDeleteMessage)
        }
        .alert("Delete \(cotypistModelToDelete?.label ?? ModelsCopy.Dialogs.modelWord)?", isPresented: Binding(
            get: { cotypistModelToDelete != nil },
            set: { if !$0 { cotypistModelToDelete = nil } }
        )) {
            Button(ModelsCopy.delete, role: .destructive) {
                if let model = cotypistModelToDelete { cotypist.delete(model) }
                cotypistModelToDelete = nil
            }
            Button(ModelsCopy.cancel, role: .cancel) { cotypistModelToDelete = nil }
        } message: {
            Text(ModelsCopy.Dialogs.cotypistDeleteMessage)
        }
    }

    private var postProcessorUpdateTitle: String {
        guard let option = postProcModelToUpdate else { return "" }
        return "Update \(option.label)?"
    }

    private var postProcessorUpdateMessage: String {
        guard let option = postProcModelToUpdate,
              let update = appState.modelLibrary.cleanupModelUpdates[option.id] else { return "" }
        let installed = appState.modelLibrary.installedCleanupReleases[option.id]
        let size = ByteCountFormatter.string(fromByteCount: update.downloadByteCount(replacing: installed), countStyle: .file)
        return (update.notes.map { $0 + "\n\n" } ?? "")
            + "\(size) download. Cleanup keeps using the current model until the update finishes."
    }

    private var postProcessorDeleteMessage: String {
        guard let option = postProcModelToDelete, !option.isDownloadable else {
            return ModelsCopy.Dialogs.deleteFilesAgain
        }
        return ModelsCopy.Dialogs.deleteFilesLegacy
    }

    private var activeFeatureTourTarget: FeatureTourTarget? {
        appState.activeFeatureTourTarget
    }

    private func liveCaptionModelCard(entry: ModelsListEntry, showsActionButtons: Bool = true,
                                      jobFacts: JobPaneFacts? = nil) -> some View {
        let isActive = isLiveCaptionModelDownloaded
            && appState.config.enableLiveStreamingPartials
            && appState.config.resolvedMeetingLiveCaptionBackend == .parakeetRealtimeEOU

        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            ModelsPaneText(ModelsCopy.Pane.liveCaptionCardText)
            if let jobFacts {
                ModelsJobFactsGrid(facts: jobFacts, variantText: nil, hasVariantControl: false) { EmptyView() }
            } else {
                paneFacts(entry, extra: [(ModelsCopy.Chips.language, ModelsCopy.Pane.english)])
            }

            if shouldShowDownloadStatus(for: MeetingLiveCaptionModelStore.modelID,
                                        isDownloading: isDownloadingLiveCaptionModel) {
                downloadProgressView(
                    for: MeetingLiveCaptionModelStore.modelID,
                    fallbackProgress: liveCaptionDownloadProgress,
                    fallbackMessage: downloadMessages[MeetingLiveCaptionModelStore.modelID],
                    isDownloading: isDownloadingLiveCaptionModel
                )
            }

            if let operation = appState.pendingModelFileOperations[MeetingLiveCaptionModelStore.modelID] {
                modelOperationStatus(operation)
            } else if showsActionButtons {
                liveCaptionActionButtons(isActive: isActive)
            }
            modelOperationFailure(for: MeetingLiveCaptionModelStore.modelID)
        }
        .modelFormGroup()
    }

    private func liveCaptionActionButtons(isActive: Bool) -> some View {
        var buttons: [ModelsInspectorButton] = []
        if isDownloadingLiveCaptionModel {
            buttons.append(pauseButton(cancelling: isCancellingLiveCaptionModelDownload) {
                pauseLiveCaptionModelDownload()
            })
        } else if isLiveCaptionModelDownloaded {
            if !isActive {
                buttons.append(ModelsInspectorButton(
                    id: "set-active", title: ModelsCopy.Pane.setActive, prominent: true,
                    perform: {
                        controller.updateConfig {
                            $0.meetingLiveCaptionBackend = MeetingLiveCaptionBackend.parakeetRealtimeEOU.rawValue
                            $0.enableLiveStreamingPartials = true
                        }
                    }))
            }
            buttons.append(ModelsInspectorButton(
                id: "delete", title: ModelsCopy.Pane.deleteLiveCaptionModel,
                isEnabled: controller.canModifyModelFiles,
                perform: { showDeleteLiveCaptionModelConfirmation = true }))
        } else {
            buttons.append(ModelsInspectorButton(
                id: "download",
                title: downloadTitle(for: MeetingLiveCaptionModelStore.modelID, size: MeetingLiveCaptionModelStore.sizeLabel),
                prominent: true,
                perform: { startLiveCaptionModelDownload() }))
        }
        return inspectorActionGroups(buttons)
    }

    /// Pauses the live caption download; a later Download resumes it.
    private func pauseLiveCaptionModelDownload() {
        guard !isCancellingLiveCaptionModelDownload else { return }
        let task = liveCaptionDownloadTask
        task?.cancel()
        let cancellationGeneration = liveCaptionDownloadGeneration.begin()
        isCancellingLiveCaptionModelDownload = true
        Task {
            let shouldCancel = await MainActor.run {
                liveCaptionDownloadGeneration.contains(cancellationGeneration)
            }
            guard shouldCancel else { return }
            await ManagedASRModelDownloader.cancelAndWait(
                modelID: MeetingLiveCaptionModelStore.modelID
            )
            _ = await task?.value
            await MainActor.run {
                guard liveCaptionDownloadGeneration.clear(cancellationGeneration) else { return }
                liveCaptionDownloadTask = nil
                isDownloadingLiveCaptionModel = false
                isCancellingLiveCaptionModelDownload = false
                liveCaptionDownloadProgress = 0
            }
        }
        liveCaptionDownloadProgress = 0
        downloadMessages[MeetingLiveCaptionModelStore.modelID] = ModelsCopy.Downloads.pausedResume
        if let snapshot = downloadSnapshots[MeetingLiveCaptionModelStore.modelID] {
            downloadSnapshots[MeetingLiveCaptionModelStore.modelID] = snapshot.replacing(
                phase: .paused,
                message: ModelsCopy.Downloads.pausedResume
            )
        }
    }

    private func startLiveCaptionModelDownload() {
        guard !isDownloadingLiveCaptionModel,
              appState.pendingModelFileOperations[MeetingLiveCaptionModelStore.modelID] == nil else { return }
        isCancellingLiveCaptionModelDownload = false
        isDownloadingLiveCaptionModel = true
        liveCaptionDownloadProgress = 0
        downloadMessages.removeValue(forKey: MeetingLiveCaptionModelStore.modelID)
        downloadSnapshots.removeValue(forKey: MeetingLiveCaptionModelStore.modelID)
        let generation = liveCaptionDownloadGeneration.begin()
        liveCaptionDownloadTask = Task {
            // Refresh once after files settle, including cancellation/failure races.
            // The controller coalesces requests and scans off the main actor.
            defer { controller.refreshSettingsModelAvailability(force: true) }
            do {
                try await MeetingLiveCaptionModelStore.download { progress in
                    Task { @MainActor in
                        guard liveCaptionDownloadGeneration.contains(generation) else { return }
                        liveCaptionDownloadProgress = progress
                    }
                } progressSnapshot: { snapshot in
                    Task { @MainActor in
                        guard liveCaptionDownloadGeneration.contains(generation) else { return }
                        downloadSnapshots[MeetingLiveCaptionModelStore.modelID] = snapshot
                        if let fraction = snapshot.fractionCompleted {
                            liveCaptionDownloadProgress = fraction
                        }
                    }
                }
                guard !Task.isCancelled,
                      liveCaptionDownloadGeneration.contains(generation)
                else { return }
                isLiveCaptionModelDownloaded = true
            } catch is CancellationError {
                // Cancellation is an expected user action.
            } catch {
                fputs("[transcriber-native] live caption model download failed: \(error)\n", stderr)
                // The row and the pane say that it stopped and why, as for every other model.
                if liveCaptionDownloadGeneration.contains(generation) {
                    let message = error.localizedDescription
                    downloadMessages[MeetingLiveCaptionModelStore.modelID] = message
                    if let snapshot = downloadSnapshots[MeetingLiveCaptionModelStore.modelID] {
                        downloadSnapshots[MeetingLiveCaptionModelStore.modelID] = snapshot.replacing(
                            phase: .failed, message: message)
                    }
                }
            }
            guard liveCaptionDownloadGeneration.clear(generation) else { return }
            isDownloadingLiveCaptionModel = false
            isCancellingLiveCaptionModelDownload = false
            liveCaptionDownloadProgress = 0
            liveCaptionDownloadTask = nil
            if isLiveCaptionModelDownloaded {
                downloadMessages.removeValue(forKey: MeetingLiveCaptionModelStore.modelID)
                downloadSnapshots.removeValue(forKey: MeetingLiveCaptionModelStore.modelID)
            }
        }
    }

    private func deleteLiveCaptionModel() {
        let modelID = MeetingLiveCaptionModelStore.modelID
        guard let mutation = controller.beginModelFileOperation(.deleting, modelID: modelID) else { return }
        Task {
            var failure: String?
            defer { controller.endModelFileOperation(mutation, modelID: modelID, failure: failure) }
            do {
                try await Task.detached(priority: .userInitiated) {
                    try MeetingLiveCaptionModelStore.delete()
                }.value
                isLiveCaptionModelDownloaded = false
                if appState.config.resolvedMeetingLiveCaptionBackend == .parakeetRealtimeEOU {
                    controller.updateConfig { $0.enableLiveStreamingPartials = false }
                }
            } catch {
                fputs("[transcriber-native] live caption model delete failed: \(error)\n", stderr)
                failure = "Couldn’t delete \(MeetingLiveCaptionModelStore.label): \(error.localizedDescription)"
                isLiveCaptionModelDownloaded = MeetingLiveCaptionModelStore.isDownloaded()
            }
        }
    }

    @ViewBuilder
    private func bodhanCard(entry: ModelsListEntry, selection: Binding<String>, isCore: Bool,
                            showsActionButtons: Bool = true, jobFacts: JobPaneFacts? = nil) -> some View {
        let variants = BackendOption.compatibleOptions(BackendOption.bodhanFamily).filter { BodhanModel(rawValue: $0.model)?.isCore == isCore }
        if let selected = variants.first(where: { $0.model == selection.wrappedValue }) ?? variants.first {
            modelCard(option: selected, entry: variantEntry(entry, selected), precisionSelection: selection,
                      showsActionButtons: showsActionButtons, jobFacts: jobFacts)
        }
    }

    // MARK: - 5. CARDS

    private func cotypistModelCard(_ model: CotypistModel, entry: ModelsListEntry) -> some View {
        let state = cotypist.state(of: model)
        let isSelected = appState.config.cotypistModel == model

        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            ModelsPaneText(model.summary)
            paneFacts(entry)

            if case .downloading(let fraction) = state {
                downloadProgressView(for: "cotypist-" + model.rawValue, fallbackProgress: fraction,
                                     snapshot: cotypist.downloadSnapshots[model])
            }

            cotypistActionButtons(model: model, state: state, isSelected: isSelected)
        }
        .modelFormGroup()
    }

    private func cotypistActionButtons(model: CotypistModel, state: CotypistSetup.ModelState, isSelected: Bool) -> some View {
        if case .unavailable = state {
            return AnyView(Text(ModelsCopy.Pane.comingSoon)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary))
        }
        var buttons: [ModelsInspectorButton] = []
        switch state {
        case .downloading:
            buttons.append(pauseButton(cancelling: false) { cotypist.cancelDownload(model) })
        case .ready:
            if !isSelected {
                buttons.append(ModelsInspectorButton(
                    id: "set-active", title: ModelsCopy.Pane.useForCotypist, prominent: true,
                    perform: { controller.setSettingFromUI("cotypist_model", value: model.rawValue) }))
                buttons.append(ModelsInspectorButton(
                    id: "delete", title: "Delete \(model.label)",
                    perform: { cotypistModelToDelete = model }))
            }
        case .missing, .failed:
            buttons.append(ModelsInspectorButton(
                id: "download", title: cotypistDownloadTitle(model),
                prominent: true,
                perform: { cotypist.download(model) }))
        case .unavailable:
            break
        }
        return AnyView(inspectorActionGroups(buttons))
    }

    /// The pane's buttons: the main action filled in Mist, the others bordered, each label inside
    /// its pill so the whole pill is clickable. Labels keep one line; a row too narrow for every
    /// button wraps to a second line instead.
    private func modelCardButton(_ title: String, prominent: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(TranscriberTheme.captionMedium())
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, TranscriberTheme.spacing10)
                .frame(minHeight: rem(TranscriberControlSize.regular.height))
        }
        .buttonStyle(.transcriber(prominent ? .primary : .secondary))
    }

    /// Delete in coral with a hairline edge; every delete waits for a confirmation.
    private func modelDeleteButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(ModelsCopy.delete)
                .font(TranscriberTheme.captionMedium())
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, TranscriberTheme.spacing10)
                .frame(minHeight: rem(TranscriberControlSize.regular.height))
        }
        .buttonStyle(.transcriber(.destructive))
        .help(title)
        .accessibilityLabel(title)
    }

    private func selectQuillModel(backend: TranscriptCleanupBackendOption, model: String) {
        controller.updateConfig {
            $0.quilBackend = backend.backend
            $0.quilModel = model
        }
        if appState.config.enableQuilMode {
            _ = controller.ensureQuilModelIsAvailable()
        }
    }

    private func gemmaCleanupModelCard(_ model: Gemma4LiteRTModel, entry: ModelsListEntry, forQuill: Bool = false) -> some View {
        let option = BackendOption.gemma4LiteRT(model)
        let isDownloaded = downloadedModels.contains(option.model)
        let isCompatible = forQuill || TranscriptCleanupBackendOption.gemma4LiteRT
            .isCompatible(with: appState.selectedBackend)

        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            modelCard(
                option: option,
                entry: entry,
                isActive: isDownloaded
                    && (forQuill
                        ? appState.config.quilBackend == TranscriptCleanupBackendOption.gemma4LiteRT.backend && appState.config.quilModel == model.repoID
                        : appState.selectedPostProcessorBackend == .gemma4LiteRT && appState.config.postProcessorGemmaModel == model.repoID),
                onSetActive: {
                    if forQuill {
                        selectQuillModel(backend: .gemma4LiteRT, model: model.repoID)
                    } else {
                        controller.selectGemma4PostProcessor(model)
                    }
                },
                description: model.isCleanupOnly ? option.description : forQuill
                    ? ModelsCopy.Pane.gemmaQuillDescription
                    : "An experimental local option for filler removal, formatting, and obvious transcript errors. It shares the \(model.label) download with dictation and Quill.",
                downloadedLabel: isCompatible ? ModelsCopy.downloaded : ModelsCopy.Pane.usedForDictation,
                actionTitle: forQuill ? ModelsCopy.Pane.useForQuill : ModelsCopy.Pane.useForCleanup,
                activationDisabledReason: isCompatible
                    ? nil
                    : ModelsCopy.Pane.unavailableGemmaDictationLong,
                // The shared card below holds the one Delete of this file, with its reason.
                showsDelete: false
            )
            gemmaModelUsesCard(model: model, isDownloaded: isDownloaded)
        }
    }

    /// Every feature sharing this Gemma download, drawn through the shared model use list, and
    /// the removal block naming the shared file and why Delete download stays disabled until
    /// every active feature switches away.
    private func gemmaUses(for model: Gemma4LiteRTModel, isDownloaded: Bool) -> [TranscriberModelUseList.Use] {
        let gemmaOption = BackendOption.gemma4LiteRT(model)
        return ModelsUseLogic.gemmaUses(
            isDownloaded: isDownloaded,
            quillIsActive: isGemmaActive(model, forQuill: true),
            dictationIsActive: appState.selectedBackend.backend == gemmaOption.backend
                && appState.selectedBackend.model == model.repoID,
            cleanupIsActive: isGemmaActive(model, forQuill: false))
    }

    /// The reason a shared Gemma file is blocked from deletion, or nil when every use has
    /// switched away or the file is not a shared Gemma model.
    private func deleteBlockedReason(for option: BackendOption) -> String? {
        guard let model = gemmaModel(for: option) else { return nil }
        return ModelsRemovalPolicy.blockedReason(
            uses: gemmaUses(for: model, isDownloaded: downloadedModels.contains(option.model)))
    }

    /// Whether a model delete may run, guarding every shared Gemma file through the same policy
    /// as its uses card.
    private func canDeleteModel(_ option: BackendOption) -> Bool {
        deleteBlockedReason(for: option) == nil
    }

    private func gemmaModel(for option: BackendOption) -> Gemma4LiteRTModel? {
        Gemma4LiteRTModel.allCases.first { BackendOption.gemma4LiteRT($0) == option }
    }

    private var modelDeleteConfirmation: ModelsRemovalConfirmation? {
        guard let option = modelToDelete, let model = gemmaModel(for: option) else { return nil }
        return ModelsUseLogic.removalConfirmation(title: option.label, size: ModelsDownloadLogic.sizeText(option.sizeLabel),
                                                  uses: gemmaUses(for: model, isDownloaded: downloadedModels.contains(option.model)))
    }

    @ViewBuilder
    private func gemmaModelUsesCard(model: Gemma4LiteRTModel, isDownloaded: Bool) -> some View {
        let repo = model.repoID
        let uses = gemmaUses(for: model, isDownloaded: isDownloaded)
        let blocked = ModelsRemovalPolicy.blockedReason(uses: uses)
        TranscriberCard(style: .inset, inset: TranscriberTheme.spacing12, showsBorder: false) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                Text(ModelsCopy.Pane.sharedDownload)
                    .font(TranscriberTheme.sectionHeading())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                // Each use stands whole above the list's fade or is not drawn.
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(uses.enumerated()), id: \.element.id) { index, use in
                        let row = VStack(alignment: .leading, spacing: 0) {
                            if index > 0 {
                                Rectangle()
                                    .fill(TranscriberTheme.listHairline)
                                    .frame(height: TranscriberTheme.hairline)
                                    .accessibilityHidden(true)
                            }
                            TranscriberModelUseList(uses: [use])
                        }
                        // The first use stays with its heading, under the fade if need be.
                        // Hidden, it would leave a plate with a title and nothing in it.
                        if index > 0 {
                            row.modifier(SidebarWholeRow(room: TranscriberTheme.spacing24))
                        } else {
                            row
                        }
                    }
                }
                if ModelsQuillChangeLogic.showsPopup(for: model) {
                    changeQuillModelPopup(excluding: model)
                }
                SettingsDivider()
                Text(ModelsRemovalPolicy.removeTitle)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                if let blocked {
                    Text(blocked)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                modelDeleteButton(ModelsRemovalPolicy.blockedTitle) {
                    modelToDelete = BackendOption.gemma4LiteRT(model)
                }
                .disabled(blocked != nil || !isDownloaded || !controller.canModifyModelFiles || appState.pendingModelFileOperations[repo] != nil)
            }
        }
    }

    /// The full-width pop-up that switches Quill to another model, drawn under the shared uses
    /// so the removal block's switch-first instruction has its control in the same pane.
    private func changeQuillModelPopup(excluding model: Gemma4LiteRTModel) -> some View {
        TranscriberMenuTrigger(itemID: "models.change-quill-model", title: ModelsCopy.Pane.changeQuillModel,
                          sections: quillModelChangeSections(excluding: model),
                          keepsSectionTitles: true, help: ModelsCopy.Pane.switchQuillHelp) {
            HStack(spacing: TranscriberTheme.spacing8) {
                Text(ModelsCopy.Pane.changeQuillModel)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .lineLimit(1)
                Spacer(minLength: TranscriberTheme.spacing4)
                TranscriberIcon(.caretUpDown, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, TranscriberTheme.spacing8)
            .frame(maxWidth: .infinity)
            .transcriberTriggerChrome(.field)
        }
        .accessibilityIdentifier("models.change-quill-model")
    }

    /// The picks the Change Quill model pop-up offers. Another installed general-purpose Gemma
    /// can take over from this download; when none is installed the pop-up offers the missing
    /// downloads instead, so nobody is told to switch to a model that is not on the Mac.
    private func quillModelChangeSections(excluding model: Gemma4LiteRTModel) -> [TranscriberActionSection] {
        let installed = ModelsQuillChangeLogic.installedAlternatives(excluding: model, downloaded: downloadedModels)
        if ModelsRemovalPolicy.pickerOffersDownloads(installedAlternatives: installed.count) {
            let downloads = ModelsQuillChangeLogic.downloadAlternatives(excluding: model, downloaded: downloadedModels).map { choice in
                TranscriberAction(id: "quill-download-\(choice.repoID)", title: "Download \(choice.label)",
                             symbol: "arrow.down.circle", subtitle: choice.maker) {
                    startDownload(BackendOption.gemma4LiteRT(choice))
                }
            }
            return [TranscriberActionSection(id: "quill-model-downloads", title: ModelsCopy.Pane.downloadAModel, actions: downloads)]
        }
        let rows = installed.map { choice in
            TranscriberAction(id: "quill-model-\(choice.repoID)", title: choice.label, symbol: "",
                         isChosen: appState.config.quilBackend == TranscriptCleanupBackendOption.gemma4LiteRT.backend
                             && appState.config.quilModel == choice.repoID,
                         subtitle: choice.maker) {
                selectQuillModel(backend: .gemma4LiteRT, model: choice.repoID)
            }
        }
        return [TranscriberActionSection(id: "quill-model-installed", title: ModelsCopy.Pane.installedModels,
                                    actions: rows, kind: .radio)]
    }

    private func postProcModelCard(_ option: PostProcessorOption, entry: ModelsListEntry) -> some View {
        let isDownloaded = downloadedPostProcModels.contains(option.id)
        let isActive = isDownloaded && isPostProcessorActive(option)
        let isDownloading = downloadingPostProcModels.contains(option.id)
        let progress = downloadProgressPostProc[option.id] ?? 0
        let showsDownloadStatus = shouldShowDownloadStatus(for: option.id, isDownloading: isDownloading)
        let availableUpdate = isDownloaded ? appState.modelLibrary.cleanupModelUpdates[option.id] : nil
        let updateNotice = availableUpdate.map { _ in
            ModelsUpdateNoticeLogic.notice(modelName: option.label, installedBuild: ModelsCopy.Pane.legacyBuild,
                                           activeFeature: ModelsCopy.Pane.cleanupFeature, updateActivates: isActive)
        }

        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            ModelsPaneText(option.description)
            paneFacts(entry)

            // What is new stands in the question that Update asks.
            if let updateNotice {
                TranscriberNotice(style: .info, title: updateNotice.title, message: updateNotice.message,
                                  titleTakesInk: true)
            }

            if showsDownloadStatus {
                downloadProgressView(
                    for: option.id,
                    fallbackProgress: progress,
                    fallbackMessage: downloadMessages[option.id],
                    isDownloading: isDownloading
                )
            }

            if let operation = appState.pendingModelFileOperations[option.id] {
                modelOperationStatus(operation)
            } else {
                postProcActionButtons(option: option, isActive: isActive, isDownloaded: isDownloaded,
                                      isDownloading: isDownloading,
                                      availableUpdate: availableUpdate, updateNotice: updateNotice)
            }
            modelOperationFailure(for: option.id)
        }
        .modelFormGroup()
    }

    private func postProcActionButtons(option: PostProcessorOption, isActive: Bool, isDownloaded: Bool,
                                       isDownloading: Bool,
                                       availableUpdate: CleanupModelRelease?,
                                       updateNotice: ModelsUpdateResult?) -> some View {
        if isDownloading {
            let cancelling = appState.modelLibrary.cancellingDownloads.contains(option.id)
            return AnyView(inspectorActionGroups([pauseButton(cancelling: cancelling) {
                cancelPostProcDownload(option)
            }]))
        }
        if isDownloaded {
            var buttons: [ModelsInspectorButton] = []
            if let availableUpdate, let updateNotice {
                buttons.append(ModelsInspectorButton(
                    id: "update", title: updateNotice.updateTitle,
                    prominent: true, isEnabled: controller.canModifyModelFiles,
                    help: availableUpdate.notes ?? ModelsCopy.Pane.improvedVersionHelp,
                    perform: { postProcModelToUpdate = option }))
            }
            if !isActive {
                // Until updated, choosing this card runs the older model.
                let alternativeTitle = updateNotice?.alternativeTitle ?? ModelsCopy.Pane.useForCleanup
                buttons.append(ModelsInspectorButton(
                    id: "set-active", title: alternativeTitle, prominent: updateNotice == nil,
                    perform: { controller.selectPostProcessor(option) }))
            }
            buttons.append(ModelsInspectorButton(
                id: "delete", title: "Delete \(option.label)",
                perform: { postProcModelToDelete = option }))
            return AnyView(inspectorActionGroups(buttons))
        }
        if option.isDownloadable {
            return AnyView(inspectorActionGroups([ModelsInspectorButton(
                id: "download",
                title: downloadTitle(for: option.id, size: option.sizeLabel),
                prominent: true,
                perform: { startPostProcDownload(option) })]))
        }
        return AnyView(Text(ModelsCopy.Pane.noLongerAvailable)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textTertiary))
    }

    private func familyCard(
        entry: ModelsListEntry,
        subtitle: String,
        defaultBadge: String,
        selection: Binding<String>,
        options: [BackendOption],
        showsActionButtons: Bool = true,
        jobFacts: JobPaneFacts? = nil
    ) -> some View {
        let selectedOption = options.first(where: { $0.model == selection.wrappedValue }) ?? options[0]
        let isActive = appState.selectedBackend == selectedOption
        let isDownloaded = downloadedModels.contains(selectedOption.model)
        let isDownloading = downloadingModels.contains(selectedOption.model)
        let progress = downloadProgress[selectedOption.model] ?? 0
        let showsDownloadStatus = shouldShowDownloadStatus(for: selectedOption.model, isDownloading: isDownloading)
        let incompatibilityReason = selectedOption.incompatibilityReason()

        func variantPopup() -> some View {
            let variantChoices = options.map { option in
                TranscriberAction(id: option.model, title: option.label, symbol: "cpu", subtitle: option.maker)
            }
            let variantIndex = options.firstIndex(where: { $0.model == selection.wrappedValue })
            return TranscriberPopUpButton(itemID: paneControlID("variant"), label: ModelsCopy.Chips.variant, choices: variantChoices,
                              selectedIndex: variantIndex,
                              closedTitle: ModelsInspectorLayout.closedVariantTitle(selectedOption.label, family: entry.title),
                              isFormField: true) { index in
                guard options.indices.contains(index) else { return }
                selection.wrappedValue = options[index].model
            }
            .help(selectedOption.label)
            .disabled(incompatibilityReason != nil)
        }

        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            ModelsPaneText(selectedOption.description.isEmpty ? subtitle : selectedOption.description)
            if let jobFacts {
                ModelsJobFactsGrid(facts: jobFacts, variantText: nil, hasVariantControl: true) {
                    variantPopup().frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                paneFacts(variantEntry(entry, selectedOption), extra: [(ModelsCopy.Pane.defaultLabel, defaultBadge)])
                inspectorField("variant", isLocked: incompatibilityReason != nil) { variantPopup() }
            }

            if selectedOption == .parakeetRedux {
                Text(ModelsCopy.Pane.parakeetReduxAttribution)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }

            if selectedOption.supportsWhisperLanguageSelection {
                inspectorField("language", isLocked: incompatibilityReason != nil || isDownloading) {
                    TranscriberSettingControl(controller: controller, id: "whisper_language",
                                        allowedChoiceIDs: Set(WhisperKitLanguage.choices(for: selectedOption.model).map(\.rawValue)))
                        .accessibilityIdentifier(paneControlID("language"))
                        .help(paneSettingValue("whisper_language"))
                }
            }

            parakeetLanguageControls(for: selectedOption, isDownloading: isDownloading)

            if isDownloading, selectedOption.supportsWhisperLanguageSelection
                || selectedOption.backend == BackendOption.parakeetMultilingual.backend {
                lockedSettingsNote
            }

            if showsDownloadStatus, incompatibilityReason == nil {
                downloadProgressView(
                    for: selectedOption.model,
                    fallbackProgress: progress,
                    fallbackMessage: downloadMessages[selectedOption.model],
                    isDownloading: isDownloading
                )
            }

            if let incompatibilityReason {
                Label { Text(incompatibilityReason) } icon: { TranscriberIcon(.warning, size: TranscriberTheme.glyphMedium) }
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }

            actionButtons(
                for: selectedOption,
                isActive: isActive,
                isDownloaded: isDownloaded,
                isDownloading: isDownloading,
                incompatibilityReason: incompatibilityReason,
                showsActionButtons: showsActionButtons
            )
        }
        .modelFormGroup()
    }

    /// The one download presentation the list row, the pane and the Pause action read.
    private func downloadSummary(for modelID: String, variantID: String, fallbackProgress: Double,
                                 isDownloading: Bool,
                                 snapshot externalSnapshot: ModelDownloadProgress? = nil) -> ModelsDownloadSummary {
        ModelsDownloadLogic.summary(modelID: modelID, variantID: variantID,
                                    snapshot: externalSnapshot ?? downloadSnapshots[modelID],
                                    fallbackProgress: fallbackProgress, isDownloading: isDownloading)
    }

    /// A running or paused download: the bar, how much has arrived when that is known and one
    /// quiet line of facts. A download that failed draws nothing here, the pane says why under
    /// its header.
    @ViewBuilder
    private func downloadProgressView(
        for modelID: String,
        fallbackProgress: Double,
        fallbackMessage: String? = nil,
        isDownloading: Bool = true,
        snapshot externalSnapshot: ModelDownloadProgress? = nil
    ) -> some View {
        // Downloads this view doesn't own (Cotypist's) pass their snapshot in.
        let snapshot = externalSnapshot ?? downloadSnapshots[modelID]
        let stopped = isDownloading ? nil
            : ModelsDownloadLogic.stoppedPhase(snapshot: snapshot?.phase, message: fallbackMessage)
        if stopped != .failed {
            let summary = downloadSummary(for: modelID, variantID: modelID, fallbackProgress: fallbackProgress,
                                          isDownloading: isDownloading, snapshot: snapshot)
            let knowsBytes = !summary.transferredText.isEmpty
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
                if summary.paneShowsProgress, isDownloading || knowsBytes {
                    TranscriberProgressBar(fraction: summary.fraction, label: ModelsCopy.download)
                }
                if isDownloading || knowsBytes,
                   let line = ModelsDownloadLogic.paneLine(summary, rowOnScreen: !detailsReplaceList) {
                    Text(line)
                        .font(TranscriberTheme.caption())
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textSecondary)
                }
                let detail: [String] = stopped == .paused ? [ModelsCopy.Downloads.resumeToFinish]
                    : snapshot.map(downloadDetailFacts) ?? fallbackMessage.map { [$0] } ?? []
                if detail.contains(where: { !$0.isEmpty }) {
                    ModelsRowFactLines(facts: detail, font: TranscriberTheme.caption(),
                                       ink: TranscriberTheme.textSecondary, isSpokenByRow: false,
                                       wrapsLongFact: true)
                }
            }
        }
    }

    /// Why the download behind the pane's model ended with an error, or nil. A model this Mac
    /// cannot run says that instead.
    private func paneFailureMessage(_ entry: ModelsListEntry) -> String? {
        func failure(_ modelID: String, isDownloading: Bool) -> String? {
            ModelsDownloadLogic.failureMessage(isDownloading: isDownloading,
                                               snapshot: downloadSnapshots[modelID],
                                               message: downloadMessages[modelID])
        }
        func optionFailure(_ option: BackendOption?) -> String? {
            guard let option, option.incompatibilityReason() == nil else { return nil }
            return failure(option.model, isDownloading: downloadingModels.contains(option.model))
        }
        switch entry.kind {
        case .backend(let model), .liveBackend(let model):
            return optionFailure(BackendOption.all.first { $0.model == model })
        case .family(let family):
            let (options, selection) = familyOptions(family)
            return optionFailure(options.first { $0.model == selection.wrappedValue } ?? options.first)
        case .gemma(let raw, _):
            return optionFailure(Gemma4LiteRTModel(rawValue: raw).map { BackendOption.gemma4LiteRT($0) })
        case .liveCaption:
            return failure(MeetingLiveCaptionModelStore.modelID, isDownloading: isDownloadingLiveCaptionModel)
        case .postProcessor(let id):
            return failure(id, isDownloading: downloadingPostProcModels.contains(id))
        case .cotypist(let raw):
            guard let model = CotypistModel(rawValue: raw),
                  case .failed(let message) = cotypist.state(of: model) else { return nil }
            return message
        case .comingSoon, .unavailableDownload, .hosted:
            return nil
        }
    }

    /// Why a download stopped and the step that goes on.
    private func downloadStoppedNotice(_ message: String) -> some View {
        TranscriberNotice(style: .failure, title: ModelsCopy.Downloads.downloadStopped, message: ModelsDownloadLogic.failureText(message),
                          titleTakesInk: true)
            .help(message)
    }

    /// The quiet line of a running download: the file, how many are done, the speed and the time
    /// left. The transferred size stands above it.
    private func downloadDetailFacts(_ snapshot: ModelDownloadProgress) -> [String] {
        guard snapshot.phase == .downloading else { return [snapshot.message ?? ""] }
        var facts: [String] = []
        if let file = snapshot.currentFile?.split(separator: "/").last { facts.append(String(file)) }
        if snapshot.totalFileCount > 1 {
            let completed = min(max(snapshot.completedFileCount, 0), snapshot.totalFileCount)
            facts.append("\(completed) of \(snapshot.totalFileCount) files")
        }
        if snapshot.bytesPerSecond > 0 {
            facts.append(ModelDownloadDisplayFormatting.rate(snapshot.bytesPerSecond))
        }
        if let eta = snapshot.estimatedSecondsRemaining, let formattedETA = ModelDownloadDisplayFormatting.eta(eta) {
            facts.append("\(formattedETA) left")
        }
        if snapshot.retryCount > 0 { facts.append("retry \(snapshot.retryCount) of 3") }
        return facts
    }

    private func shouldShowDownloadStatus(for modelID: String, isDownloading: Bool) -> Bool {
        guard let phase = downloadSnapshots[modelID]?.phase else {
            return isDownloading || downloadMessages[modelID] != nil
        }
        return isDownloading || phase == .paused || phase == .failed
    }

    private func logoForBackend(_ option: BackendOption) -> String? {
        if option == .phonon25 { return "fermion-logo" }
        switch option.backend {
        case "fluidaudio": return "nvidia-logo"
        case "parakeet-unified": return "nvidia-logo"
        case "whisper": return "openai-logo"
        case "medasr": return "google-logo"
        case "cohere": return "cohere-logo"
        case "qwen": return "qwen-logo"
        case "nemotron35": return "nvidia-logo"
        case "bodhan": return "bodhan-logo"
        case "sensevoice": return "qwen-logo"
        case "gemma4-litert": return "google-logo"
        case "apple-speech": return "apple-system-logo"
        default: return nil
        }
    }

    private struct ModelsInspectorButton: Identifiable {
        let id: String
        let title: String
        var prominent = false
        var isEnabled = true
        var help: String? = nil
        /// Why the button is off, printed right above it.
        var reason: String? = nil
        let perform: () -> Void
    }

    /// Pause is the pane's main action while a model downloads, so it is filled as Download and
    /// Update are.
    private func pauseButton(cancelling: Bool, perform: @escaping () -> Void) -> ModelsInspectorButton {
        ModelsInspectorButton(id: "pause", title: ModelsDownloadLogic.pauseTitle(cancelling: cancelling),
                              prominent: true, isEnabled: !cancelling, perform: perform)
    }

    /// Draws the inspector actions in the shared group order, so switching controls stay in the
    /// action group and destructive actions sit in their own group below them.
    @ViewBuilder
    private func inspectorActionGroups(_ buttons: [ModelsInspectorButton]) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            ForEach(ModelsInspectorLayout.groupOrder, id: \.self) { group in
                let grouped = buttons.filter { ModelsInspectorLayout.group(for: $0.id) == group }
                if !grouped.isEmpty {
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                        if let reason = grouped.lazy.compactMap(\.reason).first {
                            ModelsPaneText(reason)
                        }
                        TranscriberWordFlowLayout(spacing: TranscriberTheme.spacing8) {
                            ForEach(grouped) { button in
                                if group == ModelsInspectorLayout.destructiveGroup {
                                    modelDeleteButton(button.title, action: button.perform)
                                        .disabled(!button.isEnabled)
                                        .help(button.help ?? button.title)
                                } else {
                                    modelCardButton(button.title, prominent: button.prominent, action: button.perform)
                                        .disabled(!button.isEnabled)
                                        .help(button.help ?? button.title)
                                }
                            }
                        }
                    }
                    // Each group on its own, so a cut Delete never hides the actions that fit.
                    .modifier(SidebarWholeRow())
                }
            }
        }
        // With the pane's own gap the buttons stand 16 points under the last field.
        .padding(.top, TranscriberTheme.spacing4)
    }

    /// One field of the inspector, on the label and value columns of the facts.
    private func inspectorField(_ fieldID: String, isLocked: Bool, @ViewBuilder control: () -> some View) -> some View {
        let column = ModelsInspectorLayout.column(for: fieldID)
        let content = control()
        return ModelsPaneField(label: ModelsInspectorLayout.fieldTitles[fieldID] ?? fieldID.capitalized) {
            content
                .disabled(isLocked)
                // A page under a panel keeps its controls' look, which a locked field must not
                // take back.
                .transformEnvironment(\.transcriberCoveredByPanel) { covered in
                    covered = ModelsInspectorLayout.coveredByPanel(covered, isLocked: isLocked)
                }
        }
        .accessibilityIdentifier("models.inspector.\(column).\(fieldID)")
    }

    /// The chosen value of a setting as its closed pop-up words it.
    private func paneSettingValue(_ settingID: String) -> String {
        let definition = presentationCatalog.definitions(for: controller).first { $0.id == settingID }
        guard let snapshot = definition?.snapshot(config: appState.config, source: .manualUI) else { return "" }
        return snapshot.choices.first { $0.id == snapshot.current }?.label ?? snapshot.current
    }

    private func paneControlID(_ chipID: String) -> String {
        ModelsChipTargetLogic.paneEquivalentIDs(chipIDs: [chipID]).first ?? chipID
    }

    private func actionButtons(
        for option: BackendOption,
        isActive: Bool,
        isDownloaded: Bool,
        isDownloading: Bool,
        actionTitle: String = ModelsCopy.Pane.setActive,
        activationDisabledReason: String? = nil,
        incompatibilityReason: String? = nil,
        showsDelete: Bool = true,
        onSetActive: (() -> Void)? = nil,
        showsActionButtons: Bool = true
    ) -> some View {
        let operation = appState.pendingModelFileOperations[option.model]
        let buttons = operation == nil
            ? backendInspectorButtons(for: option, isActive: isActive, isDownloaded: isDownloaded,
                                      isDownloading: isDownloading, actionTitle: actionTitle,
                                      activationDisabledReason: activationDisabledReason,
                                      incompatibilityReason: incompatibilityReason, showsDelete: showsDelete,
                                      onSetActive: onSetActive)
            : []
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            // A delete/update in flight replaces Set active and Delete, so neither can select or
            // remove a model while its files are changing.
            if let operation {
                modelOperationStatus(operation)
            } else if showsActionButtons {
                inspectorActionGroups(buttons)
            }
            modelOperationFailure(for: option.model)
        }
    }

    private func backendInspectorButtons(
        for option: BackendOption,
        isActive: Bool,
        isDownloaded: Bool,
        isDownloading: Bool,
        actionTitle: String,
        activationDisabledReason: String?,
        incompatibilityReason: String?,
        showsDelete: Bool,
        onSetActive: (() -> Void)?
    ) -> [ModelsInspectorButton] {
        var buttons: [ModelsInspectorButton] = []
        if isDownloading {
            let cancelling = appState.modelLibrary.cancellingDownloads.contains(option.model)
            buttons.append(pauseButton(cancelling: cancelling) { cancelDownload(option) })
        } else if isDownloaded {
            // The update is the one filled button while it is offered, as with cleanup models.
            let offersUpdate = option.backend == BackendOption.nemotron35Multilingual.backend && nemotron35UpdateAvailable
            if offersUpdate {
                buttons.append(ModelsInspectorButton(
                    id: "update", title: ModelsCopy.update, prominent: true,
                    isEnabled: incompatibilityReason == nil && controller.canModifyModelFiles,
                    help: incompatibilityReason ?? ModelsCopy.update, perform: { nemotronToUpdate = option }))
            }
            if !isActive {
                let disabledReason = incompatibilityReason ?? activationDisabledReason
                buttons.append(ModelsInspectorButton(
                    id: "set-active", title: actionTitle, prominent: !offersUpdate,
                    isEnabled: disabledReason == nil, help: disabledReason ?? actionTitle,
                    perform: {
                        if let onSetActive { onSetActive() } else { controller.selectBackend(option) }
                    }))
            }
            if showsDelete, !option.isSystemManaged {
                let blockedDelete = deleteBlockedReason(for: option)
                buttons.append(ModelsInspectorButton(
                    id: "delete", title: "Delete \(option.label)",
                    isEnabled: controller.canModifyModelFiles && blockedDelete == nil,
                    help: blockedDelete ?? "Delete \(option.label)", reason: blockedDelete,
                    perform: { modelToDelete = option }))
            }
        } else {
            buttons.append(ModelsInspectorButton(
                id: "download", title: downloadTitle(for: option.model, size: option.sizeLabel), prominent: true,
                isEnabled: incompatibilityReason == nil, help: incompatibilityReason ?? ModelsCopy.download,
                perform: { startDownload(option) }))
        }
        return buttons
    }

    private func modelOperationStatus(_ operation: ModelFileOperation) -> some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            ProgressView().transcriberSpinner()
            Text(operation == .deleting ? ModelsCopy.Pane.deleting : ModelsCopy.Pane.updating)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textSecondary)
        }
        .frame(minHeight: rem(TranscriberControlSize.regular.height))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func modelOperationFailure(for modelID: String) -> some View {
        if let failure = appState.modelFileOperationErrors[modelID] {
            Label { Text(failure) } icon: { TranscriberIcon(.warning, size: TranscriberTheme.glyphMedium) }
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.destructiveText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private func parakeetLanguageControls(for option: BackendOption, isDownloading: Bool) -> some View {
        if option.backend == BackendOption.parakeetMultilingual.backend {
            inspectorField("language", isLocked: option.incompatibilityReason() != nil || isDownloading) {
                TranscriberSettingControl(controller: controller, id: "parakeet_language")
                    .accessibilityIdentifier(paneControlID("language"))
                    .help(paneSettingValue("parakeet_language"))
            }

            Text(option == .phonon25 ? ModelsCopy.Pane.filtersWritingScript : ModelsCopy.Pane.filtersWritingScriptParakeet)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
        }
    }

    private func modelCard(
        option: BackendOption,
        entry: ModelsListEntry,
        precisionSelection: Binding<String>? = nil,
        isActive activeOverride: Bool? = nil,
        onSetActive: (() -> Void)? = nil,
        description: String? = nil,
        downloadedLabel: String = ModelsCopy.downloaded,
        actionTitle: String = ModelsCopy.Pane.setActive,
        activationDisabledReason: String? = nil,
        showsDelete: Bool = true,
        showsActionButtons: Bool = true,
        jobFacts: JobPaneFacts? = nil
    ) -> some View {
        let isActive = activeOverride ?? (appState.selectedBackend == option)
        let isDownloaded = downloadedModels.contains(option.model)
        let isDownloading = downloadingModels.contains(option.model)
        let progress = downloadProgress[option.model] ?? 0
        let showsDownloadStatus = shouldShowDownloadStatus(for: option.model, isDownloading: isDownloading)
        let incompatibilityReason = option.incompatibilityReason()
        // One rule for every field, so no field reads as open beside a dim one.
        let fieldsLocked = incompatibilityReason != nil || isDownloading
        let variantText = precisionSelection.flatMap { BodhanModel(rawValue: $0.wrappedValue)?.tierName }
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            ModelsPaneText(description ?? option.description, muted: incompatibilityReason != nil)
            if let jobFacts {
                ModelsJobFactsGrid(facts: jobFacts, variantText: variantText, hasVariantControl: false) { EmptyView() }
            } else {
                paneFacts(entry, statusText: downloadedLabel)
            }

            if option == .medASR {
                Text(ModelsCopy.Pane.medASRAttribution)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                if isActive && !controller.medASRTerms.isAccepted {
                    Button {
                        controller.requestMedASRLicense {
                            if appState.selectedBackend == .medASR { controller.selectBackend(.medASR) }
                        }
                    } label: {
                        TranscriberButtonLabel(ModelsCopy.Pane.reviewTerms, size: .compact)
                    }
                    .buttonStyle(.transcriber(.secondary, size: .compact))
                }
            }

            if option == .phonon25 {
                Text(ModelsCopy.Pane.phononAttribution)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }

            parakeetLanguageControls(for: option, isDownloading: isDownloading)

            if option.backend == BackendOption.cohereTranscribe.backend {
                inspectorField("language", isLocked: fieldsLocked) {
                    TranscriberSettingControl(controller: controller, id: "cohere_language")
                        .accessibilityIdentifier(paneControlID("language"))
                        .help(paneSettingValue("cohere_language"))
                }
            }

            if option.backend == BackendOption.bodhanFlex.backend {
                inspectorField("language", isLocked: fieldsLocked) {
                    TranscriberSettingControl(controller: controller, id: "bodhan_language",
                                        allowedChoiceIDs: Set(BodhanLanguage.choices(for: option.model).map(\.rawValue)))
                        .accessibilityIdentifier(paneControlID("language"))
                        .help(paneSettingValue("bodhan_language"))
                }
                // Precision takes its own line under Language, in the same label column, so the
                // Language picker keeps its full width in a narrow pane.
                if let precisionSelection {
                    let precisionOptions = BackendOption.bodhanFamily.filter {
                        BodhanModel(rawValue: $0.model)?.isCore == BodhanModel(rawValue: option.model)?.isCore
                    }
                    let precisionIndex = precisionOptions.firstIndex(where: { $0.model == precisionSelection.wrappedValue })
                    let selectedVariant = precisionSelection.wrappedValue
                    let precisionBits = BodhanModel(rawValue: selectedVariant)?.isInt8 == true ? 8 : 16
                    inspectorField("precision", isLocked: fieldsLocked) {
                        let precisionChoices = precisionOptions.map { variant in
                            TranscriberAction(id: variant.model,
                                         title: BodhanModel(rawValue: variant.model)?.tierName ?? ModelsCopy.Chips.proTier,
                                         symbol: "cpu")
                        }
                        TranscriberPopUpButton(itemID: paneControlID("precision"), label: ModelsCopy.Chips.precision,
                                          choices: precisionChoices, selectedIndex: precisionIndex,
                                          isFormField: true) { index in
                            guard precisionOptions.indices.contains(index) else { return }
                            precisionSelection.wrappedValue = precisionOptions[index].model
                        }
                        .help(isDownloading
                              ? (ModelsPrecisionPolicy.lockReason(precision: precisionBits, isLocked: true) ?? "")
                              : ModelsCopy.Chips.precision)
                    }
                }
                if BodhanModel(rawValue: option.model)?.isCore == false {
                    inspectorField("output", isLocked: fieldsLocked) {
                        TranscriberSettingControl(controller: controller, id: "bodhan_output")
                            .featureTourTarget(.bodhanFlexCard)
                            .help(ModelsCopy.Pane.nativeScriptHelp)
                            .accessibilityIdentifier(paneControlID("output"))
                    }
                }

            }

            if option.backend == BackendOption.qwen3Asr.backend {
                inspectorField("language", isLocked: fieldsLocked) {
                    TranscriberSettingControl(controller: controller, id: "qwen_language")
                        .accessibilityIdentifier(paneControlID("language"))
                        .help(paneSettingValue("qwen_language"))
                }
            }

            if option.backend == BackendOption.appleSpeechAnalyzer.backend {
                inspectorField("language", isLocked: fieldsLocked) {
                    TranscriberSettingControl(controller: controller, id: "apple_speech_language")
                        .accessibilityIdentifier(paneControlID("language"))
                        .help(paneSettingValue("apple_speech_language"))
                }
                let isSystemLanguage = appState.config.resolvedAppleSpeechLanguage
                    == AppleSpeechLanguageOption.systemIdentifier
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                    if isSystemLanguage {
                        Text(ModelsSystemLanguage.paneLine(resolved: resolvedAppleSpeechLanguageName))
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textSecondary)
                    }
                    Text(ModelsSystemLanguage.builtInStatus)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                    Text(ModelsSystemLanguage.explanation)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            if option.supportsWhisperLanguageSelection {
                inspectorField("language", isLocked: fieldsLocked) {
                    TranscriberSettingControl(controller: controller, id: "whisper_language",
                                        allowedChoiceIDs: Set(WhisperKitLanguage.choices(for: option.model).map(\.rawValue)))
                        .accessibilityIdentifier(paneControlID("language"))
                        .help(paneSettingValue("whisper_language"))
                }
            }

            if option.backend == BackendOption.nemotron35Multilingual.backend {
                inspectorField("language", isLocked: fieldsLocked) {
                    TranscriberSettingControl(controller: controller, id: "nemotron_language")
                        .accessibilityIdentifier(paneControlID("language"))
                        .help(paneSettingValue("nemotron_language"))
                }

                if isDownloaded && nemotron35UpdateAvailable && !isDownloading
                    && appState.pendingModelFileOperations[option.model] == nil {
                    let notice = ModelsUpdateNoticeLogic.notice(
                        modelName: option.label, installedBuild: ModelsCopy.Pane.currentBuild,
                        activeFeature: ModelsCopy.List.dictationWord, updateActivates: appState.selectedBackend == option,
                        keepsInstalledBuild: false)
                    TranscriberNotice(style: .info, title: notice.title, message: notice.message, titleTakesInk: true)
                }
            }

            if isDownloading, ModelsRowChipResolver.hasSettings(option) {
                lockedSettingsNote
            }

            if showsDownloadStatus, incompatibilityReason == nil {
                downloadProgressView(
                    for: option.model,
                    fallbackProgress: progress,
                    fallbackMessage: downloadMessages[option.model],
                    isDownloading: isDownloading
                )
            }

            if let incompatibilityReason {
                Label { Text(incompatibilityReason) } icon: { TranscriberIcon(.warning, size: TranscriberTheme.glyphMedium) }
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            } else if let activationDisabledReason, isDownloaded, !isActive {
                Label { Text(activationDisabledReason) } icon: { TranscriberIcon(.lockKey, size: TranscriberTheme.glyphMedium, badge: .warning) }
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }

            actionButtons(
                for: option,
                isActive: isActive,
                isDownloaded: isDownloaded,
                isDownloading: isDownloading,
                actionTitle: actionTitle,
                activationDisabledReason: activationDisabledReason,
                incompatibilityReason: incompatibilityReason,
                showsDelete: showsDelete,
                onSetActive: onSetActive,
                showsActionButtons: showsActionButtons
            )
        }
        .modelFormGroup()
    }

    /// Why the fields above are dim while their model arrives.
    private var lockedSettingsNote: some View {
        Text(ModelsRowChipResolver.downloadLockNote)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - 2. POST-PROCESSOR ACTIONS

    private func startPostProcDownload(_ option: PostProcessorOption, forQuill: Bool = false) {
        guard option.isDownloadable, appState.modelLibrary.canStartDownload(option.id, kind: .postProcessor),
              appState.pendingModelFileOperations[option.id] == nil else { return }
        TranscriberMotion.perform(.default) { _ = downloadingPostProcModels.insert(option.id) }
        downloadProgressPostProc[option.id] = 0.02
        downloadMessages.removeValue(forKey: option.id)
        downloadSnapshots.removeValue(forKey: option.id)
        let generation = UUID()
        downloadGenerations[option.id] = generation

        let task = Task {
            // Refresh once after files settle, including cancellation/failure races.
            // The controller coalesces requests and scans off the main actor.
            defer { controller.refreshSettingsModelAvailability(force: true) }
            let fm = FileManager.default
            do {
                if option.cleanupSlot == nil {
                    try fm.createDirectory(at: option.cacheDirectory, withIntermediateDirectories: true)
                }

                let replacedInstalledModel = try await downloadPostProcModel(option, generation: generation)
                if replacedInstalledModel {
                    // Loaded engines hold the previous weights; the next request loads the new build.
                    // Unload even if paused meanwhile: the swap has already happened.
                    await controller.transcriptionCoordinator.invalidateLocalPostProcessor(modelDirectory: option.cacheDirectory)
                }
                try Task.checkCancellation()

                await MainActor.run {
                    guard downloadGenerations[option.id] == generation, !Task.isCancelled else { return }
                    TranscriberMotion.perform(.default) {
                        downloadingPostProcModels.remove(option.id)
                        downloadedPostProcModels.insert(option.id)
                        controller.refreshCleanupAvailability()
                        downloadProgressPostProc.removeValue(forKey: option.id)
                        downloadMessages.removeValue(forKey: option.id)
                        downloadSnapshots.removeValue(forKey: option.id)
                        if downloadGenerations[option.id] == generation {
                            downloadGenerations.removeValue(forKey: option.id)
                        }
                        downloadTasksPostProc.removeValue(forKey: option.id)
                    }
                    if !forQuill && appState.config.enablePostProcessor && !appState.activePostProcessor.isDownloaded {
                        controller.selectPostProcessor(option)
                        controller.preloadExperimentalTranscriptionFeatures()
                    } else if replacedInstalledModel && appState.config.enablePostProcessor
                                && appState.activePostProcessor.id == option.id {
                        controller.preloadExperimentalTranscriptionFeatures()
                    }
                }
            } catch {
                let isCancelled = error is CancellationError || (error as? URLError)?.code == .cancelled
                await MainActor.run {
                    guard downloadGenerations[option.id] == generation else { return }
                    TranscriberMotion.perform(.default) {
                        downloadingPostProcModels.remove(option.id)
                        downloadProgressPostProc.removeValue(forKey: option.id)
                        downloadMessages[option.id] = isCancelled
                            ? ModelsCopy.Downloads.pausedResume
                            : error.localizedDescription
                        if let snapshot = downloadSnapshots[option.id] {
                            downloadSnapshots[option.id] = snapshot.replacing(
                                phase: isCancelled ? .paused : .failed,
                                message: downloadMessages[option.id]
                            )
                        }
                        if downloadGenerations[option.id] == generation {
                            downloadGenerations.removeValue(forKey: option.id)
                        }
                        downloadTasksPostProc.removeValue(forKey: option.id)
                    }
                }
                if !isCancelled {
                    fputs("[transcriber-native] Post-processor download failed: \(error)\n", stderr)
                }
            }
        }
        downloadTasksPostProc[option.id] = task
    }

    /// Returns true when an installed build was replaced by a newer one.
    private func downloadPostProcModel(_ option: PostProcessorOption, generation: UUID) async throws -> Bool {
        return try await AnalyticsAttempt.measure(.model_setup, fields: [.stage: .download], model: .catalog(provider: "local", model: option.id)) {

        if let slot = option.cleanupSlot {
            return try await installCleanupRelease(option,
                release: appState.modelLibrary.latestCleanupReleases[option.id] ?? slot.bundled, generation: generation)
        }
        guard let build = option.pinnedBuilds.first else { throw CocoaError(.fileNoSuchFile) }
        let manifest = build.manifest(id: option.id)
        try await ModelDownloadCoordinator.shared.download(manifest, to: option.cacheDirectory) { snapshot in
            DispatchQueue.main.async {
                guard downloadGenerations[option.id] == generation else { return }
                downloadProgressPostProc[option.id] = max(snapshot.fractionCompleted ?? 0.02, 0.02)
                downloadSnapshots[option.id] = snapshot
            }
        }
        // The coordinator verifies every managed file's size and SHA-256 on its
        // own actor before returning. Do not rehash multi-GB weights on the UI actor.
        // GGUF downloads additionally need this four-byte format check.
        do {
            if option.modelURL.pathExtension == "gguf" {
                try validateGGUFHeader(at: option.modelURL)
            }
        } catch {
            try? FileManager.default.removeItem(at: option.modelURL)
            throw error
        }
        try Task.checkCancellation()
        return false
        }
    }

    /// Downloads a Transcriber cleanup build beside the live folder and swaps it in only
    /// after every file verifies, so the installed model keeps working until then.
    private func installCleanupRelease(_ option: PostProcessorOption, release: CleanupModelRelease,
                                       generation: UUID) async throws -> Bool {
        let live = option.cacheDirectory
        let staging = try await Task.detached(priority: .userInitiated) {
            try CleanupModelInstallation.prepareStaging(for: release, liveDirectory: live, installed: option.installedRelease)
        }.value
        try await ModelDownloadCoordinator.shared.download(release.artifact.manifest(id: option.id), to: staging) { snapshot in
            DispatchQueue.main.async {
                guard downloadGenerations[option.id] == generation else { return }
                downloadProgressPostProc[option.id] = max(snapshot.fractionCompleted ?? 0.02, 0.02)
                downloadSnapshots[option.id] = snapshot
            }
        }
        try Task.checkCancellation()
        // A load of this model still validating its files would fail mid-swap.
        await controller.transcriptionCoordinator.waitForLocalPostProcessorLoads(modelDirectory: live)
        // Pause may have been pressed while waiting; it must still win over the swap.
        try Task.checkCancellation()
        // The coordinator verified every size and SHA-256 before returning.
        return try await Task.detached(priority: .userInitiated) {
            let replaced = option.installedRelease != nil
            try CleanupModelInstallation.commit(release, staging: staging, liveDirectory: live)
            return replaced
        }.value
    }

    private func validateGGUFHeader(at url: URL) throws {
        let fh = try FileHandle(forReadingFrom: url)
        defer { try? fh.close() }
        let header = try fh.read(upToCount: 4) ?? Data()
        guard header == Data([0x47, 0x47, 0x55, 0x46]) else {
            throw NSError(domain: "PostProcDownload", code: 1, userInfo: [
                NSLocalizedDescriptionKey: ModelsCopy.Downloads.ggufError,
            ])
        }
    }

    private func cancelPostProcDownload(_ option: PostProcessorOption) {
        appState.modelLibrary.pauseDownload(option.id, kind: .postProcessor) {
            await ModelDownloadCoordinator.shared.cancelAndWait(modelID: option.id)
        } completion: {
            controller.refreshSettingsModelAvailability(force: true)
        }
    }

    private func deletePostProcModel(_ option: PostProcessorOption) {
        guard let mutation = controller.beginModelFileOperation(.deleting, modelID: option.id) else { return }
        // Move cleanup off this model before its files start disappearing.
        if appState.activePostProcessor.id == option.id {
            let remainingDownloadedIDs = downloadedPostProcModels.subtracting([option.id])
            if let fallback = PostProcessorOption.firstDownloaded(for: appState.selectedBackend, excluding: option.id, downloadedIDs: remainingDownloadedIDs) {
                controller.selectPostProcessor(fallback)
            } else {
                controller.setPostProcessorEnabled(false)
            }
        }
        let directory = option.cacheDirectory
        let isManaged = option.cleanupSlot != nil
        Task {
            var failure: String?
            defer { controller.endModelFileOperation(mutation, modelID: option.id, failure: failure) }
            do {
                if isManaged { await ModelDownloadCoordinator.shared.cancelAndWait(modelID: option.id) }
                try await Task.detached(priority: .userInitiated) {
                    try Self.removeItemIfPresent(at: directory, fileManager: .default)
                    for auxiliary in CleanupModelInstallation.auxiliaryDirectories(of: directory) {
                        try? FileManager.default.removeItem(at: auxiliary)
                    }
                }.value
            } catch {
                fputs("[transcriber-native] cleanup model delete failed for \(option.id): \(error)\n", stderr)
                failure = "Couldn’t delete \(option.label): \(error.localizedDescription)"
            }
            // A partial failure keeps the card only if the model is still complete.
            if failure == nil || !option.isDownloaded {
                downloadedPostProcModels.remove(option.id)
            }
            controller.refreshCleanupAvailability()
            downloadSnapshots.removeValue(forKey: option.id)
            downloadGenerations.removeValue(forKey: option.id)
        }
    }

    // MARK: - 3. ACTIONS

    private func startDownload(_ option: BackendOption) {
        guard option.isCompatible(), appState.modelLibrary.canStartDownload(option.model, kind: .backend) else { return }
        if option == .medASR, !controller.medASRTerms.isAccepted {
            controller.requestMedASRLicense {
                startDownload(option)
            }
            return
        }
        TranscriberMotion.perform(.default) { _ = downloadingModels.insert(option.model) }
        // Show initial progress immediately
        downloadProgress[option.model] = 0.05
        downloadMessages.removeValue(forKey: option.model)
        downloadSnapshots.removeValue(forKey: option.model)
        let generation = UUID()
        downloadGenerations[option.model] = generation

        let startTime = Date()
        let task = Task {
            // Refresh once after files settle, including cancellation/failure races.
            // The controller coalesces requests and scans off the main actor.
            defer { controller.refreshSettingsModelAvailability(force: true) }
            do {
                try await controller.transcriptionCoordinator.preloadRequired(
                    backend: option,
                    includeMeetingHelpers: false,
                    meetingHelperTrigger: .modelLibrary,
                    appleSpeechLanguage: appState.config.resolvedAppleSpeechLanguage
                ) { progress, message in
                    DispatchQueue.main.async {
                        guard downloadGenerations[option.model] == generation else { return }
                        downloadProgress[option.model] = max(progress, 0.05)
                        if let message { downloadMessages[option.model] = message }
                    }
                } progressSnapshot: { snapshot in
                    DispatchQueue.main.async {
                        guard downloadGenerations[option.model] == generation else { return }
                        downloadSnapshots[option.model] = snapshot
                        if let fraction = snapshot.fractionCompleted {
                            downloadProgress[option.model] = max(fraction, 0.05)
                        }
                    }
                }
                guard !Task.isCancelled else {
                    await MainActor.run {
                        guard downloadGenerations[option.model] == generation else { return }
                        TranscriberMotion.perform(.default) {
                            downloadingModels.remove(option.model)
                            downloadProgress.removeValue(forKey: option.model)
                            downloadMessages[option.model] = ModelsCopy.Downloads.pausedResume
                            if let snapshot = downloadSnapshots[option.model] {
                                downloadSnapshots[option.model] = snapshot.replacing(
                                    phase: .paused,
                                    message: ModelsCopy.Downloads.pausedResume
                                )
                            }
                            downloadGenerations.removeValue(forKey: option.model)
                            downloadTasks.removeValue(forKey: option.model)
                        }
                    }
                    return
                }
                guard isModelDownloaded(option, fm: FileManager.default) else {
                    throw NSError(
                        domain: "TranscriberModelDownload",
                        code: 1,
                        userInfo: [NSLocalizedDescriptionKey: "\(option.label) was not downloaded successfully."]
                    )
                }
                guard !Task.isCancelled else {
                    await MainActor.run {
                        guard downloadGenerations[option.model] == generation else { return }
                        TranscriberMotion.perform(.default) {
                            downloadingModels.remove(option.model)
                            downloadProgress.removeValue(forKey: option.model)
                            downloadMessages[option.model] = ModelsCopy.Downloads.pausedResume
                            if let snapshot = downloadSnapshots[option.model] {
                                downloadSnapshots[option.model] = snapshot.replacing(
                                    phase: .paused,
                                    message: ModelsCopy.Downloads.pausedResume
                                )
                            }
                            downloadGenerations.removeValue(forKey: option.model)
                            downloadTasks.removeValue(forKey: option.model)
                        }
                    }
                    return
                }
                // Ensure the downloading state is visible for at least 1.5s
                let elapsed = Date().timeIntervalSince(startTime)
                if elapsed < 1.5 {
                    try? await Task.sleep(nanoseconds: UInt64((1.5 - elapsed) * 1_000_000_000))
                }
                await MainActor.run {
                    guard downloadGenerations[option.model] == generation, !Task.isCancelled else { return }
                    TranscriberMotion.perform(.default) {
                        downloadingModels.remove(option.model)
                        downloadedModels.insert(option.model)
                        downloadProgress.removeValue(forKey: option.model)
                        downloadMessages.removeValue(forKey: option.model)
                        downloadSnapshots.removeValue(forKey: option.model)
                        downloadGenerations.removeValue(forKey: option.model)
                        downloadTasks.removeValue(forKey: option.model)
                    }
                }
            } catch {
                let isCancelled = error is CancellationError || (error as? URLError)?.code == .cancelled
                await MainActor.run {
                    TranscriberMotion.perform(.default) {
                        guard downloadGenerations[option.model] == generation else { return }
                        downloadingModels.remove(option.model)
                        downloadProgress.removeValue(forKey: option.model)
                        if isCancelled {
                            if let snapshot = downloadSnapshots[option.model] {
                                downloadSnapshots[option.model] = snapshot.replacing(
                                    phase: .paused,
                                    message: ModelsCopy.Downloads.pausedResume
                                )
                            }
                        } else {
                            downloadMessages[option.model] = error.localizedDescription
                            if let snapshot = downloadSnapshots[option.model] {
                                downloadSnapshots[option.model] = snapshot.replacing(
                                    phase: .failed,
                                    message: error.localizedDescription
                                )
                            }
                        }
                        downloadGenerations.removeValue(forKey: option.model)
                        downloadTasks.removeValue(forKey: option.model)
                    }
                }
                if !isCancelled {
                    fputs("[transcriber-native] model download failed for \(option.backend)/\(option.model): \(error)\n", stderr)
                }
            }
        }
        downloadTasks[option.model] = task
    }

    private func loadAppleSpeechLanguageOptions() {
        guard #available(macOS 26.0, *), AppleSpeechAnalyzerTranscriber.isSupportedOnCurrentSystem else {
            appleSpeechLanguageOptions = [.system]
            return
        }

        Task {
            var options = await AppleSpeechLanguageOption.supportedOptions()
            let selectedIdentifier = appState.config.resolvedAppleSpeechLanguage
            if selectedIdentifier != AppleSpeechLanguageOption.systemIdentifier,
               !options.contains(where: { $0.id == selectedIdentifier }) {
                options.append(.locale(Locale(identifier: selectedIdentifier)))
            }
            appleSpeechLanguageOptions = options
            controller.appState.settingsAppleSpeechLanguages = options
        }
    }

    private func cancelDownload(_ option: BackendOption) {
        appState.modelLibrary.pauseDownload(option.model, kind: .backend) {
            await ManagedASRModelDownloader.cancelAndWait(modelID: option.model)
        } completion: {
            controller.refreshSettingsModelAvailability(force: true)
        }
    }

    /// Re-download Nemotron 3.5 to pick up a newer upstream build: delete the cached
    /// files (so the download isn't skipped), then start a fresh download.
    private func updateNemotron35(_ option: BackendOption) {
        // Check before unloading or deleting the installed model: startDownload also
        // rejects incompatible backends, so otherwise no replacement would be started.
        guard option.isCompatible() else { return }
        // Reserved synchronously: the card shows "Updating…" and repeat clicks are refused.
        guard let mutation = controller.beginModelFileOperation(.updating, modelID: option.model) else { return }
        Task {
            var failure: String?
            defer { controller.endModelFileOperation(mutation, modelID: option.model, failure: failure) }
            do {
                await controller.transcriptionCoordinator.unloadNemotron35Transcriber()
                try await deleteModelFiles(option)
                await MainActor.run {
                    downloadedModels.remove(option.model)
                    nemotron35UpdateAvailable = false
                    startDownload(option)
                }
            } catch {
                fputs("[transcriber-native] model update cleanup failed for \(option.backend)/\(option.model): \(error)\n", stderr)
                failure = "Couldn’t update \(option.label): \(error.localizedDescription)"
            }
        }
    }

    private func deleteModel(_ option: BackendOption) {
        guard canDeleteModel(option) else { return }
        guard let mutation = controller.beginModelFileOperation(.deleting, modelID: option.model) else { return }
        if option == .nemotron35Multilingual,
           appState.config.resolvedMeetingLiveCaptionBackend == .nemotron35 {
            controller.updateConfig { $0.enableLiveStreamingPartials = false }
        }
        if appState.selectedPostProcessorBackend == .gemma4LiteRT,
           appState.config.postProcessorGemmaModel == option.model {
            controller.selectPostProcessorBackend(.local)
        }
        if let model = gemmaModel(for: option),
           appState.config.quilBackend == TranscriptCleanupBackendOption.gemma4LiteRT.backend,
           appState.config.quilModel == model.repoID {
            if let fallback = Gemma4LiteRTModel.generalPurpose.first(where: {
                $0 != model && downloadedModels.contains(BackendOption.gemma4LiteRT($0).model)
            }) {
                selectQuillModel(backend: .gemma4LiteRT, model: fallback.repoID)
            } else {
                controller.updateConfig {
                    $0.quilBackend = TranscriptCleanupBackendOption.local.backend
                    $0.quilModel = PostProcessorOption.defaultQuilOption.id
                }
                if appState.config.enableQuilMode { _ = controller.ensureQuilModelIsAvailable() }
            }
        }
        if appState.selectedBackend == option {
            let fallback = BackendOption.compatibleOptions().first {
                $0 != option && downloadedModels.contains($0.model)
            } ?? (option == .parakeetUnified ? .parakeetMultilingual : .parakeetUnified)
            controller.selectBackend(fallback)
        }
        let task = downloadTasks[option.model]
        task?.cancel()
        let deletionGeneration = UUID()
        downloadGenerations[option.model] = deletionGeneration
        downloadTasks.removeValue(forKey: option.model)

        // Stop any transfer before removing files so a late write cannot recreate
        // part of the model after the deletion has completed.
        Task {
            var failure: String?
            defer { controller.endModelFileOperation(mutation, modelID: option.model, failure: failure) }
            let deletionToken = await ManagedASRModelDownloader.beginDeletion(
                modelID: option.model
            )
            do {
                _ = await task?.value
                let shouldDelete = await MainActor.run {
                    downloadGenerations[option.model] == deletionGeneration
                }
                guard shouldDelete else {
                    await ManagedASRModelDownloader.endDeletion(deletionToken)
                    return
                }
                try await deleteModelFiles(option)
                await MainActor.run {
                    _ = downloadedModels.remove(option.model)
                    if appState.selectedMeetingTranscriptionBackend == option {
                        controller.refreshMeetingTranscriptionSelectionForAvailability()
                    }
                    downloadSnapshots.removeValue(forKey: option.model)
                    downloadMessages.removeValue(forKey: option.model)
                    downloadGenerations.removeValue(forKey: option.model)
                }
            } catch {
                fputs("[transcriber-native] model delete failed for \(option.backend)/\(option.model): \(error)\n", stderr)
                failure = "Couldn’t delete \(option.label): \(error.localizedDescription)"
            }
            await ManagedASRModelDownloader.endDeletion(deletionToken)
        }
    }

    /// Transcribers unload on their coordinator first; the file removal itself then runs
    /// off the main actor so deleting multi-GB weights cannot stall rendering.
    private func deleteModelFiles(_ option: BackendOption) async throws {
        switch option.backend {
        case "medasr":
            await controller.transcriptionCoordinator.unloadMedASRTranscriber()
        case "bodhan":
            if let model = BodhanModel(rawValue: option.model), model.localOverride == nil {
                await controller.transcriptionCoordinator.unloadBodhanTranscriber(ifLoadedModelID: model.rawValue)
            }
        case "gemma4-litert":
            await controller.transcriptionCoordinator.unloadGemma4LiteRTTranscriber()
        case "fluidaudio":
            await controller.transcriptionCoordinator.unloadFluidAudioTranscriber(ifLoadedModelID: option.model)
        case "parakeet-unified":
            await controller.transcriptionCoordinator.unloadParakeetUnifiedTranscriber()
        case "qwen":
            await controller.transcriptionCoordinator.unloadQwen3Transcriber()
        case "mlx-speech":
            await controller.transcriptionCoordinator.unloadMLXSpeechTranscriber()
        default:
            break
        }
        let backend = option.backend
        let model = option.model
        try await Task.detached(priority: .userInitiated) {
            try Self.removeModelFiles(backend: backend, model: model)
        }.value
    }

    /// Filesystem work only; no view or controller state.
    nonisolated private static func removeModelFiles(backend: String, model: String) throws {
        let fm = FileManager.default
        switch backend {
        case "whisper":
            WhisperKitTranscriber.deleteModel(model)
        case "nemotron35":
            try removeItemIfPresent(at: Nemotron35ModelStore.cacheDirectory(fileManager: fm), fileManager: fm)
        case "medasr":
            try MedASRModel.plan().delete(fileManager: fm)
        case "cohere":
            try removeItemIfPresent(at: CohereTranscribeModelStore.cacheDirectory(), fileManager: fm)
        case "bodhan":
            if let bodhan = BodhanModel(rawValue: model), bodhan.localOverride == nil {
                try removeItemIfPresent(at: bodhan.cacheDirectory, fileManager: fm)
            }
        case "sensevoice":
            SenseVoiceTranscriber.deleteModelFiles(fileManager: fm)
        case "gemma4-litert":
            try Gemma4LiteRTModelStore.deleteModelFiles(
                model: Gemma4LiteRTModel.resolved(model),
                fileManager: fm
            )
        case "fluidaudio":
            try FluidAudioModel.plan(for: model).delete(fileManager: fm)
        case "parakeet-unified":
            try ManagedASRModelPlans.parakeetUnified().delete(fileManager: fm)
        case "qwen":
            try Qwen3AsrModelStore.deleteModelFiles(fileManager: fm)
        case "mlx-speech":
            try MLXSpeechModel(rawValue: model)?.deleteModelFiles()
        default:
            break
        }
    }

    nonisolated private static func removeItemIfPresent(at url: URL, fileManager: FileManager) throws {
        guard fileManager.fileExists(atPath: url.path) else { return }
        try fileManager.removeItem(at: url)
    }

    // MARK: - 4. CHECK DOWNLOADED STATUS

    /// Background check: does FluidInference's repo have a newer commit than what's
    /// installed for Nemotron 3.5? Never auto-downloads — just surfaces a badge.
    private func checkNemotron35Update() {
        guard #available(macOS 15, *),
              downloadedModels.contains(BackendOption.nemotron35Multilingual.model) else { return }
        Task {
            let available = await Nemotron35StreamingTranscriber.updateAvailable()
            await MainActor.run { nemotron35UpdateAvailable = available }
        }
    }

    private func syncSelectionsFromActiveBackend() {
        let active = appState.selectedBackend
        if BackendOption.parakeetFamily.contains(active) {
            selectedParakeetModel = active.model
        }
        if BackendOption.whisperFamily.contains(active) {
            selectedWhisperModel = active.model
        }
        if let model = BodhanModel(rawValue: active.model) {
            if model.isCore { selectedBodhanCoreModel = active.model }
            else { selectedBodhanFlexModel = active.model }
        }
    }

    private func isModelDownloaded(_ option: BackendOption, fm: FileManager) -> Bool {
        switch option.backend {
        case "whisper":
            return WhisperKitTranscriber.isModelDownloaded(option.model)
        case "nemotron35":
            return Nemotron35ModelStore.isModelDownloaded(fileManager: fm)
        case "fluidaudio":
            let plan = FluidAudioModel.plan(for: option.model)
            return plan.isAvailableLocally(fileManager: fm)
        case "parakeet-unified":
            return ManagedASRModelPlans.parakeetUnified().isAvailableLocally(fileManager: fm)
        case "qwen":
            return Qwen3AsrModelStore.isModelDownloaded(fileManager: fm)
        case "mlx-speech":
            return MLXSpeechModel(rawValue: option.model)?.isDownloaded ?? false
        case "medasr":
            return MedASRModel.plan().isAvailableLocally(fileManager: fm)
        case "cohere":
            return CohereTranscribeModelStore.isAvailableLocally()
        case "bodhan":
            return BodhanModel(rawValue: option.model)?.isDownloaded ?? false
        case "sensevoice":
            return SenseVoiceTranscriber.isModelDownloaded(fileManager: fm)
        case "gemma4-litert":
            return Gemma4LiteRTModelStore.isAvailableLocally(
                model: Gemma4LiteRTModel.resolved(option.model),
                fileManager: fm
            )
        case "apple-speech":
            if #available(macOS 26.0, *) {
                return AppleSpeechAnalyzerTranscriber.isSupportedOnCurrentSystem
            }
            return false
        default:
            return false
        }
    }
}

/// The Change Quill model choices for one Gemma card. Only general-purpose models share the
/// file with Quill, and a card never offers to download or switch to itself.
enum ModelsQuillChangeLogic {
    static func showsPopup(for model: Gemma4LiteRTModel) -> Bool {
        !model.isCleanupOnly
    }

    static func installedAlternatives(excluding model: Gemma4LiteRTModel,
                                      downloaded: Set<String>) -> [Gemma4LiteRTModel] {
        Gemma4LiteRTModel.generalPurpose.filter {
            $0 != model && downloaded.contains(BackendOption.gemma4LiteRT($0).model)
        }
    }

    static func downloadAlternatives(excluding model: Gemma4LiteRTModel,
                                     downloaded: Set<String>) -> [Gemma4LiteRTModel] {
        Gemma4LiteRTModel.generalPurpose.filter {
            $0 != model && !downloaded.contains(BackendOption.gemma4LiteRT($0).model)
        }
    }
}

/// Carries the settings matches into the list shell. They hold a closure nobody can compare, so
/// every new description of the page counts as a change and the list never shows old matches. While
/// a search lists settings here, the list therefore runs as often as the page does.
private final class ModelsSettingsMatchesBox: Equatable {
    let matches: SettingsSectionMatches

    init(_ matches: SettingsSectionMatches) {
        self.matches = matches
    }

    static func == (left: ModelsSettingsMatchesBox, right: ModelsSettingsMatchesBox) -> Bool {
        left === right
    }
}

/// The chosen row and the row asked to show, watched together so a scroll knows where it came from.
private struct ModelsListPosition: Equatable {
    let selection: String?
    let target: String?
}

/// Everything the Models list draws that belongs to the page value. The rows are described again
/// only when one of these changes, so a resize step inside one layout class leaves them alone
/// while a changed search, selection, zoom or model state still reaches them.
private struct ModelsListInputs: Equatable {
    let entries: [ModelsListEntry]
    let sections: [ModelsListLogic.Section]
    let order: [String]
    let selection: String?
    let query: String
    let opensDetails: Bool
    let compact: Bool
    let showsMakers: Bool
    let showsMarks: Bool
    /// The rows whose Recommended badge fits beside the name at this width.
    let recommendedIDs: Set<String>
    /// The name column of each row while a narrow list sets its own lines, nil otherwise.
    let nameWidths: [String: CGFloat]?
    let markWidth: CGFloat
    let makerWidth: CGFloat?
    let sizeWidth: CGFloat?
    let chipSettings: [String: ModelsRowChipResolver.SettingState]
    let selectedParakeetModel: String
    let selectedWhisperModel: String
    let selectedBodhanCoreModel: String
    let selectedBodhanFlexModel: String
    /// Cotypist publishes through ObservableObject, so its model states come in as inputs.
    let cotypistStates: [CotypistModel: CotypistSetup.ModelState]
    let settingsMatches: ModelsSettingsMatchesBox?
    let settingsMatchCursor: Int?
    let settingsMatchTargetID: String?
    let settingsMatchWidth: CGFloat?
    /// The settings definitions revision the row chips were built from.
    let catalogRevision: Int
}

/// The fields of a cotypist download the pane draws, as a value two runs compare.
private struct ModelsCotypistProgress: Equatable {
    let phase: ModelDownloadPhase
    let fraction: Double?
    let message: String?
    let currentFile: String?
    let completedBytes: Int64
    let totalBytes: Int64?
    let currentFileCompletedBytes: Int64
    let currentFileTotalBytes: Int64?
    let bytesPerSecond: Double
    let estimatedSecondsRemaining: Double?
    let retryCount: Int
    let completedFileCount: Int
    let totalFileCount: Int

    init(_ progress: ModelDownloadProgress) {
        phase = progress.phase
        fraction = progress.fractionCompleted
        message = progress.message
        currentFile = progress.currentFile
        completedBytes = progress.completedBytes
        totalBytes = progress.totalBytes
        currentFileCompletedBytes = progress.currentFileCompletedBytes
        currentFileTotalBytes = progress.currentFileTotalBytes
        bytesPerSecond = progress.bytesPerSecond
        estimatedSecondsRemaining = progress.estimatedSecondsRemaining
        retryCount = progress.retryCount
        completedFileCount = progress.completedFileCount
        totalFileCount = progress.totalFileCount
    }
}

/// Everything the Models details pane draws that belongs to the page value.
private struct ModelsPaneInputs: Equatable {
    let entry: ModelsListEntry
    let selectedParakeetModel: String
    let selectedWhisperModel: String
    let selectedBodhanCoreModel: String
    let selectedBodhanFlexModel: String
    let appleSpeechLanguageOptions: [AppleSpeechLanguageOption]
    /// The details take the list's place, so the pane line leaves the percent to no row.
    let detailsReplaceList: Bool
    let cotypistStates: [CotypistModel: CotypistSetup.ModelState]
    let cotypistProgress: [CotypistModel: ModelsCotypistProgress]
    let catalogRevision: Int
}

/// Describes the Models list only when its inputs change.
private struct ModelsListShell<Content: View>: View, Equatable {
    let inputs: ModelsListInputs
    let counterScope: String
    @ViewBuilder let content: (ModelsListInputs) -> Content

    static func == (left: Self, right: Self) -> Bool {
        left.inputs == right.inputs
    }

    var body: some View {
        let _ = PerformanceCounters.count(.modelsListRuns, scope: counterScope)
        content(inputs)
    }
}

/// Describes the Models details pane only when its inputs change.
private struct ModelsPaneShell<Content: View>: View, Equatable {
    let inputs: ModelsPaneInputs
    let counterScope: String
    @ViewBuilder let content: (ModelsPaneInputs) -> Content

    static func == (left: Self, right: Self) -> Bool {
        left.inputs == right.inputs
    }

    var body: some View {
        let _ = PerformanceCounters.count(.modelsPaneRuns, scope: counterScope)
        content(inputs)
    }
}

extension PerformanceCounters.Name {
    /// The Models list was described again.
    static let modelsListRuns = PerformanceCounters.Name(rawValue: "modelsListRuns")
    /// The Models details pane was described again.
    static let modelsPaneRuns = PerformanceCounters.Name(rawValue: "modelsPaneRuns")
}

private extension View {
    /// A model's card in the detail pane: its lines at the pane's width, with no edge of its own.
    func modelFormGroup() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// The details' scrolling column. Its text starts on the line of the list beside it.
private struct ModelsPaneColumn<Content: View>: View {
    /// The column gap from the list beside it, or the list's own text line when it stands alone.
    let leading: CGFloat
    @ViewBuilder let content: Content

    var body: some View {
        SidebarFadingScroll(surface: TranscriberTheme.backgroundBase, cue: .words(leadingInset: leading),
                            keepsSystemScroller: true, cuesAbove: true, bottomInset: TranscriberTheme.spacing16) {
            VStack(alignment: .leading, spacing: 0) { content }
                .padding(.leading, leading)
                .padding(.trailing, TranscriberTheme.spacing16)
                .padding(.vertical, TranscriberTheme.spacing16)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(TranscriberTheme.backgroundBase)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(ModelsCopy.Jobs.detailsLabel)
    }
}

/// One line of the pane: a label in the shared column and its value or field. Facts and fields
/// both draw through it, so values and field plates start on one x.
private struct ModelsLabelRow<Value: View>: View {
    let label: String
    var alignment: VerticalAlignment = .center
    @ViewBuilder let value: Value

    var body: some View {
        HStack(alignment: alignment, spacing: rem(ModelsInspectorLayout.fieldGap)) {
            Text(label)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textLabel)
                .frame(width: rem(ModelsInspectorLayout.fieldColumnWidth), alignment: .leading)
            value
        }
        .modifier(SidebarWholeRow())
    }
}

/// One field of the pane. Its plate starts on the x of the facts' values, and every plate takes
/// one width, or the room of a narrower pane, so a long value ends in an ellipsis.
private struct ModelsPaneField<Control: View>: View {
    let label: String
    @ViewBuilder let control: Control

    var body: some View {
        ModelsLabelRow(label: label) {
            control
                .frame(maxWidth: rem(ModelsInspectorLayout.fieldWidth), alignment: .leading)
                .frame(minHeight: rem(TranscriberControlSize.regular.height))
        }
    }
}

/// Unzoomed lengths of the jobs table. The theme applies the window zoom when it reads one.
private enum ModelsJobsMetrics {
    /// The width of one score column.
    static let scoreColumn: CGFloat = 76
    /// The width of the label column of a score row in the pane.
    static let scoreLabelColumn: CGFloat = 68
    /// Below the width where a list column folds, the score columns fold under the name.
    static let compactWidth: CGFloat = 400
    /// The round end of one score segment, half its four point height.
    static let scoreSegmentCorner: CGFloat = TranscriberStep.corner4 / 2
    /// The room of one score value beside its bar, wide enough for three figures.
    static let scoreValueWidth: CGFloat = 22
}

/// One score as five segments, each filled by the share of its fifth it holds,
/// so the bar reads at a glance and the number beside it stays exact.
private struct ModelsScoreBar: View {
    let value: Int

    var body: some View {
        GeometryReader { proxy in
            let segmentWidth = max((proxy.size.width - 4 * TranscriberTheme.spacing2) / 5, 0)
            HStack(spacing: TranscriberTheme.spacing2) {
                ForEach(0..<5, id: \.self) { index in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: rem(ModelsJobsMetrics.scoreSegmentCorner))
                            .fill(TranscriberTheme.surfaceBorder)
                        let fill = min(max((Double(value) - Double(index * 20)) / 20, 0), 1)
                        if fill > 0 {
                            RoundedRectangle(cornerRadius: rem(ModelsJobsMetrics.scoreSegmentCorner))
                                .fill(TranscriberTheme.textPrimary)
                                .frame(width: segmentWidth * fill)
                        }
                    }
                }
            }
        }
        .frame(height: TranscriberTheme.spacing4)
        .accessibilityHidden(true)
    }
}

/// Size, state and the like between two hairlines, as the People pane draws its facts.
private struct ModelsPaneFacts: View {
    let rows: [(String, String)]

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
            ForEach(rows, id: \.0) { label, value in
                ModelsLabelRow(label: label, alignment: .firstTextBaseline) {
                    Text(value)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .paneLineBox(12)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.vertical, rem(ModelsViewMetrics.factsInset))
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1) }
        .padding(.vertical, TranscriberTheme.spacing12)
    }
}

/// The facts one entry carries into the pane of a job, as plain strings.
private struct JobPaneFacts {
    let status: String
    let size: String?
    let usedFor: String
    let extraLabel: String?
    let extraValue: String?
}

/// The facts of the jobs pane in two columns between two hairlines: Status and Size,
/// then Used for and Variant. A family draws its variant choice in the fourth cell.
private struct ModelsJobFactsGrid<Variant: View>: View {
    let facts: JobPaneFacts
    let variantText: String?
    let hasVariantControl: Bool
    @ViewBuilder let variant: () -> Variant

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: TranscriberTheme.spacing16, alignment: .leading),
                            GridItem(.flexible(), spacing: TranscriberTheme.spacing16, alignment: .leading)],
                  spacing: TranscriberTheme.spacing12) {
            cell(ModelsCopy.Pane.statusLabel, facts.status)
            if let size = facts.size { cell(ModelsCopy.Pane.sizeLabel, size) }
            cell(ModelsCopy.Pane.usedForLabel, facts.usedFor)
            if hasVariantControl {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                    Text(ModelsCopy.Chips.variant)
                        .font(TranscriberTheme.captionMedium())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .lineLimit(1)
                    variant()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else if let variantText {
                cell(ModelsCopy.Chips.variant, variantText)
            }
            if let label = facts.extraLabel, let value = facts.extraValue {
                cell(label, value)
            }
        }
        .padding(.vertical, TranscriberTheme.spacing16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1) }
    }

    private func cell(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            Text(label)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .lineLimit(1)
            Text(value)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .lineLimit(1)
                .help(value)
                .frame(height: rem(TranscriberControlSize.regular.height), alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }
}

extension ModelsHostedLogic {
    /// The value of the pane's "Used for" fact. It starts its own line, so its first letter is a
    /// capital. The purposes stay lower case for the sentences and button titles they end.
    static func usedForValue(_ uses: [ModelsHostedUse]) -> String {
        guard !uses.isEmpty else { return ModelsCopy.Pane.nothingYet }
        let joined = uses.map(\.purpose).joined(separator: ", ")
        return joined.prefix(1).uppercased() + joined.dropFirst()
    }
}

extension ModelsDownloadLogic {
    /// The presentation of one download from what is known of it. A total gives the bytes. Without
    /// one the share is that of the featured file, and only then the last one stored, which is the
    /// rule the list rows follow, so a row and the pane's bar read the same percent.
    static func summary(modelID: String, variantID: String, snapshot: ModelDownloadProgress?,
                        fallbackProgress: Double, isDownloading: Bool) -> ModelsDownloadSummary {
        if let snapshot, (snapshot.totalBytes ?? 0) > 0 {
            return summary(modelID: modelID, variantID: variantID, phase: snapshot.phase,
                           completedBytes: snapshot.completedBytes, totalBytes: snapshot.totalBytes)
        }
        let phase = snapshot?.phase ?? (isDownloading ? .downloading : .failed)
        return summary(modelID: modelID, variantID: variantID, phase: phase,
                       fraction: snapshot?.fractionCompleted ?? fallbackProgress)
    }

    /// The one line under the pane's bar: how much has arrived, or that the model is still being
    /// prepared. A row on screen carries the percent, so it stands here only where there is no row
    /// and no amount to say.
    static func paneLine(_ summary: ModelsDownloadSummary, rowOnScreen: Bool = true) -> String? {
        let line = summary.paneShowsProgress ? summary.transferredText : summary.percentText
        if line.isEmpty { return rowOnScreen ? nil : summary.percentText }
        return line
    }
}

/// Unzoomed lengths of the Models view. The theme applies the window zoom when it reads one.
private enum ModelsViewMetrics {
    /// The room between a hairline of the facts and their first or last line.
    static let factsInset: CGFloat = 13
    /// The side of the mark beside a pane's title.
    static let paneGlyph: CGFloat = 28
}
