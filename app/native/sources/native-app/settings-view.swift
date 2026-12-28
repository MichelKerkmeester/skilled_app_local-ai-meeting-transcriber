// ───────────────────────────────────────────────────────────────
// MODULE: Settings View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import AVFoundation
import SwiftUI
import TranscriberCore
import UniformTypeIdentifiers

private struct MicrophoneOption: Identifiable {
    let uid: String?
    let label: String

    var id: String { uid ?? "__automatic__" }
}

enum SettingsPermissionRefreshReason {
    case initialDisplay
    case permissionRequested
    case settingsSelected
    case appActivated

    var refreshesLaunchAtLogin: Bool {
        self == .appActivated
    }

    var refreshesSystemAudio: Bool {
        switch self {
        case .initialDisplay, .settingsSelected, .appActivated:
            true
        case .permissionRequested:
            false
        }
    }
}

struct ICloudLinkedDevicePresentation: Equatable {
    let name: String
    let platformLabel: String
    let systemImage: String

    init(name: String, platform: String?) {
        self.name = name
        switch platform?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "ipados":
            platformLabel = SettingsCopy.General.deviceIPad
            systemImage = "ipad"
        case "ios":
            platformLabel = SettingsCopy.General.deviceIPhone
            systemImage = "iphone.gen3"
        default:
            platformLabel = SettingsCopy.General.deviceLabel
            systemImage = "iphone.gen3"
        }
    }
}


private struct ICloudLinkedDeviceRow: View {
    let device: ICloudLinkedDevicePresentation

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            TranscriberStoredIcon(symbol: device.systemImage, size: TranscriberTheme.glyphLarge)
                .foregroundStyle(TranscriberTheme.accentText)
                .frame(width: SettingsViewMetrics.linkedDeviceTile, height: SettingsViewMetrics.linkedDeviceTile)
                .background(TranscriberTheme.accentSubtle)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: SettingsViewMetrics.linkedDeviceLineSpacing) {
                Text(device.name)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .lineLimit(1)
                Text("\(device.platformLabel) · Linked")
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textSecondary)
            }

            TranscriberIcon(.checkCircle, size: TranscriberTheme.glyphMedium, weight: .state)
                .foregroundStyle(TranscriberTheme.successText)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, TranscriberTheme.spacing8)
        .padding(.vertical, TranscriberTheme.spacing6)
        .background(TranscriberStatusTone.success.fill)
        .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                .strokeBorder(TranscriberStatusTone.success.border, lineWidth: TranscriberTheme.hairline)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(device.platformLabel) \(device.name), linked")
    }
}

/// The heading of a Settings section, one role and one line height on every section, About too.
struct SettingsPaneTitle: View {
    static let height: CGFloat = 32

    let title: String

    var body: some View {
        Text(title)
            .font(TranscriberTheme.title2())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .accessibilityAddTraits(.isHeader)
            .frame(minHeight: rem(Self.height), alignment: .leading)
    }
}

/// Hands a Jump to section panel the room from its top to the end of the surface behind it, so a
/// list too long for that room rests on whole rows over More below instead of leaving the window.
struct SettingsJumpPanelFit<Panel: View>: View {
    /// The named coordinate space the panel has to end in, or nil for the scroll view around it.
    private let surface: String?
    private let panel: (_ maximumHeight: CGFloat?) -> Panel
    /// How far under the panel's top the surface ends, in drawn points.
    @State private var below: CGFloat? = nil

    init(surface: String? = nil, @ViewBuilder panel: @escaping (_ maximumHeight: CGFloat?) -> Panel) {
        self.surface = surface
        self.panel = panel
    }

    var body: some View {
        let room = below.map { SettingsPageMetrics.jumpPanelRoom(below: $0, factor: TranscriberTheme.zoom.factor) }
        panel(room)
            // Drawn anew once the room is known, so a cut list opens with its selected row in view.
            .id(room == nil)
            .onGeometryChange(for: CGFloat?.self) { [surface] proxy in
                proxy.bounds(of: surface.map { NamedCoordinateSpace.named($0) } ?? .scrollView)?.maxY
            } action: { below = $0 }
    }
}

struct SettingsView: View {
    private enum Metrics {
        static let jumpPanelWidth: CGFloat = 260
        /// Clears the jump chip in the page bar and its gap, so the panel opens under the trigger.
        static let jumpPanelOffset: CGFloat = 36
        /// The space the jump panel's room is measured to: the pane under the page bar.
        static let jumpSurface = "settings-jump-surface"
    }

    let appState: AppState
    let controller: TranscriberController
    @ObservedObject private var cotypist = CotypistSetup.shared
    /// Keeps the count of one test's page apart from pages other tests draw at the same time.
    private let counterScope: String
    /// A pane counts as shown while the Settings page is the main window's open page.
    private var isShown: Bool { appState.selectedTab == .settings }

    fileprivate enum OpenAIConnectionTestState: Equatable {
        case idle
        case testing
        case success
        case failed(String)
    }

    @State private var chatGPTSignInError: String?
    @FocusState private var focusedIntegerLabel: String?
    @State private var isSigningInChatGPT = false
    @State private var claudeCodeAuthStatus: ClaudeCodeAuthenticationStatus?
    @State private var claudeCodeSignInError: String?
    @State private var isShowingInvalidClaudeCodeExecutableAlert = false
    @State private var isWaitingForClaudeCodeSignIn = false
    @State private var isShowingClaudeCodeAdvanced = false
    @State private var isShowingSummaryOutputAdvanced = false
    @State private var ownCalendarForms = CalendarEventForms()
    @Environment(\.settingsCalendarRenderState) private var calendarRender
    @State private var isShowingMeetingsJump = false
    @Environment(\.settingsMeetingsJumpRender) private var meetingsJumpRender
    @Environment(\.settingsKeyOwner) private var keyOwner
    @Environment(\.settingsFormRenderLoading) private var renderLoading

    /// Before the first model availability scan lands, rows would show guessed availability, so
    /// the form shows its loading placeholder under the section title instead.
    private var isLoadingForm: Bool {
        renderLoading || appState.awaitsFirstAvailabilityScan
    }
    @State private var meetingsJumpIndex = 0
    /// The section the jump panel last moved to, checked in the panel so the current place reads.
    @State private var meetingsJumpCurrent: String?
    @FocusState private var meetingsJumpTriggerFocused: Bool
    @State private var isShowingDictionaryAccessibilityPrompt = false
    @State private var isPreviewingClip = false
    /// The clean up time waiting for its confirmation dialog, and what that dialog counted.
    @State private var cleanupPendingRetention: MeetingAudioCleanupRetention?
    @State private var cleanupIncludeUnmarked = false
    @State private var cleanupPreview = MeetingAudioCleanupPreview()
    /// The stamp of the preview refresh now standing, so a count that ends for an
    /// earlier tick cannot replace the count of the tick shown now.
    @State private var cleanupPreviewGeneration = ModelDownloadGenerationState()
    @State private var selectedPane: SettingsPane
    private var downloadedBackendOptions: [BackendOption] { BackendOption.compatibleOptions().filter { appState.settingsModelAvailability.contains($0) } }
    private var downloadedPostProcOptions: [PostProcessorOption] { PostProcessorOption.all.filter { appState.settingsModelAvailability.postProcessorIDs.contains($0.id) } }
    private var downloadedMeetingLiveCaptionBackends: [MeetingLiveCaptionBackend] { MeetingLiveCaptionBackend.allCases.filter { appState.settingsModelAvailability.liveCaptionIDs.contains($0.rawValue) } }
    @State private var audioInputDevices: [AudioInputDeviceInfo] = []
    @State private var audioInputDeviceRefreshTask: Task<Void, Never>?
    @State private var permissionMonitoringClientID = UUID()
    @State private var isCleanupPromptManagerPresented = false
    @AppStorage("settings.pendingScreenContextEnable") private var pendingScreenContextEnable = false
    @AppStorage("settings.pendingScreenContextRequestedAt") private var pendingScreenContextRequestedAt = 0.0
    @State private var systemAudioGranted = false
    @State private var isCheckingSystemAudioPermission = false
    @State private var calendarPermission = CalendarPermissionState()
    @State private var calendarSourcesRefresh = CalendarSourceRefreshState()
    @State private var isShowingICloudSyncReconnectConfirmation = false
    @State private var isShowingICloudSyncResetConfirmation = false
    @State private var isShowingIPhoneBridgeQRCode = false
    @State private var openAIDictationAPIKey: String = ""
    @State private var openAITestState: OpenAIConnectionTestState = .idle
    @State private var stacksSettingsControls = false

    init(appState: AppState, controller: TranscriberController, counterScope: String = "") {
        self.appState = appState
        self.controller = controller
        self.counterScope = counterScope
        _selectedPane = State(initialValue: appState.selectedSettingsPane)
    }

    private var micGranted: Bool {
        appState.interactionPermissionSnapshot?.microphone ?? false
    }

    private var accessibilityGranted: Bool {
        appState.interactionPermissionSnapshot?.accessibility ?? false
    }

    private var inputMonitoringGranted: Bool {
        appState.interactionPermissionSnapshot?.inputMonitoring ?? false
    }

    private var screenRecordingGranted: Bool {
        appState.interactionPermissionSnapshot?.screenRecording ?? false
    }

    // Uniform width for menus and fields; switches use `settingsCompactRow`.
    @Environment(\.settingsTrailingRoom) private var trailingRoom
    private let controlWidth = SettingsLayout.controlWidth
    // Model/provider rows use the same default as every other settings control.
    private var meetingControlWidth: CGFloat { controlWidth }

    private var dictationBackendOptions: [BackendOption] {
        guard appState.dictationProvider.isHosted else {
            return backendOptions(including: appState.selectedBackend)
        }
        return downloadedBackendOptions.filter(\.supportsHostedDictationFallback)
    }

    private var displayedDictationBackend: BackendOption? {
        guard appState.dictationProvider.isHosted else { return appState.selectedBackend }
        return BackendOption.resolveHostedDictationFallback(
            selected: appState.selectedBackend,
            available: dictationBackendOptions
        )
    }

    private var disabledDictationBackendLabels: Set<String> {
        guard !appState.selectedPostProcessorBackend.isCompatible(with: .gemma4E2BLiteRT),
              dictationBackendOptions.contains(where: { $0.backend == "gemma4-litert" }) else { return [] }
        return Set(dictationBackendOptions.filter { $0.backend == "gemma4-litert" }.map(\.label))
    }

    private var meetingBackendOptions: [BackendOption] {
        downloadedBackendOptions.filter(\.supportsMeetingTranscription)
    }

    private var usesUnifiedMeetingTranscript: Bool {
        appState.config.enableLiveStreamingPartials
            && appState.config.resolvedMeetingLiveCaptionBackend.producesFinalTranscript
            && downloadedMeetingLiveCaptionBackends.contains(appState.config.resolvedMeetingLiveCaptionBackend)
    }

    private var meetingLiveTranscriptDescription: String {
        let selected = appState.config.resolvedMeetingLiveCaptionBackend
        if appState.config.enableLiveStreamingPartials, selected == .mistralRealtime { return MeetingCopy.Model.hostedLiveEffect }
        guard appState.config.enableLiveStreamingPartials,
              downloadedMeetingLiveCaptionBackends.contains(selected) else {
            return SettingsCopy.Meetings.liveTranscriptCompletedOnly
        }
        if usesUnifiedMeetingTranscript {
            return SettingsCopy.Meetings.liveTranscriptCreatesBoth
        }
        if selected == .selectedModelBuffered {
            guard appState.selectedMeetingTranscriptionBackend.supportsBufferedLiveTranscription else {
                return SettingsCopy.Meetings.liveTranscriptChooseParakeetOrWhisper
            }
            return SettingsCopy.Meetings.liveTranscriptPreviewsSelected
        }
        return SettingsCopy.Meetings.liveTranscriptAddsPreview
    }

    private var selectedMeetingBackendLabel: String {
        if meetingBackendOptions.contains(appState.selectedMeetingTranscriptionBackend) {
            return appState.selectedMeetingTranscriptionBackend.label
        }
        return meetingBackendOptions.first?.label ?? SettingsCopy.Meetings.noDownloadedModels
    }

    private var cleanupPromptPresets: [TranscriptCleanupPromptPreset] {
        TranscriptCleanupPrompts.presets(custom: appState.config.customTranscriptCleanupPrompts)
    }

    private var cleanupBackendOptions: [TranscriptCleanupBackendOption] {
        TranscriptCleanupBackendOption.all.filter { !$0.isGemma4LiteRT }
    }

    private var selectedQuilBackend: TranscriptCleanupBackendOption {
        TranscriptCleanupBackendOption.resolved(appState.config.quilBackend)
    }

    private var selectedQuilModelSource: QuilModelSourceOption {
        QuilModelSourceOption.resolved(for: selectedQuilBackend)
    }

    private var quilLocalModels: [OnDeviceCleanupModel] {
        var models: [OnDeviceCleanupModel] = []
        for model in Gemma4LiteRTModel.generalPurpose where appState.settingsModelAvailability.gemmaIDs.contains(model.rawValue) {
            models.append(.gemma4(model))
        }
        return models
    }

    private var selectedQuilLocalModelLabel: String {
        if selectedQuilBackend == .gemma4LiteRT {
            return Gemma4LiteRTModel.resolved(appState.config.quilModel).label
        }
        return quilLocalModels.first(where: { $0.id == appState.config.quilModel })?.quilLabel
            ?? quilLocalModels.first?.quilLabel
            ?? SettingsCopy.Experimental.noCompatibleModel
    }

    private var selectedCleanupBackendLabel: String {
        appState.selectedPostProcessorBackend.isOnDevice
            ? TranscriptCleanupBackendOption.local.label
            : appState.selectedPostProcessorBackend.label
    }

    private var onDeviceCleanupModels: [OnDeviceCleanupModel] {
        var models = downloadedPostProcOptions
            .filter { $0.isCompatible(with: appState.selectedBackend) }
            .map(OnDeviceCleanupModel.gguf)
        if TranscriptCleanupBackendOption.gemma4LiteRT.isCompatible(with: appState.selectedBackend) {
            for model in Gemma4LiteRTModel.allCases where appState.settingsModelAvailability.gemmaIDs.contains(model.rawValue) {
                models.append(.gemma4(model))
            }
        }
        return models
    }

    private var selectedOnDeviceCleanupModelLabel: String {
        if appState.selectedPostProcessorBackend == .gemma4LiteRT {
            return Gemma4LiteRTModel.resolved(appState.config.postProcessorGemmaModel).label
        }
        let selectedID = appState.activePostProcessor.id
        return onDeviceCleanupModels.first(where: { $0.id == selectedID })?.label
            ?? onDeviceCleanupModels.first?.label
            ?? ""
    }

    private var selectedCleanupPromptName: String {
        cleanupPromptPresets.first { $0.id == appState.config.activeTranscriptCleanupPromptId }?.name
            ?? TranscriptCleanupPrompts.builtIns[0].name
    }

    private var cleanupModelUsesFixedPrompt: Bool {
        (appState.selectedPostProcessorBackend == .local
            && appState.activePostProcessor.inputFormat != .configurable)
            || (appState.selectedPostProcessorBackend == .gemma4LiteRT
                && Gemma4LiteRTModel.resolved(appState.config.postProcessorGemmaModel).isCleanupOnly)
    }

    private var gemmaCleanupIsUnavailable: Bool {
        !appState.settingsModelAvailability.gemmaIDs.isEmpty
            && !TranscriptCleanupBackendOption.gemma4LiteRT.isCompatible(with: appState.selectedBackend)
    }

    private var cleanupBackendDescription: String {
        if appState.selectedPostProcessorBackend.isOnDevice {
            return onDeviceCleanupModels.isEmpty
                ? SettingsCopy.Dictation.cleanupModelMissingDetail
                : SettingsCopy.Dictation.cleanupModelOnMacDetail
        }
        return "Sends dictated text to \(appState.selectedPostProcessorBackend.label) and may add latency."
    }

    private var selectedCohereLanguage: CohereTranscribeLanguage {
        appState.config.resolvedCohereLanguage
    }

    private var selectedUpcomingMeetingsWindow: UpcomingMeetingsWindow {
        appState.config.upcomingMeetingsWindow
    }

    private var selectedBodhanLanguage: BodhanLanguage {
        appState.config.resolvedBodhanLanguage
    }

    private var selectedNemotron35Language: Nemotron35Language {
        appState.config.resolvedNemotron35Language
    }
    private var selectedWhisperLanguage: WhisperKitLanguage {
        appState.config.resolvedWhisperLanguage
    }

    private var dictationMicrophoneOptions: [MicrophoneOption] {
        microphoneOptions(selectedUID: appState.config.dictationInputDeviceUID)
    }

    private var selectedDictationMicrophoneLabel: String {
        let selectedUID = appState.config.dictationInputDeviceUID
        return dictationMicrophoneOptions.first(where: { $0.uid == selectedUID })?.label ?? SettingsCopy.Dictation.automaticMicrophone
    }

    private var meetingMicrophoneOptions: [MicrophoneOption] {
        microphoneOptions(selectedUID: appState.config.meetingInputDeviceUID)
    }

    private var selectedMeetingMicrophoneLabel: String {
        let selectedUID = appState.config.meetingInputDeviceUID
        return meetingMicrophoneOptions.first(where: { $0.uid == selectedUID })?.label ?? SettingsCopy.Dictation.automaticMicrophone
    }

    private func microphoneOptions(selectedUID: String?) -> [MicrophoneOption] {
        var options = [MicrophoneOption(uid: nil, label: SettingsCopy.Dictation.automaticMicrophone)]
        options += audioInputDevices.map { MicrophoneOption(uid: $0.uid, label: $0.name) }
        if let selectedUID, !options.contains(where: { $0.uid == selectedUID }) {
            options.append(MicrophoneOption(uid: selectedUID, label: SettingsCopy.Dictation.selectedMicrophoneUnavailable))
        }
        return options
    }

    @State private var presentationCatalog = SettingsPresentationCatalog()

    private var activeFeatureTourTarget: FeatureTourTarget? {
        appState.activeFeatureTourTarget
    }

    var body: some View {
        // Geometry, hover and permission updates reuse the same catalog.
        settingsContent.environment(\.transcriberSettingDefinitions, presentationCatalog.definitions(for: controller))
    }

    private var settingsContent: some View {
        VStack(spacing: 0) {
            paneBar
            SettingsPageLayout {
                settingsForm
            }
        }
        .coordinateSpace(.named(Metrics.jumpSurface))
    }

    /// The one bar over the scrolling form: the section name over its hairline, with the
    /// Meetings jump trigger at its right. It stands outside the scroll, so the title stays
    /// over the rows while they move under it.
    private var paneBar: some View {
        // The bar stands over the scroll, so an open jump panel draws over the cards below it.
        // It takes the form's centred column, so its title and Jump end where the rows begin
        // and end, and its hairline spans only that column.
        TranscriberPageBar(title: SettingsTab(selectedPane).title) {
            if selectedPane == .meetings {
                meetingsJumpControl
            }
        }
        .frame(maxWidth: SettingsPageMetrics.formWidth)
        .frame(maxWidth: .infinity)
        // An always-visible scroll bar narrows the form under the bar. The bar takes its room
        // beside the title, so title and rows keep one centred column.
        .padding(.trailing, trailingRoom + SettingsWindowResults.scrollerRoom())
        .zIndex(TranscriberLayer.raised.zIndex)
    }

