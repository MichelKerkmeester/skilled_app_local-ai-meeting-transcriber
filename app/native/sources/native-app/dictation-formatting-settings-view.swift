// ───────────────────────────────────────────────────────────────
// MODULE: Dictation Formatting Settings View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import SwiftUI
import TranscriberCore

// MARK: - 2. FORMATTING SETTINGS VIEW
struct DictationFormattingSettingsView: View {
    let appState: AppState
    let controller: TranscriberController
    @State private var usage: [InsightsUsage] = []
    @State private var loadFailed = false
    @State private var expandedAppIDs: Set<String> = []
    @State private var templateToSave: DictationAppFormattingRule?
    private let suggestionPreferences = DictationFormattingSuggestionPreferences.shared

    private var visibleRules: [DictationAppFormattingRule] {
        appState.config.dictationAppFormattingRules.filter {
            $0.formatting != .unchanged || expandedAppIDs.contains($0.bundleID)
        }
    }

    private var suggestions: [DictationFormattingSuggestion] {
        Array(DictationFormattingSuggestion.ranked(usage: usage,
            excluding: visibleRules, dismissed: suggestionPreferences.dismissed).prefix(5))
    }

    /// The rows of the App formatting group. The group around them is the Settings group's own, and
    /// the explanation that belongs under the group is `DictationFormattingFootnote`.
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SettingsCardBlock(inset: SettingsFormMetrics.cardBlockCompactInset) {
                SettingsNote(DictationsCopy.Formatting.setStyleNote)
            }

            ForEach(visibleRules) { rule in
                if rule.id != visibleRules.first?.id { SettingsDivider() }
                appRow(rule)
            }

            if !suggestions.isEmpty {
                if !visibleRules.isEmpty { SettingsDivider() }
                SettingsCardBlock(inset: SettingsFormMetrics.cardBlockCompactInset) {
                    Text(DictationsCopy.Formatting.mostUsedApps)
                        .font(TranscriberTheme.captionSemibold())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                    SettingsNote(DictationsCopy.Formatting.mostUsedNote)
                }
                ForEach(suggestions) { suggestion in
                    if suggestion.id != suggestions.first?.id { SettingsDivider() }
                    suggestionRow(suggestion)
                }
            }

            if !visibleRules.isEmpty || !suggestions.isEmpty { SettingsDivider() }
            SettingsRow(label: "", description: emptyMessage, controlWidth: nil) {
                formButton(DictationsCopy.Formatting.addApp) {
                    NewFeatureDiscovery.shared.markUsed(.appFormatting)
                    controller.chooseDictationFormattingApp(onChoose: beginEditing)
                }
            }

