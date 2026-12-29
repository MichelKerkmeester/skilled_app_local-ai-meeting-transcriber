// ───────────────────────────────────────────────────────────────
// MODULE: Chat Settings Inspector
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The settings of one chat, in a side panel at the trailing edge: the meeting context and the
// library search permission right under it, the model and its thinking level, creativity,
// standing instructions and the privacy notice, with Reset and Use for new chats. Every change
// is live for this chat only. The panel follows Untitled UI's slideout menu (a header with a
// title, a scope badge and a close button, a body and a footer of actions) and Base UI's Dialog
// part names, as a non-modal panel: it docks beside the conversation in a wide chat window and
// overlays it in the floating panel or a narrow one.
// MARK: - 1. IMPORTS
import SwiftUI
import TranscriberCore

// MARK: - 2. INSPECTOR
struct ChatSettingsInspector: View {
    /// The chat's own settings, nil when it follows the chat default in every field.
    let settings: MeetingChatSettings?
    /// The settings in force: the chat's over the chat default over the summary settings.
    let requestConfig: AppConfig
    let modelText: String
    let modelGlyph: String
    let pickerSections: [TranscriberActionSection]
    let pickerContext: ChatModelPickerContext
    /// Unique per surface, so the panel and the window each anchor their own picker.
    let surfaceID: String
    let scopeLabel: String
    var scopeGlyph = "calendar"
    let docks: Bool
    let onChange: (MeetingChatSettings?) -> Void
    let onSaveDefault: (MeetingChatSettings?) -> Void
    let onChooseScope: () -> Void
    let onPickerOpenChange: (Bool) -> Void
    let onClose: () -> Void

    private static let instructionsHeight: CGFloat = 86

    @State private var instructions = ""
    @State private var loadedInstructions: String?
    @FocusState private var instructionsFocused: Bool

    private var provider: MeetingSummaryBackendOption {
        MeetingSummaryBackendOption.resolved(requestConfig.meetingSummaryBackend)
    }
    private var model: String { MeetingTextGenerationClient.model(requestConfig) }
    private var efforts: [ReasoningEffort] { ReasoningEffortPolicy.selectableEfforts(for: model) }
    private var effort: ReasoningEffort? {
        ReasoningEffortPolicy.resolvedEffort(for: model, preferred: requestConfig.meetingSummaryReasoningEffort)
    }
    private var pickerHeader: AnyView {
        let name = ChatModelPickerSections.currentName(pickerContext) ?? modelText
        return AnyView(TranscriberModelPickerHeader(label: ChatModelPickerSections.currentLabel, name: name))
    }
    private var selectedPickerID: String? { ChatModelPickerSections.rowID(modelKey: pickerContext.currentKey) }

    var body: some View {
        TranscriberSidePanel(title: ChatCopy.ChatPopoverCopy.inspectorTitle,
                        closeLabel: ChatCopy.ChatPopoverCopy.inspectorCloseLabel,
                        badge: ChatCopy.ChatPopoverCopy.inspectorThisChatBadge,
                        keyCap: "esc",
                        docks: docks,
                        onClose: onClose) {
            contextBlock
            searchBlock
            Rectangle().fill(TranscriberTheme.listBorder).frame(height: TranscriberTheme.hairline).accessibilityHidden(true)
            modelBlock
            if !efforts.isEmpty { thinkingBlock }
            creativityBlock
            instructionsBlock
            privacyBlock
        } footer: {
            footer
        }
        .accessibilityIdentifier(ChatPopoverIdentifiers.inspector)
        .onAppear { loadInstructions() }
        .onDisappear { commitInstructions() }
        .onChange(of: requestConfig.chatInstructions) { _, _ in if !instructionsFocused { loadInstructions() } }
        // Typing is saved a moment after it pauses, so every keystroke does not write the chat.
        .task(id: instructions) {
            guard loadedInstructions != nil, instructions != loadedInstructions else { return }
            try? await Task.sleep(for: .milliseconds(450))
            guard !Task.isCancelled else { return }
            commitInstructions()
        }
    }

