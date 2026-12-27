// ───────────────────────────────────────────────────────────────
// MODULE: Mistral Connection Settings
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The one place the Mistral key is pasted, checked and removed. Dictation, live text and the
// final transcript of meetings all use this connection.
// MARK: - 1. IMPORTS
import SwiftUI
import TranscriberCore

// MARK: - 2. COPY


/// Lengths of the connection section and the form fields, scaled by the zoom where they are read.
private enum MistralSettingsMetrics {
    static var dotSide: CGFloat { rem(6) }
    /// What a field holds inside its face, so every field of the form ends up one height.
    static var fieldContentHeight: CGFloat { rem(18) }
}

// MARK: - 3. CHOICE HINTS
extension TranscriberController {
    /// The line under a Mistral choice in Settings: that it sends audio, and what is missing.
    var mistralChoiceHint: TranscriberSetting.ChoiceHint {
        switch mistralAvailability {
        case .notConnected:
            return .init(detail: "\(SettingsCopy.Mistral.sendsAudio). \(SettingsCopy.Mistral.notConnected)",
                         fixTitle: SettingsCopy.Mistral.connectTitle,
                         fix: { [weak self] in self?.showMistralConnection() })
        case .blocked(let reason): return .init(detail: reason)
        case .ready, .notDownloaded: return .init(detail: SettingsCopy.Mistral.sendsAudio)
        }
    }

    func downloadChoiceHint(role: String? = nil, _ fix: @escaping () -> Void) -> TranscriberSetting.ChoiceHint {
        let detail = [role, MeetingModelAvailability.notDownloaded.reason].compactMap { $0 }.joined(separator: ". ")
        return .init(detail: detail, fixTitle: SettingsCopy.Mistral.downloadTitle, fix: fix)
    }
}

// MARK: - 4. USES
/// What one of the three uses has now.
struct MistralUseStatus: Equatable, Identifiable {
    let use: MistralUse
    let isOn: Bool
    /// The name of the model the use has now.
    let current: String

    var id: MistralUse { use }

    /// In the order the section lists them, from the stored choices and the models on this Mac.
    static func all(config: AppConfig, dictationModel: String, meetingModel: String) -> [MistralUseStatus] {
        MistralUse.allCases.map { use in
            let current: String
            switch use {
            case .dictation:
                switch config.resolvedDictationProvider {
                case .local: current = dictationModel
                case .openAI: current = DictationProvider.openAI.label
                case .mistral: current = MistralTranscription.realtimeModelLabel
                }
            case .live: current = config.defaultMeetingLiveModel.label
            case .final:
                if config.usesMistral(.final) {
                    current = MistralTranscription.fileModelLabel
                } else if config.enableLiveStreamingPartials,
                          config.resolvedMeetingLiveCaptionBackend.producesFinalTranscript {
                    current = config.defaultMeetingLiveModel.label
                } else {
                    current = meetingModel
                }
            }
            return MistralUseStatus(use: use, isOn: config.usesMistral(use), current: current)
        }
    }
}

// MARK: - 5. CONNECTION SECTION
/// Plain values in, actions out, so each state can be drawn without a controller.
struct MistralConnectionSection: View {
    let apiKey: String
    let languages: [String]
    let state: MistralConnectionState
    var isPrivateMode = false
    var onKey: (String) -> Void = { _ in }
    var onLanguages: ([String]) -> Void = { _ in }
    var onTest: () -> Void = {}
    var onRemove: () -> Void = {}
    /// A typed key that could not be saved. The field keeps showing it.
    var unsavedKey = ""
    var uses: [MistralUseStatus] = []
    /// The consent question that is open anywhere, by the place that raised it.
    var consentID: String?
    var waitingUses: Set<MistralUse> = []
    var refusedUse: MistralUse?
    var onConnect: (String) -> Void = { _ in }
    var onUse: (MistralUse, Bool) -> Void = { _, _ in }
    var onConsent: () -> Void = {}
    var onDecline: () -> Void = {}
    var onPrivacyOff: () -> Void = {}
    @State private var isConfirmingRemoval = false
    /// What the field holds while it is being edited.
    @State private var draft: String? = nil
    @State private var keyField = SecureFieldHandle()