    private var settingsForm: some View {
        ScrollViewReader { scrollProxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isLoadingForm {
                        SettingsFormSkeleton()
                    } else {
                        SettingsPaneShell(inputs: paneInputs, counterScope: counterScope) { inputs in
                            paneContent(inputs)
                        }
                        .equatable()
                    }
                }
                .background {
                    // One page-level breakpoint; individual rows do not measure themselves.
                    GeometryReader { proxy in
                        Color.clear
                            .onAppear { updateSettingsControlStacking(contentWidth: proxy.size.width) }
                            .onChange(of: proxy.size.width) { _, width in
                                updateSettingsControlStacking(contentWidth: width)
                            }
                            // The breakpoint scales with zoom, so a zoom step can cross it at an unchanged width.
                            .onChange(of: TranscriberTheme.zoom.factor) { _, _ in
                                updateSettingsControlStacking(contentWidth: proxy.size.width)
                            }
                    }
                }
                .environment(\.settingsStacksControls, stacksSettingsControls)
                // The Settings page draws each group as a flat form, in a centred column
                // that stops growing on wide windows so rows stay a readable length.
                .environment(\.settingsGroupStyle, .form)
                .disclosureGroupStyle(TranscriberDisclosureStyle(metric: { rem($0) }, showsHoverPlate: true))
                .frame(maxWidth: SettingsPageMetrics.formWidth)
                .padding(.top, rem(SettingsFormMetrics.formTopInset))
                .padding(.bottom, TranscriberTheme.spacing32)
                .frame(maxWidth: .infinity)
                // The scroll view runs to the window's edge while the form stays by the side list.
                .padding(.trailing, trailingRoom)
            }
            .background(TranscriberTheme.backgroundBase)
            .onAppear {
                refreshDownloadedModelOptions(force: true)
                refreshAudioInputDevices()
                startPermissionMonitoring()
            }
            .onDisappear {
                SoundController.stopMaraudersMapClip()
                isPreviewingClip = false
                audioInputDeviceRefreshTask?.cancel()
                audioInputDeviceRefreshTask = nil
                stopPermissionMonitoring()
            }
            .onChange(of: appState.selectedTab) { _, tab in
                if tab != .settings { appState.requestsPermissionsSettings = false }
                if tab == .settings {
                    selectedPane = appState.selectedSettingsPane
                    refreshDownloadedModelOptions(force: true)
                    refreshAudioInputDevices()
                    refreshPermissionStatuses(for: .settingsSelected)
                }
            }
            .onChange(of: appState.selectedSettingsPane) { _, pane in
                selectedPane = pane
            }
            .onChange(of: selectedPane) { _, pane in
                if pane != .privacy { appState.requestsPermissionsSettings = false }
                appState.selectedSettingsPane = pane
                calendarPermission.refresh()
                if pane == .dictation || pane == .meetings {
                    loadCachedAudioInputDevices()
                }
            }
            .task(id: appState.requestsPermissionsSettings && selectedPane == .privacy && isShown) {
                guard appState.requestsPermissionsSettings, selectedPane == .privacy,
                      isShown else { return }
                await Task.yield()
                guard !Task.isCancelled, selectedPane == .privacy,
                      isShown else { return }
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) { scrollProxy.scrollTo("settings.permissions", anchor: .top) }
                appState.requestsPermissionsSettings = false
            }
            .task(id: SettingsSearchScrollRequest(anchor: appState.settingsSearchAnchor, pane: selectedPane,
                                                   isLoading: isLoadingForm)) {
                // A search result opens its pane first; scroll once the loaded form holds its anchors.
                guard let anchor = appState.settingsSearchAnchor,
                      appState.selectedSettingsPane == selectedPane,
                      !isLoadingForm else { return }
                await Task.yield()
                guard !Task.isCancelled, !isLoadingForm else { return }
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) { scrollProxy.scrollTo(anchor, anchor: .top) }
                appState.settingsSearchAnchor = nil
            }
            .task(id: SettingsTourScrollRequest(target: activeFeatureTourTarget, pane: selectedPane)) {
                let request = SettingsTourScrollRequest(target: activeFeatureTourTarget, pane: selectedPane)
                // Give the destination pane one layout pass. Cancellation prevents an old
                // step from scrolling a newer pane after rapid Next/Back navigation.
                await Task.yield()
                guard !Task.isCancelled, let target = request.scrollTarget else { return }
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) {
                    scrollProxy.scrollTo(target.rawValue, anchor: .center)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
                guard isShown else { return }
                refreshAudioInputDevices()
                refreshPermissionStatuses(for: .appActivated)
                if selectedPane == .meetings {
                    if appState.selectedMeetingSummaryBackend == .claudeCode {
                        Task { await refreshClaudeCodeAuthStatus() }
                    }
                }
                if selectedPane == .privacy || selectedPane == .calendar || selectedPane == .meetings {
                    refreshCalendarSources(reconcileAccess: true)
                }
            }
            .onChange(of: appState.selectedBackend) { _, _ in
                refreshDownloadedModelOptions()
            }
            .onChange(of: appState.selectedMeetingTranscriptionBackend) { _, _ in
                refreshDownloadedModelOptions()
            }
            .onChange(of: appState.selectedMeetingSummaryBackend) { _, backend in
                if backend == .claudeCode {
                    Task { await refreshClaudeCodeAuthStatus() }
                }
            }
            .alert(
                SettingsCopy.Dictation.enableAccessibilityTitle,
                isPresented: $isShowingDictionaryAccessibilityPrompt
            ) {
                Button(SettingsCopy.Common.cancel, role: .cancel) {
                    controller.cancelDictionaryCorrectionAccessibilityEnableRequest()
                }
                Button(SettingsCopy.Dictation.enableAccessibilityButton) {
                    controller.requestDictionaryCorrectionAccessibilityEnable()
                }
            } message: {
                Text(SettingsCopy.Dictation.enableAccessibilityMessage)
            }
            .alert(SettingsCopy.General.reconnectICloudTitle, isPresented: $isShowingICloudSyncReconnectConfirmation) {
                Button(SettingsCopy.Common.cancel, role: .cancel) {}
                Button(SettingsCopy.General.reconnect) {
                    controller.reconnectICloudSyncToCurrentAccount()
                }
            } message: {
                Text(SettingsCopy.General.reconnectICloudMessage)
            }
            .alert(SettingsCopy.General.resetICloudTitle, isPresented: $isShowingICloudSyncResetConfirmation) {
                Button(SettingsCopy.Common.cancel, role: .cancel) {}
                Button(SettingsCopy.General.resetSync, role: .destructive) {
                    controller.resetICloudSync()
                }
            } message: {
                Text(SettingsCopy.General.resetICloudMessage)
            }
            .sheet(isPresented: $isShowingIPhoneBridgeQRCode, onDismiss: {
                controller.cancelIPhoneBridgeDeviceDiscovery()
            }) {
                IPhoneBridgeQRCodeSheet(
                    deepLinkURL: IPhoneBridgeLinks.iOSSyncDeepLinkURL,
                    isWaitingForDevice: appState.iCloudBridgeCompanionDiscoveryState == .waiting
                )
            }
            .onChange(of: syncQRCodePresentationPhase) { _, phase in
                guard phase == .dismiss else { return }
                isShowingIPhoneBridgeQRCode = false
            }
            .sheet(isPresented: $isCleanupPromptManagerPresented) {
                TranscriptCleanupPromptsManagerView(
                    appState: appState,
                    controller: controller,
                    onClose: { isCleanupPromptManagerPresented = false }
                )
            }
        }

    }

    private func updateSettingsControlStacking(contentWidth: CGFloat) {
        let stacks = SettingsLayout.stacksControls(contentWidth: contentWidth)
        if stacksSettingsControls != stacks { stacksSettingsControls = stacks }
    }

    private func refreshDownloadedModelOptions(force: Bool = false) {
        controller.refreshSettingsModelAvailability(force: force)
    }

    private func refreshAudioInputDevices() {
        loadCachedAudioInputDevices()
        audioInputDeviceRefreshTask?.cancel()
        audioInputDeviceRefreshTask = Task { @MainActor in
            let devices = await controller.refreshDictationInputDevices()
            guard !Task.isCancelled else { return }
            audioInputDevices = devices
        }
    }

    private func loadCachedAudioInputDevices() {
        audioInputDevices = controller.cachedDictationInputDevices()
    }

    private func backendOptions(including selection: BackendOption) -> [BackendOption] {
        var options = downloadedBackendOptions
        if !options.contains(where: { $0 == selection }) {
            options.insert(selection, at: 0)
        }
        return options
    }

    private func screenContextDescription(includesScreenOCR: Bool) -> String {
        if !accessibilityGranted {
            return SettingsCopy.Common.screenContextAccessibilityRequired
        }
        if includesScreenOCR, !screenRecordingGranted {
            return SettingsCopy.Common.screenContextOCRDetail
        }
        if includesScreenOCR {
            return SettingsCopy.Common.screenContextOCROnlyDetail
        }
        return SettingsCopy.Common.screenContextPlainDetail
    }

    private var dictationOCRContextDescription: String {
        if appState.config.enableScreenContext, !screenRecordingGranted {
            return SettingsCopy.Dictation.screenOCRPrerequisite
        }
        return SettingsCopy.Dictation.ocrContextDetail
    }

    private func screenContextRow(_ title: String, includesScreenOCR: Bool = false) -> some View {
        settingsCompactRow(title, description: screenContextDescription(includesScreenOCR: includesScreenOCR)) {
            screenContextControl()
        }
    }

    private var dictationOCRContextRow: some View {
        // With App context off, the definition's one reason stands under the label. With it on,
        // the missing Screen Recording grant has its Grant button instead.
        settingsCompactRow(SettingsCopy.Dictation.screenOCRContext, description: dictationOCRContextDescription,
                           availability: appState.config.enableScreenContext ? nil : settingAvailability("ocr_context"),
                           isIndented: true, dependsOn: SettingsCopy.Meetings.contextRowTitle) {
            dictationOCRContextControl()
        }
    }

    private let customIndicatorPositionLabel = SettingsCopy.Appearance.customIndicatorPosition

    /// What the open pane reads from the page's own value, compared before the pane is described
    /// again. A width step changes none of these, so the pane takes its new size in layout without
    /// being described again. What the pane reads from an observed object, such as the config or
    /// the zoom, stays out and reaches the shell directly.
    private var paneInputs: SettingsPaneInputs {
        let cotypistState: SettingsCotypistState
        switch cotypist.state {
        case .off: cotypistState = .off
        case .on: cotypistState = .on
        case .addingInputSource: cotypistState = .addingInputSource
        }
        let cotypistModelState: SettingsCotypistModelState
        switch cotypist.modelState {
        case .ready: cotypistModelState = .ready
        case .missing: cotypistModelState = .missing
        case .unavailable: cotypistModelState = .unavailable
        case .downloading(let fraction): cotypistModelState = .downloading(fraction)
        case .failed(let message): cotypistModelState = .failed(message)
        }
        let calendarInputs = calendarRender.map { state in
            SettingsCalendarRenderInputs(macAccess: state.macAccess,
                                         setupExpanded: state.setupExpanded,
                                         pendingConsent: state.pendingConsent,
                                         forms: ObjectIdentifier(state.forms),
                                         jumpSection: state.jumpSection)
        }
        return SettingsPaneInputs(
            selectedPane: selectedPane,
            controlWidth: controlWidth,
            stacksSettingsControls: stacksSettingsControls,
            chatGPTSignInError: chatGPTSignInError,
            focusedIntegerLabel: focusedIntegerLabel,
            isSigningInChatGPT: isSigningInChatGPT,
            claudeCodeAuthStatus: claudeCodeAuthStatus,
            claudeCodeSignInError: claudeCodeSignInError,
            isShowingInvalidClaudeCodeExecutableAlert: isShowingInvalidClaudeCodeExecutableAlert,
            isWaitingForClaudeCodeSignIn: isWaitingForClaudeCodeSignIn,
            isShowingClaudeCodeAdvanced: isShowingClaudeCodeAdvanced,
            isShowingSummaryOutputAdvanced: isShowingSummaryOutputAdvanced,
            ownCalendarForms: ObjectIdentifier(ownCalendarForms),
            calendarRender: calendarInputs,
            isShowingMeetingsJump: isShowingMeetingsJump,
            meetingsJumpRender: meetingsJumpRender,
            keyOwner: keyOwner,
            meetingsJumpIndex: meetingsJumpIndex,
            meetingsJumpCurrent: meetingsJumpCurrent,
            meetingsJumpTriggerFocused: meetingsJumpTriggerFocused,
            isPreviewingClip: isPreviewingClip,
            systemAudioGranted: systemAudioGranted,
            isCheckingSystemAudioPermission: isCheckingSystemAudioPermission,
            calendarPermission: ObjectIdentifier(calendarPermission),
            calendarSourcesRefresh: SettingsCalendarSourcesRefreshInputs(pendingCount: calendarSourcesRefresh.pendingCount,
                                                                       hasLoaded: calendarSourcesRefresh.hasLoaded),
            openAITestState: openAITestState,
            presentationCatalog: ObjectIdentifier(presentationCatalog),
            anthropicWorkspaceIDDescription: anthropicWorkspaceIDDescription,
            cotypistState: cotypistState,
            cotypistModelState: cotypistModelState,
            cotypistSuggestsRelogin: cotypist.suggestsRelogin
        )
    }

    @ViewBuilder
    private func paneContent(_ inputs: SettingsPaneInputs) -> some View {
        switch inputs.selectedPane {
        case .general:
            generalSettingsPane
        case .dictation:
            dictationSettingsPane
        case .meetings:
            meetingsSettingsPane
        case .notifications:
            notificationsSettingsPane
        case .calendar:
            calendarSettingsPane
        case .privacy:
            privacySettingsPane
        case .appearance:
            appearanceSettingsPane
        case .experimental:
            experimentalSettingsPane
        }
    }

    private var generalSettingsPane: some View {
        VStack(alignment: .leading, spacing: 0) {
            settingsSection(SettingsCopy.General.whenAppStarts) {
                settingsCompactRow(SettingsCopy.General.launchAtLogin) {
                    settingsControl("launch_at_login")
                }
                if appState.launchAtLoginRegistrationState == .requiresApproval {
                    launchAtLoginApprovalPrompt
                }
                SettingsDivider()
                settingsCompactRow(SettingsCopy.General.openDashboardOnLaunch) {
                    settingsControl("open_dashboard")
                }
                SettingsDivider()
                settingsCompactRow(SettingsCopy.General.setUpAgain, description: SettingsCopy.General.setUpAgainDetail) {
                    formButton(SettingsCopy.Common.open) {
                        controller.showOnboardingAgain()
                    }
                }
            }

            syncSettingsPane
        }
    }

    /// Permissions and the history clears: what the app may read, and what it keeps.
    private var privacySettingsPane: some View {
        VStack(alignment: .leading, spacing: 0) {
            permissionsSection

            settingsSection(SettingsCopy.Privacy.historyTitle) {
                settingsCompactRow("Dictation history", description: SettingsCopy.General.clearDictationsScope) {
                    SettingsClearHistoryButton(history: .dictations, controller: controller)
                }
                SettingsDivider()
                settingsCompactRow(
                    "Meeting history", description: SettingsCopy.General.clearMeetingsScope,
                    availability: SettingsHistory.meetings.blockedReason(controller)
                        .map { TranscriberSettingAvailability(reason: $0) }
                ) {
                    SettingsClearHistoryButton(history: .meetings, controller: controller)
                }
            }
        }
    }

    private var launchAtLoginApprovalPrompt: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            TranscriberIcon(.warningCircle, size: TranscriberTheme.glyphSmall, weight: .state)
                .foregroundStyle(TranscriberTheme.destructiveText)
            SettingsNote(SettingsCopy.General.launchApprovalNote)
            Spacer(minLength: TranscriberTheme.spacing12)
            formButton(SettingsCopy.Common.open) {
                controller.openLaunchAtLoginSettings()
            }
            .help(SettingsCopy.General.openLoginItemsHelp)
        }
        .padding(.horizontal, rem(SettingsFormMetrics.formRowInset))
        .padding(.bottom, TranscriberTheme.spacing12)
    }

    private var syncSettingsPane: some View {
        VStack(alignment: .leading, spacing: 0) {
            settingsSection(SettingsCopy.General.syncAndStorage) {
                // The shared form row, so the group follows its content. The control takes a
                // width only when stacked, because a row without one never stacks and the button
                // keeps its own width beside the label.
                SettingsRow(label: SettingsCopy.General.syncRowLabel,
                            description: syncHasFailed ? nil : syncRowLines(status: syncStatusText),
                            controlWidth: stacksSettingsControls ? controlWidth : nil) {
                    syncFlowControls
                }
                if syncHasFailed {
                    syncFailureNote
                }
                if let linkedDevice = syncLinkedDevice {
                    ICloudLinkedDeviceRow(device: linkedDevice)
                        .padding(.horizontal, rem(SettingsFormMetrics.formRowInset))
                        .padding(.bottom, TranscriberTheme.spacing12)
                }
                SettingsDivider()
                LocalStorageUsageView()
                    .padding(.horizontal, rem(SettingsFormMetrics.formRowInset))
                SettingsDivider()
                DictationSoundSettingsRow(controller: controller)
            }
        }
    }

    private var syncHasFailed: Bool {
        SettingsCopy.ICloudSyncRow.isFailure(displayedICloudBridgeState)
    }

    private func syncRowLines(status: String?) -> String {
        SettingsCopy.ICloudSyncRow.description(
            status: status, lastSynced: syncLastSyncedText,
            unlinkedDevice: syncLinkedDevice == nil ? syncUnlinkedDeviceText : nil)
    }

    /// Stands under the row like the approval prompt of Launch at login. The last sync and the
    /// missing device follow in helper ink, so only the failure reads as a warning.
    private var syncFailureNote: some View {
        let details = syncRowLines(status: nil)
        return VStack(alignment: .leading, spacing: rem(SettingsFormMetrics.descriptionSpacing)) {
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberIcon(.warningCircle, size: TranscriberTheme.glyphSmall, weight: .state)
                    .foregroundStyle(TranscriberTheme.warningText)
                    .accessibilityHidden(true)
                SettingsNote(syncStatusText, tone: .warning)
            }
            if !details.isEmpty {
                SettingsNote(details)
            }
        }
        .padding(.horizontal, rem(SettingsFormMetrics.formRowInset))
        .padding(.bottom, TranscriberTheme.spacing12)
    }

    @ViewBuilder
    private var syncFlowControls: some View {
        VStack(alignment: stacksSettingsControls ? .leading : .trailing, spacing: TranscriberTheme.spacing8) {
            switch syncFlowAction {
            case .setUp:
                formButton(SettingsCopy.General.setUpSync) {
                    showSyncSetupQRCode(source: "macos_settings_setup")
                    controller.enableIPhoneBridgeSync()
                }
            case .continueSetup:
                formButton(SettingsCopy.General.continueSetup) {
                    showSyncSetupQRCode(source: "macos_settings_continue")
                    controller.enableIPhoneBridgeSync()
                }
            case .connectDevice:
                formButton(SettingsCopy.General.connectDevice) {
                    showSyncSetupQRCode(source: "macos_settings")
                }
            case .waitingForDevice:
                formButton(SettingsCopy.General.checking) {}
                    .disabled(true)
            case .syncNow:
                formButton(SettingsCopy.General.syncNow) {
                    controller.performICloudSync()
                }
            case .reconnect:
                formButton(SettingsCopy.General.reconnect) {
                    isShowingICloudSyncReconnectConfirmation = true
                }
            case .reset:
                formButton(SettingsCopy.General.resetSync) {
                    isShowingICloudSyncResetConfirmation = true
                }
            case .retry:
                formButton(SettingsCopy.Common.tryAgain) {
                    controller.enableIPhoneBridgeSync()
                }
            case .working:
                formButton(SettingsCopy.General.working) {}
                    .disabled(true)
            }

            if shouldOfferICloudSyncReset {
                formButton(SettingsCopy.General.resetSync) {
                    isShowingICloudSyncResetConfirmation = true
                }
            }
        }
    }

    private func showSyncSetupQRCode(source: String) {
        isShowingIPhoneBridgeQRCode = true
        controller.beginIPhoneBridgeDeviceDiscovery()
    }

    private var syncFlowAction: ICloudSyncFlowAction {
        ICloudSyncFlowPolicy.action(
            for: displayedICloudBridgeState,
            isEnabled: appState.config.iCloudSyncEnabled,
            hasCompanionDevice: appState.iCloudBridgeCompanionDeviceName != nil,
            companionDiscoveryState: appState.iCloudBridgeCompanionDiscoveryState
        )
    }

    private var syncQRCodePresentationPhase: ICloudSyncQRCodePresentationPhase {
        ICloudSyncQRCodePresentationPolicy.phase(
            isPresented: isShowingIPhoneBridgeQRCode,
            hasCompanionDevice: appState.iCloudBridgeCompanionDeviceName != nil
        )
    }

    private var displayedICloudBridgeState: ICloudBridgeState {
        appState.iCloudBridgeState
    }

    private var syncStatusText: String {
        // An explicit status line wins over the bridge state.
        if let status = appState.iCloudSyncStatus, !status.isEmpty { return status }
        switch displayedICloudBridgeState {
        case .checkingICloud:
            return SettingsCopy.General.checkingICloud
        case .syncing:
            if appState.isICloudBridgeActivationPending {
                return appState.iCloudBridgeCompanionDeviceName == nil
                    ? SettingsCopy.General.settingUpSync
                    : SettingsCopy.General.deviceLinkedFinishingSync
            }
            return SettingsCopy.General.syncing
        case .needsICloud:
            return SettingsCopy.General.signInToICloud
        case .needsReconnection:
            if ICloudSyncRecoveryPolicy.action(for: appState.iCloudBridgeState) == .resetAccountLink {
                return SettingsCopy.General.resetSyncToStartAgain
            }
            return SettingsCopy.General.reconnectToKeepSyncing
        case .needsAccountReplacement:
            return SettingsCopy.General.resetSyncToUseAccount
        case .error:
            return appState.iCloudBridgeCompanionDeviceName == nil
                ? SettingsCopy.General.setupInterrupted
                : SettingsCopy.General.syncCouldNotFinish
        case .active:
            guard appState.config.iCloudSyncEnabled else { return SettingsCopy.General.syncOff }
            if appState.iCloudBridgeCompanionDeviceName != nil {
                return SettingsCopy.General.syncOnAudioStays
            }
            switch appState.iCloudBridgeCompanionDiscoveryState {
            case .waiting:
                return SettingsCopy.General.finishingDeviceSetup
            case .timedOut:
                return "Couldn't find your device. Open \(AppIdentity.displayName) there, then try again."
            case .idle:
                return SettingsCopy.General.readyToConnect
            }
        case .notConfigured:
            return SettingsCopy.General.setUpPrivateSync
        }
    }

    private var syncLastSyncedText: String? {
        guard let date = appState.iCloudLastSyncedAt else { return nil }
        return DateFormatter.localizedString(from: date, dateStyle: .medium, timeStyle: .short)
    }

    private var syncLinkedDevice: ICloudLinkedDevicePresentation? {
        guard let remoteDeviceName = appState.iCloudBridgeCompanionDeviceName else { return nil }
        return ICloudLinkedDevicePresentation(
            name: remoteDeviceName,
            platform: appState.iCloudBridgeRemoteDevicePlatform
        )
    }

    private var syncUnlinkedDeviceText: String? {
        // While active, `syncStatusText` already describes device discovery.
        guard appState.config.iCloudSyncEnabled, displayedICloudBridgeState != .active else { return nil }
        switch appState.iCloudBridgeCompanionDiscoveryState {
        case .waiting:
            return SettingsCopy.General.waitingForDevice
        case .timedOut:
            return SettingsCopy.General.noDeviceFound
        case .idle:
            return SettingsCopy.General.noLinkedDevice
        }
    }

    private var shouldOfferICloudSyncReset: Bool {
        appState.config.iCloudSyncEnabled
            && displayedICloudBridgeState == .active
            && (syncFlowAction == .syncNow || syncFlowAction == .connectDevice)
    }

    /// A pending question about sending audio says so on the row that raised it.
    private func consentWaitingDescription(for settingID: String, fallback: String?) -> String? {
        if appState.meetingModels.consentSettingID == settingID { return SettingsCopy.Mistral.consentWaiting }
        return fallback
    }

    private var providerRowDescription: String? {
        consentWaitingDescription(for: "dictation_provider",
                                  fallback: appState.dictationProvider == .mistral ? SettingsCopy.Mistral.dictationEffect : nil)
    }

    private var dictationModelSettingsSection: some View {
        settingsSection(SettingsCopy.Dictation.speechRecognition, menuIDs: ["dictation_provider", "dictation_model", "dictation_fallback_model",
                                                        "openai_dictation_model", "cohere_language", "bodhan_language",
                                                        "bodhan_output", "whisper_language"]) {
            settingsRow(SettingsCopy.Fields.provider, description: providerRowDescription,
                        descriptionTone: providerRowDescription == SettingsCopy.Mistral.consentWaiting ? .warning : .helper,
                        controlWidth: meetingControlWidth) {
                settingsControl("dictation_provider")
            }
            .id(FeatureTourTarget.dictationProviderSetting.rawValue)
            .featureTourTarget(.dictationProviderSetting)
            MistralConsentRow(settingID: "dictation_provider", controller: controller, appState: appState)
            SettingsDivider()
            if appState.dictationProvider == .openAI {
                openAIDictationSettingsRows
                SettingsDivider()
            }
            settingsRow(
                appState.dictationProvider.isHosted ? SettingsCopy.Dictation.fallbackModel : SettingsCopy.Dictation.dictationModel,
                description: dictationModelDescription,
                controlWidth: meetingControlWidth
            ) {
                if displayedDictationBackend != nil {
                    settingsControl(appState.dictationProvider.isHosted ? "dictation_fallback_model" : "dictation_model")
                } else {
                    VStack(alignment: .trailing, spacing: TranscriberTheme.spacing4) {
                        Text(SettingsCopy.Dictation.noCompatibleModelInstalled)
                            .font(TranscriberTheme.callout())
                            .foregroundStyle(TranscriberTheme.textSecondary)
                        TranscriberSettingControl.AvailabilitySlots(
                            reason: SettingsCopy.Dictation.lockedModelRoute,
                            recoveryTitle: SettingsCopy.Mistral.downloadTitle,
                            recovery: { controller.showModels(category: .dictation) })
                    }
                }
            }
            if displayedDictationBackend?.backend == BackendOption.cohereTranscribe.backend {
                SettingsDivider()
                settingsRow(SettingsCopy.Dictation.cohereLanguage, controlWidth: meetingControlWidth, isIndented: true,
                            dependsOn: appState.dictationProvider.isHosted ? SettingsCopy.Dictation.fallbackModel : SettingsCopy.Dictation.dictationModel) {
                    cohereLanguageMenu
                }
            }
            if displayedDictationBackend?.backend == BackendOption.bodhanFlex.backend {
                SettingsDivider()
                settingsRow(SettingsCopy.Dictation.bodhanLanguage, controlWidth: meetingControlWidth, isIndented: true,
                            dependsOn: appState.dictationProvider.isHosted ? SettingsCopy.Dictation.fallbackModel : SettingsCopy.Dictation.dictationModel) {
                    indicLanguageMenu(model: displayedDictationBackend?.model ?? "")
                }
                bodhanOutputMenu(model: displayedDictationBackend?.model ?? "")
            }
            if displayedDictationBackend?.supportsWhisperLanguageSelection == true {
                SettingsDivider()
                settingsRow(SettingsCopy.Dictation.whisperLanguage, controlWidth: meetingControlWidth, isIndented: true,
                            dependsOn: appState.dictationProvider.isHosted ? SettingsCopy.Dictation.fallbackModel : SettingsCopy.Dictation.dictationModel) {
                    whisperLanguageMenu(model: displayedDictationBackend?.model ?? appState.config.sttModel)
                }
            }
        }
    }

    private var dictationModelDescription: String? {
        var notes: [String] = []
        if appState.dictationProvider.isHosted {
            notes.append(displayedDictationBackend == nil
                ? SettingsCopy.Dictation.noFallbackModelDetail
                : "Used automatically if \(appState.dictationProvider.label) transcription fails.")
        }
        if !disabledDictationBackendLabels.isEmpty {
            notes.append(SettingsCopy.Dictation.gemmaDictationUnavailable)
        }
        return notes.isEmpty ? nil : notes.joined(separator: " ")
    }

    @ViewBuilder
    private var openAIDictationSettingsRows: some View {
        settingsRow(SettingsCopy.Fields.apiKey, controlWidth: meetingControlWidth, isIndented: true, dependsOn: SettingsCopy.Fields.provider) {
            PastableSecureField(
                text: appState.config.openAIAPIKey,
                placeholder: SettingsCopy.Fields.skPlaceholder,
                commitsOnEndEditing: true,
                onChange: { val in
                    openAITestState = .idle
                    controller.setOpenAIDictationAPIKey(val)
                },
                drawsBezel: false
            )
            .settingsFieldChrome()
        }
        if controller.hostedDictationModelVisibility.shows(.openAI) {
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.model, controlWidth: meetingControlWidth, isIndented: true, dependsOn: SettingsCopy.Fields.provider) {
                settingsControl("openai_dictation_model")
            }
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.connection, controlWidth: meetingControlWidth, isIndented: true, dependsOn: SettingsCopy.Fields.provider) {
                openAITestControl
            }
            if case .failed(let message) = openAITestState {
                SettingsNote(message, tone: .error)
                    .padding(.bottom, TranscriberTheme.spacing4)
            }
        }
    }

    private var openAIDictationModelPresets: [SummaryModelPreset] {
        OpenAITranscriptionClient.modelPresets.map { SummaryModelPreset(id: $0, label: $0) }
    }

    @ViewBuilder
    private var openAITestControl: some View {
        switch openAITestState {
        case .idle:
            HStack {
                Spacer()
                formButton(SettingsCopy.Dictation.testConnection) {
                    testOpenAIConnection()
                }
            }
        case .testing:
            HStack(spacing: TranscriberTheme.spacing8) {
                Spacer()
                ProgressView()
                    .transcriberSpinner()
                Text(SettingsCopy.Dictation.openAITesting)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textSecondary)
            }
        case .success:
            HStack(spacing: TranscriberTheme.spacing6) {
                Spacer()
                Circle()
                    .fill(TranscriberTheme.success)
                    .frame(width: SettingsViewMetrics.statusDot, height: SettingsViewMetrics.statusDot)
                Text(SettingsCopy.Dictation.openAIConnected)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.successText)
                formButton(SettingsCopy.Dictation.testAgain) {
                    testOpenAIConnection()
                }
            }
        case .failed:
            // The failure message is shown in full beneath the row.
            HStack(spacing: TranscriberTheme.spacing6) {
                Spacer()
                Text(SettingsCopy.Dictation.openAIFailed)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.destructiveText)
                formButton(SettingsCopy.Common.tryAgain) {
                    testOpenAIConnection()
                }
            }
        }
    }

    private func testOpenAIConnection() {
        openAITestState = .testing
        Task {
            do {
                try await controller.testOpenAIConnection()
                await MainActor.run { openAITestState = .success }
            } catch {
                await MainActor.run { openAITestState = .failed(error.localizedDescription) }
            }
        }
    }

    /// The final transcript rows. They stand in the After a meeting group, with the language
    /// row indented under the model it belongs to.
    @ViewBuilder
    private var finalTranscriptRows: some View {
            let finalTranscriptDescription = consentWaitingDescription(
                for: "meeting_model",
                fallback: appState.config.meetingFinalHostedModel.isEmpty ? nil : MeetingCopy.Model.hostedFinalEffect)
            settingsRow(SettingsCopy.Meetings.finalTranscript,
                        description: finalTranscriptDescription,
                        descriptionTone: finalTranscriptDescription == SettingsCopy.Mistral.consentWaiting ? .warning : .helper,
                        controlWidth: meetingControlWidth) {
                if usesUnifiedMeetingTranscript, appState.config.meetingFinalHostedModel.isEmpty {
                    Text("\(appState.config.resolvedMeetingLiveCaptionBackend.label) (same model)")
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                } else {
                    settingsControl("meeting_model")
                }
            }
            MistralConsentRow(settingID: "meeting_model", controller: controller, appState: appState)
            if usesUnifiedMeetingTranscript {
                SettingsDivider()
                settingsRow(SettingsCopy.Fields.language, controlWidth: meetingControlWidth, isIndented: true, dependsOn: SettingsCopy.Meetings.finalTranscript) {
                    if appState.config.resolvedMeetingLiveCaptionBackend == .nemotron35 {
                        nemotron35LanguageMenu
                    } else {
                        Text(SettingsCopy.Meetings.setInModelsAppleSpeech)
                            .font(TranscriberTheme.callout())
                            .foregroundStyle(TranscriberTheme.textSecondary)
                    }
                }
            } else if appState.selectedMeetingTranscriptionBackend.backend == BackendOption.cohereTranscribe.backend {
                SettingsDivider()
                settingsRow(SettingsCopy.Dictation.cohereLanguage, controlWidth: meetingControlWidth, isIndented: true, dependsOn: SettingsCopy.Meetings.finalTranscript) {
                    cohereLanguageMenu
                }
            } else if appState.selectedMeetingTranscriptionBackend.backend == BackendOption.bodhanFlex.backend {
                SettingsDivider()
                settingsRow(SettingsCopy.Dictation.bodhanLanguage, controlWidth: meetingControlWidth, isIndented: true, dependsOn: SettingsCopy.Meetings.finalTranscript) {
                    indicLanguageMenu(model: appState.selectedMeetingTranscriptionBackend.model)
                }
                bodhanOutputMenu(model: appState.selectedMeetingTranscriptionBackend.model)
            } else if appState.selectedMeetingTranscriptionBackend.supportsWhisperLanguageSelection {
                SettingsDivider()
                settingsRow(SettingsCopy.Dictation.whisperLanguage, controlWidth: meetingControlWidth, isIndented: true, dependsOn: SettingsCopy.Meetings.finalTranscript) {
                    whisperLanguageMenu(model: appState.selectedMeetingTranscriptionBackend.model)
                }
            }
    }

    private var duringMeetingSettingsSection: some View {
        settingsSection(SettingsCopy.Meetings.duringAMeeting, menuIDs: ["meeting_microphone", "live_transcript"]) {
            settingsRow(
                SettingsCopy.Fields.microphone,
                description: SettingsCopy.Meetings.microphoneDetail,
                controlWidth: meetingControlWidth
            ) {
                settingsControl("meeting_microphone")
                .frame(height: TranscriberTheme.controlHeight)
            }
            SettingsDivider()
            let liveTranscriptRowDescription = consentWaitingDescription(for: "live_transcript",
                                                                          fallback: meetingLiveTranscriptDescription)
            settingsRow(
                SettingsCopy.Meetings.liveTranscriptModel,
                description: liveTranscriptRowDescription,
                descriptionTone: liveTranscriptRowDescription == SettingsCopy.Mistral.consentWaiting ? .warning : .helper,
                controlWidth: meetingControlWidth
            ) {
                settingsControl("live_transcript")
            }
            .id(FeatureTourTarget.liveCaptionsSetting.rawValue)
            .featureTourTarget(.liveCaptionsSetting)
            MistralConsentRow(settingID: "live_transcript", controller: controller, appState: appState)
            SettingsDivider()
            settingsCompactRow(
                SettingsCopy.Meetings.showTranscriptOnHover,
                description: SettingsCopy.Meetings.showTranscriptOnHoverDetail
            ) {
                settingsControl("meeting_hover_transcript")
            }
            SettingsDivider()
            settingsCompactRow(
                SettingsCopy.Meetings.identifyInRoomSpeakers,
                description: SettingsCopy.Meetings.identifyInRoomSpeakersDetail
            ) {
                settingsControl("diarize_microphone")
            }
            SettingsDivider()
            settingsCompactRow(
                SettingsCopy.Meetings.rememberVoices,
                description: SettingsCopy.Meetings.rememberVoicesDetail
            ) {
                settingsControl("speaker_voice_memory")
            }
            SettingsDivider()
            settingsCompactRow(
                SettingsCopy.Meetings.nameSpeakersAutomatically,
                description: SettingsCopy.Meetings.nameSpeakersAutomaticallyDetail
            ) {
                settingsControl("speaker_auto_naming")
            }
            SettingsDivider()
            settingsCompactRow(
                SettingsCopy.Meetings.showLiveSpeakerNames,
                description: SettingsCopy.Meetings.showLiveSpeakerNamesDetail
            ) {
                settingsControl("speaker_live_names")
            }
            SettingsDivider()
            settingsCompactRow(
                SettingsCopy.Meetings.filterSpeakerBleed,
                description: SettingsCopy.Meetings.filterSpeakerBleedDetail
            ) {
                settingsControl("microphone_bleed_filter")
            }
            SettingsDivider()
            settingsRow(
                SettingsCopy.Meetings.microphoneBleedOverlapThreshold,
                description: SettingsCopy.Meetings.bleedThresholdExplanation,
                controlWidth: meetingControlWidth, isIndented: true,
                dependsOn: SettingsCopy.Meetings.filterSpeakerBleed
            ) {
                settingsControl("microphone_bleed_filter_threshold")
            }
            .disabled(!appState.config.microphoneBleedFilterEnabled)
            SettingsDivider()
            screenContextRow(SettingsCopy.Meetings.contextRowTitle, includesScreenOCR: true)
        }
    }

    /// What happens when dictation stops: cleanup under its switch, then the paste, dictionary
    /// and formatting rows that apply to the finished text.
    private var whenYouStopSettingsSection: some View {
        settingsSection(SettingsCopy.Dictation.whenYouStop, menuIDs: ["cleanup_source", "cleanup_on_device_model", "cleanup_preset",
                                                   "cleanup_chatgpt_model", "cleanup_openai_model",
                                                   "cleanup_anthropic_model", "cleanup_thinking"]) {
            settingsCompactRow(SettingsCopy.Dictation.aiTranscriptCleanup) {
                settingsControl("transcript_cleanup")
            }
            Group {
                SettingsDivider()
                if cleanupModelUsesFixedPrompt {
                    fixedCleanupPromptNotice
                } else {
                    cleanupPromptSettings
                }
                SettingsDivider()
                settingsRow(
                    SettingsCopy.Dictation.cleanupSource,
                    description: cleanupBackendDescription,
                    controlWidth: meetingControlWidth
                ) {
                    settingsControl("cleanup_source")
                }
                .id(FeatureTourTarget.cloudCleanupSetting.rawValue)
                .featureTourTarget(.cloudCleanupSetting)
                if appState.selectedPostProcessorBackend.isOnDevice {
                    SettingsDivider()
                    settingsRow(
                        SettingsCopy.Fields.cleanupModel,
                        description: gemmaCleanupIsUnavailable
                            ? SettingsCopy.Dictation.gemmaCleanupUnavailable
                            : nil,
                        controlWidth: meetingControlWidth
                    ) {
                        if onDeviceCleanupModels.isEmpty {
                            formButton(SettingsCopy.Dictation.viewCleanupModels) {
                                controller.showModels(category: .postProcessing)
                            }
                        } else {
                            settingsControl("cleanup_on_device_model")
                            .frame(height: TranscriberTheme.controlHeight)
                        }
                    }
                } else {
                    hostedCleanupSettings(for: appState.selectedPostProcessorBackend)
                }
            }
            .padding(.leading, TranscriberTheme.spacing24)
            .disabled(!appState.config.enablePostProcessor)
            SettingsDivider()
            settingsRow(
                SettingsCopy.Dictation.pasteShortcut,
                description: SettingsCopy.Dictation.pasteShortcutDetail,
                controlWidth: meetingControlWidth
            ) {
                PasteShortcutControl(controller: controller, appState: appState)
                    .help(SettingsCopy.Dictation.pasteShortcutHelp)
            }
            SettingsDivider()
            settingsCompactRow(
                SettingsCopy.Dictation.dictionarySuggestions,
                description: SettingsCopy.Dictation.dictionarySuggestionsDetail
            ) {
                settingsControl("dictionary_suggestions")
            }
            SettingsDivider()
            VStack(alignment: .leading, spacing: 0) {
                DictationFormattingSettingsView(appState: appState, controller: controller)
                DictationFormattingFootnote(rules: appState.config.dictationAppFormattingRules)
            }
            .id(FeatureTourTarget.appFormatting.rawValue)
            .featureTourTarget(.appFormatting)
            .id(SettingsSearchIndex.anchor("App formatting"))
        }
    }

    private var quilSettingsSection: some View {
        settingsSection(SettingsCopy.Experimental.quill, icon: QuillIcon.image(), menuIDs: ["quill_source", "quill_local_model"]) {
            settingsCompactRow(
                SettingsCopy.Experimental.rewriteSelectedText,
                description: SettingsCopy.Experimental.rewriteSelectedTextDetail,
                availability: settingAvailability("quill")
            ) {
                settingsControl("quill", showsUnavailableReason: false)
            }
            Group {
                SettingsDivider()
                settingsCompactRow(SettingsCopy.Experimental.playQuillSounds) {
                    settingsControl("quill_sound")
                }
                SettingsDivider()
                settingsRow(SettingsCopy.Experimental.writingModelSource, description: quillWritingModelSourceDescription, controlWidth: meetingControlWidth) {
                    settingsControl("quill_source", showsUnavailableReason: false)
                }
                if selectedQuilBackend.isOnDevice {
                    SettingsDivider()
                    settingsRow(SettingsCopy.Fields.writingModel, controlWidth: meetingControlWidth) {
                        if quilLocalModels.isEmpty {
                            formButton(SettingsCopy.Experimental.viewLocalModels) {
                                controller.showModels(category: .quill)
                            }
                        } else {
                            settingsControl("quill_local_model")
                            .frame(height: TranscriberTheme.controlHeight)
                        }
                    }
                } else {
                    hostedQuilSettings(for: selectedQuilBackend)
                }
            }
            .padding(.leading, TranscriberTheme.spacing24)
            .disabled(!appState.config.enableQuilMode)
        }
        .id(FeatureTourTarget.quillSettings.rawValue)
        .featureTourTarget(.quillSettings)
    }

    @ViewBuilder
    private func hostedQuilSettings(for backend: TranscriptCleanupBackendOption) -> some View {
        if backend == .hosted(.chatGPT) {
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.account, controlWidth: meetingControlWidth) {
                chatGPTAccountControl(selectMeetingSummaryBackend: false)
            }
        } else if backend == .hosted(.openAI) {
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.apiKey, controlWidth: meetingControlWidth) {
                PastableSecureField(
                    text: appState.config.openAIAPIKey,
                    placeholder: SettingsCopy.Fields.skPlaceholder,
                    commitsOnEndEditing: true,
                    onChange: { value in controller.updateConfig { $0.openAIAPIKey = value } },
                    drawsBezel: false
                ).settingsFieldChrome()
            }
        } else if backend == .hosted(.anthropic) {
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.apiKey, controlWidth: meetingControlWidth) {
                PastableSecureField(
                    text: appState.config.anthropicAPIKey,
                    placeholder: SettingsCopy.Fields.skAntPlaceholder,
                    commitsOnEndEditing: true,
                    onChange: { value in controller.updateConfig { $0.anthropicAPIKey = value } },
                    drawsBezel: false
                ).settingsFieldChrome()
            }
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.workspaceID, description: anthropicWorkspaceIDDescription, controlWidth: meetingControlWidth) {
                PastableTextField(
                    text: appState.config.anthropicWorkspaceID,
                    placeholder: SettingsCopy.Fields.optionalWorkspaceID,
                    commitsOnEndEditing: true,
                    onChange: { value in controller.updateConfig { $0.anthropicWorkspaceID = value } },
                    drawsBezel: false
                ).settingsFieldChrome()
            }
        } else if backend == .hosted(.ollama) {
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.ollamaURL, controlWidth: meetingControlWidth) {
                PastableTextField(
                    text: appState.config.ollamaURL,
                    placeholder: SettingsCopy.Fields.localhostOllama,
                    commitsOnEndEditing: true,
                    onChange: { value in controller.updateConfig { $0.ollamaURL = value } },
                    drawsBezel: false
                ).settingsFieldChrome()
            }
        } else if backend == .hosted(.lmStudio) {
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.lmStudioURL, controlWidth: meetingControlWidth) {
                PastableTextField(
                    text: appState.config.lmStudioURL,
                    placeholder: SettingsCopy.Fields.localhostLMStudio,
                    commitsOnEndEditing: true,
                    onChange: { value in controller.updateConfig { $0.lmStudioURL = value } },
                    drawsBezel: false
                ).settingsFieldChrome()
            }
        } else if backend == .hosted(.customLLM) {
            SettingsDivider()
            customLLMSettingsRows(model: appState.config.quilModel) { value in
                controller.updateConfig { $0.quilModel = value }
            }
        }
        if backend != .hosted(.customLLM) {
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.writingModel, controlWidth: meetingControlWidth) {
                settingsModelTextField(
                    currentModel: appState.config.quilModel,
                    placeholder: TranscriptCleanupClient.defaultModel(for: backend)
                ) { value in controller.updateConfig { $0.quilModel = value } }
            }
        }
    }

    private let anthropicWorkspaceIDDescription = SettingsCopy.Fields.workspaceIDDetail

    private var cohereLanguageMenu: some View {
        settingsControl("cohere_language")
    }

    private var nemotron35LanguageMenu: some View {
        settingsControl("nemotron_language")
    }

    private func whisperLanguageMenu(model: String) -> some View {
        TranscriberSettingControl(controller: controller, id: "whisper_language",
            allowedChoiceIDs: Set(WhisperKitLanguage.choices(for: model).map(\.rawValue)))
    }

    @ViewBuilder
    private func bodhanOutputMenu(model: String) -> some View {
        if BodhanModel(rawValue: model)?.isCore == false {
            settingsRow(SettingsCopy.Dictation.bodhanOutput, controlWidth: meetingControlWidth, isIndented: true, dependsOn: SettingsCopy.Dictation.bodhanLanguage) {
                settingsControl("bodhan_output")
            }
        }
    }

    private func indicLanguageMenu(model: String) -> some View {
        return TranscriberSettingControl(controller: controller, id: "bodhan_language",
            allowedChoiceIDs: Set(BodhanLanguage.choices(for: model).map(\.rawValue)))
        .frame(height: TranscriberTheme.controlHeight)
    }

    @ViewBuilder
    private func hostedCleanupSettings(for backend: TranscriptCleanupBackendOption) -> some View {
        switch backend.llmBackend {
        case .some(.chatGPT):
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.account, controlWidth: meetingControlWidth) {
                chatGPTAccountControl(selectMeetingSummaryBackend: false)
            }
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.cleanupModel, controlWidth: meetingControlWidth) {
                settingsControl("cleanup_chatgpt_model")
            }
            let model = TranscriptCleanupClient.configuredModel(for: backend, config: appState.config)
            if !ReasoningEffortPolicy.selectableEfforts(for: model).isEmpty {
                SettingsDivider()
                settingsRow(SettingsCopy.Fields.thinking, controlWidth: meetingControlWidth) {
                    settingsControl("cleanup_thinking")
                }
            }
        case .some(.openAI):
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.apiKey, controlWidth: meetingControlWidth) {
                VStack(alignment: .trailing, spacing: TranscriberTheme.spacing4) {
                    PastableSecureField(
                        text: appState.config.openAIAPIKey,
                        placeholder: SettingsCopy.Fields.skPlaceholder,
                        commitsOnEndEditing: true,
                        onChange: { val in controller.updateConfig { $0.openAIAPIKey = val } },
                        drawsBezel: false
                    )
                    .settingsFieldChrome()
                    keyStatusRow(key: appState.config.openAIAPIKey)
                }
            }
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.cleanupModel, controlWidth: meetingControlWidth) {
                settingsControl("cleanup_openai_model")
            }
            let model = TranscriptCleanupClient.configuredModel(for: backend, config: appState.config)
            if !ReasoningEffortPolicy.selectableEfforts(for: model).isEmpty {
                SettingsDivider()
                settingsRow(SettingsCopy.Fields.thinking, controlWidth: meetingControlWidth) {
                    settingsControl("cleanup_thinking")
                }
            }
        case .some(.anthropic):
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.apiKey, controlWidth: meetingControlWidth) {
                VStack(alignment: .trailing, spacing: TranscriberTheme.spacing4) {
                    PastableSecureField(
                        text: appState.config.anthropicAPIKey,
                        placeholder: SettingsCopy.Fields.skAntPlaceholder,
                        commitsOnEndEditing: true,
                        onChange: { val in controller.updateConfig { $0.anthropicAPIKey = val } },
                        drawsBezel: false
                    )
                    .settingsFieldChrome()
                    keyStatusRow(key: MeetingSummaryClient.resolvedAnthropicAPIKey(config: appState.config))
                }
            }
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.cleanupModel, controlWidth: meetingControlWidth) {
                settingsControl("cleanup_anthropic_model")
            }
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.customModelID, controlWidth: meetingControlWidth) {
                settingsModelTextField(
                    currentModel: appState.config.postProcessorAnthropicModel,
                    placeholder: SettingsCopy.Fields.optionalModelID
                ) { controller.updatePostProcessorModel($0, for: backend) }
            }
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.workspaceID, description: anthropicWorkspaceIDDescription, controlWidth: meetingControlWidth) {
                PastableTextField(
                    text: appState.config.anthropicWorkspaceID,
                    placeholder: SettingsCopy.Fields.optionalWorkspaceID,
                    commitsOnEndEditing: true,
                    onChange: { val in controller.updateConfig { $0.anthropicWorkspaceID = val } },
                    drawsBezel: false
                )
                .settingsFieldChrome()
            }
        case .some(.ollama):
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.ollamaURL, controlWidth: meetingControlWidth) {
                PastableTextField(
                    text: appState.config.ollamaURL,
                    placeholder: SettingsCopy.Fields.localhostOllama,
                    commitsOnEndEditing: true,
                    onChange: { val in controller.updateConfig { $0.ollamaURL = val } },
                    drawsBezel: false
                )
                .settingsFieldChrome()
            }
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.cleanupModel, controlWidth: meetingControlWidth) {
                settingsModelTextField(
                    currentModel: appState.config.postProcessorOllamaModel,
                    placeholder: TranscriptCleanupClient.defaultModel(for: backend)
                ) { controller.updatePostProcessorModel($0, for: backend) }
            }
        case .some(.lmStudio):
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.lmStudioURL, controlWidth: meetingControlWidth) {
                PastableTextField(
                    text: appState.config.lmStudioURL,
                    placeholder: SettingsCopy.Fields.localhostLMStudio,
                    commitsOnEndEditing: true,
                    onChange: { val in controller.updateConfig { $0.lmStudioURL = val } },
                    drawsBezel: false
                )
                .settingsFieldChrome()
            }
            SettingsDivider()
            settingsRow(SettingsCopy.Fields.cleanupModel, controlWidth: meetingControlWidth) {
                settingsModelTextField(
                    currentModel: appState.config.postProcessorLMStudioModel,
                    placeholder: SettingsCopy.Fields.loadedLMStudioModel
                ) { controller.updatePostProcessorModel($0, for: backend) }
            }
        case .some(.customLLM):
            SettingsDivider()
            customLLMSettingsRows(model: appState.config.postProcessorCustomLLMModel) {
                controller.updatePostProcessorModel($0, for: backend)
            }
        default:
            EmptyView()
        }
    }

    private var cleanupPromptSettings: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            settingsRow(SettingsCopy.Dictation.cleanupPreset, controlWidth: meetingControlWidth) {
                settingsControl("cleanup_preset")
                .frame(height: TranscriberTheme.controlHeight)
            }

            Text(appState.config.postProcessorSystemPrompt)
                .font(TranscriberTheme.font(size: SettingsViewMetrics.codeSampleSize, design: .monospaced))
                .foregroundStyle(TranscriberTheme.textSecondary)
                .lineLimit(4)
                .padding(SettingsViewMetrics.promptPreviewInset)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(TranscriberTheme.surfacePrimary.opacity(TranscriberTheme.promptPreviewWellAlpha))
                .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                .overlay(
                    RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                        .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                )

            HStack {
                Spacer()
                formButton(SettingsCopy.Dictation.managePresets) {
                    isCleanupPromptManagerPresented = true
                }
            }
        }
    }

    private var fixedCleanupPromptNotice: some View {
        settingsRow(
            SettingsCopy.Dictation.cleanupPrompt,
            description: appState.selectedPostProcessorBackend == .gemma4LiteRT
                ? SettingsCopy.Dictation.cleanupPromptProDetail
                : (appState.activePostProcessor.inputFormat.isTrainedV12 ? SettingsCopy.Dictation.cleanupPromptTrainedDetail : SettingsCopy.Dictation.cleanupPromptS1MiniDetail),
            controlWidth: meetingControlWidth
        ) {
            Text(SettingsCopy.Dictation.builtIn)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textSecondary)
        }
    }

    private var meetingSummarySettingsSection: some View {
        settingsSection(SettingsCopy.Meetings.summaries, menuIDs: ["summary_source", "summary_chatgpt_model", "summary_openai_model",
                                               "summary_anthropic_model", "summary_gemma_model",
                                               "summary_claude_code_model", "summary_thinking",
                                               "custom_llm_format", "summary_output_limit"]) {
            let disclosure = SettingsCopy.Meetings.summaryDisclosure(
                provider: appState.selectedMeetingSummaryBackend.label,
                screenContextOn: appState.config.enableScreenContext)
            SettingsCardBlock(inset: SettingsFormMetrics.cardBlockCompactInset) {
                TranscriberNotice(style: .warning, title: disclosure.title, message: disclosure.message)
                    .accessibilityIdentifier("settings.meetings.disclosure")
            }
            SettingsDivider()
            settingsRow(
                // The notice above is the one data warning. Ollama, LM Studio and custom endpoints
                // can be on another machine, so it never says the text stays on this Mac.
                SettingsCopy.Meetings.summaryProvider,
                controlWidth: meetingControlWidth
            ) {
                VStack(alignment: .trailing, spacing: TranscriberTheme.spacing4) {
                    settingsControl("summary_source")
                        .id(FeatureTourTarget.meetingSummaryProvider.rawValue)
                        .featureTourTarget(.meetingSummaryProvider)
                    if !appState.settingsModelAvailability.claudeCodeAvailable,
                       appState.selectedMeetingSummaryBackend != .claudeCode {
                        Button { pickExistingClaudeCodeExecutable() } label: {
                            TranscriberButtonLabel(SettingsCopy.Meetings.locateExistingClaudeCode)
                        }
                            .buttonStyle(.transcriber(.secondary, size: .regular))
                            .fixedSize()
                            .alert(SettingsCopy.Meetings.claudeCodeAlertTitle, isPresented: $isShowingInvalidClaudeCodeExecutableAlert) {
                                Button(SettingsCopy.Common.ok, role: .cancel) {}
                            } message: {
                                Text(SettingsCopy.Meetings.claudeCodeAlertMessage)
                            }
                    }
                }
            }
            SettingsDivider()
            settingsRow(
                SettingsCopy.Meetings.chatDefaultModel,
                description: ChatCopy.ChatDefaultSettingsCopy.description,
                controlWidth: meetingControlWidth
            ) {
                HStack(spacing: TranscriberTheme.spacing8) {
                    Text(ChatCopy.ChatDefaultSettingsCopy.label(config: appState.config))
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    if appState.config.chatDefault != nil {
                        Button(ChatCopy.ChatDefaultSettingsCopy.resetLabel) { controller.updateConfig { $0.chatDefault = nil } }
                            .buttonStyle(.transcriber(.quiet))
                    }
                }
            }
            SettingsDivider()

            Group {
            if appState.selectedMeetingSummaryBackend == .chatGPT {
                settingsRow(SettingsCopy.Fields.account, controlWidth: meetingControlWidth) {
                    chatGPTAccountControl()
                }
                SettingsDivider()
                settingsRow(SettingsCopy.Fields.model, controlWidth: meetingControlWidth) {
                    settingsControl("summary_chatgpt_model")
                }
                let model = appState.config.chatGPTModel.isEmpty
                    ? (SummaryModelPreset.chatGPTModels.first?.id ?? "")
                    : appState.config.chatGPTModel
                if !ReasoningEffortPolicy.selectableEfforts(for: model).isEmpty {
                    SettingsDivider()
                    settingsRow(SettingsCopy.Fields.thinking, controlWidth: meetingControlWidth) {
                        settingsControl("summary_thinking")
                    }
                }
            } else if appState.selectedMeetingSummaryBackend == .openAI {
                settingsRow(SettingsCopy.Fields.apiKey, controlWidth: meetingControlWidth) {
                    VStack(alignment: .trailing, spacing: TranscriberTheme.spacing4) {
                        PastableSecureField(
                            text: appState.config.openAIAPIKey,
                            placeholder: SettingsCopy.Fields.skPlaceholder,
                            commitsOnEndEditing: true,
                            onChange: { val in controller.updateConfig { $0.openAIAPIKey = val } },
                            drawsBezel: false
                        )
                        .settingsFieldChrome()
                        keyStatusRow(key: appState.config.openAIAPIKey)
                    }
                }
                SettingsDivider()
                settingsRow(SettingsCopy.Fields.model, controlWidth: meetingControlWidth) {
                    settingsControl("summary_openai_model")
                }
                let model = appState.config.openAIModel.isEmpty
                    ? (SummaryModelPreset.openAIModels.first?.id ?? "")
                    : appState.config.openAIModel
                if !ReasoningEffortPolicy.selectableEfforts(for: model).isEmpty {
                    SettingsDivider()
                    settingsRow(SettingsCopy.Fields.thinking, controlWidth: meetingControlWidth) {
                        settingsControl("summary_thinking")
                    }
                }
            } else if appState.selectedMeetingSummaryBackend == .anthropic {
                settingsRow(SettingsCopy.Fields.apiKey, description: SettingsCopy.Meetings.anthropicKeyDetail, controlWidth: meetingControlWidth) {
                    VStack(alignment: .trailing, spacing: TranscriberTheme.spacing4) {
                        PastableSecureField(
                            text: appState.config.anthropicAPIKey,
                            placeholder: SettingsCopy.Fields.skAntPlaceholder,
                            commitsOnEndEditing: true,
                            onChange: { val in controller.updateConfig { $0.anthropicAPIKey = val } },
                            drawsBezel: false
                        )
                        .settingsFieldChrome()
                        keyStatusRow(key: MeetingSummaryClient.resolvedAnthropicAPIKey(config: appState.config))
                    }
                }
                SettingsDivider()
                settingsRow(SettingsCopy.Fields.model, controlWidth: meetingControlWidth) {
                    settingsControl("summary_anthropic_model")
                }
                SettingsDivider()
                settingsRow(SettingsCopy.Fields.customModelID, description: SettingsCopy.Meetings.anthropicModelDetail, controlWidth: meetingControlWidth) {
                    settingsModelTextField(
                        currentModel: appState.config.anthropicModel,
                        placeholder: SettingsCopy.Fields.optionalModelID
                    ) { val in controller.updateConfig { $0.anthropicModel = val } }
                }
                SettingsDivider()
                settingsRow(SettingsCopy.Fields.workspaceID, description: anthropicWorkspaceIDDescription, controlWidth: meetingControlWidth) {
                    PastableTextField(
                        text: appState.config.anthropicWorkspaceID,
                        placeholder: SettingsCopy.Fields.optionalWorkspaceID,
                        commitsOnEndEditing: true,
                        onChange: { val in controller.updateConfig { $0.anthropicWorkspaceID = val } },
                        drawsBezel: false
                    )
                    .settingsFieldChrome()
                }
            } else if appState.selectedMeetingSummaryBackend == .gemmaMLX {
                settingsRow(SettingsCopy.Fields.model, description: SettingsCopy.Meetings.gemmaSummaryDetail, controlWidth: meetingControlWidth) {
                    settingsControl("summary_gemma_model")
                }
            } else if appState.selectedMeetingSummaryBackend == .claudeCode {
                settingsRow(SettingsCopy.Fields.account, description: SettingsCopy.Meetings.claudeCodeAccountDetail, controlWidth: meetingControlWidth) {
                    claudeCodeAccountControl()
                }
                SettingsDivider()
                settingsRow(SettingsCopy.Fields.model, description: SettingsCopy.Meetings.claudeCodeModelDetail, controlWidth: meetingControlWidth) {
                    claudeCodeModelControl()
                }
                SettingsDivider()
                SettingsCardBlock(inset: SettingsFormMetrics.cardBlockCompactInset) {
                DisclosureGroup(isExpanded: $isShowingClaudeCodeAdvanced) {
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                        settingsRow(SettingsCopy.Meetings.customExecutablePath, description: SettingsCopy.Meetings.customExecutablePathDetail, controlWidth: meetingControlWidth) {
                            PastableTextField(
                                text: appState.config.claudeCodeExecutablePath,
                                placeholder: SettingsCopy.Fields.optionalPath,
                                commitsOnEndEditing: true,
                                onChange: { val in controller.updateConfig { $0.claudeCodeExecutablePath = val } },
                                drawsBezel: false
                            )
                            .settingsFieldChrome()
                        }
                        settingsRow(SettingsCopy.Fields.customModelID, controlWidth: meetingControlWidth) {
                            settingsModelTextField(
                                currentModel: appState.config.claudeCodeModel,
                                placeholder: SettingsCopy.Fields.optionalModelID
                            ) { val in controller.updateConfig { $0.claudeCodeModel = val } }
                        }
                    }
                    .padding(.top, TranscriberTheme.spacing12)
                } label: {
                    disclosureTitle(SettingsCopy.Meetings.advanced, font: TranscriberTheme.captionMedium())
                }
                .disclosureGroupStyle(settingsDisclosureStyle(ink: TranscriberTheme.textSecondary))
                }
            } else if appState.selectedMeetingSummaryBackend == .ollama {
                settingsRow(SettingsCopy.Fields.ollamaURL, controlWidth: meetingControlWidth) {
                    PastableTextField(
                        text: appState.config.ollamaURL,
                        placeholder: SettingsCopy.Fields.localhostOllama,
                        commitsOnEndEditing: true,
                        onChange: { val in controller.updateConfig { $0.ollamaURL = val } },
                        drawsBezel: false
                    )
                    .settingsFieldChrome()
                }
                SettingsDivider()
                settingsRow(SettingsCopy.Fields.model, controlWidth: meetingControlWidth) {
                    settingsModelTextField(
                        currentModel: appState.config.ollamaModel,
                        placeholder: SettingsCopy.Fields.qwen35Placeholder
                    ) { val in controller.updateConfig { $0.ollamaModel = val } }
                }
            } else if appState.selectedMeetingSummaryBackend == .lmStudio {
                settingsRow(SettingsCopy.Fields.lmStudioURL, controlWidth: meetingControlWidth) {
                    PastableTextField(
                        text: appState.config.lmStudioURL,
                        placeholder: SettingsCopy.Fields.localhostLMStudio,
                        commitsOnEndEditing: true,
                        onChange: { val in controller.updateConfig { $0.lmStudioURL = val } },
                        drawsBezel: false
                    )
                    .settingsFieldChrome()
                }
                SettingsDivider()
                settingsRow(SettingsCopy.Fields.model, controlWidth: meetingControlWidth) {
                    settingsModelTextField(
                        currentModel: appState.config.lmStudioModel,
                        placeholder: SettingsCopy.Fields.selectLoadedLMStudioModel
                    ) { val in controller.updateConfig { $0.lmStudioModel = val } }
                }
            } else if appState.selectedMeetingSummaryBackend == .customLLM {
                customLLMSettingsRows(model: appState.config.customLLMModel) {
                    val in controller.updateConfig { $0.customLLMModel = val }
                }
            }
            if ![MeetingSummaryBackendOption.chatGPT, .claudeCode].contains(appState.selectedMeetingSummaryBackend) {
                SettingsDivider()
                SettingsCardBlock(inset: SettingsFormMetrics.cardBlockCompactInset) {
                DisclosureGroup(isExpanded: $isShowingSummaryOutputAdvanced) {
                    settingsRow(
                        SettingsCopy.Meetings.outputTokenLimit,
                        description: SettingsCopy.Meetings.outputTokenLimitDetail,
                        controlWidth: meetingControlWidth
                    ) {
                        settingsControl("summary_output_limit")
                    }
                    .padding(.top, TranscriberTheme.spacing8)
                } label: {
                    disclosureTitle(SettingsCopy.Meetings.advanced, font: TranscriberTheme.captionMedium())
                }
                .disclosureGroupStyle(settingsDisclosureStyle(ink: TranscriberTheme.textSecondary))
                }
            }
            }
            .padding(.leading, TranscriberTheme.spacing24)
        }
    }

    @ViewBuilder
    private func customLLMSettingsRows(model: String, onModelChange: @escaping (String) -> Void) -> some View {
        settingsRow(SettingsCopy.Meetings.apiFormat, controlWidth: meetingControlWidth) {
            settingsControl("custom_llm_format")
        }
        SettingsDivider()
        settingsRow(SettingsCopy.Meetings.endpoint, description: CustomLLMConnectionGuidance.endpointHelp, controlWidth: meetingControlWidth) {
            PastableTextField(
                text: appState.config.customLLMURL,
                placeholder: appState.config.customLLMFormat == CustomLLMFormat.anthropic.rawValue
                    ? SettingsCopy.Fields.anthropicEndpoint
                    : SettingsCopy.Fields.localEndpoint,
                commitsOnEndEditing: true,
                onChange: { val in controller.updateConfig { $0.customLLMURL = val } },
                drawsBezel: false
            )
            .settingsFieldChrome()
        }
        settingsDetails(SettingsCopy.Meetings.httpsSetup) {
            SettingsNote(SettingsCopy.Meetings.httpsSetupNote)
        }
        SettingsDivider()
        settingsRow(SettingsCopy.Fields.apiKey, controlWidth: meetingControlWidth) {
            PastableSecureField(
                text: appState.config.customLLMAPIKey,
                placeholder: appState.config.customLLMFormat == CustomLLMFormat.anthropic.rawValue
                    ? SettingsCopy.Fields.requiredForAnthropic
                    : SettingsCopy.Fields.optionalForLocalServers,
                commitsOnEndEditing: true,
                onChange: { val in controller.updateConfig { $0.customLLMAPIKey = val } },
                drawsBezel: false
            )
            .settingsFieldChrome()
        }
        SettingsDivider()
        settingsRow(
            SettingsCopy.Meetings.apiKeyCommand,
            description: SettingsCopy.Meetings.apiKeyCommandDetail,
            controlWidth: meetingControlWidth
        ) {
            PastableTextField(
                text: appState.config.customLLMAPIKeyCommand,
                placeholder: SettingsCopy.Fields.apiKeyCommandExample,
                commitsOnEndEditing: true,
                onChange: { val in controller.updateConfig { $0.customLLMAPIKeyCommand = val } },
                drawsBezel: false
            )
            .settingsFieldChrome()
        }
        settingsDetails(SettingsCopy.Meetings.apiKeyCommandSetup) {
            SettingsNote(SettingsCopy.Meetings.apiKeyCommandSetupNote)
        }
        SettingsDivider()
        settingsRow(
            SettingsCopy.Meetings.headers,
            description: SettingsCopy.Meetings.headersDetail,
            controlWidth: meetingControlWidth
        ) {
            VStack(alignment: .trailing, spacing: TranscriberTheme.spacing8) {
                ForEach(appState.config.customLLMHeaders) { header in
                    HStack(spacing: TranscriberTheme.spacing6) {
                        PastableTextField(
                            text: header.name,
                            placeholder: SettingsCopy.Fields.headerName,
                            commitsOnEndEditing: true,
                            onChange: { updateCustomLLMHeader(id: header.id, name: $0) },
                            drawsBezel: false
                        )
                        .settingsFieldChrome()
                        .frame(maxWidth: .infinity)
                        PastableTextField(
                            text: header.value,
                            placeholder: SettingsCopy.Fields.headerValue,
                            commitsOnEndEditing: true,
                            onChange: { updateCustomLLMHeader(id: header.id, value: $0) },
                            drawsBezel: false
                        )
                        .settingsFieldChrome()
                        .frame(maxWidth: .infinity)
                        Button {
                            removeCustomLLMHeader(id: header.id)
                        } label: {
                            TranscriberIcon(.trash, size: TranscriberTheme.glyphSmall)
                                .foregroundStyle(TranscriberTheme.textSecondary)
                        }
                        .buttonStyle(.transcriberIcon(size: .regular, tone: .quiet))
                        .accessibilityLabel(SettingsCopy.Meetings.removeHeader)
                        .help(SettingsCopy.Meetings.removeHeader)
                    }
                }
                formButton(SettingsCopy.Meetings.addHeader) {
                    controller.updateConfig {
                        $0.customLLMHeaders.append(CustomLLMRequestHeader())
                    }
                }
                .help(SettingsCopy.Meetings.addHeaderHelp)
                .disabled(appState.config.customLLMHeaders.count >= CustomLLMRequestHeaders.maximumCount)
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(.vertical, SettingsViewMetrics.headerListVerticalInset)
        }
        if let message = customLLMHeadersValidationMessage {
            SettingsNote(message, tone: .error)
                .padding(.bottom, TranscriberTheme.spacing4)
        }
        SettingsDivider()
        settingsRow(SettingsCopy.Fields.model, controlWidth: meetingControlWidth) {
            settingsModelTextField(
                currentModel: model,
                placeholder: appState.config.customLLMFormat == CustomLLMFormat.anthropic.rawValue
                    ? SettingsCopy.Fields.anthropicModelExample
                    : SettingsCopy.Fields.customModelExample
            ) { val in onModelChange(val) }
        }
    }

    private var customLLMHeadersValidationMessage: String? {
        do {
            _ = try CustomLLMRequestHeaders.validated(appState.config.customLLMHeaders)
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    private func updateCustomLLMHeader(id: String, name: String? = nil, value: String? = nil) {
        controller.updateConfig { config in
            guard let index = config.customLLMHeaders.firstIndex(where: { $0.id == id }) else { return }
            if let name { config.customLLMHeaders[index].name = name }
            if let value { config.customLLMHeaders[index].value = value }
        }
    }

    private func removeCustomLLMHeader(id: String) {
        controller.updateConfig {
            $0.customLLMHeaders.removeAll { $0.id == id }
        }
    }

    private var dictationSettingsPane: some View {
        VStack(alignment: .leading, spacing: 0) {
            dictationModelSettingsSection
            MistralConnectionSettings(controller: controller, appState: appState)

            settingsSection(SettingsCopy.Dictation.whileYouSpeak, menuIDs: ["dictation_microphone"]) {
                settingsRow(
                    SettingsCopy.Fields.microphone,
                    description: SettingsCopy.Dictation.automaticMicrophoneDetail
                ) {
                    settingsControl("dictation_microphone")
                    .frame(height: TranscriberTheme.controlHeight)
                }
                if appState.dictationProvider == .local,
                   displayedDictationBackend?.supportsBufferedLiveTranscription == true {
                    SettingsDivider()
                    settingsCompactRow(
                        SettingsCopy.Dictation.watchTextAppear,
                        description: SettingsCopy.Dictation.watchTextAppearDetail,
                        availability: settingAvailability("buffered_live_dictation"),
                        newFeature: .liveDictation
                    ) {
                        settingsControl("buffered_live_dictation", showsUnavailableReason: false)
                    }
                    .id(FeatureTourTarget.liveDictation.rawValue)
                    .featureTourTarget(.liveDictation)
                }
                SettingsDivider()
                settingsCompactRow(SettingsCopy.Dictation.pauseMedia) {
                    settingsControl("pause_media")
                }
                SettingsDivider()
                settingsCompactRow(SettingsCopy.Dictation.muteSystemAudio) {
                    settingsControl("mute_audio")
                }
                SettingsDivider()
                screenContextRow(SettingsCopy.Meetings.contextRowTitle)
                SettingsDivider()
                dictationOCRContextRow
            }

            whenYouStopSettingsSection
        }
    }

    /// Cotypist (experimental, dev builds): on means its input source is active. Turning it on
    /// selects it, or opens Keyboard settings with a guide until the user has added it.
    private var cotypistSettingsSection: some View {
        settingsSection(SettingsCopy.Experimental.cotypist, newFeature: .cotypist, menuIDs: ["cotypist_length", "cotypist_frequency", "cotypist_word_pause"]) {
            settingsCompactRow(SettingsCopy.Experimental.typeaheadSuggestions, description: cotypistStatus) {
                settingsControl("cotypist_enabled")
            }
            if cotypist.state == .addingInputSource {
                formButton(SettingsCopy.Experimental.showSetupGuide) {
                    cotypist.showGuide()
                }
                .padding(.bottom, TranscriberTheme.spacing12)
            }
            if cotypist.modelState != .ready {
                cotypistModelRow
                    .padding(.bottom, TranscriberTheme.spacing12)
            }
            if cotypist.state == .on {
                cotypistKeyHints
                    .padding(.bottom, TranscriberTheme.spacing12)
            }
            cotypistOptions
                .padding(.leading, TranscriberTheme.spacing24)
                .disabled(cotypist.state != .on)
        }
        .id(FeatureTourTarget.cotypistSettings.rawValue)
        .featureTourTarget(.cotypistSettings)
    }

    /// Shown only while Cotypist is on: off, none of them do anything.
    @ViewBuilder
    private var cotypistOptions: some View {
        SettingsDivider()
        cotypistModelLine
        SettingsDivider()
        settingsRow(SettingsCopy.Experimental.suggestionLength) {
            settingsControl("cotypist_length")
        }
        SettingsDivider()
        settingsRow(SettingsCopy.Experimental.howOftenToSuggest, description: SettingsCopy.Experimental.howOftenToSuggestDetail) {
            settingsControl("cotypist_frequency")
        }
        SettingsDivider()
        settingsCompactRow(SettingsCopy.Experimental.finishHalfTypedWords, description: appState.config.cotypistCompleteWords
            ? SettingsCopy.Experimental.finishHalfTypedWordsOnDetail
            : SettingsCopy.Experimental.finishHalfTypedWordsOffDetail) {
            settingsControl("cotypist_complete_words")
        }
        cotypistSubRow(SettingsCopy.Experimental.pauseBeforeCompleting) {
            settingsControl("cotypist_word_pause")
        }
        .disabled(!appState.config.cotypistCompleteWords)
        SettingsDivider()
        settingsCompactRow(SettingsCopy.Experimental.useOnScreenText, description: SettingsCopy.Experimental.useOnScreenTextDetail) {
            settingsControl("cotypist_screen_context")
        }
        SettingsDivider()
        cotypistQuietApps
            .padding(.top, TranscriberTheme.spacing4)
    }

    private var cotypistStatus: String {
        switch cotypist.state {
        case .on:
            SettingsCopy.Experimental.cotypistStatusOn
        case .addingInputSource:
            cotypist.suggestsRelogin
                ? "\(CotypistSetup.displayName) isn't listed yet. Log out and back in, then turn this on again."
                : "Add \(CotypistSetup.displayName) in Keyboard settings. It turns on as soon as it's added."
        case .off:
            SettingsCopy.Experimental.cotypistStatusOff
        }
    }

    /// The selected typeahead model, until it's on this Mac: its size, download progress, or what
    /// went wrong. Models › Cotypist has the full choice.
    private var cotypistModelRow: some View {
        let model = appState.config.cotypistModel
        return HStack(spacing: TranscriberTheme.spacing12) {
            TranscriberIcon(.cpu, size: TranscriberTheme.glyphMedium)
                .foregroundStyle(TranscriberTheme.accentText)
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                Text("Typeahead model: \(model.label)")
                    .font(TranscriberTheme.calloutMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                switch cotypist.modelState {
                case .downloading(let fraction):
                    TranscriberProgressBar(fraction: fraction, label: SettingsCopy.Common.download)
                    SettingsNote("Downloading… \(Int(fraction * 100))% of \(model.sizeLabel)")
                case .failed(let message):
                    SettingsNote("Download failed: \(message)", tone: .error)
                case .unavailable:
                    SettingsNote(SettingsCopy.Experimental.comingSoonChooseModel)
                default:
                    SettingsNote("\(model.sizeLabel). Runs on this Mac. Downloads when you turn Cotypist on.")
                }
            }
            Spacer(minLength: 0)
            switch cotypist.modelState {
            case .missing, .failed:
                formButton(SettingsCopy.Common.download) { cotypist.downloadModelIfNeeded() }
            default:
                formButton(SettingsCopy.Experimental.modelsButton) { controller.showModels(category: .cotypist) }
            }
        }
        .padding(TranscriberTheme.spacing12)
        .background(TranscriberTheme.surfacePrimary.opacity(TranscriberTheme.opacityMedium))
        .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
    }

    /// The model in use, with a way to change it, once Cotypist is set up.
    private var cotypistModelLine: some View {
        settingsCompactRow(SettingsCopy.Fields.model) {
            HStack(spacing: TranscriberTheme.spacing8) {
                Text(appState.config.cotypistModel.label)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                formButton(SettingsCopy.Experimental.change) { controller.showModels(category: .cotypist) }
            }
        }
    }

    /// The keys, shown once Cotypist is on.
    private var cotypistKeyHints: some View {
        HStack(spacing: TranscriberTheme.spacing16) {
            cotypistKeyHint(["Tab"], SettingsCopy.Experimental.accept)
            cotypistKeyHint(["⌥", "→"], SettingsCopy.Experimental.acceptOneWord)
            Text(SettingsCopy.Experimental.keepTypingToIgnore)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textSecondary)
            Spacer(minLength: 0)
        }
    }

    private func cotypistKeyHint(_ keys: [String], _ action: String) -> some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            HStack(spacing: SettingsViewMetrics.keycapGroupSpacing) {
                ForEach(keys, id: \.self) { key in
                    Text(key)
                        .font(TranscriberTheme.metadata())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .padding(.horizontal, TranscriberTheme.spacing6)
                        .frame(minWidth: SettingsViewMetrics.keycapSide, minHeight: SettingsViewMetrics.keycapSide)
                        .background(TranscriberTheme.surfacePrimary)
                        .clipShape(RoundedRectangle(cornerRadius: SettingsViewMetrics.keycapCorner))
                        .overlay(RoundedRectangle(cornerRadius: SettingsViewMetrics.keycapCorner).strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline))
                }
            }
            Text(action)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textSecondary)
        }
        .accessibilityElement(children: .combine)
    }

    /// A setting that refines the row above it: indented, without its own divider.
    private func cotypistSubRow(_ label: String, @ViewBuilder control: () -> some View) -> some View {
        settingsRow(label, control: control)
            .padding(.leading, TranscriberTheme.spacing16)
            .padding(.bottom, TranscriberTheme.spacing4)
    }

    // MARK: - 1. COTYPIST QUIET APPS

    private var cotypistQuietApps: some View {
        let quiet = appState.config.cotypistDisabledApps
        let recommended = CotypistQuietApps.recommended(excluding: quiet)
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            settingsCompactRow(SettingsCopy.Experimental.quietInTheseApps, description: SettingsCopy.Experimental.quietInTheseAppsDetail) {
                cotypistAddAppMenu(excluding: quiet)
            }
            if quiet.isEmpty {
                cotypistQuietAppsEmptyState
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: SettingsViewMetrics.quietAppColumn), spacing: TranscriberTheme.spacing8)],
                          alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    ForEach(quiet, id: \.self) { bundleID in
                        cotypistQuietAppChip(bundleID)
                    }
                }
            }
            if !recommended.isEmpty {
                HStack(spacing: TranscriberTheme.spacing8) {
                    Text(SettingsCopy.Experimental.suggested)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                    ForEach(recommended, id: \.self) { bundleID in
                        cotypistRecommendedAppButton(bundleID)
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(.bottom, TranscriberTheme.spacing4)
    }

    private var cotypistQuietAppsEmptyState: some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            TranscriberIcon(.checkCircle, size: TranscriberTheme.glyphLarge, weight: .state)
                .foregroundStyle(TranscriberTheme.accentText)
            VStack(alignment: .leading, spacing: SettingsViewMetrics.emptyStateTextSpacing) {
                Text(SettingsCopy.Experimental.onInEveryApp)
                    .font(TranscriberTheme.calloutMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                SettingsNote(SettingsCopy.Experimental.onInEveryAppDetail)
            }
            Spacer(minLength: 0)
        }
        .padding(TranscriberTheme.spacing12)
        .background(TranscriberTheme.surfacePrimary.opacity(TranscriberTheme.opacityMedium))
        .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        .overlay(
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                // The dash pattern belongs to the unscaled hairline stroke, so it stays fixed too.
                .strokeBorder(TranscriberTheme.surfaceBorder, style: StrokeStyle(lineWidth: TranscriberTheme.hairline, dash: [4, 3]))
        )
    }

    private func cotypistQuietAppChip(_ bundleID: String) -> some View {
        let name = CotypistQuietApps.name(of: bundleID)
        return HStack(spacing: TranscriberTheme.spacing8) {
            cotypistAppIcon(bundleID, size: TranscriberTheme.glyphLarge)
            Text(name)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .lineLimit(1)
            Spacer(minLength: TranscriberTheme.spacing4)
            Button {
                controller.setSettingFromUI(CotypistQuietApps.settingID(bundleID), value: "off")
            } label: {
                TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                    .frame(width: TranscriberTheme.controlHeight, height: TranscriberTheme.controlHeight)
            }
            .buttonStyle(.transcriber(.secondary, shape: .circle))
            .help("Turn Cotypist back on in \(name)")
            .accessibilityLabel("Remove \(name)")
        }
        .padding(.leading, SettingsViewMetrics.quietAppChipLeadingInset)
        .padding(.trailing, TranscriberTheme.spacing8)
        .frame(height: TranscriberTheme.largeControlHeight)
        .background(TranscriberTheme.surfacePrimary)
        .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        .overlay(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall).strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline))
    }

    private func cotypistRecommendedAppButton(_ bundleID: String) -> some View {
        let name = CotypistQuietApps.name(of: bundleID)
        return Button {
            controller.setSettingFromUI(CotypistQuietApps.settingID(bundleID), value: "on")
        } label: {
            HStack(spacing: SettingsViewMetrics.recommendedAppButtonSpacing) {
                cotypistAppIcon(bundleID, size: TranscriberTheme.glyphSmall)
                Text(name).lineLimit(1)
                TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
            }
            .font(TranscriberTheme.captionMedium())
            .padding(.horizontal, TranscriberTheme.spacing8)
            .frame(minHeight: TranscriberTheme.controlHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.secondary))
        .help("Keep Cotypist quiet in \(name)")
    }

    /// Open apps first, A to Z, then any app from the Applications folder. A List with field,
    /// because the running apps can be many.
    private func cotypistAddAppMenu(excluding quiet: [String]) -> some View {
        let running = CotypistQuietApps.running(excluding: quiet)
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        var sections: [TranscriberActionSection] = []
        if !running.isEmpty {
            sections.append(TranscriberActionSection(id: "cotypist-open-apps", title: SettingsCopy.Experimental.openApps,
                                                actions: running.map { app in
                TranscriberAction(id: "cotypist-add-" + app.bundleID, title: app.name, symbol: "app-window") {
                    controller.setSettingFromUI(CotypistQuietApps.settingID(app.bundleID), value: "on")
                }
            }))
        }
        sections.append(TranscriberActionSection(id: "cotypist-choose-app", actions: [
            TranscriberAction(id: "cotypist-choose-app-row", title: SettingsCopy.Experimental.chooseFromApplications, symbol: "folder") {
                chooseCotypistQuietApp(excluding: quiet)
            },
        ]))
        return TranscriberMenuTrigger(itemID: "cotypist.add-app", title: SettingsCopy.Dictation.addAppTitle, sections: sections,
                                 keepsSectionTitles: true, placeholder: SettingsCopy.Fields.searchApps, variant: .listWithField,
                                 kind: .secondary) {
            HStack(spacing: TranscriberTheme.spacing6) {
                TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
                Text(SettingsCopy.Dictation.addAppTitle)
            }
            .font(TranscriberTheme.captionMedium())
            .padding(.horizontal, SettingsViewMetrics.addAppTriggerHorizontalInset)
            .frame(minHeight: TranscriberTheme.controlHeight)
        }
        .fixedSize()
    }

    private func chooseCotypistQuietApp(excluding quiet: [String]) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.applicationBundle]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowsMultipleSelection = true
        panel.prompt = SettingsCopy.Panels.addPrompt
        panel.message = SettingsCopy.Panels.cotypistChooseAppMessage
        panel.begin { response in
            guard response == .OK else { return }
            let chosen = panel.urls.compactMap { Bundle(url: $0)?.bundleIdentifier }.filter { !quiet.contains($0) }
            CotypistQuietApps.chosen.append(contentsOf: chosen)
            for bundleID in chosen { controller.setSettingFromUI(CotypistQuietApps.settingID(bundleID), value: "on") }
        }
    }

    @ViewBuilder
    private func cotypistAppIcon(_ bundleID: String, size: CGFloat) -> some View {
        if let icon = CotypistQuietApps.icon(of: bundleID) {
            Image(nsImage: icon).resizable().scaledToFit().frame(width: size, height: size)
        } else {
            TranscriberIcon(.selection, size: size)
                .foregroundStyle(TranscriberTheme.textTertiary)
        }
    }


    private var experimentalSettingsPane: some View {
        VStack(alignment: .leading, spacing: 0) {
            computerUseSettingsPane
            quilSettingsSection
            if appState.settingsModelAvailability.cotypistAvailable {
                cotypistSettingsSection
            }
        }
    }

    private var computerUseSettingsPane: some View {
        VStack(alignment: .leading, spacing: 0) {
            settingsSection(SettingsCopy.Experimental.computerUse, menuIDs: ["cua_backend", "cua_model", "cua_thinking"]) {
                settingsCompactRow(SettingsCopy.Experimental.enablePlanner) {
                    settingsControl("cua_planner")
                }
                SettingsDivider()
                let plannerModel = ComputerUsePlannerClient.plannerModel(for: appState.config)
                let isLocalPlanner = ComputerUseLocalPlanner.isLocal(plannerModel)
                // One reason per row stands in the label column, so the readiness words
                // leave while the availability reason is there.
                let plannerProviderAvailability = settingAvailability("cua_backend")
                settingsRow(SettingsCopy.Experimental.plannerProvider,
                            description: plannerProviderAvailability == nil
                                ? SettingsCopy.Experimental.plannerReadiness(
                                    isLocal: isLocalPlanner,
                                    localModelReady: appState.settingsModelAvailability.localPlannerIDs.contains(plannerModel),
                                    isSignedIn: appState.isChatGPTAuthenticated)
                                : nil,
                            availability: plannerProviderAvailability,
                            controlWidth: meetingControlWidth, isIndented: true, dependsOn: SettingsCopy.Experimental.enablePlanner) {
                    settingsControl("cua_backend", showsUnavailableReason: false)
                }
                .disabled(!appState.config.enableComputerUsePlanner)
                SettingsDivider()
                if !isLocalPlanner {
                    settingsRow(SettingsCopy.Fields.account, controlWidth: meetingControlWidth, isIndented: true, dependsOn: SettingsCopy.Experimental.enablePlanner) {
                        chatGPTAccountControl(selectMeetingSummaryBackend: false)
                    }
                    .disabled(!appState.config.enableComputerUsePlanner)
                    SettingsDivider()
                }
                let plannerModelAvailability = settingAvailability("cua_model")
                settingsRow(
                    SettingsCopy.Experimental.plannerModel,
                    description: plannerModelAvailability == nil
                        ? (isLocalPlanner
                            ? SettingsCopy.Experimental.plannerLocalDetail
                            : (!appState.settingsModelAvailability.localPlannerIDs.isEmpty
                                ? nil
                                : SettingsCopy.Experimental.plannerDownloadGemmaDetail))
                        : nil,
                    availability: plannerModelAvailability,
                    controlWidth: meetingControlWidth, isIndented: true, dependsOn: SettingsCopy.Experimental.enablePlanner
                ) {
                    // The stored model stays listed when it is not downloaded, so the menu names
                    // it. The identifier is left to the hover help and VoiceOver.
                    settingsControl("cua_model", showsUnavailableReason: false,
                        allowedChoiceIDs: (isLocalPlanner
                            ? appState.settingsModelAvailability.localPlannerIDs
                            : Set(SummaryModelPreset.computerUsePlannerModels.map(\.id)))
                            .union([plannerModel]))
                        .help(plannerModel)
                }
                .disabled(!appState.config.enableComputerUsePlanner)
                if !isLocalPlanner, !ReasoningEffortPolicy.selectableEfforts(for: plannerModel).isEmpty {
                    SettingsDivider()
                    settingsRow(SettingsCopy.Fields.thinking, controlWidth: meetingControlWidth, isIndented: true, dependsOn: SettingsCopy.Experimental.enablePlanner) {
                        settingsControl("cua_thinking")
                    }
                    .disabled(!appState.config.enableComputerUsePlanner)
                }
                SettingsDivider()
                settingsRow(
                    SettingsCopy.Experimental.executionTimeout,
                    description: SettingsCopy.Experimental.executionTimeoutDetail,
                    controlWidth: meetingControlWidth, isIndented: true, dependsOn: SettingsCopy.Experimental.enablePlanner
                ) {
                    integerInput(
                        label: SettingsCopy.Experimental.executionTimeoutLabel,
                        value: Binding(
                            get: { max(appState.config.computerUseTimeoutSeconds, 1) },
                            set: { newValue in
                                controller.updateConfig { $0.computerUseTimeoutSeconds = max(newValue, 1) }
                            }
                        ),
                        range: 1...600,
                        step: 15,
                        unit: { $0 == 1 ? SettingsCopy.Common.second : SettingsCopy.Common.seconds }
                    )
                }
                .disabled(!appState.config.enableComputerUsePlanner)
            }
        }
    }

    /// The line under the clean up row with the last run. It stands only after a run happened,
    /// so a fresh install shows no line about a deletion that never ran.
    private var meetingAudioCleanupLastRunText: String? {
        let config = appState.config
        guard let lastRunAt = config.meetingAudioCleanupLastRunAt else { return nil }
        var text = "Last clean up \(TranscriberDateFormatting.listDateTime(lastRunAt)): \(config.meetingAudioCleanupLastRunRemovedCount) recording\(config.meetingAudioCleanupLastRunRemovedCount == 1 ? "" : "s") deleted, \(LocalStorageUsageView.sizeText(config.meetingAudioCleanupLastRunRemovedBytes)) freed."
        if config.meetingAudioCleanupLastRunFailedCount > 0 {
            text += " \(config.meetingAudioCleanupLastRunFailedCount) could not be deleted and will be tried again."
        }
        return text
    }

    /// Turning the clean up on or shortening its time asks first, with the counts in the
    /// dialog. Off and a longer time store directly and can only ever keep more audio.
    private func selectMeetingAudioCleanupRetention(_ retention: MeetingAudioCleanupRetention) {
        guard retention.needsConfirmation(from: appState.config.meetingAudioCleanupRetention) else {
            controller.setMeetingAudioCleanupRetention(retention)
            return
        }
        cleanupPendingRetention = retention
        cleanupIncludeUnmarked = false
        cleanupPreview = MeetingAudioCleanupPreview()
        refreshMeetingAudioCleanupPreview()
    }

    private func refreshMeetingAudioCleanupPreview() {
        guard let retention = cleanupPendingRetention else { return }
        let token = cleanupPreviewGeneration.begin()
        let includeUnmarked = cleanupIncludeUnmarked
        Task {
            // The count lands only while the tick it was counted for still stands.
            await CurrentStepGate.run(
                stillCurrent: {
                    cleanupPreviewGeneration.contains(token)
                        && cleanupPendingRetention == retention
                        && cleanupIncludeUnmarked == includeUnmarked
                },
                step: {
                    await controller.meetingAudioCleanupPreview(
                        retention: retention, includeUnmarked: includeUnmarked)
                },
                onResult: { cleanupPreview = $0 })
        }
    }

    /// What the recording itself does, in the order a meeting meets it: stopping, keeping the
    /// audio, and whether a calendar meeting records on its own.
    private var recordingSettingsSection: some View {
        settingsSection(SettingsCopy.Meetings.recording, menuIDs: ["recording_policy", "recording_format", "meeting_capture_mode",
                                               "call_end_countdown_seconds", "call_end_grace_seconds",
                                               "call_end_merge_floor_seconds", "call_end_split_threshold_seconds",
                                               "call_end_silence_threshold_seconds"]) {
            settingsCompactRow(SettingsCopy.Meetings.stopRecordingAutomatically, description: SettingsCopy.Row.stopRecordingWhenMeetingEnds) {
                settingsControl("meeting_auto_stop")
            }
            Group {
                SettingsDivider()
                settingsRow(SettingsCopy.Meetings.countdownBeforeStopping, description: SettingsCopy.Row.callEndCountdown,
                            isIndented: true, dependsOn: SettingsCopy.Meetings.stopRecordingAutomatically) {
                    settingsControl("call_end_countdown_seconds")
                }
                SettingsDivider()
                settingsRow(SettingsCopy.Meetings.silenceSafetyNetTitle, description: SettingsCopy.Row.silenceSafetyNet,
                            isIndented: true, dependsOn: SettingsCopy.Meetings.stopRecordingAutomatically) {
                    settingsControl("call_end_silence_threshold_seconds")
                }
                SettingsDivider()
                settingsDetails(SettingsCopy.Meetings.advancedCallEndTiming, isIndented: true, showsAsRow: true) {
                    VStack(alignment: .leading, spacing: 0) {
                        settingsRow(SettingsCopy.Meetings.waitBeforeStopping, description: SettingsCopy.Row.callEndGrace) {
                            settingsControl("call_end_grace_seconds")
                        }
                        SettingsDivider()
                        settingsRow(SettingsCopy.Meetings.mergeShortGaps, description: SettingsCopy.Row.callEndMergeFloor) {
                            settingsControl("call_end_merge_floor_seconds")
                        }
                        SettingsDivider()
                        settingsRow(SettingsCopy.Meetings.startNewMeetingAfterGap, description: SettingsCopy.Row.callEndSplitThreshold) {
                            settingsControl("call_end_split_threshold_seconds")
                        }
                    }
                }
            }
            .disabled(!appState.config.meetingAutoStopEnabled)
            SettingsDivider()
            settingsRow(SettingsCopy.Meetings.keepMeetingAudio, description: SettingsCopy.Meetings.keepMeetingAudioDetail) {
                settingsControl("recording_policy")
            }
            SettingsDivider()
            settingsRow(
                SettingsCopy.Meetings.deleteAudioAfter,
                description: SettingsCopy.Meetings.deleteAudioAfterDetail,
                isIndented: true, dependsOn: SettingsCopy.Meetings.keepMeetingAudio
            ) {
                // No settings definition stands behind this menu, so no voice command, command
                // line path or synced value can store a confirmed time. Only the dialog can.
                TranscriberPopUpButton(
                    itemID: "meeting_audio_cleanup.retention", label: SettingsCopy.Meetings.deleteAudioAfter,
                    choices: MeetingAudioCleanupRetention.allCases.map {
                        TranscriberAction(id: $0.rawValue, title: $0.label, symbol: "")
                    },
                    selectedIndex: MeetingAudioCleanupRetention.allCases.firstIndex(of: appState.config.meetingAudioCleanupRetention) ?? 0
                ) { index in
                    selectMeetingAudioCleanupRetention(MeetingAudioCleanupRetention.allCases[index])
                }
                .sheet(isPresented: Binding(
                    get: { cleanupPendingRetention != nil },
                    set: { if !$0 { cleanupPendingRetention = nil } }
                )) {
                    if let pending = cleanupPendingRetention {
                        MeetingAudioCleanupConfirmationView(
                            retention: pending, preview: cleanupPreview,
                            includeUnmarked: $cleanupIncludeUnmarked,
                            onCancel: { cleanupPendingRetention = nil },
                            onConfirm: {
                                let retention = pending
                                let includeUnmarked = cleanupIncludeUnmarked
                                cleanupPendingRetention = nil
                                Task { await controller.confirmMeetingAudioCleanup(retention: retention, includeUnmarked: includeUnmarked) }
                            })
                        .onChange(of: cleanupIncludeUnmarked) { _, _ in refreshMeetingAudioCleanupPreview() }
                    }
                }
            }
            if let lastRunText = meetingAudioCleanupLastRunText {
                SettingsNote(lastRunText)
                    .padding(.horizontal, rem(SettingsFormMetrics.formRowInset))
            }
            Group {
                SettingsDivider()
                settingsRow(
                    SettingsCopy.Meetings.recordingFormat,
                    description: SettingsCopy.Meetings.recordingFormatDetail,
                    isIndented: true, dependsOn: SettingsCopy.Meetings.keepMeetingAudio
                ) {
                    settingsControl("recording_format")
                }
                SettingsDivider()
                settingsCompactRow(
                    SettingsCopy.Meetings.retranscribeAfterEachMeeting,
                    description: SettingsCopy.Meetings.retranscribeDetail,
                    isIndented: true, dependsOn: SettingsCopy.Meetings.keepMeetingAudio
                ) {
                    settingsControl("auto_full_pass")
                }
            }
            .disabled(appState.config.meetingRecordingSavePolicy == .never)
            SettingsDivider()
            settingsCompactRow(SettingsCopy.Meetings.autoRecordCalendarMeetings) {
                settingsControl("auto_record_meetings")
            }
            SettingsDivider()
            settingsRow(SettingsCopy.Meetings.captureMode, description: appState.config.meetingCaptureModeDefault.detail) {
                settingsControl("meeting_capture_mode")
            }
        }
    }

    private var beforeMeetingSettingsSection: some View {
        settingsSection(SettingsCopy.Meetings.beforeAMeeting, menuIDs: ["meeting_now_lead_time"]) {
            settingsCompactRow(SettingsCopy.Meetings.showFullScreenNotice, description: SettingsCopy.Meetings.showFullScreenNoticeDetail) {
                settingsControl("meeting_now_overlay")
            }
            SettingsDivider()
            settingsRow(SettingsCopy.Meetings.reminderTime, description: SettingsCopy.Meetings.reminderTimeDetail,
                        isIndented: true, dependsOn: SettingsCopy.Meetings.showFullScreenNotice) {
                settingsControl("meeting_now_lead_time")
            }
            .disabled(!appState.config.showMeetingNowOverlay)
        }
    }

    /// What the finished meeting gets: its final transcript, template, export and hook.
    private var afterMeetingSettingsSection: some View {
        settingsSection(SettingsCopy.Meetings.afterAMeeting, menuIDs: ["meeting_model", "meeting_template", "export_content",
                                                     "export_format"]) {
            finalTranscriptRows
            SettingsDivider()
            settingsCompactRow(
                SettingsCopy.Meetings.writeSummaryAutomatically,
                description: SettingsCopy.Meetings.writeSummaryAutomaticallyDetail
            ) {
                settingsControl("meeting_summary_automatic")
            }
            SettingsDivider()
            settingsRow(SettingsCopy.Meetings.defaultTemplate, controlWidth: meetingControlWidth,
                        isIndented: true, dependsOn: SettingsCopy.Meetings.writeSummaryAutomatically) {
                settingsControl("meeting_template")
            }
            .disabled(!appState.config.writeMeetingSummaryAutomatically)
            SettingsDivider()
            settingsRow(SettingsCopy.Meetings.templates, controlWidth: meetingControlWidth) {
                formButton(SettingsCopy.Meetings.manageTemplates) {
                    controller.showMeetingTemplatesManager()
                }
            }
            SettingsDivider()
            settingsRow(
                SettingsCopy.Meetings.summaryRetries,
                description: SettingsCopy.Meetings.summaryRetriesDetail,
                controlWidth: meetingControlWidth
            ) {
                integerInput(
                    label: SettingsCopy.Meetings.summaryRetries,
                    value: Binding(
                        get: {
                            MeetingSummaryRetryPolicy.clampedRetryCount(appState.config.meetingSummaryRetryCount)
                        },
                        set: { newValue in
                            controller.updateConfig {
                                $0.meetingSummaryRetryCount = MeetingSummaryRetryPolicy.clampedRetryCount(newValue)
                            }
                        }
                    ),
                    range: 0...MeetingSummaryRetryPolicy.maximumRetryCount,
                    unit: { $0 == 1 ? SettingsCopy.Common.retry : SettingsCopy.Common.retries }
                )
            }
            SettingsDivider()
            settingsCompactRow(SettingsCopy.Meetings.autoExportMeetings) {
                settingsControl("auto_export_meetings")
            }
            Group {
                SettingsDivider()
                settingsRow(SettingsCopy.Meetings.destinationFolder, isIndented: true, dependsOn: SettingsCopy.Meetings.autoExportMeetings) {
                    autoExportFolderPicker
                }
                SettingsDivider()
                settingsRow(SettingsCopy.Meetings.content, isIndented: true, dependsOn: SettingsCopy.Meetings.autoExportMeetings) {
                    settingsControl("export_content")
                }
                SettingsDivider()
                settingsRow(SettingsCopy.Meetings.fileFormat, isIndented: true, dependsOn: SettingsCopy.Meetings.autoExportMeetings) {
                    settingsControl("export_format")
                }
            }
            .disabled(!appState.config.autoExportMarkdownEnabled)
            SettingsDivider()
            settingsCompactRow(
                SettingsCopy.Meetings.enablePostMeetingHook,
                description: SettingsCopy.Meetings.enablePostMeetingHookDetail
            ) {
                settingsControl("meeting_hook")
            }
            settingsDetails(SettingsCopy.Meetings.hookDetails) {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    SettingsNote(SettingsCopy.Meetings.hookDetailsNote)
                    Text(verbatim: #"{"schemaVersion":1,"event":"meeting.completed","kind":"meeting","id":42,"completedAt":"2026-01-01T12:00:00Z"}"#)
                        .font(TranscriberTheme.font(size: SettingsViewMetrics.codeSampleSize, design: .monospaced))
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Group {
                SettingsDivider()
                settingsRow(SettingsCopy.Meetings.hookScript, controlWidth: meetingControlWidth, isIndented: true, dependsOn: SettingsCopy.Meetings.enablePostMeetingHook) {
                    meetingHookPathPicker
                }
                SettingsDivider()
                settingsRow(SettingsCopy.Meetings.timeout, controlWidth: meetingControlWidth, isIndented: true, dependsOn: SettingsCopy.Meetings.enablePostMeetingHook) {
                    meetingHookTimeoutControl
                }
            }
            .disabled(!appState.config.meetingHookEnabled)
        }
    }

    /// What happens while a meeting starts: a reminder, a detection, and the action a notice offers.
    private var notificationsSettingsPane: some View {
        VStack(alignment: .leading, spacing: 0) {
            settingsSection(SettingsCopy.Notifications.whenMeetingStarts, menuIDs: ["meeting_reminder_time", "meeting_join_action"]) {
                settingsCompactRow(SettingsCopy.Notifications.scheduledMeetings, description: SettingsCopy.Notifications.scheduledMeetingsDetail) {
                    settingsControl("meeting_reminders")
                }
                SettingsDivider()
                settingsRow(SettingsCopy.Notifications.reminderTiming, isIndented: true, dependsOn: SettingsCopy.Notifications.scheduledMeetings) {
                    settingsControl("meeting_reminder_time")
                }
                .disabled(!appState.config.showScheduledMeetingNotifications)
                SettingsDivider()
                settingsRow(SettingsCopy.Notifications.defaultAction, description: meetingJoinActionDescription) {
                    settingsControl("meeting_join_action")
                }
                SettingsDivider()
                settingsCompactRow(
                    SettingsCopy.Notifications.autoDetectedMeetings,
                    description: SettingsCopy.Notifications.autoDetectedMeetingsDetail
                ) {
                    settingsControl("meeting_detection")
                }
                SettingsDivider()
                SettingsCardBlock(inset: SettingsFormMetrics.cardBlockCompactInset, isIndented: true) {
                    mutedMeetingDetectionAppsControl
                }
                .disabled(!appState.config.showMeetingDetectionNotification)
            }
        }
        .onAppear { refreshMeetingCalendarSourcesIfNeeded() }
    }

    private var calendarSettingsPane: some View {
        VStack(alignment: .leading, spacing: 0) {
            settingsSection(SettingsCopy.Calendar.upcomingMeetings, menuIDs: ["upcoming_meetings"]) {
                HStack(spacing: TranscriberTheme.spacing8) {
                    Text(controller.calendarWriteTargets().isEmpty
                         ? CalendarAccountsPresentation.addEventNeedsEditing
                         : SettingsCopy.Calendar.chooseCalendarsDetail)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                    Spacer(minLength: TranscriberTheme.spacing8)
                    if !calendarForms.isOpen {
                        CalendarNewEventButton(
                            isWriteConsented: !controller.calendarWriteTargets().isEmpty,
                            day: { Date() },
                            targets: { controller.calendarWriteTargets() },
                            client: { controller.calendarRoutingEditingClient() },
                            onOpen: { model in
                                model.onChange = { controller.calendarEventChanged($0) }
                                calendarForms.open(model)
                            }
                        )
                    }
                }
                .frame(minHeight: CalendarCardMetrics.setupRowHeight)
                .padding(.horizontal, rem(SettingsFormMetrics.formRowInset))
                SettingsDivider()
                settingsCompactRow(SettingsCopy.Calendar.calendarReminderOnMeetings, description: SettingsCopy.Calendar.calendarReminderOnMeetingsDetail) {
                    settingsControl("calendar_access_row")
                }
                SettingsDivider()
                settingsRow(
                    SettingsCopy.Calendar.upcomingMeetings,
                    description: SettingsCopy.Calendar.upcomingMeetingsDetail,
                    controlWidth: meetingControlWidth
                ) {
                    settingsControl("upcoming_meetings")
                }
                SettingsDivider()
                settingsCompactRow(SettingsCopy.Calendar.onlyShowEventsWithLink) {
                    settingsControl("calendar_meeting_links_only")
                }
            }

            // The accounts and calendars stand under the heading, outside the group above, as
            // flat blocks on the same text line.
            VStack(alignment: .leading, spacing: 0) {
                SettingsSectionHeading(title: SettingsCopy.Calendar.yourCalendars)
                    .id(SettingsSearchIndex.anchor("Your calendars"))
                    .padding(.leading, rem(SettingsFormMetrics.formTextInset))
                    .padding(.top, rem(SettingsFormMetrics.headingTopSpacing))
                    .padding(.bottom, rem(SettingsFormMetrics.headingBottomSpacing))
                Group {
                    if calendarForms.isOpen {
                        CalendarEventFormCard(forms: calendarForms)
                    } else {
                        calendarSourcesControl
                    }
                }
                .padding(.top, TranscriberTheme.spacing16)
            }
        }
        .onAppear {
            refreshMeetingCalendarSourcesIfNeeded(); controller.refreshCalendarAccounts()
        }
    }

    private var meetingsSettingsPane: some View {
        VStack(alignment: .leading, spacing: 0) {
            recordingSettingsSection
            beforeMeetingSettingsSection
            duringMeetingSettingsSection
            afterMeetingSettingsSection

            meetingSummarySettingsSection
        }
        .onAppear {
            refreshMeetingCalendarSourcesIfNeeded(); controller.refreshCalendarAccounts()
            if let section = calendarRender?.jumpSection,
               let index = SettingsCopy.Meetings.jumpSections.firstIndex(of: section) {
                // The fixture reopens the panel on the section an earlier jump picked, as a person
                // does after scrolling back to the top. The panel hangs from the page header, so
                // the page keeps its top: a scroll anchor here would carry the open panel out of
                // the window.
                meetingsJumpIndex = index
                meetingsJumpCurrent = section
                isShowingMeetingsJump = true
            }
        }
    }

    /// The Jump to section trigger in the page bar, opening the shared action panel of section
    /// headings under it. Picking a section scrolls to its heading, and Escape closes the panel
    /// and restores the trigger.
    private var meetingsJumpControl: some View {
        let jumpButton = Button {
            meetingsJumpIndex = meetingsJumpCurrent.flatMap(SettingsCopy.Meetings.jumpSections.firstIndex(of:)) ?? 0
            isShowingMeetingsJump.toggle()
        } label: {
            // A choice of where to go, so it wears the header chip like every other one.
            Text(SettingsCopy.Meetings.jumpTitle)
                .font(TranscriberTheme.captionMedium())
                .transcriberPanelChip()
                .environment(\.transcriberTriggerIsOpen, isShowingMeetingsJump)
        }
        .transcriberTriggerPress()
        .fixedSize()
        .disabled(SettingsCopy.Meetings.jumpSections.isEmpty)
        .focused($meetingsJumpTriggerFocused)
        .help(SettingsCopy.Meetings.jumpHelp)
        .accessibilityIdentifier("settings.meetings.jump")
        return jumpButton
        .onAppear {
            guard let meetingsJumpRender else { return }
            meetingsJumpCurrent = meetingsJumpRender
            meetingsJumpIndex = SettingsCopy.Meetings.jumpSections.firstIndex(of: meetingsJumpRender) ?? 0
            isShowingMeetingsJump = true
        }
        // The open jump panel hangs over the cards below, so it draws above them.
        .overlay(alignment: .topTrailing) {
            if isShowingMeetingsJump {
                SettingsJumpPanelFit(surface: Metrics.jumpSurface) { maximumHeight in
                    TranscriberActionPanel(
                        sections: [SettingsCopy.Meetings.sectionActions(current: meetingsJumpCurrent)],
                        selectedID: meetingsJumpSelectedID,
                        query: .constant(""),
                        width: Metrics.jumpPanelWidth,
                        showsFilterField: false,
                        maximumHeight: maximumHeight,
                        onHover: { id in
                            if let index = SettingsCopy.Meetings.jumpSections.firstIndex(of: id) {
                                meetingsJumpIndex = index
                            }
                        },
                        onRun: { action in
                            runMeetingsJumpSection(action.id)
                        }
                    )
                }
                .onExitCommand { closeMeetingsJump(restoreFocus: true) }
                // Padding, not offset, so the room the fit measures ends at the panel top.
                .padding(.top, rem(Metrics.jumpPanelOffset))
            }
        }
        .onChange(of: keyOwner) { _, owner in
            // The page's Actions panel and its search never open over this panel.
            if owner != .section { isShowingMeetingsJump = false }
        }
        .onChange(of: appState.settingsSearchFocusRequest) { _, _ in
            // Find moves the keyboard to the search, so this panel stops taking the arrows.
            isShowingMeetingsJump = false
        }
        .transcriberKeyMonitor(isActive: isShowingMeetingsJump && keyOwner == .section) { command, _ in
            handleMeetingsJumpKey(command)
        }
    }

    /// The highlighted section of the open jump panel, or nil when the list is empty.
    private var meetingsJumpSelectedID: String? {
        guard SettingsCopy.Meetings.jumpSections.indices.contains(meetingsJumpIndex) else { return nil }
        return SettingsCopy.Meetings.jumpSections[meetingsJumpIndex]
    }

    /// Keys while the jump panel is open: the arrows move the highlight, Return runs the
    /// highlighted section and Escape closes the panel back to its trigger.
    private func handleMeetingsJumpKey(_ command: TranscriberListCommand) -> Bool {
        guard isShowingMeetingsJump else { return false }
        switch command {
        case .moveUp, .moveDown:
            meetingsJumpIndex = SettingsCopy.Meetings.jumpMoved(from: meetingsJumpIndex, by: command == .moveUp ? -1 : 1)
            return true
        case .activate:
            if let id = meetingsJumpSelectedID {
                runMeetingsJumpSection(id)
            }
            return true
        case .escape:
            closeMeetingsJump(restoreFocus: true)
            return true
        case .itemMenu, .shortcut:
            return false
        }
    }

    private func runMeetingsJumpSection(_ id: String) {
        isShowingMeetingsJump = false
        guard let index = SettingsCopy.Meetings.jumpSections.firstIndex(of: id) else { return }
        meetingsJumpIndex = index
        meetingsJumpCurrent = id
        appState.settingsSearchAnchor = SettingsCopy.Meetings.jumpAnchor(forSection: id)
    }

    private func closeMeetingsJump(restoreFocus: Bool) {
        isShowingMeetingsJump = false
        // Without Keyboard navigation a button takes no focus, and SwiftUI would select the first
        // text field of the page instead.
        if restoreFocus, NSApp.isFullKeyboardAccessEnabled {
            meetingsJumpTriggerFocused = true
        }
    }

    private var meetingJoinActionDescription: String {
        appState.config.meetingJoinDefaultAction == .recordOnly
            ? SettingsCopy.Notifications.joinActionDefault
            : SettingsCopy.Notifications.joinActionChooseTranscribeOnly
    }

    private var appearanceSettingsPane: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                settingsSection(SettingsCopy.Appearance.menuBarAndSounds) {
                    // No bounded width: the picker takes its twelve columns where they fit.
                    SettingsRow(label: SettingsCopy.Appearance.menuBarIcon, controlWidth: nil) {
                        menuBarIconPicker
                    }
                    SettingsDivider()
                    settingsCompactRow(SettingsCopy.Appearance.showHotkeyInMenuBar) {
                        settingsControl("show_hotkey_menu")
                    }
                    SettingsDivider()
                    settingsCompactRow(SettingsCopy.Appearance.playSoundEffects) {
                        settingsControl("sound")
                    }
                    SettingsDivider()
                    settingsCompactRow(SettingsCopy.Appearance.showNextMeetingInMenuBar) {
                        settingsControl("show_next_meeting")
                    }
                }

                settingsSection(SettingsCopy.Appearance.recordingIndicator, menuIDs: ["indicator_position"]) {
                    SettingsCardBlock {
                        RecordingIndicatorStylePicker(selection: appState.config.recordingIndicatorStyle,
                            accent: Color(nsColor: RecordingIndicatorPalette.accent), showsTitle: false) { style in
                            controller.setSettingFromUI("indicator_style", value: style.rawValue)
                        }
                        .id(FeatureTourTarget.recordingIndicatorStyle.rawValue)
                        if appState.config.recordingIndicatorStyle == .notch {
                            SettingsNote(SettingsCopy.Appearance.notchNote)
                                .padding(.top, TranscriberTheme.spacing8)
                        }
                    }
                    if appState.config.recordingIndicatorStyle == .notch {
                        SettingsDivider()
                        settingsRow(SettingsCopy.Appearance.notchStyle,
                                    description: SettingsCopy.Appearance.notchStyleDetail) {
                            settingsControl("notch_style")
                        }
                    }
                    if appState.config.recordingIndicatorStyle != .notch {
                        SettingsDivider()
                        settingsCompactRow(
                            SettingsCopy.Appearance.keepVisibleWhenIdle,
                            description: SettingsCopy.Appearance.keepVisibleWhenIdleDetail
                        ) {
                            settingsControl("show_floating_indicator")
                        }
                        SettingsDivider()
                        settingsRow(SettingsCopy.Appearance.position) {
                            settingsControl("indicator_position")
                        }
                        SettingsDivider()
                        settingsCompactRow(SettingsCopy.Appearance.showKeyboardShortcutOnHover,
                                           availability: settingAvailability("show_hotkey_hover")) {
                            settingsControl("show_hotkey_hover", showsUnavailableReason: false)
                        }
                    }
                }

                settingsSection(SettingsCopy.Appearance.themes) {
                    SettingsCardBlock { AppearanceThemesView() }
                }
            }
            .settingsFormColumn()

            if appState.config.maraudersMapUnlocked {
                settingsSection(SettingsCopy.Appearance.maraudersMap) {
                    settingsRow(SettingsCopy.Appearance.meetingCountdownAudio) {
                        maraudersMapControl
                    }
                    SettingsDivider()
                    settingsRow("") {
                        TranscriberTextButton(SettingsCopy.Appearance.mischiefManaged) {
                            SoundController.stopMaraudersMapClip()
                            isPreviewingClip = false
                            controller.resetMaraudersMap()
                        }
                    }
                }
                .settingsFormColumn()
            }
        }
    }

    /// The menu bar icon options in one line of twelve where the row has room, else two even
    /// rows of six, so no option stands alone on a ragged line. Every option keeps its own
    /// focus ring, help and accessible name.
    private var menuBarIconPicker: some View {
        ViewThatFits(in: .horizontal) {
            menuBarIconGrid(columns: SettingsCopy.Appearance.iconGridWideColumns)
            menuBarIconGrid(columns: SettingsCopy.Appearance.iconGridColumns)
        }
        .fixedSize(horizontal: true, vertical: false)
        .accessibilityIdentifier("settings.appearance.iconGrid")
    }

    private func menuBarIconGrid(columns: Int) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(TranscriberTheme.controlHeight), spacing: TranscriberTheme.spacing4),
                                 count: columns),
                  alignment: .leading, spacing: TranscriberTheme.spacing4) {
            ForEach(MenuBarIconRenderer.options, id: \.id) { option in
                let isSelected = appState.config.menuBarIcon == option.id
                Button {
                    controller.setSettingFromUI("menu_icon", value: option.id)
                } label: {
                    Group {
                        if option.id == "transcriber",
                           let img = MenuBarIconRenderer.make(choice: "transcriber") {
                            Image(nsImage: img)
                                .resizable()
                                .scaledToFit()
                                .frame(width: TranscriberTheme.glyphSmall, height: TranscriberTheme.glyphSmall)
                        } else {
                            TranscriberStoredIcon(symbol: option.id, size: TranscriberTheme.glyphSmall)
                        }
                    }
                    .foregroundStyle(isSelected ? TranscriberTheme.accentText : TranscriberTheme.textSecondary)
                    .frame(width: TranscriberTheme.controlHeight, height: TranscriberTheme.controlHeight)
                    .overlay(
                        RoundedRectangle(cornerRadius: SettingsViewMetrics.menuBarIconCorner)
                            .strokeBorder(
                                isSelected ? TranscriberTheme.accentText.opacity(TranscriberTheme.opacityStrong) : TranscriberTheme.surfaceBorder,
                                lineWidth: TranscriberTheme.hairline
                            )
                    )
                }
                .buttonStyle(.transcriber(isSelected ? .tinted : .quiet, shape: .rounded(SettingsViewMetrics.menuBarIconCorner)))
                .help(option.label)
                .accessibilityLabel(option.label)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }

    private func claudeCodeAccountControl() -> some View {
        VStack(alignment: .center, spacing: SettingsViewMetrics.accountControlSpacing) {
            switch claudeCodeAuthStatus {
            case .signedIn:
                Label { Text(SettingsCopy.Account.connectedToClaudeCode) } icon: { TranscriberIcon(.checkCircle, size: TranscriberTheme.glyphMedium, weight: .state) }
                    .foregroundStyle(TranscriberTheme.successText)
            case .unavailable:
                Label { Text(SettingsCopy.Account.claudeCodeUnavailable) } icon: { TranscriberIcon(.warningCircle, size: TranscriberTheme.glyphMedium) }
                    .foregroundStyle(TranscriberTheme.textSecondary)
            case .signedOut, .unknown:
                if isWaitingForClaudeCodeSignIn {
                    HStack(spacing: TranscriberTheme.spacing6) {
                        ProgressView().transcriberSpinner()
                        Text(SettingsCopy.Account.finishSignInInTerminal)
                    }
                    .foregroundStyle(TranscriberTheme.textSecondary)
                } else {
                    ClaudeCodeSignInButton(compact: true) { beginClaudeCodeSignIn() }
                }
                TranscriberTextButton(SettingsCopy.Account.checkAgain, color: TranscriberTheme.textPrimary) { Task { await refreshClaudeCodeAuthStatus() } }
            case nil:
                HStack(spacing: TranscriberTheme.spacing6) {
                    ProgressView().transcriberSpinner()
                    Text(SettingsCopy.Account.checkingClaudeCode)
                }
                .foregroundStyle(TranscriberTheme.textSecondary)
            }
            if let claudeCodeSignInError {
                SettingsNote(claudeCodeSignInError, tone: .error)
            }
        }
        .font(TranscriberTheme.caption())
        .frame(maxWidth: .infinity, alignment: .center)
        .task(id: appState.config.claudeCodeExecutablePath) {
            await refreshClaudeCodeAuthStatus()
        }
        .task(id: isWaitingForClaudeCodeSignIn) {
            guard isWaitingForClaudeCodeSignIn else { return }
            for _ in 0..<90 {
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                guard !Task.isCancelled else { return }
                await refreshClaudeCodeAuthStatus()
                if claudeCodeAuthStatus == .signedIn || claudeCodeAuthStatus == .unavailable {
                    isWaitingForClaudeCodeSignIn = false
                    return
                }
            }
            isWaitingForClaudeCodeSignIn = false
        }
    }

    private func claudeCodeModelControl() -> some View {
        settingsControl("summary_claude_code_model")
    }

    @MainActor
    private func refreshClaudeCodeAuthStatus() async {
        claudeCodeAuthStatus = await ClaudeCodeSummarizer.authenticationStatus(
            executablePath: appState.config.claudeCodeExecutablePath
        )
    }

    @MainActor
    private func beginClaudeCodeSignIn() {
        claudeCodeSignInError = nil
        do {
            try ClaudeCodeSignInLauncher.start(executablePath: appState.config.claudeCodeExecutablePath)
            isWaitingForClaudeCodeSignIn = true
        } catch {
            claudeCodeSignInError = error.localizedDescription
        }
    }

    @ViewBuilder
    private func chatGPTAccountControl(selectMeetingSummaryBackend: Bool = true) -> some View {
        if appState.isChatGPTAuthenticated {
            HStack(spacing: SettingsViewMetrics.signedInRowSpacing) {
                Label { Text(SettingsCopy.Account.signedIn) } icon: { TranscriberIcon(.checkCircle, size: TranscriberTheme.glyphMedium, weight: .state) }
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.successText)
                Spacer(minLength: TranscriberTheme.spacing8)
                TranscriberTextButton(SettingsCopy.Account.signOut) { controller.signOutChatGPT() }
                    .padding(.trailing, -TranscriberTheme.spacing8)
                    .help(SettingsCopy.Account.signOutOfChatGPT)
            }
            .frame(minHeight: TranscriberTheme.controlHeight)
        } else if isSigningInChatGPT {
            HStack(spacing: TranscriberTheme.spacing6) {
                ProgressView()
                    .transcriberSpinner()
                Text(SettingsCopy.Account.signingIn)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textSecondary)
            }
            // Occupies the sign-in button's frame so the row does not jump.
            .frame(maxWidth: .infinity)
            .frame(height: rem(TranscriberControlSize.regular.height))
        } else {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                Button {
                    isSigningInChatGPT = true
                    chatGPTSignInError = nil
                    Task {
                        let error = await controller.signInWithChatGPT(selectMeetingSummaryBackend: selectMeetingSummaryBackend)
                        isSigningInChatGPT = false
                        chatGPTSignInError = error
                    }
                } label: {
                    HStack(spacing: SettingsViewMetrics.signInButtonSpacing) {
                        OpenAILogoShape()
                            .fill(.foreground)
                            .frame(width: TranscriberTheme.glyphMicro, height: TranscriberTheme.glyphMicro)
                        Text(SettingsCopy.Account.signInWithChatGPT)
                            .font(TranscriberTheme.captionMedium())
                            .lineLimit(1)
                    }
                    .padding(.horizontal, SettingsViewMetrics.buttonHorizontalInset)
                }
                .buttonStyle(.transcriber(.primary, size: .regular))
                .fixedSize()

                if let chatGPTSignInError {
                    SettingsNote(chatGPTSignInError, tone: .error)
                }
            }
        }
    }

    private var maraudersMapControl: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            settingsControl("marauders_audio")
            formButton(SettingsCopy.Appearance.customClip) { pickCustomAudioFile() }
            Button {
                if isPreviewingClip {
                    SoundController.stopMaraudersMapClip()
                    isPreviewingClip = false
                } else {
                    SoundController.playMaraudersMapClip(
                        id: appState.config.maraudersMapAudioClip,
                        customPath: appState.config.maraudersMapCustomAudioPath
                    ) {
                        isPreviewingClip = false
                    }
                    isPreviewingClip = true
                }
            } label: {
                TranscriberIcon((isPreviewingClip) ? .stop : .play, size: TranscriberTheme.glyphSmall, weight: .state)
                    .foregroundColor(TranscriberTheme.textSecondary)
                    .frame(width: TranscriberTheme.controlHeight, height: TranscriberTheme.controlHeight)
            }
            .buttonStyle(.transcriber(.quiet))
            .help(isPreviewingClip ? SettingsCopy.Appearance.stopPreview : SettingsCopy.Appearance.previewSound)
            .accessibilityLabel(isPreviewingClip ? SettingsCopy.Appearance.stopPreview : SettingsCopy.Appearance.previewSound)
        }
    }

    // MARK: - 2. MARAUDER'S MAP

    private func pickCustomAudioFile() {
        let panel = NSOpenPanel()
        panel.title = SettingsCopy.Panels.audioClipTitle
        panel.allowedContentTypes = [.mp3, .mpeg4Audio, .wav, .aiff]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false

        guard panel.runModal() == .OK, let url = panel.url else { return }

        guard let appSupportBase = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            fputs("[transcriber-native] Could not resolve Application Support directory\n", stderr)
            return
        }

        do {
            let supportDir = appSupportBase
                .appendingPathComponent(AppIdentity.supportDirectoryName)
            let destPath = try SoundController.importCustomClip(from: url, supportDir: supportDir)
            controller.updateConfig {
                $0.maraudersMapAudioClip = SoundController.customClipID
                $0.maraudersMapCustomAudioPath = destPath
            }
            controller.updateMaraudersMapAudioClip()
        } catch {
            fputs("[transcriber-native] Failed to import custom audio: \(error)\n", stderr)
        }
    }

    private func pickMeetingHookFile() {
        let panel = NSOpenPanel()
        panel.title = SettingsCopy.Panels.hookScriptTitle
        panel.prompt = SettingsCopy.Panels.chooseScriptPrompt
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.directoryURL = preferredMeetingHookDirectoryURL()

        presentOpenPanel(panel) { url in
            controller.updateConfig { $0.meetingHookPath = url.standardizedFileURL.path }
        }
    }

    private func pickExistingClaudeCodeExecutable() {
        let panel = NSOpenPanel()
        panel.title = SettingsCopy.Panels.claudeExecutableTitle
        panel.prompt = SettingsCopy.Panels.useClaudeCodePrompt
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.showsHiddenFiles = true
        panel.directoryURL = FileManager.default.homeDirectoryForCurrentUser

        presentOpenPanel(panel) { url in
            let path = url.standardizedFileURL.path
            guard ClaudeCodeSummarizer.executableURL(configuredPath: path) != nil else {
                isShowingInvalidClaudeCodeExecutableAlert = true
                return
            }
            controller.updateConfig {
                $0.claudeCodeExecutablePath = path
                $0.meetingSummaryBackend = MeetingSummaryBackendOption.claudeCode.backend
            }
        }
    }

    private func pickAutoExportFolder() {
        let panel = NSOpenPanel()
        panel.title = SettingsCopy.Panels.exportFolderTitle
        panel.prompt = SettingsCopy.Panels.chooseFolderPrompt
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.directoryURL = preferredAutoExportDirectoryURL()

        presentOpenPanel(panel) { url in
            controller.updateConfig { $0.autoExportMarkdownFolderPath = url.standardizedFileURL.path }
        }
    }

    private func preferredAutoExportDirectoryURL() -> URL {
        let configuredPath = appState.config.autoExportMarkdownFolderPath.trimmingCharacters(in: .whitespacesAndNewlines)
        if !configuredPath.isEmpty {
            let configuredURL = URL(fileURLWithPath: configuredPath).standardizedFileURL
            if FileManager.default.fileExists(atPath: configuredURL.path) {
                return configuredURL
            }
        }
        return FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Documents", isDirectory: true)
    }

    private func preferredMeetingHookDirectoryURL() -> URL {
        let configuredPath = appState.config.meetingHookPath.trimmingCharacters(in: .whitespacesAndNewlines)
        if !configuredPath.isEmpty {
            let configuredURL = URL(fileURLWithPath: configuredPath).standardizedFileURL
            let parentDirectory = configuredURL.deletingLastPathComponent()
            if FileManager.default.fileExists(atPath: parentDirectory.path) {
                return parentDirectory
            }
        }
        return FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Desktop", isDirectory: true)
    }

    private func presentOpenPanel(_ panel: NSOpenPanel, onPick: @escaping (URL) -> Void) {
        NSApp.activate()
        if let window = NSApp.keyWindow ?? NSApp.mainWindow {
            panel.beginSheetModal(for: window) { response in
                guard response == .OK, let url = panel.url else { return }
                onPick(url)
            }
        } else {
            panel.begin { response in
                guard response == .OK, let url = panel.url else { return }
                onPick(url)
            }
        }
    }

    // MARK: - 3. PERMISSIONS

    private var permissionsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            permissionsCard
            // Always there: a grant changed in System Settings can read as unchanged until the
            // app restarts.
            permissionRestartLine
        }
        .id("settings.permissions")
    }

    private var permissionRestartLine: some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            SettingsNote(SettingsCopy.General.restartExplanation)
            formButton(SettingsCopy.Common.restartApp) { controller.confirmPermissionRestart() }
                .fixedSize()
        }
        .padding(.horizontal, rem(SettingsFormMetrics.formTextInset))
        .padding(.top, TranscriberTheme.spacing8)
    }

    private var permissionsCard: some View {
        settingsSection(SettingsCopy.Privacy.permissions) {
            permissionStatusRow(
                "Microphone",
                granted: micGranted,
                action: FeaturePermission.microphone.request,
                pane: "Privacy_Microphone"
            )
            SettingsDivider()
            permissionStatusRow(
                "Accessibility",
                granted: accessibilityGranted,
                action: FeaturePermission.accessibility.request,
                pane: "Privacy_Accessibility"
            )
            SettingsDivider()
            permissionStatusRow(
                "Input Monitoring",
                granted: inputMonitoringGranted,
                action: FeaturePermission.inputMonitoring.request,
                pane: "Privacy_ListenEvent"
            )
            SettingsDivider()
            permissionStatusRow(
                "Screen Recording",
                granted: screenRecordingGranted,
                action: FeaturePermission.screenRecording.request,
                pane: "Privacy_ScreenCapture"
            )
            if appState.config.useCoreAudioTap {
                SettingsDivider()
                permissionStatusRow(
                    "System Audio",
                    granted: systemAudioGranted,
                    action: {
                        guard !isCheckingSystemAudioPermission else { return }
                        if CoreAudioSystemRecorder.isRefused {
                            CoreAudioSystemRecorder.openSystemAudioSettings()
                            return
                        }
                        isCheckingSystemAudioPermission = true
                        Task { @MainActor in
                            defer { isCheckingSystemAudioPermission = false }
                            systemAudioGranted = await CoreAudioSystemRecorder.requestSystemAudioAccess()
                        }
                    },
                    pane: "Privacy_ScreenCapture",
                    isBusy: isCheckingSystemAudioPermission
                )
            }
            SettingsDivider()
            permissionStatusRow(
                "Calendars",
                granted: calendarPermission.granted,
                action: requestCalendarPermission,
                pane: "Privacy_Calendars",
                isBusy: calendarPermission.requesting,
                actionTitle: calendarPermission.canRequest ? SettingsCopy.Common.grant : SettingsCopy.Privacy.openSystemSettings
            )
            if let errorMessage = calendarPermission.errorMessage {
                SettingsNote(errorMessage, tone: .error)
                    .padding(.bottom, TranscriberTheme.spacing4)
            }
        }
    }

    @ViewBuilder
    private func permissionStatusRow(
        _ name: String,
        granted: Bool,
        action: @escaping () -> Void,
        pane: String,
        isBusy: Bool = false,
        actionTitle: String = SettingsCopy.Common.grant
    ) -> some View {
        // The status sits flush right as in the form, with the System Settings link always beside it.
        settingsCompactRow(name, description: SettingsCopy.General.permissionExplanations.first { $0.permission == name }?.usedBy) {
            HStack(spacing: TranscriberTheme.spacing8) {
                Button {
                    openPrivacyPane(pane)
                } label: {
                    TranscriberIcon(.arrowSquareOut, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .frame(width: TranscriberTheme.controlHeight, height: TranscriberTheme.controlHeight)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.transcriber(.quiet))
                .help(SettingsCopy.Privacy.openInSystemSettings)
                .accessibilityLabel("Open \(name) in System Settings")
                permissionStatusControl(granted: granted, actionTitle: actionTitle, isBusy: isBusy, action: action)
            }
        }
    }

    /// Shared by Permissions and Calendars so the same permission reads the same way in both places.
    @ViewBuilder
    private func permissionStatusControl(
        granted: Bool,
        actionTitle: String,
        isBusy: Bool,
        action: @escaping () -> Void
    ) -> some View {
        SettingsPermissionStatus(granted: granted, actionTitle: actionTitle, isBusy: isBusy, action: action)
    }

    private func openPrivacyPane(_ pane: String) {
        if let permission = [FeaturePermission.accessibility, .inputMonitoring, .screenRecording]
            .first(where: { $0.privacyPane == pane }) {
            permission.openSettings()
            return
        }
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?\(pane)") {
            NSWorkspace.shared.open(url)
        }
    }

    private func requestCalendarPermission() {
        calendarPermission.refresh()
        guard calendarPermission.canRequest else {
            CalendarIntegration.openPrivacy()
            return
        }
        Task { @MainActor in
            await calendarPermission.requestAccess()
            if calendarPermission.granted {
                refreshCalendarSources(reconcileAccess: true)
            }
        }
    }

    @ViewBuilder
    private func screenContextControl() -> some View {
        if accessibilityGranted {
            settingsControl("app_context")
        } else {
            formButton(SettingsCopy.Common.grant) {
                handleScreenContextToggle(true)
            }
        }
    }

    @ViewBuilder
    private func dictationOCRContextControl() -> some View {
        if !appState.config.enableScreenContext {
            settingsControl("ocr_context", showsUnavailableReason: false)
                .disabled(true)
        } else if screenRecordingGranted {
            settingsControl("ocr_context", showsUnavailableReason: false)
        } else {
            formButton(SettingsCopy.Common.grant) {
                FeaturePermission.screenRecording.request()
                refreshPermissionStatuses(for: .permissionRequested)
            }
        }
    }

    @discardableResult
    private func handleScreenContextToggle(_ enabled: Bool) -> Bool {
        guard enabled else {
            clearPendingScreenContextEnable()
            controller.updateConfig {
                $0.enableScreenContext = false
                $0.enableDictationOCRContext = false
            }
            return false
        }

        guard accessibilityGranted else {
            pendingScreenContextEnable = true
            pendingScreenContextRequestedAt = Date().timeIntervalSince1970
            let granted = controller.requestScreenContextEnable()
            controller.refreshInteractionPermissionSnapshot()
            if granted {
                clearPendingScreenContextEnable()
            }
            return granted
        }

        clearPendingScreenContextEnable()
        return controller.requestScreenContextEnable()
    }

    private func startPermissionMonitoring() {
        controller.beginInteractionPermissionMonitoring(clientID: permissionMonitoringClientID)
        refreshPermissionStatuses(for: .initialDisplay)
    }

    private func stopPermissionMonitoring() {
        controller.endInteractionPermissionMonitoring(clientID: permissionMonitoringClientID)
    }

    private func refreshPermissionStatuses(for reason: SettingsPermissionRefreshReason) {
        calendarPermission.refresh()
        if reason.refreshesLaunchAtLogin {
            controller.refreshLaunchAtLoginState()
        }
        controller.refreshInteractionPermissionSnapshot()
        if reason.refreshesSystemAudio {
            refreshSystemAudioPermissionIfNeeded()
        }
    }

    private func clearPendingScreenContextEnable() {
        pendingScreenContextEnable = false
        pendingScreenContextRequestedAt = 0
    }

    private func refreshSystemAudioPermissionIfNeeded() {
        guard appState.config.useCoreAudioTap, !isCheckingSystemAudioPermission else { return }
        isCheckingSystemAudioPermission = true

        Task {
            let granted = await Task.detached(priority: .utility) {
                CoreAudioSystemRecorder.checkSystemAudioPermission()
            }.value
            await MainActor.run {
                self.systemAudioGranted = granted
                self.isCheckingSystemAudioPermission = false
            }
        }
    }

    // MARK: - 4. LAYOUT PRIMITIVES

    /// The one width the menus of a group take, from the longest choice name of its settings.
    private func groupMenuWidth(ids: [String]) -> CGFloat {
        SettingsLayout.menuWidth(definitions: presentationCatalog.definitions(for: controller), ids: ids)
    }

    private func settingsSection(
        _ title: String,
        icon: NSImage? = nil,
        newFeature: NewFeature? = nil,
        showsHeading: Bool = true,
        menuIDs: [String]? = nil,
        @ViewBuilder content: () -> some View
    ) -> some View {
        SettingsGroup(title: title, icon: icon, newFeature: newFeature,
                      anchor: SettingsSearchIndex.anchor(title), showsHeading: showsHeading,
                      menuWidth: menuIDs.map { groupMenuWidth(ids: $0) }, content: content)
    }

    /// Menus, fields and compound controls: a bounded trailing column that stacks in narrow windows.
    private func settingsRow(
        _ label: String,
        description: String? = nil,
        descriptionTone: SettingsNote.Tone = .helper,
        availability: TranscriberSettingAvailability? = nil,
        controlWidth rowControlWidth: CGFloat? = nil,
        isIndented: Bool = false,
        dependsOn: String? = nil,
        @ViewBuilder control: () -> some View
    ) -> some View {
        SettingsRow(label: label, description: description, descriptionTone: descriptionTone, availability: availability,
                    controlWidth: rowControlWidth ?? controlWidth, isIndented: isIndented, dependsOn: dependsOn,
                    control: control)
    }

    /// Switches and small buttons: intrinsic width, so the label keeps the remaining space.
    private func settingsCompactRow(
        _ label: String,
        description: String? = nil,
        availability: TranscriberSettingAvailability? = nil,
        newFeature: NewFeature? = nil,
        isIndented: Bool = false,
        dependsOn: String? = nil,
        @ViewBuilder control: () -> some View
    ) -> some View {
        SettingsRow(label: label, description: description, availability: availability,
                    controlWidth: nil, newFeature: newFeature, isIndented: isIndented, dependsOn: dependsOn,
                    control: control)
    }

    /// The availability slots a setting definition reports for its label column.
    private func settingAvailability(_ id: String) -> TranscriberSettingAvailability? {
        TranscriberSettingControl.availability(forSettingID: id,
            definitions: presentationCatalog.definitions(for: controller),
            config: appState.config)
    }

    /// The writing model source row's label copy, with the Quill prerequisite beside the label.
    private var quillWritingModelSourceDescription: String {
        var parts = [SettingsCopy.Experimental.writingModelSourceDetail]
        if let prerequisite = SettingsCopy.Experimental.prerequisiteReason(
            feature: "Quill", isAvailable: !quilLocalModels.isEmpty) {
            parts.append(prerequisite)
        }
        return parts.joined(separator: " ")
    }

    /// Optional setup reference, kept out of the way but available without hovering. As a row
    /// it wears the row name style at the plain row's height, as the rows beside it do.
    private func settingsDetails(_ title: String, isIndented: Bool = false, showsAsRow: Bool = false,
                                 @ViewBuilder content: @escaping () -> some View) -> some View {
        DisclosureGroup {
            content()
                .padding(.top, TranscriberTheme.spacing4)
                // The panes of this page draw the flat form, so the folded text stands on
                // the row text line, inside the hairline.
                .padding(.horizontal, rem(SettingsFormMetrics.formRowInset))
        } label: {
            disclosureTitle(title, font: showsAsRow ? TranscriberTheme.headline() : TranscriberTheme.captionMedium())
        }
        .disclosureGroupStyle(settingsDisclosureStyle(
            ink: showsAsRow ? TranscriberTheme.textPrimary : TranscriberTheme.textSecondary,
            rowInset: SettingsFormMetrics.formRowInset))
        .frame(minHeight: showsAsRow ? rem(SettingsFormMetrics.rowHeight) : nil)
        .padding(.leading, isIndented ? TranscriberTheme.spacing24 : 0)
        .padding(.bottom, TranscriberTheme.spacing8)
    }

    /// The trigger of a fold on this page. It takes the row's width, so the caret stands at the
    /// right edge, and leaves its ink to the style, which brightens it under the pointer.
    private func disclosureTitle(_ title: String, font: Font) -> some View {
        HStack {
            Text(title)
                .font(font)
            Spacer(minLength: 0)
        }
    }

    private func settingsDisclosureStyle(ink: Color, rowInset: CGFloat = 0) -> TranscriberDisclosureStyle {
        TranscriberDisclosureStyle(metric: { rem($0) }, labelInk: ink, showsHoverPlate: true, rowInset: rowInset)
    }

    // MARK: - 5. CONTROLS

    /// A menu draws its status line here, so the word and its button end on the control's right
    /// edge. A switch and a slider place their own.
    @ViewBuilder
    private func settingsControl(_ id: String, showsUnavailableReason: Bool = true,
                                 allowedChoiceIDs: Set<String>? = nil) -> some View {
        let setting = presentationCatalog.definitions(for: controller).first { $0.id == id }
        if showsUnavailableReason, let setting, setting.presentation != .discreteSlider,
           Set(setting.choices.map(\.id)) != ["on", "off"] {
            // A grant changes what is available without changing the saved config.
            let _ = appState.interactionPermissionSnapshot
            VStack(alignment: .trailing, spacing: TranscriberTheme.spacing6) {
                TranscriberSettingControl(controller: controller, id: id, allowedChoiceIDs: allowedChoiceIDs,
                                          showsUnavailableReason: false)
                if let availability = settingAvailability(id) {
                    TranscriberSettingControl.AvailabilitySlots(availability: availability)
                }
            }
        } else {
            TranscriberSettingControl(controller: controller, id: id, allowedChoiceIDs: allowedChoiceIDs,
                                      showsUnavailableReason: showsUnavailableReason)
        }
    }

    private var mutedMeetingDetectionAppsControl: some View {
        let muted = Set(appState.config.mutedMeetingDetectionAppBundleIDs)
        return DisclosureGroup {
            VStack(alignment: .leading, spacing: SettingsViewMetrics.mutedAppsSectionSpacing) {
                Text(SettingsCopy.Meetings.mutedAppsSelection(count: muted.count))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: TranscriberTheme.spacing8),
                    GridItem(.flexible(), spacing: TranscriberTheme.spacing8),
                ], alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    ForEach(TranscriberSettings.meetingDetectionAppOptions) { app in
                        mutedDetectionAppButton(app, isMuted: muted.contains(app.bundleID))
                    }
                }
            }
            .padding(.top, TranscriberTheme.spacing8)
        } label: {
            disclosureTitle(SettingsCopy.Meetings.mutedAppsTitle(count: muted.count), font: TranscriberTheme.headline())
        }
        .disclosureGroupStyle(settingsDisclosureStyle(ink: TranscriberTheme.textPrimary))
        .accessibilityIdentifier("settings.meetings.mutedApps")
    }

    private func mutedDetectionAppButton(_ app: MeetingDetectionAppOption, isMuted: Bool) -> some View {
        Button {
            updateMutedMeetingDetectionApp(app.bundleID, isMuted: !isMuted)
        } label: {
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberIcon((isMuted) ? .checkSquare : .square, size: TranscriberTheme.glyphMedium, weight: (isMuted) ? .state : .line)
                    .foregroundStyle(isMuted ? TranscriberTheme.accentText : TranscriberTheme.textTertiary)
                    .frame(width: SettingsViewMetrics.mutedCheckColumn)
                TranscriberStoredIcon(symbol: app.icon, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .frame(width: SettingsViewMetrics.mutedIconColumn)
                Text(app.name)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, TranscriberTheme.spacing8)
            .frame(height: TranscriberTheme.controlHeight)
            .overlay {
                if isMuted {
                    RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                        .strokeBorder(TranscriberTheme.accent.opacity(TranscriberTheme.mutedAccentEdgeAlpha), lineWidth: TranscriberTheme.hairline)
                }
            }
        }
        .buttonStyle(.transcriber(isMuted ? .tinted : .secondary, bordered: !isMuted))
        .accessibilityAddTraits(isMuted ? .isSelected : [])
    }

    private func updateMutedMeetingDetectionApp(_ bundleID: String, isMuted: Bool) {
        controller.setSettingFromUI("mute_meeting_detection_" + bundleID, value: isMuted ? "on" : "off")
    }

    // MARK: - 6. CALENDARS

    private struct CalendarToggleItem: Identifiable, Equatable {
        let id: String
        let title: String
        let colorHex: String?
        let isEnabled: Bool
    }

    private struct CalendarSourceGroup: Identifiable, Equatable {
        let id: String
        let title: String
        let subtitle: String
        let items: [CalendarToggleItem]
    }

    private var calendarSourceGroups: [CalendarSourceGroup] {
        let disabled = Set(appState.config.disabledCalendarIDs)
        var groups: [CalendarSourceGroup] = []

        let ekBySource = Dictionary(grouping: appState.availableEventKitCalendars) { $0.sourceTitle }
        for sourceTitle in ekBySource.keys.sorted() {
            let items = (ekBySource[sourceTitle] ?? [])
                .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
                .map { cal in
                    CalendarToggleItem(
                        id: cal.id,
                        title: cal.title,
                        colorHex: cal.colorHex,
                        isEnabled: !disabled.contains(cal.id)
                    )
                }
            groups.append(CalendarSourceGroup(
                id: "ek::\(sourceTitle)",
                title: sourceTitle,
                subtitle: calendarSourceSubtitle(for: sourceTitle),
                items: items
            ))
        }

        return groups
    }

    private var calendarForms: CalendarEventForms { calendarRender?.forms ?? ownCalendarForms }

    private var calendarSourcesControl: some View {
        let sourceGroups = calendarSourceGroups
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            calendarAccountsControl
            // macOS access and the provider accounts above are separate permissions, so a
            // denied Mac block never hides or disables the account controls.
            CalendarMacCard(granted: calendarRender?.macAccess ?? calendarPermission.granted,
                            canRequest: calendarRender == nil && calendarPermission.canRequest,
                            isRequesting: calendarPermission.requesting, errorMessage: calendarPermission.errorMessage,
                            onReview: requestCalendarPermission) {
                if sourceGroups.isEmpty {
                    SettingsNote(calendarSourcesRefresh.isLoading ? SettingsCopy.Calendar.loadingCalendars : SettingsCopy.Calendar.noCalendars)
                } else {
                    ForEach(sourceGroups) { group in
                        CalendarCardRule(outset: CalendarCardMetrics.innerPadding)
                        calendarSourceGroupView(group)
                    }
                }
            }
            CalendarAccountEvents(events: calendarAccountEvents) { event, editing in
                calendarForms.open(controller.makeCalendarEventEditorModel(for: event), editing: editing)
            }
        }
    }

    /// Upcoming events that a connected account can open, not the ones read from macOS.
    private var calendarAccountEvents: [UnifiedCalendarEvent] {
        let ids = Set(appState.calendarAccounts.map(\.id))
        return appState.visibleUpcomingCalendarEvents.filter { $0.accountID.map(ids.contains) ?? false }
    }

    /// One macOS source on one line with its calendars beside it, or below it when they are many.
    private func calendarSourceGroupView(_ group: CalendarSourceGroup) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: TranscriberTheme.spacing16) {
                calendarSourceTitle(group).fixedSize()
                Spacer(minLength: 0)
                ForEach(group.items) { item in calendarCheck(item).fixedSize() }
            }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                calendarSourceTitle(group)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: SettingsViewMetrics.calendarColumn), alignment: .leading)],
                          alignment: .leading, spacing: TranscriberTheme.spacing4) {
                    ForEach(group.items) { item in calendarCheck(item) }
                }
            }
        }
    }

    private func calendarSourceTitle(_ group: CalendarSourceGroup) -> some View {
        VStack(alignment: .leading, spacing: SettingsViewMetrics.calendarSourceTitleSpacing) {
            Text(group.title)
                .font(TranscriberTheme.headline())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .lineLimit(1)
            Text(group.subtitle)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .lineLimit(1)
        }
    }

    private func calendarSourceSubtitle(for sourceTitle: String) -> String {
        let normalized = sourceTitle.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if normalized == "icloud" {
            return SettingsCopy.Calendar.calendarSourceICloud
        }
        if normalized == "subscribed calendars" {
            return SettingsCopy.Calendar.calendarSourceSubscribed
        }
        if normalized == "other" {
            return SettingsCopy.Calendar.calendarSourceOther
        }
        return SettingsCopy.Calendar.calendarSourceDefault
    }

    private func calendarCheck(_ item: CalendarToggleItem) -> some View {
        CalendarCheck(title: item.title, isOn: item.isEnabled,
                      dot: item.colorHex.map { TranscriberTheme.calendarColor(hexString: $0) } ?? TranscriberTheme.textTertiary) {
            updateDisabledCalendar(item.id, isDisabled: item.isEnabled)
        }
        .accessibilityLabel(item.title)
        .accessibilityValue(item.isEnabled ? SettingsCopy.Calendar.included : SettingsCopy.Calendar.hidden)
    }

    private func refreshMeetingCalendarSourcesIfNeeded() {
        guard calendarSourcesRefresh.needsInitialRefresh else { return }
        refreshCalendarSources()
    }

    private func refreshCalendarSources(reconcileAccess: Bool = false) {
        calendarSourcesRefresh.begin()
        Task { @MainActor in
            defer { calendarSourcesRefresh.finish(completed: !Task.isCancelled) }
            if reconcileAccess {
                await controller.calendarAccessDidChange()
            } else {
                await controller.refreshAvailableEventKitCalendars()
            }
        }
    }

    private func updateDisabledCalendar(_ calendarID: String, isDisabled: Bool) {
        controller.setSettingFromUI("calendar_" + calendarID, value: isDisabled ? "off" : "on")
    }

    @ViewBuilder
    private var autoExportFolderPicker: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberIcon(.folderSimple, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)

                if appState.config.autoExportMarkdownFolderPath.isEmpty {
                    Text(SettingsCopy.Meetings.chooseFolderPlaceholder)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .lineLimit(1)
                } else {
                    Text(appState.config.autoExportMarkdownFolderPath)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, SettingsViewMetrics.pathFieldHorizontalInset)
            .frame(height: TranscriberTheme.controlHeight)
            .background(TranscriberTheme.surfacePrimary)
            .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
            .overlay(
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                    .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
            )
            .help(appState.config.autoExportMarkdownFolderPath.isEmpty ? SettingsCopy.Meetings.noDestinationFolderSelected : appState.config.autoExportMarkdownFolderPath)

            if !appState.config.autoExportMarkdownFolderPath.isEmpty {
                Button {
                    controller.updateConfig { $0.autoExportMarkdownFolderPath = "" }
                } label: {
                    TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                        .frame(width: TranscriberTheme.controlHeight, height: TranscriberTheme.controlHeight)
                }
                .buttonStyle(.transcriber(.secondary))
                .accessibilityLabel(SettingsCopy.Meetings.clearDestinationFolder)
                .help(SettingsCopy.Meetings.clearDestinationFolder)
            }

            Button {
                pickAutoExportFolder()
            } label: {
                TranscriberIcon(.folderSimplePlus, size: TranscriberTheme.glyphSmall)
                    .frame(width: TranscriberTheme.controlHeight, height: TranscriberTheme.controlHeight)
            }
            .buttonStyle(.transcriber(.secondary))
            .accessibilityLabel(SettingsCopy.Meetings.chooseDestinationFolder)
            .help(SettingsCopy.Meetings.chooseDestinationFolder)
        }
    }

    @ViewBuilder
    private var meetingHookPathPicker: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberIcon(.fileText, size: TranscriberTheme.glyphSmall, badge: .gear)
                    .foregroundStyle(TranscriberTheme.textTertiary)

                if appState.config.meetingHookPath.isEmpty {
                    Text(SettingsCopy.Meetings.chooseScriptPlaceholder)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .lineLimit(1)
                } else {
                    Text(appState.config.meetingHookPath)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, SettingsViewMetrics.pathFieldHorizontalInset)
            .frame(height: TranscriberTheme.controlHeight)
            .background(TranscriberTheme.surfacePrimary)
            .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
            .overlay(
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                    .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
            )
            .frame(maxWidth: .infinity)
            .help(appState.config.meetingHookPath.isEmpty ? SettingsCopy.Meetings.noHookScriptSelected : appState.config.meetingHookPath)

            if !appState.config.meetingHookPath.isEmpty {
                Button {
                    controller.updateConfig { $0.meetingHookPath = "" }
                } label: {
                    TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                        .frame(width: TranscriberTheme.controlHeight, height: TranscriberTheme.controlHeight)
                }
                .buttonStyle(.transcriber(.secondary))
                .accessibilityLabel(SettingsCopy.Meetings.clearHookScript)
                .help(SettingsCopy.Meetings.clearHookScript)
            }

            Button {
                pickMeetingHookFile()
            } label: {
                TranscriberIcon(.folderSimple, size: TranscriberTheme.glyphSmall)
                    .frame(width: TranscriberTheme.controlHeight, height: TranscriberTheme.controlHeight)
            }
            .buttonStyle(.transcriber(.secondary))
            .accessibilityLabel(SettingsCopy.Meetings.chooseHookScript)
            .help(SettingsCopy.Meetings.chooseHookScript)
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    private var meetingHookTimeoutControl: some View {
        integerInput(
            label: SettingsCopy.Meetings.hookTimeoutLabel,
            value: Binding(
                get: { max(appState.config.meetingHookTimeoutSeconds, 1) },
                set: { newValue in
                    controller.updateConfig { $0.meetingHookTimeoutSeconds = max(newValue, 1) }
                }
            ),
            range: 1...600,
            unit: { $0 == 1 ? SettingsCopy.Common.second : SettingsCopy.Common.seconds }
        )
    }

    private func integerInput(
        label: String,
        value: Binding<Int>,
        range: ClosedRange<Int>,
        step: Int = 1,
        unit: @escaping (Int) -> String
    ) -> some View {
        let clampedValue = min(max(value.wrappedValue, range.lowerBound), range.upperBound)
        let clampedBinding = Binding(
            get: { min(max(value.wrappedValue, range.lowerBound), range.upperBound) },
            set: { value.wrappedValue = min(max($0, range.lowerBound), range.upperBound) }
        )

        return HStack(spacing: TranscriberTheme.spacing8) {
            TextField("", value: clampedBinding, format: .number)
                .textFieldStyle(.plain)
                .focused($focusedIntegerLabel, equals: label)
                .transcriberField(nil, value: clampedValue.formatted(.number), isFocused: focusedIntegerLabel == label,
                             trailingAligned: true, font: TranscriberTheme.body().monospacedDigit(), accessibilityLabel: label)
                .multilineTextAlignment(.trailing)
                .frame(width: SettingsViewMetrics.integerFieldWidth)

            Text(unit(clampedValue))
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .frame(width: SettingsViewMetrics.integerUnitWidth, alignment: .leading)

            // The native stepper keeps its size at every zoom, so two buttons of the design
            // system step the value and repeat while held.
            HStack(spacing: TranscriberTheme.spacing4) {
                stepButton(.minusCircle, label: "Decrease \(label)", enabled: clampedValue > range.lowerBound) {
                    clampedBinding.wrappedValue = clampedValue - step
                }
                stepButton(.plusCircle, label: "Increase \(label)", enabled: clampedValue < range.upperBound) {
                    clampedBinding.wrappedValue = clampedValue + step
                }
            }
            .buttonRepeatBehavior(.enabled)
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    private func stepButton(_ glyph: TranscriberPhosphorName, label: String, enabled: Bool,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            TranscriberIcon(glyph, size: TranscriberTheme.glyphMedium)
        }
        .buttonStyle(.transcriberIcon(size: .regular, tone: .secondary))
        .disabled(!enabled)
        .accessibilityLabel(label)
        .help(label)
    }

    @ViewBuilder
    private func settingsModelTextField(
        currentModel: String,
        placeholder: String,
        onBeginEditing: (() -> Void)? = nil,
        onChange: @escaping (String) -> Void
    ) -> some View {
        SettingsModelTextField(
            text: currentModel,
            placeholder: placeholder,
            onBeginEditing: onBeginEditing,
            onChange: onChange
        )
    }

    @ViewBuilder
    private func keyStatusRow(key: String) -> some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            Spacer()
            Circle()
                .fill(key.isEmpty ? TranscriberTheme.textTertiary : TranscriberTheme.success)
                .frame(width: SettingsViewMetrics.statusDot, height: SettingsViewMetrics.statusDot)
            Text(key.isEmpty ? SettingsCopy.Dictation.noAPIKeyConfigured : SettingsCopy.Dictation.keyConfigured)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(key.isEmpty ? TranscriberTheme.textSecondary : TranscriberTheme.successText)
        }
        .frame(minHeight: SettingsViewMetrics.keyStatusHeight)
    }

    /// The one button of the form: 28 points high, 12 point medium, at its own width.
    private func formButton(_ title: String, role: ButtonRole? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) { TranscriberButtonLabel(title) }
            .buttonStyle(.transcriber(role == .destructive ? .destructive : .secondary, size: .regular))
            .fixedSize()
    }

}