    // MARK: - 3. PARTS
    private var contextBlock: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            TranscriberFormSectionHeader(ChatCopy.Common.meetingContext)
            Button(action: onChooseScope) { TranscriberMenuFieldLabel(glyph: scopeGlyph, text: scopeLabel) }
                .buttonStyle(.transcriberPlain)
                .accessibilityIdentifier(ChatPopoverIdentifiers.scope)
                .accessibilityLabel(ChatCopy.Common.meetingContextLabel(scopeLabel))
                .accessibilityHint(ChatCopy.Inspector.chooseScopeHint)
        }
    }

    private var searchBlock: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                Text(ChatCopy.ChatPopoverCopy.searchSavedMeetings)
                    .font(TranscriberTheme.headline())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                Spacer(minLength: TranscriberTheme.spacing8)
                Toggle("", isOn: Binding(
                    get: { requestConfig.chatSearchesLibrary },
                    set: { on in update { $0.searchesLibrary = on } }
                ))
                .labelsHidden()
                .toggleStyle(.transcriberSwitch)
                .accessibilityLabel(ChatCopy.ChatPopoverCopy.searchSavedMeetings)
            }
            Text(ChatCopy.ChatPopoverCopy.searchSavedMeetingsHelp)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var modelBlock: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            TranscriberFormSectionHeader(ChatCopy.Inspector.modelHeader)
            TranscriberMenuTrigger(itemID: "chat.inspector.model." + surfaceID, title: ChatCopy.ChatPopoverCopy.modelForThisChat(modelText),
                              sections: pickerSections, keepsSectionTitles: true,
                              placeholder: ChatModelPickerSections.placeholder, footer: ChatModelPickerSections.footer,
                              width: TranscriberListMetrics.pickerPanelWidth, notice: nil, selectedID: selectedPickerID,
                              header: pickerHeader,
                              onOpen: { onPickerOpenChange(true) }, onClose: { onPickerOpenChange(false) }) {
                TranscriberMenuFieldLabel(glyph: modelGlyph, text: modelText)
            }
            Text(ChatCopy.ChatPopoverCopy.inspectorSummaryNote)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(ChatCopy.ChatPopoverCopy.inspectorSummaryNote)
        }
    }

    private var thinkingBlock: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            TranscriberFormSectionHeader(ChatCopy.Inspector.thinkingHeader, help: ChatCopy.Inspector.thinkingHelp)
            TranscriberMenuTrigger(itemID: "chat.inspector.thinking." + surfaceID, title: ChatCopy.Inspector.thinkingLevel(effort?.label ?? ChatCopy.Inspector.defaultLevel),
                              sections: [TranscriberActionSection(id: "thinking", actions: efforts.map { level in
                                  TranscriberAction(id: level.rawValue, title: level.label,
                                               symbol: "brain", isChosen: level == effort) {
                                      update { $0.reasoningEffort = level.rawValue }
                                  }
                              })],
                              onOpen: { onPickerOpenChange(true) }, onClose: { onPickerOpenChange(false) }) {
                TranscriberMenuFieldLabel(glyph: "brain", text: effort?.label ?? ChatCopy.Inspector.defaultLevel)
            }
        }
    }

    private var creativityBlock: some View {
        let providerDefault = ChatModelPickerSections.providerDefaultTitle
        let customTitle = ChatCopy.Inspector.custom
        let mode = Binding<String>(
            get: { requestConfig.chatCreativity == nil ? providerDefault : customTitle },
            set: { next in
                if next == customTitle {
                    if requestConfig.chatCreativity == nil { update { $0.creativity = ChatCreativity.medium.rawValue } }
                } else {
                    update { $0.creativity = ChatRequestOverlay.providerCreativity }
                }
            }
        )
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            TranscriberFormSectionHeader(ChatCopy.Inspector.creativityHeader)
            TranscriberSegmentedControl(
                options: [providerDefault, customTitle],
                selection: mode,
                accessibilityLabel: ChatCopy.Inspector.creativityHeader,
                selectedKind: .primary,
                title: { $0 },
                unset: { $0 == providerDefault }
            )
            .disabled(ChatCreativityPolicy.unsupportedReason(provider: provider, model: model) != nil)
            // Provider default is a real unset value, so the slider appears only once Custom is chosen.
            if requestConfig.chatCreativity != nil {
                TranscriberSteppedSlider(
                    label: ChatCopy.Inspector.customCreativity,
                    steps: ChatCreativity.allCases.map { .init(value: $0, title: $0.label) },
                    selection: Binding(
                        get: { requestConfig.chatCreativity },
                        set: { value in update { $0.creativity = value?.rawValue } }
                    ),
                    unsetTitle: providerDefault,
                    disabledReason: ChatCreativityPolicy.unsupportedReason(provider: provider, model: model)
                )
            }
            if let reason = ChatCreativityPolicy.unsupportedReason(provider: provider, model: model) {
                Text(reason)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var instructionsBlock: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            TranscriberFormSectionHeader(ChatCopy.Inspector.instructionsHeader, help: ChatCopy.ChatPopoverCopy.inspectorInstructionsHelp, note: ChatCopy.Inspector.optionalNote)
            ZStack(alignment: .topLeading) {
                if instructions.isEmpty {
                    Text(ChatCopy.ChatPopoverCopy.inspectorInstructionsPlaceholder)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textPlaceholder)
                        .padding(TranscriberTheme.spacing6)
                        .padding(.leading, TranscriberTheme.spacing4)
                        .padding(.top, TranscriberTheme.spacing2)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                TextEditor(text: $instructions)
                    .font(TranscriberTheme.callout())
                    .scrollContentBackground(.hidden)
                    .focused($instructionsFocused)
                    .padding(TranscriberTheme.spacing6)
                    .accessibilityLabel(ChatCopy.Inspector.instructionsLabel)
                    .onChange(of: instructionsFocused) { _, focused in if !focused { commitInstructions() } }
            }
            .frame(height: rem(Self.instructionsHeight))
            .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            .overlay {
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                    .strokeBorder(instructionsFocused ? TranscriberTheme.borderStrong : TranscriberTheme.surfaceBorder,
                                  lineWidth: TranscriberTheme.hairline)
                    .allowsHitTesting(false)
            }
        }
    }

    private var privacyBlock: some View {
        TranscriberCallout(Text(ChatCopy.ChatPopoverCopy.inspectorNoWebSearch))
    }

    private var footer: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            Button {
                instructions = requestConfig.chatDefault?.instructions ?? ""
                loadedInstructions = instructions
                onChange(nil)
            } label: {
                TranscriberButtonLabel(ChatCopy.ChatPopoverCopy.resetLabel)
            }
            .buttonStyle(.transcriber(.quiet, size: .regular))
            .disabled(settings == nil && instructions == loadedInstructions)
            .transcriberHelp(ChatCopy.Inspector.followDefaultHelp)
            Spacer(minLength: 0)
            Button {
                commitInstructions()
                onSaveDefault(settingsWithInstructions)
            } label: {
                TranscriberButtonLabel(ChatCopy.ChatPopoverCopy.saveDefaultLabel)
            }
            // Bordered and dim until this chat differs from the default, then filled, as Save is.
            .buttonStyle(.transcriber(canSaveDefault ? .primary : .secondary, size: .regular))
            .disabled(!canSaveDefault)
            .transcriberHelp(ChatCopy.Inspector.saveDefaultHelp)
        }
    }

    // MARK: - 4. CHANGES
    private func update(_ change: (inout MeetingChatSettings) -> Void) {
        var next = settings ?? MeetingChatSettings()
        change(&next)
        onChange(next)
    }

    /// Whether this chat holds something new chats would not start with.
    private var canSaveDefault: Bool {
        Self.canSaveDefault(settings: settingsWithInstructions, chatDefault: requestConfig.chatDefault,
                            provider: provider, model: model)
    }

    static func canSaveDefault(settings: MeetingChatSettings?, chatDefault: MeetingChatSettings?,
                               provider: MeetingSummaryBackendOption, model: String) -> Bool {
        settings != nil && chatDefault != ChatRequestOverlay.defaultForNewChats(
            session: settings, chatDefault: chatDefault, provider: provider, model: model)
    }

    private func loadInstructions() {
        instructions = requestConfig.chatInstructions
        loadedInstructions = instructions
    }

    private var settingsWithInstructions: MeetingChatSettings? {
        guard loadedInstructions != nil else { return settings }
        let trimmed = instructions.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed != requestConfig.chatInstructions else { return settings }
        var next = settings ?? MeetingChatSettings()
        // An explicit empty string suppresses inherited instructions for this chat.
        next.instructions = trimmed
        return next
    }

    private func commitInstructions() {
        guard let loadedInstructions, loadedInstructions != instructions else { return }
        self.loadedInstructions = instructions
        if settingsWithInstructions != settings { onChange(settingsWithInstructions) }
    }
}