    private var hasKey: Bool { !apiKey.isEmpty }
    private var shownKey: String { unsavedKey.isEmpty ? apiKey : unsavedKey }
    private var typedKey: String { (draft ?? shownKey).trimmingCharacters(in: .whitespacesAndNewlines) }
    /// A new key can be connected while the check of the old one still runs. In Privacy mode
    /// the saved key alone cannot connect, because connecting it would test a key Privacy
    /// mode holds back, so only a newly typed key can be saved there.
    private var canConnect: Bool {
        !typedKey.isEmpty && (state != .testing || typedKey != apiKey)
            && !(isPrivateMode && typedKey == apiKey)
    }

    /// The click on a button leaves the cursor in the field, so the edit is ended here. Without
    /// that the field would save its text again later, also after Remove.
    private func connect() {
        guard canConnect else { return }
        onConnect(typedKey)
        keyField.endEditing()
    }

    var body: some View {
        SettingsGroup(title: SettingsCopy.Mistral.heading,
                      anchor: SettingsSearchIndex.anchor(SettingsCopy.Mistral.heading)) {
            SettingsCardBlock(inset: SettingsFormMetrics.cardBlockCompactInset) {
                SettingsNote(SettingsCopy.Mistral.intro)
            }
            SettingsRow(label: SettingsCopy.Mistral.keyTitle, description: SettingsCopy.Mistral.keyDetail) {
                HStack(spacing: TranscriberTheme.spacing8) {
                    PastableSecureField(text: shownKey, placeholder: SettingsCopy.Mistral.pasteKey, commitsOnEndEditing: true,
                                        onChange: onKey, drawsBezel: false, onDraft: { draft = $0 },
                                        onSubmit: connect, handle: keyField)
                        .settingsFieldChrome()
                    button(SettingsCopy.Mistral.connectTitle,
                           isPrivateMode || (state == .connected && typedKey == apiKey) ? .secondary : .primary, connect)
                        .disabled(!canConnect)
                        .fixedSize()
                }
            }
            .onChange(of: shownKey) { _, _ in draft = nil }
            if case .failed(let message) = state {
                SettingsNote(SettingsCopy.Mistral.failureNote(message), tone: .error)
                    .padding(.horizontal, rem(SettingsFormMetrics.formRowInset))
                    .padding(.bottom, TranscriberTheme.spacing4)
            }
            SettingsDivider()
            connectionRow
            if isPrivateMode {
                SettingsDivider()
                SettingsRow(label: SettingsCopy.Mistral.privacyTitle, description: SettingsCopy.Mistral.privacyDetail,
                            descriptionTone: .warning, controlWidth: nil) {
                    button(SettingsCopy.Mistral.privacyOff, .secondary, onPrivacyOff)
                        .accessibilityLabel(SettingsCopy.Mistral.privacyOffLabel)
                }
                .id(SettingsSearchIndex.anchor(SettingsCopy.Mistral.privacyTitle))
            }
            if hasKey {
                ForEach(uses) { useRows($0) }
            }
            if hasKey {
                SettingsDivider()
                SettingsRow(label: SettingsCopy.Mistral.languagesTitle, description: SettingsCopy.Mistral.languagesDetail) {
                    MistralLanguageChecklist(selected: languages, onChange: onLanguages)
                }
                .id(SettingsSearchIndex.anchor(SettingsCopy.Mistral.languagesTitle))
                if let problem = SettingsCopy.Mistral.invalidLanguages(languages) {
                    SettingsNote(problem, tone: .warning)
                        .padding(.horizontal, rem(SettingsFormMetrics.formRowInset))
                        .padding(.bottom, TranscriberTheme.spacing4)
                }
            }
        }
        .confirmationDialog(SettingsCopy.Mistral.removeTitle, isPresented: $isConfirmingRemoval) {
            Button(SettingsCopy.Mistral.remove, role: .destructive, action: onRemove)
            Button(SettingsCopy.Common.cancel, role: .cancel) {}
        } message: {
            Text(SettingsCopy.Mistral.removeDetail)
        }
    }