// MARK: - 7. PASTABLE SECURE FIELD (NSViewRepresentable)

/// The rect a pasted field draws one line of text in. It keeps the leading edge and width the
/// system cell gives it and takes the height of one line of the field font, centred in the drawn
/// bounds. The face around the field already pads its sides, so the cell adds no leading room of
/// its own and the value starts where a select field beside it starts. The font already carries
/// the zoom, so its line height is taken as drawn and is not scaled again.
enum CentredFieldCellRect {
    static func centred(_ rect: NSRect, in bounds: NSRect, font: NSFont?) -> NSRect {
        let lineHeight = font.map { ceil($0.ascender - $0.descender + $0.leading) } ?? rect.height
        let height = min(rect.height, lineHeight)
        return NSRect(x: rect.minX, y: bounds.midY - height / 2, width: rect.width, height: height)
    }
}

/// The cell of a secure field. Its text rect, drawing rect and the rects AppKit derives from
/// them for editing and selection all stand centred in the field, so the value, its prompt and
/// the secure dots sit on the middle of the face and the caret sits on the text while editing.
final class VerticallyCentredSecureTextFieldCell: NSSecureTextFieldCell {
    override func titleRect(forBounds rect: NSRect) -> NSRect {
        CentredFieldCellRect.centred(super.titleRect(forBounds: rect), in: rect, font: font)
    }