            if !appState.config.dictationFormattingTemplates.isEmpty {
                SettingsDivider()
                templatesRow
            }
        }
        .task {
            do { usage = try await controller.insightsSnapshot(range: .thirtyDays).appUsage }
            catch { loadFailed = true }
        }
        .sheet(item: $templateToSave) { rule in
            DictationFormattingTemplateSheet(controller: controller, rule: rule)
        }
        .onChange(of: appState.config.dictationAppFormattingRules.map(\.bundleID)) { oldIDs, newIDs in
            let currentIDs = Set(newIDs)
            expandedAppIDs.formIntersection(currentIDs)
            expandedAppIDs.formUnion(currentIDs.subtracting(oldIDs))
        }
    }

    /// Said beside Add app while there is no app and no suggestion to show.
    private var emptyMessage: String? {
        guard suggestions.isEmpty, visibleRules.isEmpty else { return nil }
        return loadFailed ? DictationsCopy.Formatting.usageFailed
            : DictationsCopy.Formatting.chooseApp
    }

    private func appRow(_ rule: DictationAppFormattingRule) -> some View {
        DisclosureGroup(isExpanded: expansion(for: rule.bundleID)) {
            VStack(alignment: .leading, spacing: 0) {
                control(DictationsCopy.Formatting.templateLabel, id: "dictation_format_preset_" + rule.bundleID,
                    description: templateDescription(rule.formatting))
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
                    Text(DictationsCopy.Formatting.preview).font(TranscriberTheme.metadata()).foregroundStyle(TranscriberTheme.textSecondary)
                    Text(rule.formatting.apply(to: DictationFormattingTemplate.previewText))
                        .font(TranscriberTheme.callout())
                        .textSelection(.enabled)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(TranscriberTheme.spacing12)
                .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))

                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 0) {
                        control(DictationsCopy.Formatting.capitalization, id: "dictation_format_case_" + rule.bundleID,
                            description: DictationsCopy.Formatting.capitalizationDetail)
                        SettingsDivider()
                        control(DictationsCopy.Formatting.finalPeriod, id: "dictation_format_period_" + rule.bundleID,
                            description: DictationsCopy.Formatting.finalPeriodDetail)
                        formButton(DictationsCopy.Formatting.saveAsTemplate) { templateToSave = rule }
                            .disabled(rule.formatting == .unchanged)
                            .padding(.bottom, TranscriberTheme.spacing12)
                    }
                } label: {
                    disclosureLabel(DictationsCopy.Formatting.customizeStyle)
                }
                .disclosureGroupStyle(TranscriberDisclosureStyle(metric: { rem($0) }, showsHoverPlate: true,
                                                                rowInset: SettingsFormMetrics.formRowInset))

                formButton(DictationsCopy.Formatting.removeApp, kind: .destructive) {
                    controller.removeDictationFormattingApp(bundleID: rule.bundleID)
                }
                .accessibilityLabel(DictationsCopy.Formatting.removeFormattingFor(rule.appName))
                .padding(.bottom, TranscriberTheme.spacing12)
            }
        } label: {
            HStack(spacing: TranscriberTheme.spacing12) {
                TargetApplicationIconView(appName: rule.appName, bundleIdentifier: rule.bundleID, size: TranscriberTheme.glyphDisplay)
                    .accessibilityHidden(true)
                Text(rule.appName)
                    .font(TranscriberTheme.headline())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                Spacer()
                Text(DictationFormattingTemplate.selected(for: rule,
                    saved: appState.config.dictationFormattingTemplates)?.name ?? DictationsCopy.Formatting.custom)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textSecondary)
            }
            .frame(minHeight: rem(SettingsFormMetrics.rowHeight) - TranscriberTheme.hairline)
        }
        .disclosureGroupStyle(TranscriberDisclosureStyle(metric: { rem($0) }, showsHoverPlate: true,
                                                        rowInset: SettingsFormMetrics.formRowInset))
    }

    private func suggestionRow(_ suggestion: DictationFormattingSuggestion) -> some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            TargetApplicationIconView(appName: suggestion.appName, bundleIdentifier: suggestion.bundleID, size: TranscriberTheme.glyphDisplay)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: rem(SettingsFormMetrics.descriptionSpacing)) {
                Text(suggestion.appName)
                    .font(TranscriberTheme.headline())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                SettingsNote(DictationsCopy.Formatting.dictations(suggestion.sessions) + (suggestion.suggestsLowercaseChat
                    ? DictationsCopy.Formatting.lowercaseChatSuggestion : ""))
            }
            formButton(DictationsCopy.Formatting.customize) {
                beginEditing(bundleID: suggestion.bundleID, name: suggestion.appName)
            }
            .accessibilityLabel(DictationsCopy.Formatting.customizeIn(suggestion.appName))
            Button {
                suggestionPreferences.dismiss(suggestion.bundleID)
                NewFeatureDiscovery.shared.markUsed(.appFormatting)
            } label: {
                TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textSecondary)
            }
            .buttonStyle(.transcriberIcon(size: .regular))
            .transcriberHelp(DictationsCopy.Formatting.dismissSuggestion)
            .accessibilityLabel(DictationsCopy.Formatting.dismissSuggestionFor(suggestion.appName))
        }
        .padding(.horizontal, rem(SettingsFormMetrics.formRowInset))
        .padding(.vertical, TranscriberTheme.spacing12)
    }

    private var templatesRow: some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 0) {
                SettingsNote(DictationsCopy.Formatting.removingTemplateNote)
                    .padding(.bottom, TranscriberTheme.spacing8)
                ForEach(appState.config.dictationFormattingTemplates) { template in
                    SettingsDivider()
                    SettingsRow(label: template.name,
                        description: template.formatting.apply(to: DictationFormattingTemplate.previewText),
                        controlWidth: nil) {
                        formButton(DictationsCopy.Formatting.remove, kind: .destructive) {
                            controller.removeDictationFormattingTemplate(id: template.id)
                        }
                        .accessibilityLabel(DictationsCopy.Formatting.removeTemplate(template.name))
                    }
                }
            }
        } label: {
            disclosureLabel(DictationsCopy.Formatting.myTemplates(appState.config.dictationFormattingTemplates.count))
        }
        .disclosureGroupStyle(TranscriberDisclosureStyle(metric: { rem($0) }, showsHoverPlate: true,
                                                        rowInset: SettingsFormMetrics.formRowInset))
    }

    /// A folded row of the card: as high as a setting row, with its caret on the right text edge.
    private func disclosureLabel(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(TranscriberTheme.headline())
                .foregroundStyle(TranscriberTheme.textPrimary)
            Spacer()
        }
        .frame(minHeight: rem(SettingsFormMetrics.rowHeight) - TranscriberTheme.hairline)
    }

    private func formButton(_ title: String, kind: TranscriberButtonStyle.Kind = .secondary,
                            action: @escaping () -> Void) -> some View {
        Button(role: kind == .destructive ? .destructive : nil, action: action) { TranscriberButtonLabel(title) }
            .buttonStyle(.transcriber(kind, size: .regular))
            .fixedSize()
    }

    private func beginEditing(bundleID: String, name: String) {
        NewFeatureDiscovery.shared.markUsed(.appFormatting)
        controller.addDictationFormattingApp(bundleID: bundleID, name: name)
        expandedAppIDs.insert(bundleID)
    }

    private func expansion(for bundleID: String) -> Binding<Bool> {
        Binding(
            get: { expandedAppIDs.contains(bundleID) },
            set: { isExpanded in
                NewFeatureDiscovery.shared.markUsed(.appFormatting)
                if isExpanded { expandedAppIDs.insert(bundleID) }
                else {
                    expandedAppIDs.remove(bundleID)
                    if appState.config.dictationAppFormattingRules.first(where: { $0.bundleID == bundleID })?.formatting == .unchanged {
                        controller.removeDictationFormattingApp(bundleID: bundleID)
                    }
                }
            }
        )
    }

    private func templateDescription(_ formatting: DictationAppFormatting) -> String {
        switch formatting.preset {
        case "unchanged": DictationsCopy.Formatting.unchangedDetail
        case "lowercase_chat": DictationsCopy.Formatting.lowercaseChatDetail
        case "no_final_period": DictationsCopy.Formatting.noFinalPeriodDetail
        default: DictationsCopy.Formatting.defaultDetail
        }
    }

    private func control(_ label: String, id: String, description: String? = nil) -> some View {
        SettingsRow(label: label, description: description) {
            TranscriberSettingControl(controller: controller, id: id)
        }
    }
}