    /// One use with its switch, and the consent question under the switch that raised it.
    @ViewBuilder
    private func useRows(_ status: MistralUseStatus) -> some View {
        let isAsking = consentID == status.use.consentID
        let isWaiting = waitingUses.contains(status.use) && consentID != nil
        let isRefused = refusedUse == status.use
        SettingsDivider()
        SettingsRow(label: SettingsCopy.Mistral.useTitle(status.use),
                    description: isWaiting ? SettingsCopy.Mistral.consentWaiting
                        : isRefused ? SettingsCopy.Mistral.finishDictation : SettingsCopy.Mistral.useDetail(status),
                    descriptionTone: isWaiting || isRefused ? .warning : .helper,
                    controlWidth: nil) {
            Toggle(SettingsCopy.Mistral.useSwitch(status.use),
                   isOn: Binding(get: { status.isOn }, set: { onUse(status.use, $0) }))
                .labelsHidden()
                .toggleStyle(.transcriberSwitch)
                // Privacy mode still lets a use go back to this Mac.
                .disabled(isPrivateMode && !status.isOn)
        }
        if isAsking {
            MistralConsentNotice(onConfirm: onConsent, onCancel: onDecline)
        }
    }

    /// One line wherever it fits. In a column too narrow for the label beside the state and both
    /// buttons, they go under the label, and the state goes over its buttons if it has to.
    private var connectionRow: some View {
        ViewThatFits(in: .horizontal) {
            SettingsRow(label: SettingsCopy.Mistral.connectionTitle, controlWidth: nil) { statusLine }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                Text(SettingsCopy.Mistral.connectionTitle)
                    .font(TranscriberTheme.headline())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .frame(minHeight: SettingsLayout.firstLineHeight, alignment: .leading)
                    .padding(.top, SettingsFormMetrics.rowVerticalPadding)
                ViewThatFits(in: .horizontal) {
                    statusLine
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                        statusState
                        HStack(spacing: TranscriberTheme.spacing8) { statusButtons }
                    }
                }
                .padding(.bottom, TranscriberTheme.spacing8)
            }
        }
    }

    private var statusLine: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            statusState
            statusButtons
        }
    }

    /// The spinner and its word stay on one line also where the buttons go under them.
    private var statusState: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            if hasKey {
                stateLabel
            } else {
                label(SettingsCopy.Mistral.notConnected, dot: TranscriberTheme.textTertiary, ink: TranscriberTheme.textSecondary)
            }
        }
    }

    @ViewBuilder
    private var statusButtons: some View {
        if hasKey {
            button(state == .connected ? SettingsCopy.Mistral.testAgain : SettingsCopy.Mistral.test, .secondary, onTest)
                .disabled(state == .testing || isPrivateMode)
            button(SettingsCopy.Mistral.remove, .destructive) {
                // A typed key is saved now, so nothing is left to come back after the removal.
                if !typedKey.isEmpty { keyField.endEditing() }
                isConfirmingRemoval = true
            }
        }
    }

    @ViewBuilder
    private var stateLabel: some View {
        switch state {
        case .idle:
            label(SettingsCopy.Mistral.notTested, dot: TranscriberTheme.textTertiary, ink: TranscriberTheme.textSecondary)
        case .testing:
            ProgressView().transcriberSpinner()
            Text(SettingsCopy.Mistral.testing)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textSecondary)
        case .connected:
            label(SettingsCopy.Mistral.connected, dot: TranscriberTheme.success, ink: TranscriberTheme.successText)
        case .failed:
            label(SettingsCopy.Mistral.failed, dot: TranscriberTheme.destructiveText, ink: TranscriberTheme.destructiveText)
        }
    }

    private func label(_ text: String, dot: Color, ink: Color) -> some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            Circle().fill(dot).frame(width: MistralSettingsMetrics.dotSide, height: MistralSettingsMetrics.dotSide)
                .accessibilityHidden(true)
            Text(text).font(TranscriberTheme.captionMedium()).foregroundStyle(ink).lineLimit(1)
        }
    }

    private func button(_ title: String, _ role: TranscriberButtonStyle.Kind, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { TranscriberButtonLabel(title) }
            .buttonStyle(.transcriber(role, size: .regular))
    }
}

// MARK: - 6. LANGUAGES CHECKLIST
/// The choices behind the checklist, kept apart from the view so they can be checked.
enum MistralLanguageChoices {
    static let limit = MistralTranscription.maximumCandidateLanguages

    static func name(_ code: String) -> String { MeetingModelLanguages.name(code) }

    /// The codes to list: what is already chosen but unknown, so it can be unticked, then every
    /// language of the file model by its English name. The filter matches a name or a code.
    static func listed(selected: [String], matching query: String = "") -> [String] {
        let unknown = selected.filter { !MistralTranscription.fileLanguages.contains($0) }
        let known = MistralTranscription.fileLanguages.sorted { name($0) < name($1) }
        let typed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !typed.isEmpty else { return unknown + known }
        return (unknown + known).filter {
            name($0).localizedCaseInsensitiveContains(typed) || $0.localizedCaseInsensitiveContains(typed)
        }
    }

