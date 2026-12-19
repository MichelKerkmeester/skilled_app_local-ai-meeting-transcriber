// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Templates Manager View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import AppKit
import UniformTypeIdentifiers
import SwiftUI
import TranscriberCore

// MARK: - 2. SKILL EDITOR DRAFT
struct SkillEditorDraft: Identifiable {
    let id = UUID()
    var editID: String?
    var name = ""
    var prompt = ""
    var icon = MeetingTemplates.customIconFallback
    var importNote: String?
    /// The one-line description Chat shows under the skill's name.
    var summary = ""
    /// Set when the draft came from a SKILL.md file, so the saved template says it was imported.
    var origin: CustomMeetingTemplate.Origin?
}

// MARK: - 3. SKILL EDITOR DRAFT EXTENSION
extension SkillEditorDraft {
    init(importing url: URL) throws {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        let data = try handle.read(upToCount: 65_537) ?? Data()
        guard data.count <= 65_536, let text = String(data: data, encoding: .utf8) else {
            throw NSError(domain: "Skills", code: 1, userInfo: [NSLocalizedDescriptionKey: "Choose a UTF-8 Markdown file under 64 KB."])
        }
        let lines = text.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")
        self.init(name: url.deletingPathExtension().lastPathComponent, prompt: text)
        if lines.first == "---", let end = lines.dropFirst().firstIndex(of: "---") {
            if let line = lines[1..<end].first(where: { $0.hasPrefix("name:") }) {
                name = String(line.dropFirst(5)).trimmingCharacters(in: .whitespaces.union(CharacterSet(charactersIn: "\"'")))
            }
            // The description becomes the line Chat shows under the skill, as it does in the file.
            if let line = lines[1..<end].first(where: { $0.hasPrefix("description:") }) {
                summary = String(line.dropFirst(12)).trimmingCharacters(in: .whitespaces.union(CharacterSet(charactersIn: "\"'")))
            }
            prompt = lines.dropFirst(end + 1).joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        }
        origin = .imported
        importNote = "Imports the instructions only. Scripts, supporting files and external tools aren’t available in \(AppIdentity.displayName)."
    }
}

// MARK: - 4. MEETING TEMPLATES MANAGER VIEW
struct MeetingTemplatesManagerView: View {
    let appState: AppState
    let controller: TranscriberController
    let onClose: () -> Void
    var initialDraft: SkillEditorDraft?
    var onSaved: ((String) -> Void)?
    @Environment(\.zoomPresentingContentSize) private var presentingContentSize