// MARK: - 3. FOOTNOTE
/// What formatting does and does not change, set under the App formatting group.
struct DictationFormattingFootnote: View {
    let rules: [DictationAppFormattingRule]

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            SettingsNote(DictationsCopy.Formatting.footnote)
            if !DictationAppFormattingRule.activeRules(rules).isEmpty {
                SettingsNote(DictationsCopy.Formatting.activeFootnote)
            }
        }
        .padding(.top, rem(SettingsFormMetrics.cardHeadingBottomSpacing))
        .padding(.horizontal, rem(SettingsFormMetrics.cardHeadingInset))
    }
}

// MARK: - 4. TEMPLATE SHEET
struct DictationFormattingTemplateSheet: View {
    let controller: TranscriberController
    let rule: DictationAppFormattingRule
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var errorMessage: String?
    @FocusState private var nameFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
                Text(DictationsCopy.Formatting.sheetTitle).font(TranscriberTheme.font(.title2))
                Text(DictationsCopy.Formatting.sheetDetail)
                    .font(TranscriberTheme.font(.callout)).foregroundStyle(TranscriberTheme.textSecondary)
                TextField("", text: $name)
                    .textFieldStyle(.plain)
                    .focused($nameFocused)
                    .transcriberField(DictationsCopy.Formatting.templateName, value: name, isFocused: nameFocused)
                Text(rule.formatting.apply(to: DictationFormattingTemplate.previewText))
                    .font(TranscriberTheme.font(.callout))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(TranscriberTheme.spacing12)
                    .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
                if let errorMessage {
                    SettingsNote(errorMessage, tone: .error)
                }
            }
            .padding(TranscriberTheme.spacing24)
            TranscriberSheetFooter(height: 50, horizontalPadding: TranscriberTheme.spacing24) {
                Spacer(minLength: 0)
                Button { dismiss() } label: { TranscriberSheetActionLabel(DictationsCopy.cancel) }
                    .buttonStyle(.transcriber(.quiet, size: .regular))
                    .keyboardShortcut(.cancelAction)
                Button {
                    do {
                        try controller.saveDictationFormattingTemplate(name: name, from: rule)
                        dismiss()
                    } catch { errorMessage = error.localizedDescription }
                } label: { TranscriberSheetActionLabel(DictationsCopy.Formatting.saveTemplate) }
                    .buttonStyle(.transcriber(.primary, size: .regular))
                    .keyboardShortcut(.defaultAction)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .frame(width: DictationFormattingMetrics.templateSheetWidth)
        .background(TranscriberTheme.backgroundBase)
    }
}