    /// An unticked language waits while five are chosen.
    static func isBlocked(_ code: String, selected: [String]) -> Bool {
        !selected.contains(code) && selected.count >= limit
    }

    static func toggled(_ code: String, in selected: [String]) -> [String] {
        if selected.contains(code) { return selected.filter { $0 != code } }
        return isBlocked(code, selected: selected) ? selected : selected + [code]
    }

    static func summary(_ selected: [String]) -> String {
        selected.isEmpty ? SettingsCopy.Mistral.chooseLanguages : selected.map(name).joined(separator: ", ")
    }

    /// The summary's forms from longest to shortest, each of whole names only, so the field shows
    /// the longest that fits and never cuts a name.
    static func fittingSummaries(_ selected: [String]) -> [String] {
        guard !selected.isEmpty else { return [summary(selected)] }
        let names = selected.map(name)
        return stride(from: names.count, through: 1, by: -1).map { count in
            names.prefix(count).joined(separator: ", ") + (count < names.count ? ", …" : "")
        }
    }

    /// The checklist as the shared panel draws it. The panel keeps the rows it was opened with,
    /// so each tick saves and then hands it fresh ones, which greys the others at the limit. The
    /// header is always there, so the rows keep their place when its words change.
    @MainActor
    static func sections(
        selected: [String], onChange: @escaping ([String]) -> Void,
        refresh: @escaping @MainActor ([TranscriberActionSection]) -> Void = {
            TranscriberMenuPanelHost.shared.replaceRootSections($0)
        }
    ) -> [TranscriberActionSection] {
        let actions = listed(selected: selected).map { code in
            var action = TranscriberAction(id: "mistral.language.\(code)", title: name(code), symbol: "")
            let blocked = isBlocked(code, selected: selected)
            action.mark = selected.contains(code) ? .on : .off
            action.isEnabled = !blocked
            action.valueText = blocked ? SettingsCopy.Mistral.languageBlocked : nil
            action.searchTerms = code
            action.highlightsQuery = true
            action.perform = {
                let next = toggled(code, in: selected)
                onChange(next)
                refresh(sections(selected: next, onChange: onChange, refresh: refresh))
            }
            return action
        }
        let title = selected.count >= limit ? SettingsCopy.Mistral.languageLimit : SettingsCopy.Mistral.languageAllowance
        return [TranscriberActionSection(id: "mistral.languages", title: title, actions: actions,
                                         kind: .checkbox, staysOpen: true, isSearchable: true)]
    }
}

/// The languages by full name, ticked in the shared panel. Each tick saves at once.
private struct MistralLanguageChecklist: View {
    let selected: [String]
    let onChange: ([String]) -> Void
    @Environment(\.transcriberLooksEnabled) private var looksEnabled

    /// Wide enough for the header that says how to get past the limit.
    private static let panelWidth: CGFloat = 340