    @State private var isCreatingTemplate = false
    @State private var editingTemplateID: String?
    @State private var draftTemplateName = ""
    @State private var draftTemplatePrompt = ""
    @State private var draftTemplateIcon = MeetingTemplates.customIconFallback
    @State private var draftTemplateSummary = ""
    @FocusState private var summaryFocused: Bool
    @State private var showNameValidationError = false
    @State private var showPromptValidationError = false
    @State private var templateToDelete: CustomMeetingTemplate?
    @State private var transferMessage: String?
    @FocusState private var nameFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing20) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                    Text(initialDraft == nil ? "Manage templates" : (initialDraft?.editID == nil ? "New skill" : "Edit skill"))
                        .font(TranscriberTheme.title2())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                    Text(initialDraft?.importNote ?? "Available in Chat and meeting summaries.")
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                }

                Spacer()

                HStack(spacing: TranscriberTheme.spacing8) {
                    if initialDraft != nil {
                        actionButton("Cancel", systemImage: "xmark", action: onClose)
                    } else if isCreatingTemplate || editingTemplateID != nil {
                        actionButton("Cancel", systemImage: "xmark") {
                            resetTemplateEditor()
                        }
                    } else {
                        actionButton("Import", systemImage: "square.and.arrow.down") {
                            importTemplates()
                        }
                        actionButton("Export", systemImage: "square.and.arrow.up") {
                            exportTemplates()
                        }
                        actionButton("New template", systemImage: "plus") {
                            beginCreatingTemplate()
                        }
                    }

                    if initialDraft == nil {
                    actionButton("Done", systemImage: "checkmark") {
                        onClose()
                    }
                    .disabled(isEditingTemplateInProgress)
                    .help(isEditingTemplateInProgress ? "Finish or cancel template editing before closing." : "Close template manager")
                    }
                }
            }

            ScrollView {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                    if !isEditingTemplateInProgress && initialDraft == nil {
                    if controller.customMeetingTemplates().isEmpty {
                        emptyState
                    } else {
                        VStack(spacing: TranscriberTheme.spacing8) {
                            ForEach(controller.customMeetingTemplates()) { template in
                                customTemplateRow(template)
                            }
                        }
                    }

                    }
                    if isCreatingTemplate || editingTemplateID != nil {
                        customTemplateEditor
                    }
                }
                .padding(.bottom, TranscriberTheme.spacing4)
            }
            .alert(
                "Templates",
                isPresented: Binding(
                    get: { transferMessage != nil },
                    set: { if !$0 { transferMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) {
                    transferMessage = nil
                }
            } message: {
                Text(transferMessage ?? "")
            }
        }
        .padding(TranscriberTheme.spacing24)
        .frame(minWidth: sheetMinimum.width, minHeight: sheetMinimum.height)
        .onAppear {
            if let initialDraft {
                editingTemplateID = initialDraft.editID
                isCreatingTemplate = initialDraft.editID == nil
                draftTemplateName = initialDraft.name
                draftTemplatePrompt = initialDraft.prompt
                draftTemplateIcon = initialDraft.icon
                draftTemplateSummary = initialDraft.summary
            }
        }
        .background(TranscriberTheme.backgroundBase)
        .overlay {
            TranscriberItemContextMenuPresenter()
        }
        .alert(
            "Delete \"\(templateToDelete?.name ?? "")\"?",
            isPresented: Binding(
                get: { templateToDelete != nil },
                set: { if !$0 { templateToDelete = nil } }
            )
        ) {
            Button("Cancel", role: .cancel) {
                templateToDelete = nil
            }
            Button("Delete", role: .destructive) {
                guard let template = templateToDelete else { return }
                controller.deleteCustomMeetingTemplate(id: template.id)
                if editingTemplateID == template.id {
                    resetTemplateEditor()
                }
                templateToDelete = nil
            }
        } message: {
            Text("This template will be permanently removed. Existing meetings will keep their saved template snapshot.")
        }
    }

    /// The sheet's minimum grows with the zoom as a window's does, but stays inside the window that
    /// presents it, falling back to the screen when there is none. The bases are in unzoomed points.
    private var sheetMinimum: CGSize {
        TranscriberZoomWindowSizing.sheetContentSize(
            base: CGSize(width: initialDraft == nil ? 760 : 480, height: initialDraft == nil ? 520 : 420),
            factor: TranscriberTheme.zoom.factor,
            screen: NSScreen.main?.visibleFrame.size,
            presenting: presentingContentSize)
    }

    @ViewBuilder
    private var emptyState: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            TranscriberStoredIcon(symbol: MeetingTemplates.customIconFallback, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textTertiary)
            Text("No custom templates yet.")
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textTertiary)
        }
        .padding(.horizontal, TranscriberTheme.spacing12)
        .padding(.vertical, TranscriberTheme.spacing8)
        .background(TranscriberTheme.backgroundRaised)
        .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        .overlay(
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)
        )
    }

    @ViewBuilder
    private func customTemplateRow(_ template: CustomMeetingTemplate) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            HStack(alignment: .top, spacing: TranscriberTheme.spacing12) {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                    HStack(spacing: TranscriberTheme.spacing6) {
                        TranscriberStoredIcon(symbol: template.icon, size: TranscriberTheme.glyphSmall)
                            .foregroundStyle(TranscriberTheme.accentText)
                        Text(template.name)
                            .font(TranscriberTheme.captionMedium())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                    }
                    Text(template.prompt)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .lineLimit(2)
                }
                Spacer()
                HStack(spacing: TranscriberTheme.spacing8) {
                    actionButton("Edit", systemImage: "pencil") {
                        beginEditingTemplate(template)
                    }
                    actionButton("Delete", systemImage: "trash", role: .destructive) {
                        templateToDelete = template
                    }
                }
            }
        }
        .padding(TranscriberTheme.spacing12)
        .background(TranscriberTheme.backgroundRaised)
        .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        .overlay(
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)
        )
        .transcriberItemContextMenu(
            itemID: "template-\(template.id)",
            title: template.name,
            sections: templateMenuSections(template)
        )
    }

    private func templateMenuSections(_ template: CustomMeetingTemplate) -> [TranscriberActionSection] {
        [
            TranscriberActionSection(id: "template", title: template.name, actions: [
                TranscriberAction(id: "edit", title: "Edit", symbol: "pencil") {
                    beginEditingTemplate(template)
                },
            ]),
            TranscriberActionSection(id: "template-delete", actions: [
                TranscriberAction(id: "delete", title: "Delete…", symbol: "trash", role: .destructive) {
                    templateToDelete = template
                },
            ]),
        ]
    }

    @ViewBuilder
    private var customTemplateEditor: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            if initialDraft == nil { Text(isCreatingTemplate ? "New template" : "Edit template")
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textPrimary)

            }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
                Text("Name")
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                TextField("", text: $draftTemplateName)
                    .textFieldStyle(.plain)
                    .focused($nameFocused)
                    .transcriberField("Customer follow-up", value: draftTemplateName, isFocused: nameFocused,
                                  isInvalid: showNameValidationError, accessibilityLabel: "Template name")
                    .onChange(of: draftTemplateName) { _, newValue in
                        if !newValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            showNameValidationError = false
                        }
                    }
                if showNameValidationError {
                    Text("Enter a template name.")
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.destructiveText)
                }
            }

            if initialDraft != nil {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
                    Text("Description")
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                    TextField("", text: $draftTemplateSummary)
                        .textFieldStyle(.plain)
                        .focused($summaryFocused)
                        .transcriberField("One line that says what it does", value: draftTemplateSummary, isFocused: summaryFocused,
                                     accessibilityLabel: "Skill description")
                }
            }

            DisclosureGroup("Icon") { customIconPicker }
                .font(TranscriberTheme.caption())

            VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
                Text("Prompt")
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                TextEditor(text: $draftTemplatePrompt)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: rem(140))
                    .padding(TranscriberTheme.spacing8)
                    .background(TranscriberTheme.backgroundBase)
                    .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                    .overlay(
                        RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                            .strokeBorder(
                                showPromptValidationError ? TranscriberTheme.recording.opacity(TranscriberTheme.opacityHeavy) : TranscriberTheme.surfaceBorder,
                                lineWidth: 1
                            )
                    )
                    .onChange(of: draftTemplatePrompt) { _, newValue in
                        if !newValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            showPromptValidationError = false
                        }
                    }
                if showPromptValidationError {
                    Text("Enter the prompt instructions for this template.")
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.destructiveText)
                }
            }

            HStack {
                Spacer()
                actionButton(
                    initialDraft != nil ? "Save" : (isCreatingTemplate ? "Create template" : "Save changes"),
                    systemImage: isCreatingTemplate ? "plus.circle" : "checkmark.circle"
                ) {
                    saveTemplateEditor()
                }
            }
        }
        .padding(TranscriberTheme.spacing12)
        .background(TranscriberTheme.surfacePrimary.opacity(TranscriberTheme.opacityMedium))
        .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .overlay(
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)
        )
    }

    private func beginCreatingTemplate() {
        isCreatingTemplate = true
        editingTemplateID = nil
        draftTemplateName = ""
        draftTemplatePrompt = ""
        draftTemplateIcon = MeetingTemplates.customIconFallback
        clearValidationErrors()
    }

    private func beginEditingTemplate(_ template: CustomMeetingTemplate) {
        isCreatingTemplate = false
        editingTemplateID = template.id
        draftTemplateName = template.name
        draftTemplatePrompt = template.prompt
        draftTemplateIcon = MeetingTemplates.normalizedCustomIcon(named: template.icon)
        clearValidationErrors()
    }

    private func resetTemplateEditor() {
        isCreatingTemplate = false
        editingTemplateID = nil
        draftTemplateName = ""
        draftTemplatePrompt = ""
        draftTemplateIcon = MeetingTemplates.customIconFallback
        clearValidationErrors()
    }

    private func saveTemplateEditor() {
        let trimmedName = draftTemplateName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPrompt = draftTemplatePrompt.trimmingCharacters(in: .whitespacesAndNewlines)
        showNameValidationError = trimmedName.isEmpty
        showPromptValidationError = trimmedPrompt.isEmpty
        guard !trimmedName.isEmpty, !trimmedPrompt.isEmpty else { return }

        if let editingTemplateID {
            controller.updateCustomMeetingTemplate(
                id: editingTemplateID,
                name: trimmedName,
                prompt: trimmedPrompt,
                icon: draftTemplateIcon
            )
            if initialDraft != nil {
                controller.setCustomMeetingTemplateSummary(id: editingTemplateID, summary: draftTemplateSummary)
            }
            onSaved?(editingTemplateID)
        } else {
            let createdID = controller.createCustomMeetingTemplate(
                name: trimmedName,
                prompt: trimmedPrompt,
                icon: draftTemplateIcon,
                summary: initialDraft == nil ? nil : draftTemplateSummary,
                origin: initialDraft == nil ? nil : (initialDraft?.origin ?? .made)
            )
            if let createdID { onSaved?(createdID) }
        }
        resetTemplateEditor()
    }

    private var isEditingTemplateInProgress: Bool {
        isCreatingTemplate || editingTemplateID != nil
    }

    private func clearValidationErrors() {
        showNameValidationError = false
        showPromptValidationError = false
    }

    @ViewBuilder
    private var customIconPicker: some View {
        let columns = [
            GridItem(.adaptive(minimum: rem(36), maximum: rem(36)), spacing: TranscriberTheme.spacing6)
        ]

        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberStoredIcon(symbol: draftTemplateIcon, size: TranscriberTheme.glyphMedium)
                    .foregroundStyle(TranscriberTheme.accentText)
                    .frame(width: rem(24), height: rem(24))
                    .background(TranscriberTheme.accentSubtle)
                    .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                Text(selectedIconLabel)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
            }

            LazyVGrid(columns: columns, alignment: .leading, spacing: TranscriberTheme.spacing6) {
                ForEach(MeetingTemplates.customIconOptions) { icon in
                    Button {
                        draftTemplateIcon = icon.symbolName
                    } label: {
                        TranscriberStoredIcon(symbol: icon.symbolName, size: TranscriberTheme.glyphMedium)
                            .foregroundStyle(
                                draftTemplateIcon == icon.symbolName
                                    ? TranscriberTheme.accentText
                                    : TranscriberTheme.textSecondary
                            )
                            .frame(maxWidth: .infinity, minHeight: rem(28))
                            .background(
                                RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                                    .fill(
                                        draftTemplateIcon == icon.symbolName
                                            ? TranscriberTheme.accent.opacity(TranscriberTheme.opacitySubtle)
                                            : TranscriberTheme.backgroundRaised
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                                    .strokeBorder(
                                        draftTemplateIcon == icon.symbolName
                                            ? TranscriberTheme.accent.opacity(TranscriberTheme.opacityMedium)
                                            : TranscriberTheme.surfaceBorder,
                                        lineWidth: 1
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                    .help(icon.label)
                    .accessibilityLabel(icon.label)
                    .accessibilityAddTraits(draftTemplateIcon == icon.symbolName ? .isSelected : [])
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var selectedIconLabel: String {
        MeetingTemplates.customIconOptions.first(where: { $0.symbolName == draftTemplateIcon })?.label ?? "Custom"
    }

    private func importTemplates() {
        let panel = NSOpenPanel()
        panel.title = "Import \(AppIdentity.displayName) Templates"
        panel.message = "Choose a JSON template file"
        panel.prompt = "Import"
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canCreateDirectories = false

        presentFilePanel(panel) { url in
            controller.importTemplates(from: url) { message in
                transferMessage = message
            }
        }
    }

    private func exportTemplates() {
        let panel = NSSavePanel()
        panel.title = "Export \(AppIdentity.displayName) Templates"
        panel.prompt = "Export"
        panel.nameFieldStringValue = "transcriber-templates.json"
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true

        presentFilePanel(panel) { url in
            controller.exportTemplates(to: url) { message in
                transferMessage = message
            }
        }
    }

    private func presentFilePanel(_ panel: NSSavePanel, onPick: @escaping (URL) -> Void) {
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

    @ViewBuilder
    private func actionButton(
        _ title: String,
        systemImage: String,
        role: ButtonRole? = nil,
        action: @escaping () -> Void
    ) -> some View {
        let isDestructive = role == .destructive
        Button(action: action) {
            HStack(spacing: TranscriberTheme.spacing6) {
                TranscriberStoredIcon(symbol: systemImage, size: TranscriberTheme.glyphSmall)
                Text(title)
                    .font(TranscriberTheme.calloutMedium())
                    .lineLimit(1)
            }
            .padding(.horizontal, TranscriberTheme.spacing12)
            .padding(.vertical, TranscriberTheme.spacing6)
            // A narrow sheet must never wrap a label inside its button.
            .fixedSize()
        }
        .buttonStyle(.transcriber(isDestructive ? .destructiveTinted : .secondary))
    }
}