/// Lengths of the formatting sheets, scaled by the zoom where they are read.
private enum DictationFormattingMetrics {
    static var templateSheetWidth: CGFloat { rem(440) }
}

// MARK: - 5. SETUP CARD
/// A skippable, one-time invitation for both existing and newly onboarded users.
/// Configuration remains available in Dictation settings after dismissal.
struct DictationFormattingSetupCard: View {
    let appState: AppState
    let controller: TranscriberController

    var body: some View {
        if !appState.config.dictationFormattingSetupDismissed,
           appState.config.dictationAppFormattingRules.isEmpty,
           appState.config.resolvedOnboardingUseCase.includesDictation {
            TranscriberCard(style: .raised, inset: TranscriberTheme.spacing16, fill: TranscriberTheme.surfacePrimary) {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    Text(DictationsCopy.Formatting.setupTitle).font(TranscriberTheme.font(.headline))
                    Text(DictationsCopy.Formatting.setupDetail)
                        .font(TranscriberTheme.font(.callout)).foregroundStyle(TranscriberTheme.textSecondary)
                    HStack {
                        Button { controller.openDictationFormattingSettings() } label: {
                            TranscriberButtonLabel(DictationsCopy.Formatting.setUp)
                        }
                        .buttonStyle(.transcriber(.primary, size: .regular))
                        Button { controller.dismissDictationFormattingSetup() } label: { TranscriberButtonLabel(DictationsCopy.Formatting.skip) }
                            .buttonStyle(.transcriber(.quiet, size: .regular))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, TranscriberTheme.pageInset)
            .padding(.bottom, TranscriberTheme.spacing12)
        }
    }
}