// MARK: - 5. SETTINGS TAB CONTENT
/// The chat settings as the Settings tab of a right pane: the same inspector the window
/// docks, fed from the coordinator and the app's config, so a page and the window edit one
/// chat's settings the same way. It docks by definition, so it draws no overlay of its own.
struct ChatSettingsTabContent: View {
    let appState: AppState
    let controller: TranscriberController
    @Bindable var coordinator: MeetingChatCoordinator
    var onChooseScope: () -> Void = {}
    var onClose: () -> Void = {}

    private var requestConfig: AppConfig {
        ChatRequestOverlay.config(base: appState.config, session: coordinator.currentSettings)
    }

    private var requestProvider: MeetingSummaryBackendOption {
        MeetingSummaryBackendOption.resolved(requestConfig.meetingSummaryBackend)
    }

    private var thinkingLabel: String? {
        guard [MeetingSummaryBackendOption.chatGPT.backend, MeetingSummaryBackendOption.openAI.backend].contains(requestConfig.meetingSummaryBackend) else { return nil }
        return ReasoningEffortPolicy.resolvedEffort(for: MeetingTextGenerationClient.model(requestConfig), preferred: requestConfig.meetingSummaryReasoningEffort)?.label
    }

    private var modelName: String {
        ChatModelCatalog.displayName(provider: requestProvider, model: MeetingTextGenerationClient.model(requestConfig), config: requestConfig)
    }