    override func drawingRect(forBounds rect: NSRect) -> NSRect {
        guard !isBezeled, !drawsBackground else { return super.drawingRect(forBounds: rect) }
        return CentredFieldCellRect.centred(super.drawingRect(forBounds: rect), in: rect, font: font)
    }
}

/// NSSecureTextField subclass that handles Cmd+V/C/X/A without needing a standard Edit menu.
/// Required because the app runs as .accessory (no menu bar), so key equivalents
/// don't route to text fields by default.
class EditableNSSecureTextField: NSSecureTextField {
    override class var cellClass: AnyClass? {
        get { VerticallyCentredSecureTextFieldCell.self }
        set {}
    }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if event.modifierFlags.contains(.command) {
            switch event.charactersIgnoringModifiers {
            case "v":
                if NSApp.sendAction(#selector(NSText.paste(_:)), to: nil, from: self) { return true }
            case "c":
                if NSApp.sendAction(#selector(NSText.copy(_:)), to: nil, from: self) { return true }
            case "x":
                if NSApp.sendAction(#selector(NSText.cut(_:)), to: nil, from: self) { return true }
            case "a":
                if NSApp.sendAction(#selector(NSText.selectAll(_:)), to: nil, from: self) { return true }
            default:
                break
            }
        }
        return super.performKeyEquivalent(with: event)
    }
}

/// Lets a button beside a field end its edit, which a click on a button does not do by itself.
final class SecureFieldHandle {
    fileprivate weak var field: NSTextField?

    @MainActor func endEditing() {
        guard let field, field.currentEditor() != nil else { return }
        field.window?.makeFirstResponder(nil)
    }
}

private extension NSTextField {
    /// The hint in the resting ink of the design system. The system's own placeholder ink reads as
    /// typed text on the dark field.
    func setPlaceholder(_ text: String) {
        var attributes: [NSAttributedString.Key: Any] = [.foregroundColor: NSColor(TranscriberTheme.textPlaceholder)]
        if let font { attributes[.font] = font }
        placeholderAttributedString = NSAttributedString(string: text, attributes: attributes)
    }
}

/// A text field that supports Cmd+V paste and masks the value when not focused.
struct PastableSecureField: NSViewRepresentable {
    let text: String
    let placeholder: String
    var commitsOnEndEditing = false
    let onChange: (String) -> Void
    /// False where the host draws the field's box, so the two never stack.
    var drawsBezel = true
    /// Hears every keystroke of a field that commits later, so a button beside it can be live.
    var onDraft: ((String) -> Void)? = nil
    /// What Return does while the field holds text. Without it Return ends the edit.
    var onSubmit: (() -> Void)? = nil
    var handle: SecureFieldHandle? = nil
    // A stored property, read when the parent builds this value, so Observation tracks the zoom there.
    var zoom: CGFloat = TranscriberTheme.zoom.factor
    /// Hears the field editor begin and end, so the chrome around the field can draw
    /// the shared focus ring. The native ring never draws beside it.
    var onFocusChange: ((Bool) -> Void)? = nil

    func makeNSView(context: Context) -> EditableNSSecureTextField {
        let field = EditableNSSecureTextField()
        field.focusRingType = .none
        context.coordinator.onFocusChange = onFocusChange
        field.font = TranscriberTheme.nativeFont(size: TranscriberStep.text13, scale: zoom)
        field.setPlaceholder(placeholder)
        context.coordinator.appliedZoom = zoom
        field.isBordered = drawsBezel
        field.isBezeled = drawsBezel
        field.drawsBackground = drawsBezel
        if drawsBezel { field.bezelStyle = .roundedBezel }
        field.delegate = context.coordinator
        field.stringValue = text
        context.coordinator.onDraft = onDraft
        context.coordinator.onSubmit = onSubmit
        handle?.field = field
        return field
    }

    func updateNSView(_ nsView: EditableNSSecureTextField, context: Context) {
        if context.coordinator.appliedZoom != zoom {
            nsView.font = TranscriberTheme.nativeFont(size: TranscriberStep.text13, scale: zoom)
            nsView.setPlaceholder(placeholder)
            context.coordinator.appliedZoom = zoom
        }
        context.coordinator.onChange = onChange
        context.coordinator.onDraft = onDraft
        context.coordinator.onSubmit = onSubmit
        context.coordinator.onFocusChange = onFocusChange
        handle?.field = nsView
        context.coordinator.synchronize(nsView, text: text)
    }

    /// The field takes exactly its cell height, so the chrome centres the cell in the face
    /// instead of centring a taller box whose text stands near its top.
    func sizeThatFits(_ proposal: ProposedViewSize, nsView: EditableNSSecureTextField, context: Context) -> CGSize? {
        let width = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? nsView.fittingSize.width
        return CGSize(width: width, height: ceil(nsView.cell?.cellSize.height ?? nsView.fittingSize.height))
    }

    func makeCoordinator() -> PastableTextField.Coordinator {
        PastableTextField.Coordinator(text: text, commitsOnEndEditing: commitsOnEndEditing, showsFullValueOnHover: false,
                                     onBeginEditing: nil, onChange: onChange, onFocusChange: onFocusChange)
    }

    static func dismantleNSView(_ nsView: EditableNSSecureTextField, coordinator: PastableTextField.Coordinator) {
        coordinator.finishEditing(nsView, deferCommit: true)
        nsView.delegate = nil
    }
}

/// Model IDs stay local to the field editor until Return or focus loss.
struct SettingsModelTextField: View {
    let text: String
    let placeholder: String
    var onBeginEditing: (() -> Void)? = nil
    let onChange: (String) -> Void

    var body: some View {
        PastableTextField(
            text: text,
            placeholder: placeholder,
            onBeginEditing: onBeginEditing,
            commitsOnEndEditing: true,
            showsFullValueOnHover: true,
            onChange: { onChange($0.trimmingCharacters(in: .whitespacesAndNewlines)) },
            drawsBezel: false
        )
        .settingsFieldChrome()
    }
}

/// Plain text field with the same accessory-app edit shortcuts as secure fields.
struct PastableTextField: NSViewRepresentable {
    let text: String
    let placeholder: String
    let onBeginEditing: (() -> Void)?
    let commitsOnEndEditing: Bool
    let showsFullValueOnHover: Bool
    let onChange: (String) -> Void
    /// False where the host draws the field's box, so the two never stack.
    let drawsBezel: Bool
    /// Hears the field editor begin and end, so the chrome around the field can draw
    /// the shared focus ring. The native ring never draws beside it.
    var onFocusChange: ((Bool) -> Void)?
    // A stored property, read when the parent builds this value, so Observation tracks the zoom there.
    var zoom: CGFloat = TranscriberTheme.zoom.factor

    init(
        text: String,
        placeholder: String,
        onBeginEditing: (() -> Void)? = nil,
        commitsOnEndEditing: Bool = false,
        showsFullValueOnHover: Bool = false,
        onChange: @escaping (String) -> Void,
        drawsBezel: Bool = true,
        onFocusChange: ((Bool) -> Void)? = nil
    ) {
        self.drawsBezel = drawsBezel
        self.text = text
        self.placeholder = placeholder
        self.onBeginEditing = onBeginEditing
        self.commitsOnEndEditing = commitsOnEndEditing
        self.showsFullValueOnHover = showsFullValueOnHover
        self.onChange = onChange
        self.onFocusChange = onFocusChange
    }

    func makeNSView(context: Context) -> EditableNSTextField {
        let field = EditableNSTextField()
        field.focusRingType = .none
        context.coordinator.onFocusChange = onFocusChange
        field.font = TranscriberTheme.nativeFont(size: TranscriberStep.text13, scale: zoom)
        field.setPlaceholder(placeholder)
        context.coordinator.appliedZoom = zoom
        field.isBordered = drawsBezel
        field.isBezeled = drawsBezel
        field.drawsBackground = drawsBezel
        if drawsBezel { field.bezelStyle = .roundedBezel }
        field.delegate = context.coordinator
        field.stringValue = text
        if commitsOnEndEditing {
            field.cell?.usesSingleLineMode = true
            field.cell?.lineBreakMode = .byTruncatingMiddle
            if showsFullValueOnHover { field.toolTip = text.isEmpty ? nil : text }
        }
        return field
    }

    func updateNSView(_ nsView: EditableNSTextField, context: Context) {
        if context.coordinator.appliedZoom != zoom {
            nsView.font = TranscriberTheme.nativeFont(size: TranscriberStep.text13, scale: zoom)
            nsView.setPlaceholder(placeholder)
            context.coordinator.appliedZoom = zoom
        }
        context.coordinator.onBeginEditing = onBeginEditing
        context.coordinator.onChange = onChange
        context.coordinator.onFocusChange = onFocusChange
        context.coordinator.synchronize(nsView, text: text)
    }

    /// The field takes exactly its cell height, so the chrome centres the cell in the face
    /// instead of centring a taller box whose text stands near its top.
    func sizeThatFits(_ proposal: ProposedViewSize, nsView: EditableNSTextField, context: Context) -> CGSize? {
        let width = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? nsView.fittingSize.width
        return CGSize(width: width, height: ceil(nsView.cell?.cellSize.height ?? nsView.fittingSize.height))
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(text: text, commitsOnEndEditing: commitsOnEndEditing, showsFullValueOnHover: showsFullValueOnHover,
                    onBeginEditing: onBeginEditing, onChange: onChange, onFocusChange: onFocusChange)
    }

    static func dismantleNSView(_ nsView: EditableNSTextField, coordinator: Coordinator) {
        // AppKit does not guarantee an end-edit notification during removal.
        // Save outside SwiftUI's teardown transaction to avoid publishing into it.
        coordinator.finishEditing(nsView, deferCommit: true)
        nsView.delegate = nil
    }

    class Coordinator: NSObject, NSTextFieldDelegate {
        var onBeginEditing: (() -> Void)?
        var onFocusChange: ((Bool) -> Void)?
        var onChange: (String) -> Void
        var onDraft: ((String) -> Void)?
        var onSubmit: (() -> Void)?
        /// The zoom factor the field's font was last sized for; restyle only when it changes.
        var appliedZoom: CGFloat = 1
        private let commitsOnEndEditing: Bool
        private let showsFullValueOnHover: Bool
        private var configuredText: String
        private var editingStartText: String?
        private var draftText: String?
        private var isEditing = false
        private weak var editingField: NSTextField?

        init(text: String, commitsOnEndEditing: Bool, showsFullValueOnHover: Bool,
             onBeginEditing: (() -> Void)?, onChange: @escaping (String) -> Void,
             onFocusChange: ((Bool) -> Void)? = nil) {
            self.configuredText = text
            self.commitsOnEndEditing = commitsOnEndEditing
            self.showsFullValueOnHover = showsFullValueOnHover
            self.onBeginEditing = onBeginEditing
            self.onChange = onChange
            self.onFocusChange = onFocusChange
        }

        func controlTextDidBeginEditing(_ obj: Notification) {
            isEditing = true
            onFocusChange?(true)
            editingStartText = configuredText
            if let field = obj.object as? NSTextField {
                draftText = field.stringValue
                editingField = field
                if commitsOnEndEditing, let window = field.window {
                    NotificationCenter.default.addObserver(
                        self, selector: #selector(windowWillClose(_:)),
                        name: NSWindow.willCloseNotification, object: window
                    )
                    // A quit closes no window first, so a pasted key is saved on the way out.
                    NotificationCenter.default.addObserver(
                        self, selector: #selector(windowWillClose(_:)),
                        name: NSApplication.willTerminateNotification, object: nil
                    )
                }
            }
            onBeginEditing?()
        }

        func controlTextDidChange(_ obj: Notification) {
            guard let field = obj.object as? NSTextField else { return }
            if commitsOnEndEditing {
                draftText = field.stringValue
                if showsFullValueOnHover { field.toolTip = field.stringValue.isEmpty ? nil : field.stringValue }
                onDraft?(field.stringValue)
                return
            }
            onChange(field.stringValue)
        }

        func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
            guard commandSelector == #selector(NSResponder.insertNewline(_:)), let onSubmit,
                  !textView.string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
            onSubmit()
            return true
        }

        func controlTextDidEndEditing(_ obj: Notification) {
            guard let field = obj.object as? NSTextField else { return }
            finishEditing(field)
        }

        @objc private func windowWillClose(_ notification: Notification) {
            guard let field = editingField else { return }
            finishEditing(field)
        }

        func finishEditing(_ field: NSTextField, deferCommit: Bool = false) {
            guard isEditing else { return }
            isEditing = false
            onFocusChange?(false)
            NotificationCenter.default.removeObserver(self, name: NSWindow.willCloseNotification, object: nil)
            NotificationCenter.default.removeObserver(self, name: NSApplication.willTerminateNotification, object: nil)
            editingField = nil
            let value = draftText ?? field.stringValue
            let changed = value != editingStartText
            editingStartText = nil
            draftText = nil
            guard commitsOnEndEditing else { return }
            if changed {
                configuredText = value
                let commit = onChange
                if deferCommit {
                    DispatchQueue.main.async { commit(value) }
                } else {
                    commit(value)
                }
            } else {
                // An external update may have arrived during an unchanged edit.
                field.stringValue = configuredText
            }
            if showsFullValueOnHover { field.toolTip = field.stringValue.isEmpty ? nil : field.stringValue }
        }

        func synchronize(_ field: NSTextField, text: String) {
            configuredText = text
            // SwiftUI can refresh from unrelated state while the user types.
            // Replacing stringValue here resets the live field editor/caret.
            guard !isEditing, field.currentEditor() == nil else { return }
            if field.stringValue != text { field.stringValue = text }
            if showsFullValueOnHover { field.toolTip = text.isEmpty ? nil : text }
        }
    }
}

/// A pasted text field in the shared face, with its keyboard focus bridged from the
/// field editor. SwiftUI focus and the editor's own begin and end both feed the one
/// ring, so Tab, Shift-Tab and a click show it in the same place.
private struct PastableTextFieldFocusChrome: View {
    let field: PastableTextField
    @FocusState private var isFocused: Bool
    @State private var isEditing = false

    var body: some View {
        var field = field
        field.onFocusChange = { isEditing = $0 }
        return field
            .focusable()
            .focused($isFocused)
            .settingsFieldChrome(isFocused: isFocused || isEditing)
    }
}

/// A pasted secure field in the shared face, with the same bridged focus ring.
private struct PastableSecureFieldFocusChrome: View {
    let field: PastableSecureField
    @FocusState private var isFocused: Bool
    @State private var isEditing = false

    var body: some View {
        var field = field
        field.onFocusChange = { isEditing = $0 }
        return field
            .focusable()
            .focused($isFocused)
            .settingsFieldChrome(isFocused: isFocused || isEditing)
    }
}

extension PastableTextField {
    /// The field in its shared face, ringed by the focus its editor reports.
    func settingsFieldChrome() -> some View {
        PastableTextFieldFocusChrome(field: self)
    }
}

extension PastableSecureField {
    /// The field in its shared face, ringed by the focus its editor reports.
    func settingsFieldChrome() -> some View {
        PastableSecureFieldFocusChrome(field: self)
    }
}

private extension NSColor {
    func toHexString() -> String? {
        guard let rgb = usingColorSpace(.sRGB) else { return nil }
        let r = Int((rgb.redComponent   * 255).rounded())
        let g = Int((rgb.greenComponent * 255).rounded())
        let b = Int((rgb.blueComponent  * 255).rounded())
        return String(format: "%02x%02x%02x", r, g, b)
    }
}

// MARK: - SETTINGS VIEW METRICS
/// Unzoomed point sizes and local lengths for the settings controls, previews and field insets.
/// The theme applies the window zoom when it builds a font or reads a length.
private enum SettingsViewMetrics {
    static let codeSampleSize: CGFloat = TranscriberStep.text12

    static var linkedDeviceLineSpacing: CGFloat { rem(1) }
    static var promptPreviewInset: CGFloat { rem(TranscriberStep.space10) }
    static var headerListVerticalInset: CGFloat { rem(TranscriberStep.space2) }
    static var keycapGroupSpacing: CGFloat { rem(TranscriberStep.space3) }
    static var keycapCorner: CGFloat { rem(5) }
    static var emptyStateTextSpacing: CGFloat { rem(2) }
    static var quietAppChipLeadingInset: CGFloat { rem(TranscriberStep.space10) }
    static var recommendedAppButtonSpacing: CGFloat { rem(TranscriberStep.space5) }
    static var addAppTriggerHorizontalInset: CGFloat { rem(TranscriberStep.space10) }
    static var menuBarIconCorner: CGFloat { rem(5) }
    static var accountControlSpacing: CGFloat { rem(TranscriberStep.space5) }
    static var signInButtonSpacing: CGFloat { rem(TranscriberStep.space5) }
    static var signedInRowSpacing: CGFloat { rem(TranscriberStep.space10) }
    static var buttonHorizontalInset: CGFloat { rem(TranscriberStep.space10) }
    static var mutedAppsSectionSpacing: CGFloat { rem(TranscriberStep.space10) }
    static var calendarSourceTitleSpacing: CGFloat { rem(TranscriberStep.space2) }
    static var pathFieldHorizontalInset: CGFloat { rem(TranscriberStep.space10) }
    static var linkedDeviceTile: CGFloat { rem(30) }
    static var statusDot: CGFloat { rem(6) }
    static var keycapSide: CGFloat { rem(20) }
    static var quietAppColumn: CGFloat { rem(168) }
    static var mutedCheckColumn: CGFloat { rem(16) }
    static var mutedIconColumn: CGFloat { rem(TranscriberStep.glyph14) }
    static var calendarColumn: CGFloat { rem(160) }
    static var integerFieldWidth: CGFloat { rem(72) }
    static var integerUnitWidth: CGFloat { rem(58) }
    static var keyStatusHeight: CGFloat { rem(20) }
}

private extension SettingsView {
    @ViewBuilder
    var calendarAccountsControl: some View {
        CalendarAccountsControl(
            accounts: appState.calendarAccounts,
            consent: appState.calendarAccountWriteConsent,
            microsoftConfigured: appState.microsoftCalendarConfigured,
            microsoftClientID: appState.microsoftCalendarClientID,
            onSetEnabled: { account, enabled in controller.setCalendarAccountEnabled(account.id, enabled) },
            onSetWriteConsent: { account, granted in controller.setCalendarAccountWriteConsent(account.id, granted) },
            onSetMicrosoftClientID: { controller.setMicrosoftCalendarClientID($0) },
            onConnectGoogle: { Task { await controller.connectGoogleCalendarAccount() } },
            onConnectMicrosoft: { Task { await controller.connectMicrosoftCalendarAccount() } },
            refreshing: appState.calendarProviderRequests > 0,
            setupExpanded: calendarRender?.setupExpanded ?? false,
            pendingConsent: calendarRender?.pendingConsent
        )
    }
}

// MARK: - 9. SETTINGS PANE SHELL

/// The typeahead state the Experimental pane reads, kept apart from the shared observable object
/// so the shell compares its value.
private enum SettingsCotypistState: Equatable {
    case off
    case on
    case addingInputSource
}

/// The typeahead model state the Cotypist rows draw, as a value the shell compares.
private enum SettingsCotypistModelState: Equatable {
    case ready
    case missing
    case unavailable
    case downloading(Double)
    case failed(String)
}

/// What the Calendars setting reads from the render fixture, compared by value so a change of
/// the fixture describes the Meetings pane again.
private struct SettingsCalendarRenderInputs: Equatable {
    let macAccess: Bool
    let setupExpanded: Bool
    let pendingConsent: CalendarAccount?
    let forms: ObjectIdentifier
    let jumpSection: String?
}

/// The calendar source refresh progress the Meetings pane draws, as a value the shell compares.
private struct SettingsCalendarSourcesRefreshInputs: Equatable {
    let pendingCount: Int
    let hasLoaded: Bool
}

/// Everything the open pane reads from the page's own value. A width step of the page moves only
/// the gutters, the trailing room and the frame around the pane, none of them here, so the pane
/// is not described again. A section change, a stacked control column, a disclosure, a question
/// the page keeps in its own state or a fixture change is an input, and there the pane follows.
/// What the pane reads from an observable object stays out and reaches the shell directly.
private struct SettingsPaneInputs: Equatable {
    let selectedPane: SettingsPane
    let controlWidth: CGFloat
    let stacksSettingsControls: Bool
    let chatGPTSignInError: String?
    let focusedIntegerLabel: String?
    let isSigningInChatGPT: Bool
    let claudeCodeAuthStatus: ClaudeCodeAuthenticationStatus?
    let claudeCodeSignInError: String?
    let isShowingInvalidClaudeCodeExecutableAlert: Bool
    let isWaitingForClaudeCodeSignIn: Bool
    let isShowingClaudeCodeAdvanced: Bool
    let isShowingSummaryOutputAdvanced: Bool
    let ownCalendarForms: ObjectIdentifier
    let calendarRender: SettingsCalendarRenderInputs?
    let isShowingMeetingsJump: Bool
    let meetingsJumpRender: String?
    let keyOwner: SettingsKeyOwner
    let meetingsJumpIndex: Int
    let meetingsJumpCurrent: String?
    let meetingsJumpTriggerFocused: Bool
    let isPreviewingClip: Bool
    let systemAudioGranted: Bool
    let isCheckingSystemAudioPermission: Bool
    let calendarPermission: ObjectIdentifier
    let calendarSourcesRefresh: SettingsCalendarSourcesRefreshInputs
    let openAITestState: SettingsView.OpenAIConnectionTestState
    let presentationCatalog: ObjectIdentifier
    let anthropicWorkspaceIDDescription: String
    let cotypistState: SettingsCotypistState
    let cotypistModelState: SettingsCotypistModelState
    let cotypistSuggestsRelogin: Bool

    static func == (left: Self, right: Self) -> Bool {
        left.selectedPane.rawValue == right.selectedPane.rawValue
            && left.controlWidth == right.controlWidth
            && left.stacksSettingsControls == right.stacksSettingsControls
            && left.chatGPTSignInError == right.chatGPTSignInError
            && left.focusedIntegerLabel == right.focusedIntegerLabel
            && left.isSigningInChatGPT == right.isSigningInChatGPT
            && left.claudeCodeAuthStatus == right.claudeCodeAuthStatus
            && left.claudeCodeSignInError == right.claudeCodeSignInError
            && left.isShowingInvalidClaudeCodeExecutableAlert == right.isShowingInvalidClaudeCodeExecutableAlert
            && left.isWaitingForClaudeCodeSignIn == right.isWaitingForClaudeCodeSignIn
            && left.isShowingClaudeCodeAdvanced == right.isShowingClaudeCodeAdvanced
            && left.isShowingSummaryOutputAdvanced == right.isShowingSummaryOutputAdvanced
            && left.ownCalendarForms == right.ownCalendarForms
            && left.calendarRender == right.calendarRender
            && left.isShowingMeetingsJump == right.isShowingMeetingsJump
            && left.meetingsJumpRender == right.meetingsJumpRender
            && left.keyOwner == right.keyOwner
            && left.meetingsJumpIndex == right.meetingsJumpIndex
            && left.meetingsJumpCurrent == right.meetingsJumpCurrent
            && left.meetingsJumpTriggerFocused == right.meetingsJumpTriggerFocused
            && left.isPreviewingClip == right.isPreviewingClip
            && left.systemAudioGranted == right.systemAudioGranted
            && left.isCheckingSystemAudioPermission == right.isCheckingSystemAudioPermission
            && left.calendarPermission == right.calendarPermission
            && left.calendarSourcesRefresh == right.calendarSourcesRefresh
            && left.openAITestState == right.openAITestState
            && left.presentationCatalog == right.presentationCatalog
            && left.anthropicWorkspaceIDDescription == right.anthropicWorkspaceIDDescription
            && left.cotypistState == right.cotypistState
            && left.cotypistModelState == right.cotypistModelState
            && left.cotypistSuggestsRelogin == right.cotypistSuggestsRelogin
    }
}

/// The open pane of the Settings page, described again only when an input changes. A step of a
/// resize moves the gutters, the trailing room and the frame around the pane and mostly none of
/// the inputs, so the pane takes its new size in layout and none of its rows is built again. The
/// closure runs in this shell's own body, which is how it reads the pane's observable sources
/// live and is not called at all while the inputs stand.
private struct SettingsPaneShell<Content: View>: View, Equatable {
    let inputs: SettingsPaneInputs
    let counterScope: String
    @ViewBuilder let content: (SettingsPaneInputs) -> Content

    nonisolated static func == (left: Self, right: Self) -> Bool {
        left.inputs == right.inputs
    }

    var body: some View {
        let _ = PerformanceCounters.count(.settingsPaneRuns, scope: counterScope)
        content(inputs)
    }
}

extension PerformanceCounters.Name {
    /// The open pane of the Settings page was described again.
    static let settingsPaneRuns = PerformanceCounters.Name(rawValue: "settingsPaneRuns")
}