    var body: some View {
        TranscriberMenuTrigger(itemID: "mistral.languages", title: SettingsCopy.Mistral.languagesTitle,
                               sections: MistralLanguageChoices.sections(selected: selected, onChange: onChange),
                               keepsSectionTitles: true, placeholder: SettingsCopy.Mistral.filterLanguages,
                               width: Self.panelWidth, queryLabel: SettingsCopy.Mistral.filterLanguages,
                               emptyMessage: SettingsCopy.Mistral.noMatchingLanguage, variant: .listWithField) {
            HStack(spacing: TranscriberTheme.spacing8) {
                // As many whole names as fit. The row's description says why no more can be
                // chosen, and hover shows the whole list.
                ViewThatFits(in: .horizontal) {
                    ForEach(MistralLanguageChoices.fittingSummaries(selected), id: \.self) { text in
                        Text(text).lineLimit(1).truncationMode(.tail)
                    }
                }
                .font(TranscriberTheme.callout())
                .foregroundStyle(selected.isEmpty || !looksEnabled ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                TranscriberIcon(.caretUpDown, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .accessibilityHidden(true)
            }
            // The one field face every field of the form wears, at the key field's height, so this
            // menu reads as the field beside it. The ring shows for the keyboard, as on the pop-up
            // buttons.
            .frame(height: MistralSettingsMetrics.fieldContentHeight)
            .transcriberFieldFace(showsForPointer: false)
        }
        .help(MistralLanguageChoices.summary(selected))
        .accessibilityValue(MistralLanguageChoices.summary(selected))
    }
}

extension View {
    /// A native key, address or model field without its own bezel, in the one field face every
    /// field of a form wears, so the key, address and language fields read as one kind of control.
    /// A pasted field passes its bridged focus here, so its ring is the shared one.
    func settingsFieldChrome(isFocused: Bool? = nil) -> some View {
        frame(height: MistralSettingsMetrics.fieldContentHeight).transcriberFieldFace(isFocused: isFocused)
    }

    /// The form's centred column, for a page part that stands beside a wider one.
    func settingsFormColumn() -> some View {
        frame(maxWidth: SettingsPageMetrics.formWidth, alignment: .leading)
            .frame(maxWidth: .infinity)
    }
}

// MARK: - 7. LIVE SECTION
/// The section wired to the app, so the settings page adds one line.
struct MistralConnectionSettings: View {
    let controller: TranscriberController
    let appState: AppState

    var body: some View {
        MistralConnectionSection(
            apiKey: appState.config.mistralAPIKey, languages: appState.config.mistralLanguages,
            state: appState.meetingModels.connection, isPrivateMode: appState.privateMode,
            onKey: { controller.setMistralAPIKey($0) },
            onLanguages: { codes in controller.updateConfig { $0.mistralLanguages = codes } },
            onTest: controller.testMistralConnection, onRemove: controller.removeMistralConnection,
            unsavedKey: appState.meetingModels.unsavedMistralKey,
            uses: MistralUseStatus.all(config: appState.config, dictationModel: appState.selectedBackend.label,
                                       meetingModel: appState.selectedMeetingTranscriptionBackend.label),
            consentID: appState.meetingModels.consentSettingID,
            waitingUses: appState.meetingModels.usesAwaitingConsent,
            refusedUse: appState.meetingModels.refusedMistralUse,
            onConnect: controller.connectMistral,
            onUse: { use, isOn in
                switch use {
                case .dictation: controller.setMistralUse(dictation: isOn)
                case .live: controller.setMistralUse(live: isOn)
                case .final: controller.setMistralUse(final: isOn)
                }
            },
            onConsent: controller.confirmHostedSetting, onDecline: controller.declineHostedSetting,
            onPrivacyOff: { controller.setPrivateMode(false) }
        )
    }
}

// MARK: - 8. CONSENT NOTICE
/// The one question under a setting that would send audio for the first time, with its two
/// answers inside the card that asks it.
struct MistralConsentNotice: View {
    var onConfirm: () -> Void = {}
    var onCancel: () -> Void = {}

    var body: some View {
        // A neutral box: the question asks for a choice and reports no state, so no hue inks it.
        // Both answers keep the same weight and end on the box's inner edge. In a column too
        // narrow for the pair, one stands under the other.
        let shape = RoundedRectangle(cornerRadius: TranscriberTheme.cornerPanel)
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
                TranscriberIcon(.cloud, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                    Text(MeetingCopy.Model.consentPageTitle)
                        .font(TranscriberTheme.captionSemibold())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(MeetingCopy.Model.consentYesDetail)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: TranscriberTheme.spacing8) { answers }
                VStack(alignment: .trailing, spacing: TranscriberTheme.spacing8) { answers }
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(TranscriberTheme.spacing12)
        .background(TranscriberTheme.backgroundRaised, in: shape)
        .overlay {
            shape.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
        .padding(.vertical, TranscriberTheme.spacing8)
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private var answers: some View {
        answer(MeetingCopy.Model.consentYesTitle, action: onConfirm)
        answer(MeetingCopy.Model.consentNoTitle, action: onCancel)
    }

    private func answer(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { TranscriberButtonLabel(title) }
            .buttonStyle(.transcriber(.secondary, size: .regular))
            .fixedSize()
    }
}

/// Shows the question only under the row whose hosted choice is waiting.
struct MistralConsentRow: View {
    let settingID: String
    let controller: TranscriberController
    let appState: AppState

    var body: some View {
        if appState.meetingModels.consentSettingID == settingID {
            MistralConsentNotice(onConfirm: controller.confirmHostedSetting,
                                 onCancel: controller.declineHostedSetting)
        }
    }
}