    private var modelText: String {
        ChatPopoverMetrics.modelLine(model: modelName, thinking: thinkingLabel)
    }

    private var scopeLabel: String {
        switch coordinator.scope.selection {
        case .all: return ChatCopy.ScopePicker.allSavedMeetings
        case .folder(let id): return ChatCopy.ScopePicker.folderOnly(appState.folders.first { $0.id == id }?.name ?? ChatCopy.ScopePicker.folder)
        case .meetings(let ids):
            if ids.isEmpty { return coordinator.scopeForRecentMeetingRequest.selection == .all ? ChatCopy.ScopePicker.savedHistory : ChatCopy.ScopePicker.chooseMeetings }
            if ids.count == 1, let source = coordinator.sourceChoices.first(where: { $0.id == ids[0] }) { return source.title }
            return ChatCopy.ScopePicker.selectedMeetings(ids.count)
        }
    }

    private var pickerContext: ChatModelPickerContext {
        let base = appState.config
        let defaultConfig = ChatRequestOverlay.config(base: base, session: nil)
        let defaultProvider = MeetingSummaryBackendOption.resolved(defaultConfig.meetingSummaryBackend)
        return ChatModelPickerContext(
            groups: ChatModelCatalog.groups(config: base, isConnected: { provider in
                provider == requestProvider || controller.canUseSummaryProvider(provider)
            }),
            currentKey: ChatModelCatalog.key(provider: requestProvider, model: MeetingTextGenerationClient.model(requestConfig)),
            defaultKey: ChatModelCatalog.key(provider: defaultProvider, model: MeetingTextGenerationClient.model(defaultConfig)),
            effort: requestConfig.meetingSummaryReasoningEffort,
            creativity: requestConfig.chatCreativity)
    }

    private func setSettings(_ settings: MeetingChatSettings?) {
        let session = coordinator.selectedSessionID
        Task { await coordinator.setSettings(settings, for: session) }
    }

    private func setChatDefault(model choice: ChatModelChoice) {
        var next = appState.config.chatDefault ?? MeetingChatSettings()
        next.backend = choice.provider.backend
        next.model = choice.modelID
        controller.updateConfig { $0.chatDefault = next }
    }

    private func saveChatDefault(_ settings: MeetingChatSettings?) {
        let next = ChatRequestOverlay.defaultForNewChats(session: settings, chatDefault: appState.config.chatDefault,
                                                         provider: requestProvider,
                                                         model: MeetingTextGenerationClient.model(requestConfig))
        controller.updateConfig { $0.chatDefault = next }
    }

    var body: some View {
        let context = pickerContext
        let actions = ChatModelPickerActions(
            choose: { choice in setSettings(ChatRequestOverlay.choosing(choice, in: coordinator.currentSettings)) },
            makeDefault: { choice in setChatDefault(model: choice) },
            setEffort: { choice, effort in
                var next = ChatRequestOverlay.choosing(choice, in: coordinator.currentSettings)
                next.reasoningEffort = effort.rawValue
                setSettings(next)
            },
            setCreativity: { choice, value in
                setSettings(ChatRequestOverlay.choosing(choice, creativity: value, in: coordinator.currentSettings))
            },
            openChatSettings: { },
            connectProvider: {
                controller.openSettings(.pane(.meetings), anchor: SettingsSearchIndex.anchor("Meeting summaries"), source: "Chat")
            })
        return ChatSettingsInspector(
            settings: coordinator.currentSettings,
            requestConfig: requestConfig,
            modelText: modelText,
            modelGlyph: ChatModelCatalog.glyph(for: requestProvider),
            pickerSections: ChatModelPickerSections.make(context, actions: actions),
            pickerContext: context,
            surfaceID: "page",
            scopeLabel: scopeLabel,
            scopeGlyph: MeetingChatScopePresentation.fieldGlyph(coordinator.scope),
            docks: true,
            onChange: { next in
                let session = coordinator.selectedSessionID
                Task { await coordinator.setSettings(next, for: session) }
            },
            onSaveDefault: saveChatDefault,
            onChooseScope: onChooseScope,
            onPickerOpenChange: { _ in },
            onClose: onClose)
            .id(coordinator.selectedSessionID)
    }
}
