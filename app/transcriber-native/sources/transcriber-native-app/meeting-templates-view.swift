// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Templates View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import AppKit
import SwiftUI
import UniformTypeIdentifiers
import TranscriberCore

// MARK: - 2. TEMPLATES PAGE LOGIC
/// Pure page helpers behind the Templates page: duplicate naming, bounded moves, dirty and save
/// checks, import banner mapping and fixture preview selection.
enum MeetingTemplatesPageLogic {
    enum MoveDirection {
        case up
        case down
    }

    struct Draft: Equatable {
        var id: String?
        var name: String
        var prompt: String
        var icon: String
        var skeleton: String

        init(
            id: String? = nil,
            name: String = "",
            prompt: String = "",
            icon: String = MeetingTemplates.customIconFallback,
            skeleton: String = ""
        ) {
            self.id = id
            self.name = name
            self.prompt = prompt
            self.icon = icon
            self.skeleton = skeleton
        }

        init(template: CustomMeetingTemplate) {
            self.init(
                id: template.id,
                name: template.name,
                prompt: template.prompt,
                icon: MeetingTemplates.normalizedCustomIcon(named: template.icon),
                skeleton: template.skeleton ?? ""
            )
        }
    }

    struct SaveCheck: Equatable {
        let nameError: Bool
        let contentError: Bool
        let skeletonDiagnostics: [MeetingTemplateSkeletonDiagnostic]
        let normalizedSkeleton: String?
        let canSave: Bool
    }

    struct ImportBanner: Equatable {
        let message: String
        let isError: Bool
    }

    static let listColumnWidth: CGFloat = 270
    static let singleColumnThreshold: CGFloat = 900
    static let minimumWindowWidth: CGFloat = DashboardWindowLayout.minimumContentWidth
    static let minimumWindowHeight: CGFloat = DashboardWindowLayout.minimumContentHeight

    static func showsSingleColumn(width: CGFloat) -> Bool {
        width < singleColumnThreshold
    }

    static func duplicatedName(for name: String, existingNames: [String]) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let base = trimmed.isEmpty ? "Template Copy" : "\(trimmed) Copy"
        let existing = Set(existingNames.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() })
        if !existing.contains(base.lowercased()) { return base }
        var suffix = 2
        while existing.contains("\(base) \(suffix)".lowercased()) {
            suffix += 1
        }
        return "\(base) \(suffix)"
    }

    static func destinationIndex(from index: Int, direction: MoveDirection, count: Int) -> Int? {
        guard count > 1, index >= 0, index < count else { return nil }
        let target = direction == .up ? index - 1 : index + 1
        guard target >= 0, target < count else { return nil }
        return target
    }

    static func moved<T>(_ items: [T], at index: Int, direction: MoveDirection) -> [T] {
        guard let target = destinationIndex(from: index, direction: direction, count: items.count) else {
            return items
        }
        var copy = items
        let item = copy.remove(at: index)
        copy.insert(item, at: target)
        return copy
    }

    static func isDirty(draft: Draft, original: Draft?) -> Bool {
        if let original {
            return draft != original
        }
        return !draft.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !draft.prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !draft.skeleton.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || draft.icon != MeetingTemplates.customIconFallback
    }

    static func normalizedSkeletonText(_ skeleton: String) -> String? {
        let trimmed = skeleton.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    static func validateSave(name: String, prompt: String, skeleton: String) -> SaveCheck {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedSkeleton = normalizedSkeletonText(skeleton)
        let diagnostics = MeetingTemplateSkeletonValidator.validate(normalizedSkeleton)
        let nameError = trimmedName.isEmpty
        let contentError = trimmedPrompt.isEmpty && normalizedSkeleton == nil
        return SaveCheck(
            nameError: nameError,
            contentError: contentError,
            skeletonDiagnostics: diagnostics,
            normalizedSkeleton: normalizedSkeleton,
            canSave: !nameError && !contentError && diagnostics.isEmpty
        )
    }

    static func defaultTemplateIDAfterDelete(deletedID: String, currentDefaultID: String) -> String {
        deletedID == currentDefaultID ? MeetingTemplates.autoID : currentDefaultID
    }

    static func reconciledSelection(
        selectedID: String?,
        previousOrder: [String],
        newOrder: [String],
        starterIDs: [String]
    ) -> String? {
        guard let selectedID else { return nil }
        if newOrder.contains(selectedID) { return selectedID }
        if let oldIndex = previousOrder.firstIndex(of: selectedID) {
            let survivors = Set(newOrder)
            if let after = previousOrder[(oldIndex + 1)...].first(where: survivors.contains) { return after }
            if let before = previousOrder[..<oldIndex].last(where: survivors.contains) { return before }
        }
        return starterIDs.first ?? newOrder.first
    }

    static func importBanner(for message: String) -> ImportBanner {
        let lower = message.lowercased()
        let isError = lower.hasPrefix("could not") || lower.contains("newer version")
        return ImportBanner(message: message, isError: isError)
    }

    static func defaultFixture() -> MeetingTemplatePreviewFixture {
        MeetingTemplateSkeleton.fixtures[0]
    }

    static func fixture(id: String) -> MeetingTemplatePreviewFixture {
        MeetingTemplateSkeleton.fixtures.first { $0.id == id } ?? defaultFixture()
    }

    static func skeletonContainsPlaceholder(_ skeleton: String) -> Bool {
        MeetingTemplateSkeletonParser.parse(skeleton).tokens.contains { token in
            if case .literal = token { return false }
            return true
        }
    }

    static func skeletonFromPromptHeadings(_ prompt: String) -> String? {
        let lines = prompt
            .replacingOccurrences(of: "\r\n", with: "\n")
            .components(separatedBy: "\n")
        let headings = lines.compactMap { line -> String? in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard trimmed.hasPrefix("## ") else { return nil }
            let title = String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespaces)
            return title.isEmpty ? nil : title
        }
        guard !headings.isEmpty else { return nil }
        var skeleton = "# {{title}}\n\nDate: {{date}}\nAttendees: {{attendees}}\n"
        for heading in headings {
            let lower = heading.lowercased()
            skeleton += "\n## \(heading)\n"
            if lower.contains("action") {
                skeleton += "{{action_items}}\n"
            } else if lower.contains("decision") {
                skeleton += "{{decisions}}\n"
            } else if lower.contains("summary") || lower.contains("overview") {
                skeleton += "{{summary}}\n"
            }
        }
        return skeleton.trimmingCharacters(in: .whitespacesAndNewlines) + "\n"
    }

    static func starterSkeleton() -> String {
        "# {{title}}\n\nDate: {{date}}\nAttendees: {{attendees}}\n\n## Summary\n{{summary}}\n\n## Action Items\n{{action_items}}\n\n## Decisions\n{{decisions}}\n"
    }

    /// The fallback when the caret of the skeleton editor is out of reach: the token goes on a
    /// line of its own at the end, never glued to the last heading.
    static func appendingPlaceholder(_ token: String, to skeleton: String) -> String {
        if skeleton.isEmpty || skeleton.hasSuffix("\n") { return skeleton + token }
        return skeleton + "\n" + token
    }

    /// The line under the skeleton editor that counts the placeholder errors, with the verb
    /// agreeing with the count.
    static func validationSummary(errorCount: Int) -> String {
        errorCount == 1
            ? "1 placeholder error blocks saving."
            : "\(errorCount) placeholder errors block saving."
    }

    /// The count line the action bar shows, such as "2 custom, 6 starters".
    static func countLine(customCount: Int, starterCount: Int) -> String {
        "\(customCount) custom, \(starterCount) \(starterCount == 1 ? "starter" : "starters")"
    }

    struct EditorActions: Equatable {
        let showsSave: Bool
        let showsCancel: Bool
    }

    /// Save appears only once the draft differs from what is stored. Cancel also stays on an
    /// untouched new draft, which is the only way out of it besides picking another row.
    static func editorActions(isDirty: Bool, isNew: Bool) -> EditorActions {
        EditorActions(showsSave: isDirty, showsCancel: isDirty || isNew)
    }

    /// The selection the page opens with when nothing is selected yet. With no custom templates
    /// the detail pane shows Auto rather than a second empty state beside the empty list.
    static func initialSelection(current: String?, hasDraft: Bool, customIDs: [String]) -> String? {
        guard current == nil, !hasDraft, customIDs.isEmpty else { return current }
        return MeetingTemplates.autoID
    }

    enum PrimaryAction: Equatable {
        case save
        case edit
        case duplicate

        var title: String {
            switch self {
            case .save: return "Save"
            case .edit: return "Edit template"
            case .duplicate: return "Duplicate to edit"
            }
        }
    }

    /// The action the bar's primary button and Return run: Save for a changed or new draft,
    /// Edit for a stored custom template, and Duplicate to edit for a read-only starter.
    static func primaryAction(hasDraft: Bool, isNewDraft: Bool, isDirty: Bool, starterSelected: Bool) -> PrimaryAction? {
        if hasDraft { return isDirty || isNewDraft ? .save : .edit }
        return starterSelected ? .duplicate : nil
    }
}

// MARK: - 2b. KEYS
/// The keys the Templates page answers itself, shown beside their actions in the bar and panel.
enum TemplatesShortcuts {
    static let actions = MeetingsBottomEdge.actionsShortcut
    static let newTemplate = MeetingsBottomEdge.newMeetingShortcut
    static let duplicate = TranscriberShortcut("d", .command)
    static let delete = MeetingsBottomEdge.deleteShortcut
    static let importFile = TranscriberShortcut("i", [.command, .shift])
    static let exportFile = TranscriberShortcut("e", .command)
}

// MARK: - 3. BANNER MESSAGE
private struct TemplatesBannerMessage: Identifiable, Equatable {
    let id = UUID()
    let message: String
    let isError: Bool
}

// MARK: - 4. TEMPLATES PAGE
/// The Templates page, laid out as the other library lists: a list column for the read-only
/// starters and the operator's custom templates, a detail pane for reading a starter or editing
/// a custom template with its output skeleton, prompt and fixture preview, and the action bar
/// with the count, New template, the primary action and the Command-K panel.
struct TemplatesPage: View {
    let appState: AppState
    let controller: TranscriberController
    @Environment(\.templatesPageRenderState) private var renderState

    private enum PendingAction: Equatable {
        case select(String)
        case newDraft
        case duplicate(String)
    }

    @State private var selection: String?
    @State private var draft: MeetingTemplatesPageLogic.Draft?
    @State private var pendingAction: PendingAction?
    @State private var templateToDelete: CustomMeetingTemplate?
    @State private var banner: TemplatesBannerMessage?
    @State private var isImporting = false
    @State private var previewFixtureID: String = MeetingTemplatesPageLogic.defaultFixture().id
    @State private var showInstructionTail = false
    @State private var showNameError = false
    @State private var showContentError = false
    @State private var saveError: String?
    @State private var narrowShowsDetail = false
    @State private var panel = TranscriberActionPanelState()
    @State private var showIconPicker = false
    @FocusState private var nameFocused: Bool
    @FocusState private var skeletonFocused: Bool
    @FocusState private var promptFocused: Bool

    private var customTemplates: [CustomMeetingTemplate] {
        appState.config.customMeetingTemplates
    }

    private var starters: [MeetingTemplateDefinition] {
        [MeetingTemplates.auto] + MeetingTemplates.builtIns
    }

    private var defaultID: String {
        appState.config.defaultMeetingTemplateID
    }

    private var orderedIDs: [String] {
        starters.map(\.id) + customTemplates.map(\.id)
    }

    private var selectedDefinition: MeetingTemplateDefinition? {
        if let starter = starters.first(where: { $0.id == selection }) {
            return starter
        }
        if let custom = customTemplates.first(where: { $0.id == selection }) {
            return MeetingTemplates.customDefinition(from: custom)
        }
        return nil
    }

    private var storedDraft: MeetingTemplatesPageLogic.Draft? {
        guard let id = draft?.id, let template = customTemplates.first(where: { $0.id == id }) else {
            return nil
        }
        return MeetingTemplatesPageLogic.Draft(template: template)
    }

    private var isDirty: Bool {
        guard let draft else { return false }
        return MeetingTemplatesPageLogic.isDirty(draft: draft, original: storedDraft)
    }

    private var draftBinding: Binding<MeetingTemplatesPageLogic.Draft> {
        Binding(
            get: { draft ?? MeetingTemplatesPageLogic.Draft() },
            set: { draft = $0 }
        )
    }

    private var isNewDraft: Bool {
        draft != nil && draft?.id == nil
    }

    private var primaryAction: MeetingTemplatesPageLogic.PrimaryAction? {
        MeetingTemplatesPageLogic.primaryAction(
            hasDraft: draft != nil,
            isNewDraft: isNewDraft,
            isDirty: isDirty,
            starterSelected: draft == nil && starters.contains { $0.id == selection }
        )
    }

    var body: some View {
        let root = actionSections()
        return VStack(spacing: 0) {
            pageContent
                .overlay(alignment: .bottomTrailing) {
                    if panel.isOpen { panelOverlay(root) }
                }
            TranscriberActionBar(
                title: "Templates",
                detail: MeetingTemplatesPageLogic.countLine(customCount: customTemplates.count, starterCount: starters.count),
                secondaryLabel: "New template",
                secondaryShortcut: TemplatesShortcuts.newTemplate,
                onSecondary: { beginNewTemplate() },
                primaryLabel: primaryAction?.title,
                onPrimary: { runPrimary() },
                onActions: { togglePanel() }
            )
        }
        .background(TranscriberTheme.backgroundBase)
        .transcriberKeyMonitor(
            isActive: templateToDelete == nil && pendingAction == nil,
            editorShortcuts: [TemplatesShortcuts.actions]
        ) { command, focus in
            handleKey(command, focus: focus, root: root)
        }
        .onChange(of: panel.query) { _, _ in panel.selection = nil }
        .onChange(of: appState.config.customMeetingTemplates.map(\.id)) { previous, current in
            reconcileSelection(previousCustomIDs: previous, currentCustomIDs: current)
        }
        .onAppear {
            applyRenderStateIfNeeded()
            selection = MeetingTemplatesPageLogic.initialSelection(
                current: selection,
                hasDraft: draft != nil,
                customIDs: customTemplates.map(\.id)
            )
        }
        .onDisappear { panel.close() }
        .alert(
            "Discard unsaved changes?",
            isPresented: Binding(
                get: { pendingAction != nil },
                set: { if !$0 { pendingAction = nil } }
            )
        ) {
            Button("Cancel", role: .cancel) {
                pendingAction = nil
            }
            Button("Discard", role: .destructive) {
                let action = pendingAction
                pendingAction = nil
                if let action { run(action) }
            }
        } message: {
            Text("Your edits to this template have not been saved.")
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
                confirmDelete()
            }
        } message: {
            Text("This template will be permanently removed. Existing meetings will keep their saved template snapshot.")
        }
    }

    private var pageContent: some View {
        GeometryReader { proxy in
            let singleColumn = MeetingTemplatesPageLogic.showsSingleColumn(width: proxy.size.width)
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                if let banner {
                    bannerView(banner)
                }
                if singleColumn {
                    if narrowShowsDetail {
                        detailPane(singleColumn: true)
                    } else {
                        listColumn()
                    }
                } else {
                    HStack(alignment: .top, spacing: 0) {
                        listColumn()
                            .frame(width: rem(MeetingTemplatesPageLogic.listColumnWidth))
                        Rectangle()
                            .fill(TranscriberTheme.listHairline)
                            .frame(width: TranscriberTheme.hairline)
                        detailPane(singleColumn: false)
                            .frame(maxWidth: .infinity, alignment: .topLeading)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
            }
            .transcriberPage(wide: true)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    // MARK: - 5. ACTION PANEL

    /// The Command-K panel: the selected template's actions first, then the page's own.
    private func actionSections() -> [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = []
        if draft == nil, let starter = starters.first(where: { $0.id == selection }) {
            var actions = [
                TranscriberAction(id: "duplicate", title: "Duplicate to edit", symbol: "plus.square.on.square",
                             shortcut: TemplatesShortcuts.duplicate) { requestDuplicate(starter.id) },
            ]
            if defaultID != starter.id {
                actions.append(TranscriberAction(id: "set-default", title: "Set as default", symbol: "star") {
                    controller.updateDefaultMeetingTemplate(id: starter.id)
                })
            }
            sections.append(TranscriberActionSection(id: "starter", title: starter.title, actions: actions))
        } else if let id = draft?.id, let template = customTemplates.first(where: { $0.id == id }) {
            let index = customTemplates.firstIndex(where: { $0.id == id })
            var actions: [TranscriberAction] = []
            if isDirty {
                actions.append(TranscriberAction(id: "save", title: "Save", symbol: "checkmark") { persistDraft() })
            }
            actions.append(TranscriberAction(id: "duplicate", title: "Duplicate", symbol: "plus.square.on.square",
                                        shortcut: TemplatesShortcuts.duplicate) { requestDuplicate(id) })
            if defaultID != id {
                actions.append(TranscriberAction(id: "set-default", title: "Set as default", symbol: "star") {
                    controller.updateDefaultMeetingTemplate(id: id)
                })
            }
            actions.append(TranscriberAction(id: "move-up", title: "Move up", symbol: "arrow.up",
                                        isEnabled: !isDirty && index != 0) {
                moveTemplate(id: id, direction: .up)
            })
            actions.append(TranscriberAction(id: "move-down", title: "Move down", symbol: "arrow.down",
                                        isEnabled: !isDirty && index != customTemplates.count - 1) {
                moveTemplate(id: id, direction: .down)
            })
            actions.append(TranscriberAction(id: "delete", title: "Delete", symbol: "trash",
                                        shortcut: TemplatesShortcuts.delete, role: .destructive,
                                        isEnabled: !isDirty) {
                templateToDelete = template
            })
            sections.append(TranscriberActionSection(id: "template", title: template.name, actions: actions))
        } else if isNewDraft {
            sections.append(TranscriberActionSection(id: "draft", title: "New template", actions: [
                TranscriberAction(id: "save", title: "Save", symbol: "checkmark") { persistDraft() },
                TranscriberAction(id: "cancel", title: "Cancel", symbol: "xmark") { cancelDraft() },
            ]))
        }
        sections.append(TranscriberActionSection(id: "page", title: "Templates", actions: [
            TranscriberAction(id: "new", title: "New template", symbol: "plus",
                         shortcut: TemplatesShortcuts.newTemplate) { beginNewTemplate() },
            TranscriberAction(id: "import", title: "Import templates…", symbol: "square.and.arrow.down",
                         shortcut: TemplatesShortcuts.importFile, isEnabled: !isImporting) { importTemplates() },
            TranscriberAction(id: "export", title: "Export templates…", symbol: "square.and.arrow.up",
                         shortcut: TemplatesShortcuts.exportFile,
                         isEnabled: !customTemplates.isEmpty) { exportTemplates() },
        ]))
        return sections
    }

    private func togglePanel() {
        if panel.isOpen {
            panel.close()
        } else {
            panel.open()
        }
    }

    private func runPanelAction(_ action: TranscriberAction) {
        guard let action = panel.run(action) else { return }
        action.perform()
    }

    private func panelOverlay(_ root: [TranscriberActionSection]) -> some View {
        ZStack(alignment: .bottomTrailing) {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture { panel.close() }
                .accessibilityHidden(true)
            TranscriberActionPanel(
                pageTitle: panel.pageTitle,
                sections: panel.visibleSections(root: root),
                selectedID: panel.selectedID(root: root),
                query: $panel.query,
                onRun: runPanelAction
            )
            .padding(.trailing, rem(8))
            .padding(.bottom, rem(6))
        }
    }

    @ViewBuilder
    private func bannerView(_ banner: TemplatesBannerMessage) -> some View {
        HStack(alignment: .top, spacing: TranscriberTheme.spacing8) {
            Image(systemName: banner.isError ? "exclamationmark.triangle" : "info.circle")
                .font(.system(size: rem(12), weight: .medium))
                .accessibilityHidden(true)
            Text(banner.message)
                .font(TranscriberTheme.callout())
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button {
                self.banner = nil
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: rem(10), weight: .semibold))
                    .frame(width: rem(28), height: rem(28))
            }
            .buttonStyle(.transcriber(.quiet))
            .accessibilityLabel("Dismiss message")
        }
        .foregroundStyle(banner.isError ? TranscriberTheme.destructiveText : TranscriberTheme.textSecondary)
        .padding(.horizontal, TranscriberTheme.spacing12)
        .padding(.vertical, TranscriberTheme.spacing8)
        .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
        }
    }

    // MARK: - 6. LIST COLUMN

    @ViewBuilder
    private func listColumn() -> some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                TranscriberListSectionHeader(title: "Starters")
                ForEach(starters) { definition in
                    starterRow(definition)
                }
                TranscriberListSectionHeader(title: "Custom")
                if customTemplates.isEmpty {
                    TranscriberEmptyState(
                        symbol: "doc.text",
                        title: "No custom templates yet",
                        detail: "Create a template to reuse your meeting instructions and output skeleton."
                    ) {
                        HStack(spacing: TranscriberTheme.spacing8) {
                            Button { beginNewTemplate() } label: {
                                buttonLabel("New template")
                            }
                            .buttonStyle(.transcriber(.secondary))
                            Button { importTemplates() } label: {
                                buttonLabel("Import", weight: .regular)
                            }
                            .buttonStyle(.transcriber(.quiet))
                            .disabled(isImporting)
                        }
                    }
                    .padding(.horizontal, TranscriberTheme.spacing8)
                    .padding(.top, TranscriberTheme.spacing16)
                    .padding(.bottom, TranscriberTheme.spacing24)
                } else {
                    ForEach(customTemplates) { template in
                        customRow(template)
                    }
                }
            }
            .padding(.horizontal, rem(6))
            .padding(.top, rem(4))
            .padding(.bottom, rem(12))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func starterRow(_ definition: MeetingTemplateDefinition) -> some View {
        let isSelected = selection == definition.id && draft == nil
        var accessories: [TranscriberListAccessory] = []
        if defaultID == definition.id {
            accessories.append(.tag("Default", .accent))
        }
        // Every built-in starter carries a skeleton, so a chip on starters would say nothing
        // and cost title width; the detail pane and VoiceOver still name it.
        let label = "\(definition.title), \(kindLabel(definition.kind)) starter\(defaultID == definition.id ? ", default" : ""), \(definition.skeleton == nil ? "no skeleton" : "has skeleton")"
        return TranscriberListRow(
            icon: .symbol(definition.icon),
            title: definition.title,
            accessories: accessories,
            isSelected: isSelected,
            accessibilityHint: "View starter",
            onSelect: { requestSelection(definition.id) },
            onActivate: { requestSelection(definition.id) }
        )
        .help(definition.title)
        .accessibilityLabel(Text(label))
    }

    private func customRow(_ template: CustomMeetingTemplate) -> some View {
        let isSelected = selection == template.id && draft?.id == template.id
        var accessories: [TranscriberListAccessory] = []
        if defaultID == template.id {
            accessories.append(.tag("Default", .accent))
        }
        if template.skeleton != nil {
            accessories.append(.tag("Skeleton", .neutral))
        }
        let label = "\(template.name), custom\(defaultID == template.id ? ", default" : ""), \(template.skeleton == nil ? "no skeleton" : "has skeleton")"
        let index = customTemplates.firstIndex(where: { $0.id == template.id })
        return TranscriberListRow(
            icon: .symbol(MeetingTemplates.normalizedCustomIcon(named: template.icon)),
            title: template.name,
            accessories: accessories,
            isSelected: isSelected,
            accessibilityHint: "Edit template",
            onSelect: { requestSelection(template.id) },
            onActivate: {
                requestSelection(template.id)
                nameFocused = true
            }
        )
        .help(template.name)
        .accessibilityLabel(Text(label))
        .transcriberItemContextMenu(
            itemID: Self.menuItemID(template.id),
            title: template.name,
            sections: templateMenuSections(template, index: index),
            onSelect: { requestSelection(template.id) }
        )
        .accessibilityAction(named: "Move up") {
            moveTemplate(id: template.id, direction: .up)
        }
        .accessibilityAction(named: "Move down") {
            moveTemplate(id: template.id, direction: .down)
        }
        .draggable(template.id)
        .dropDestination(for: String.self) { items, _ in
            guard !isDirty,
                  let sourceID = items.first,
                  let targetIndex = customTemplates.firstIndex(where: { $0.id == template.id }),
                  sourceID != template.id else { return false }
            return controller.moveCustomMeetingTemplate(id: sourceID, toIndex: targetIndex)
        }
    }

    /// The registry id of a custom template row, which the context-menu key opens by.
    static func menuItemID(_ id: String) -> String { "template-\(id)" }

    /// The actions a custom template row offers in the anchored item menu: edit and duplicate,
    /// then reorder, then delete. Reorder and delete wait while the draft has unsaved edits.
    private func templateMenuSections(_ template: CustomMeetingTemplate, index: Int?) -> [TranscriberActionSection] {
        [
            TranscriberActionSection(id: "template", title: template.name, actions: [
                TranscriberAction(id: "edit", title: "Edit", symbol: "pencil") { requestSelection(template.id) },
                TranscriberAction(id: "duplicate", title: "Duplicate", symbol: "plus.square.on.square") {
                    requestDuplicate(template.id)
                },
            ]),
            TranscriberActionSection(id: "order", actions: [
                TranscriberAction(id: "move-up", title: "Move up", symbol: "arrow.up",
                             isEnabled: !isDirty && index != 0) {
                    moveTemplate(id: template.id, direction: .up)
                },
                TranscriberAction(id: "move-down", title: "Move down", symbol: "arrow.down",
                             isEnabled: !isDirty && index != customTemplates.count - 1) {
                    moveTemplate(id: template.id, direction: .down)
                },
            ]),
            TranscriberActionSection(id: "delete", actions: [
                TranscriberAction(id: "delete", title: "Delete", symbol: "trash", role: .destructive,
                             isEnabled: !isDirty) {
                    templateToDelete = template
                },
            ]),
        ]
    }

    // MARK: - 7. DETAIL PANE

    @ViewBuilder
    private func detailPane(singleColumn: Bool) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            if singleColumn {
                Button {
                    narrowShowsDetail = false
                } label: {
                    HStack(spacing: rem(6)) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                    .font(TranscriberTheme.callout())
                    .padding(.horizontal, rem(8))
                    .frame(minHeight: rem(28))
                }
                .buttonStyle(.transcriber(.quiet))
                .accessibilityLabel("Back to templates")
            }
            ScrollView {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
                    if draft != nil {
                        editorPane()
                    } else if let definition = selectedDefinition {
                        starterDetail(definition)
                    } else {
                        noSelectionState
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, TranscriberTheme.spacing16)
            }
        }
        .padding(.leading, singleColumn ? 0 : TranscriberTheme.spacing20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder
    private var noSelectionState: some View {
        TranscriberEmptyState(
            symbol: "doc.text",
            title: "Select a template or create one",
            detail: "Choose a starter or custom template on the left, or create a new template."
        )
        .padding(.top, rem(64))
    }

    @ViewBuilder
    private func starterDetail(_ definition: MeetingTemplateDefinition) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            HStack(alignment: .top, spacing: TranscriberTheme.spacing12) {
                Image(systemName: definition.icon)
                    .font(.system(size: TranscriberTheme.iconLarge, weight: .medium))
                    .foregroundStyle(TranscriberTheme.accentText)
                    .frame(width: rem(36), height: rem(36))
                    .background(TranscriberTheme.accentSubtle, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                VStack(alignment: .leading, spacing: rem(4)) {
                    Text(definition.title)
                        .font(TranscriberTheme.title2())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                    HStack(spacing: TranscriberTheme.spacing8) {
                        if let category = definition.category {
                            TranscriberBadge(text: category, tone: .neutral)
                        }
                        TranscriberBadge(text: kindLabel(definition.kind), tone: .neutral)
                        if defaultID == definition.id {
                            TranscriberBadge(text: "Default", tone: .accent)
                        }
                    }
                }
                Spacer(minLength: 0)
            }
            Text("Read-only starter")
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textSecondary)
            HStack(spacing: TranscriberTheme.spacing8) {
                Button {
                    beginDuplicate(id: definition.id)
                } label: {
                    buttonLabel("Duplicate to edit")
                }
                .buttonStyle(.transcriber(.primary))
                .help("Copy this starter into a new custom template")
                if defaultID != definition.id {
                    Button {
                        controller.updateDefaultMeetingTemplate(id: definition.id)
                    } label: {
                        buttonLabel("Set as default")
                    }
                    .buttonStyle(.transcriber(.secondary))
                }
            }
            readingCard("Prompt", text: definition.promptBody)
            if let skeleton = definition.skeleton, !skeleton.isEmpty {
                readingCard("Output skeleton", text: skeleton)
            } else {
                Text("Auto stays prompt-only and has no output skeleton.")
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }
        }
    }

    /// A button's label in the shared geometry: the style draws its chrome around the padding
    /// and height set here, so the label owns them rather than the button.
    private func buttonLabel(_ title: String, weight: Font.Weight = .medium) -> some View {
        Text(title)
            .font(TranscriberTheme.font(size: 12, weight: weight))
            .lineLimit(1)
            .padding(.horizontal, rem(10))
            .frame(minHeight: rem(28))
    }

    private func readingCard(_ title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            Text(title)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textSecondary)
            Text(text)
                .font(TranscriberTheme.reading())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .transcriberCard(inset: TranscriberTheme.spacing12)
    }

    // MARK: - 8. EDITOR

    @ViewBuilder
    private func editorPane() -> some View {
        let current = draftBinding.wrappedValue
        let check = MeetingTemplatesPageLogic.validateSave(
            name: current.name,
            prompt: current.prompt,
            skeleton: current.skeleton
        )
        let diagnostics = check.skeletonDiagnostics
        let normalizedSkeleton = check.normalizedSkeleton
        let headingSkeleton = MeetingTemplatesPageLogic.skeletonFromPromptHeadings(current.prompt)
        let fixture = MeetingTemplatesPageLogic.fixture(id: previewFixtureID)
        let editorActions = MeetingTemplatesPageLogic.editorActions(isDirty: isDirty, isNew: current.id == nil)

        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing12) {
                Text(current.id == nil ? "New template" : "Edit template")
                    .font(TranscriberTheme.title2())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                Spacer(minLength: 0)
                if let saveError {
                    Text(saveError)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.destructiveText)
                }
                if editorActions.showsCancel {
                    Button {
                        cancelDraft()
                    } label: {
                        buttonLabel("Cancel")
                    }
                    .buttonStyle(.transcriber(.secondary))
                }
                if editorActions.showsSave {
                    Button {
                        persistDraft()
                    } label: {
                        buttonLabel("Save")
                    }
                    .buttonStyle(.transcriber(.primary))
                    .disabled(!check.skeletonDiagnostics.isEmpty)
                }
            }

            if current.id == nil {
                Menu {
                    ForEach(starters) { definition in
                        Button(definition.title) { startDraft(from: definition) }
                    }
                    if !customTemplates.isEmpty {
                        Divider()
                        ForEach(customTemplates) { template in
                            Button(template.name) {
                                startDraft(from: MeetingTemplates.customDefinition(from: template))
                            }
                        }
                    }
                } label: {
                    Text("Start from a starter")
                        .font(TranscriberTheme.font(size: 12, weight: .medium))
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
            }

            VStack(alignment: .leading, spacing: rem(6)) {
                Text("Name")
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                TextField("", text: draftBinding.name)
                    .textFieldStyle(.plain)
                    .focused($nameFocused)
                    .transcriberField(
                        "Customer follow-up",
                        value: current.name,
                        isFocused: nameFocused,
                        isInvalid: showNameError,
                        accessibilityLabel: "Template name"
                    )
                    .onChange(of: current.name) { _, newValue in
                        if !newValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            showNameError = false
                        }
                    }
                if showNameError {
                    Text("Enter a template name.")
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.destructiveText)
                }
            }

            defaultSwitchRow(current: current)

            DisclosureGroup(isExpanded: $showIconPicker) {
                iconPicker(draftBinding.icon)
            } label: {
                HStack(spacing: TranscriberTheme.spacing8) {
                    Text("Icon")
                        .font(TranscriberTheme.caption())
                    Image(systemName: current.icon)
                        .font(.system(size: TranscriberTheme.iconSmall, weight: .medium))
                        .foregroundStyle(TranscriberTheme.accentText)
                        .accessibilityHidden(true)
                    Text(selectedIconLabel(current.icon))
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                }
                .accessibilityElement(children: .combine)
            }

            skeletonEditor(
                current: current,
                diagnostics: diagnostics,
                normalizedSkeleton: normalizedSkeleton,
                headingSkeleton: headingSkeleton
            )

            promptEditor(current: current, normalizedSkeleton: normalizedSkeleton)

            previewPanel(current: current, fixture: fixture, normalizedSkeleton: normalizedSkeleton)
        }
    }

    /// One row for both a stored and an unsaved template: the visible label, then the switch,
    /// because the switch style draws the track alone and keeps its label for VoiceOver.
    @ViewBuilder
    private func defaultSwitchRow(current: MeetingTemplatesPageLogic.Draft) -> some View {
        let storedID = current.id.flatMap { id in customTemplates.contains(where: { $0.id == id }) ? id : nil }
        HStack(spacing: TranscriberTheme.spacing8) {
            Text("Set as default")
                .font(TranscriberTheme.callout())
                .foregroundStyle(storedID == nil ? TranscriberTheme.textSecondary : TranscriberTheme.textPrimary)
            Toggle(
                "Set as default",
                isOn: Binding(
                    get: { storedID.map { defaultID == $0 } ?? false },
                    set: { newValue in
                        guard let storedID else { return }
                        if newValue {
                            controller.updateDefaultMeetingTemplate(id: storedID)
                        } else if defaultID == storedID {
                            controller.updateDefaultMeetingTemplate(id: MeetingTemplates.autoID)
                        }
                    }
                )
            )
            .labelsHidden()
            .toggleStyle(.transcriberSwitch)
            .disabled(storedID == nil)
            if storedID == nil {
                Text("Save the template first.")
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }
            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private func skeletonEditor(
        current: MeetingTemplatesPageLogic.Draft,
        diagnostics: [MeetingTemplateSkeletonDiagnostic],
        normalizedSkeleton: String?,
        headingSkeleton: String?
    ) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                Text("Output skeleton")
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                Spacer(minLength: 0)
                Menu {
                    ForEach(MeetingTemplatePlaceholder.allCases, id: \.rawValue) { placeholder in
                        Button(placeholder.token) {
                            insertPlaceholder(placeholder.token, into: current)
                        }
                    }
                } label: {
                    Text("Insert placeholder")
                        .font(TranscriberTheme.font(size: 12, weight: .medium))
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
                if normalizedSkeleton == nil, let headingSkeleton {
                    Button {
                        var updated = current
                        updated.skeleton = headingSkeleton
                        draft = updated
                    } label: {
                        buttonLabel("Add skeleton from headings")
                    }
                    .buttonStyle(.transcriber(.quiet))
                }
            }

            TextEditor(text: draftBinding.skeleton)
                .font(TranscriberTheme.font(size: 12, design: .monospaced))
                .foregroundStyle(TranscriberTheme.textPrimary)
                .scrollContentBackground(.hidden)
                .focused($skeletonFocused)
                .frame(minHeight: rem(170))
                .padding(TranscriberTheme.spacing8)
                .modifier(TemplateEditorChrome(isFocused: skeletonFocused, isInvalid: !diagnostics.isEmpty))
                .accessibilityLabel("Output skeleton")

            if let normalizedSkeleton, !MeetingTemplatesPageLogic.skeletonContainsPlaceholder(normalizedSkeleton) {
                Text("This skeleton has no placeholders")
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }
            if !diagnostics.isEmpty {
                VStack(alignment: .leading, spacing: rem(4)) {
                    Text(MeetingTemplatesPageLogic.validationSummary(errorCount: diagnostics.count))
                        .font(TranscriberTheme.captionMedium())
                        .foregroundStyle(TranscriberTheme.destructiveText)
                    ForEach(Array(diagnostics.enumerated()), id: \.offset) { _, diagnostic in
                        Text(diagnostic.message)
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.destructiveText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityElement(children: .combine)
            }

            VStack(alignment: .leading, spacing: rem(6)) {
                Text("Placeholders")
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                // A grid keeps the filler and description columns at one x on every row.
                Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: TranscriberTheme.spacing12, verticalSpacing: rem(6)) {
                    ForEach(MeetingTemplatePlaceholder.allCases, id: \.rawValue) { placeholder in
                        GridRow {
                            Text(placeholder.token)
                                .font(TranscriberTheme.font(size: 12, design: .monospaced))
                                .foregroundStyle(TranscriberTheme.accentText)
                            Text(placeholder.filler == .app ? "App fills" : "Model fills")
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                            Text(placeholder.legendDescription ?? "")
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .transcriberCard(inset: TranscriberTheme.spacing12)
        }
    }

    @ViewBuilder
    private func promptEditor(
        current: MeetingTemplatesPageLogic.Draft,
        normalizedSkeleton: String?
    ) -> some View {
        let trimmedPrompt = current.prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        VStack(alignment: .leading, spacing: rem(6)) {
            Text("Prompt")
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textSecondary)
            TextEditor(text: draftBinding.prompt)
                .font(TranscriberTheme.font(size: 12))
                .foregroundStyle(TranscriberTheme.textPrimary)
                .scrollContentBackground(.hidden)
                .focused($promptFocused)
                .frame(minHeight: rem(130))
                .padding(TranscriberTheme.spacing8)
                .modifier(TemplateEditorChrome(
                    isFocused: promptFocused,
                    isInvalid: showContentError && trimmedPrompt.isEmpty && normalizedSkeleton == nil
                ))
                .accessibilityLabel("Prompt")
            if trimmedPrompt.isEmpty && normalizedSkeleton != nil {
                Text("No prompt instructions; the output skeleton is sent alone")
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }
            if showContentError && trimmedPrompt.isEmpty && normalizedSkeleton == nil {
                Text("Enter the prompt instructions or an output skeleton for this template.")
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.destructiveText)
            }
        }
    }

    @ViewBuilder
    private func previewPanel(
        current: MeetingTemplatesPageLogic.Draft,
        fixture: MeetingTemplatePreviewFixture,
        normalizedSkeleton: String?
    ) -> some View {
        let previewText: String = {
            if let normalizedSkeleton, MeetingTemplateSkeletonValidator.isValid(normalizedSkeleton) {
                return MeetingTemplateSkeleton.preview(skeleton: normalizedSkeleton, fixture: fixture)
            }
            return current.prompt
        }()
        let tailText = MeetingTemplateSkeleton.instructionTail(
            prompt: current.prompt,
            skeleton: normalizedSkeleton,
            fixture: fixture
        )
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            Text("Preview")
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textSecondary)
            TranscriberSegmentedSwitch(
                options: MeetingTemplateSkeleton.fixtures.map(\.id),
                selection: $previewFixtureID,
                accessibilityLabel: "Preview fixture",
                selectedKind: .tinted,
                size: .compact,
                title: { id in MeetingTemplatesPageLogic.fixture(id: id).title }
            )
            Text("\(fixture.title) · \(MeetingTemplateSkeleton.previewSampleNotice)")
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
            Text(previewText.isEmpty ? "No content to preview yet." : previewText)
                .font(TranscriberTheme.font(size: 12, design: .monospaced))
                .foregroundStyle(TranscriberTheme.textPrimary)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(TranscriberTheme.spacing12)
                .modifier(TemplateEditorChrome(isFocused: false, isInvalid: false))
            DisclosureGroup("Instruction tail", isExpanded: $showInstructionTail) {
                Text(tailText)
                    .font(TranscriberTheme.font(size: 12, design: .monospaced))
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(TranscriberTheme.spacing12)
                    .modifier(TemplateEditorChrome(isFocused: false, isInvalid: false))
                    .padding(.top, rem(6))
            }
            .font(TranscriberTheme.caption())
        }
    }

    @ViewBuilder
    private func iconPicker(_ selection: Binding<String>) -> some View {
        let columns = [
            GridItem(.adaptive(minimum: rem(36), maximum: rem(36)), spacing: rem(6)),
        ]
        let currentIcon = selection.wrappedValue
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            HStack(spacing: TranscriberTheme.spacing8) {
                Image(systemName: currentIcon)
                    .font(.system(size: TranscriberTheme.iconMedium, weight: .medium))
                    .foregroundStyle(TranscriberTheme.accentText)
                    .frame(width: rem(24), height: rem(24))
                    .background(TranscriberTheme.accentSubtle)
                    .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                Text(selectedIconLabel(currentIcon))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
            }
            LazyVGrid(columns: columns, alignment: .leading, spacing: rem(6)) {
                ForEach(MeetingTemplates.customIconOptions) { icon in
                    Button {
                        selection.wrappedValue = icon.symbolName
                    } label: {
                        Image(systemName: icon.symbolName)
                            .font(.system(size: TranscriberTheme.iconMedium, weight: .medium))
                            .foregroundStyle(
                                currentIcon == icon.symbolName
                                    ? TranscriberTheme.accentText
                                    : TranscriberTheme.textSecondary
                            )
                            .frame(maxWidth: .infinity, minHeight: rem(28))
                            .background(
                                RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                                    .fill(
                                        currentIcon == icon.symbolName
                                            ? TranscriberTheme.accent.opacity(TranscriberTheme.opacitySubtle)
                                            : TranscriberTheme.backgroundRaised
                                    )
                            )
                            .overlay {
                                RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                                    .strokeBorder(
                                        currentIcon == icon.symbolName
                                            ? TranscriberTheme.accent.opacity(TranscriberTheme.opacityMedium)
                                            : TranscriberTheme.surfaceBorder,
                                        lineWidth: TranscriberTheme.hairline
                                    )
                            }
                    }
                    .buttonStyle(.plain)
                    .help(icon.label)
                    .accessibilityLabel(icon.label)
                    .accessibilityAddTraits(currentIcon == icon.symbolName ? .isSelected : [])
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func selectedIconLabel(_ icon: String) -> String {
        MeetingTemplates.customIconOptions.first(where: { $0.symbolName == icon })?.label ?? "Custom"
    }

    private func kindLabel(_ kind: MeetingTemplateKind) -> String {
        switch kind {
        case .auto: return "Auto"
        case .builtin: return "Built-in"
        case .custom: return "Custom"
        }
    }

    // MARK: - 9. ACTIONS AND STATE

    private func applyRenderStateIfNeeded() {
        guard let renderState else { return }
        if let renderDraft = renderState.draft {
            selection = renderState.selection ?? renderDraft.id
            draft = renderDraft
        } else if let selection = renderState.selection {
            applySelection(selection)
        }
        if let previewFixtureID = renderState.previewFixtureID {
            self.previewFixtureID = previewFixtureID
        }
        if renderState.showInstructionTail {
            showInstructionTail = true
        }
    }

    private func requestSelection(_ id: String) {
        if isDirty {
            pendingAction = .select(id)
            return
        }
        applySelection(id)
    }

    private func applySelection(_ id: String) {
        selection = id
        showNameError = false
        showContentError = false
        saveError = nil
        if let custom = customTemplates.first(where: { $0.id == id }) {
            draft = MeetingTemplatesPageLogic.Draft(template: custom)
        } else {
            draft = nil
        }
        narrowShowsDetail = true
    }

    private func beginNewTemplate() {
        if isDirty {
            pendingAction = .newDraft
            return
        }
        startNewDraft()
    }

    private func startNewDraft() {
        selection = nil
        draft = MeetingTemplatesPageLogic.Draft()
        showNameError = false
        showContentError = false
        saveError = nil
        narrowShowsDetail = true
    }

    private func requestDuplicate(_ id: String) {
        if isDirty {
            pendingAction = .duplicate(id)
            return
        }
        beginDuplicate(id: id)
    }

    private func beginDuplicate(id: String) {
        let source: MeetingTemplatesPageLogic.Draft
        if let starter = starters.first(where: { $0.id == id }) {
            source = MeetingTemplatesPageLogic.Draft(
                id: nil,
                name: starter.title,
                prompt: starter.promptBody,
                icon: starter.icon,
                skeleton: starter.skeleton ?? ""
            )
        } else if let custom = customTemplates.first(where: { $0.id == id }) {
            source = MeetingTemplatesPageLogic.Draft(
                id: nil,
                name: custom.name,
                prompt: custom.prompt,
                icon: custom.icon,
                skeleton: custom.skeleton ?? ""
            )
        } else {
            return
        }
        let unique = MeetingTemplatesPageLogic.duplicatedName(
            for: source.name,
            existingNames: customTemplates.map(\.name)
        )
        selection = nil
        draft = MeetingTemplatesPageLogic.Draft(
            id: nil,
            name: unique,
            prompt: source.prompt,
            icon: source.icon,
            skeleton: source.skeleton
        )
        showNameError = false
        showContentError = false
        saveError = nil
        narrowShowsDetail = true
    }

    private func startDraft(from definition: MeetingTemplateDefinition) {
        let unique = MeetingTemplatesPageLogic.duplicatedName(
            for: definition.title,
            existingNames: customTemplates.map(\.name)
        )
        selection = nil
        draft = MeetingTemplatesPageLogic.Draft(
            id: nil,
            name: unique,
            prompt: definition.promptBody,
            icon: definition.icon,
            skeleton: definition.skeleton ?? ""
        )
        showNameError = false
        showContentError = false
        saveError = nil
        narrowShowsDetail = true
    }

    private func run(_ action: PendingAction) {
        switch action {
        case .select(let id):
            applySelection(id)
        case .newDraft:
            startNewDraft()
        case .duplicate(let id):
            beginDuplicate(id: id)
        }
    }

    private func persistDraft() {
        guard let current = draft else { return }
        let check = MeetingTemplatesPageLogic.validateSave(
            name: current.name,
            prompt: current.prompt,
            skeleton: current.skeleton
        )
        showNameError = check.nameError
        showContentError = check.contentError
        guard check.canSave else {
            AccessibilityNotification.Announcement("Cannot save the template yet.").post()
            return
        }
        let trimmedName = current.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPrompt = current.prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let savedID: String
        if let id = current.id {
            guard customTemplates.contains(where: { $0.id == id }) else {
                saveError = "This template no longer exists."
                return
            }
            let saved = controller.updateCustomMeetingTemplate(
                id: id,
                name: trimmedName,
                prompt: trimmedPrompt,
                icon: current.icon,
                skeleton: check.normalizedSkeleton
            )
            guard saved else {
                saveError = "Could not save the template to config.json."
                return
            }
            savedID = id
        } else {
            guard let newID = controller.createCustomMeetingTemplate(
                name: trimmedName,
                prompt: trimmedPrompt,
                icon: current.icon,
                skeleton: check.normalizedSkeleton
            ) else {
                saveError = "Could not save the template to config.json."
                return
            }
            savedID = newID
        }
        let savedTemplate = CustomMeetingTemplate(
            id: savedID,
            name: trimmedName,
            prompt: trimmedPrompt,
            icon: current.icon,
            skeleton: check.normalizedSkeleton
        )
        selection = savedID
        draft = MeetingTemplatesPageLogic.Draft(template: savedTemplate)
        saveError = nil
        showNameError = false
        showContentError = false
        nameFocused = false
        AccessibilityNotification.Announcement("Template saved.").post()
    }

    private func cancelDraft() {
        if let id = draft?.id, let custom = customTemplates.first(where: { $0.id == id }) {
            draft = MeetingTemplatesPageLogic.Draft(template: custom)
        } else {
            draft = nil
        }
        showNameError = false
        showContentError = false
        saveError = nil
        nameFocused = false
    }

    private func confirmDelete() {
        guard let template = templateToDelete else { return }
        let previousCustomIDs = customTemplates.map(\.id)
        let remainingCustomIDs = customTemplates.filter { $0.id != template.id }.map(\.id)
        let selectedWasDeleted = selection == template.id || draft?.id == template.id
        controller.deleteCustomMeetingTemplate(id: template.id)
        templateToDelete = nil
        guard selectedWasDeleted else { return }
        let next = MeetingTemplatesPageLogic.reconciledSelection(
            selectedID: selection ?? template.id,
            previousOrder: previousCustomIDs,
            newOrder: remainingCustomIDs,
            starterIDs: starters.map(\.id)
        ) ?? MeetingTemplates.autoID
        applySelection(next)
    }

    private func moveTemplate(id: String, direction: MeetingTemplatesPageLogic.MoveDirection) {
        guard !isDirty else { return }
        _ = controller.moveCustomMeetingTemplate(id: id, direction: direction)
    }

    private func reconcileSelection(previousCustomIDs: [String], currentCustomIDs: [String]) {
        guard let currentID = draft?.id ?? (selection.flatMap { previousCustomIDs.contains($0) ? $0 : nil }),
              !currentCustomIDs.contains(currentID) else { return }
        let next = MeetingTemplatesPageLogic.reconciledSelection(
            selectedID: currentID,
            previousOrder: previousCustomIDs,
            newOrder: currentCustomIDs,
            starterIDs: starters.map(\.id)
        ) ?? MeetingTemplates.autoID
        applySelection(next)
    }

    private func handleKey(
        _ command: TranscriberListCommand,
        focus: TranscriberKeyRouting.Focus,
        root: [TranscriberActionSection]
    ) -> Bool {
        if TranscriberContextMenuCoordinator.isAnyOpen { return false }
        if panel.isOpen { return handlePanelKey(command, root: root) }
        switch command {
        case .moveUp:
            guard focus == .none else { return false }
            if let next = TranscriberListSelection.moved(selection ?? draft?.id, in: orderedIDs, by: -1) {
                requestSelection(next)
            }
            return true
        case .moveDown:
            guard focus == .none else { return false }
            if let next = TranscriberListSelection.moved(selection ?? draft?.id, in: orderedIDs, by: 1) {
                requestSelection(next)
            }
            return true
        case .activate:
            guard focus == .none, primaryAction != nil else { return false }
            runPrimary()
            return true
        case .escape:
            if narrowShowsDetail {
                narrowShowsDetail = false
                return true
            }
            return false
        case .itemMenu:
            guard focus == .none, let selected = selection,
                  customTemplates.contains(where: { $0.id == selected }) else { return false }
            return TranscriberSecondaryClickRegistry.shared.trigger(itemID: Self.menuItemID(selected))
        case .shortcut(let shortcut):
            if shortcut == TemplatesShortcuts.actions {
                togglePanel()
                return true
            }
            guard focus == .none,
                  let action = TranscriberActionPanelLogic.action(for: shortcut, in: root) else { return false }
            action.perform()
            return true
        }
    }

    private func handlePanelKey(_ command: TranscriberListCommand, root: [TranscriberActionSection]) -> Bool {
        switch command {
        case .moveUp, .moveDown:
            panel.move(by: command == .moveUp ? -1 : 1, root: root)
            return true
        case .activate:
            let current = panel.selectedID(root: root)
            if let action = TranscriberActionPanelLogic.flattened(panel.visibleSections(root: root)).first(where: { $0.id == current }) {
                runPanelAction(action)
            }
            return true
        case .escape:
            panel.back()
            return true
        case .itemMenu:
            return false
        case .shortcut(let shortcut):
            if shortcut == TemplatesShortcuts.actions {
                panel.close()
                return true
            }
            guard let action = TranscriberActionPanelLogic.action(for: shortcut, in: panel.currentSections(root: root)) else {
                return false
            }
            runPanelAction(action)
            return true
        }
    }

    /// The bar's primary button and Return in the list run the same action.
    private func runPrimary() {
        switch primaryAction {
        case .save:
            persistDraft()
        case .edit:
            narrowShowsDetail = true
            nameFocused = true
        case .duplicate:
            if let selection { requestDuplicate(selection) }
        case nil:
            break
        }
    }

    /// Puts a placeholder at the caret of the skeleton editor through the text view itself, so
    /// undo and the selection behave as for typed text. When the editor does not hold the caret
    /// the token goes on its own line at the end, and the editor takes focus.
    private func insertPlaceholder(_ token: String, into current: MeetingTemplatesPageLogic.Draft) {
        if skeletonFocused,
           let editor = NSApp.keyWindow?.firstResponder as? NSTextView,
           !editor.isFieldEditor,
           editor.string == current.skeleton {
            editor.insertText(token, replacementRange: editor.selectedRange())
            return
        }
        var updated = current
        updated.skeleton = MeetingTemplatesPageLogic.appendingPlaceholder(token, to: current.skeleton)
        draft = updated
        skeletonFocused = true
    }

    // MARK: - 10. IMPORT AND EXPORT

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
            isImporting = true
            let task = controller.importTemplates(from: url) { message in
                let mapped = MeetingTemplatesPageLogic.importBanner(for: message)
                banner = TemplatesBannerMessage(message: mapped.message, isError: mapped.isError)
                isImporting = false
            }
            if task == nil {
                isImporting = false
                banner = TemplatesBannerMessage(message: "An import is already running.", isError: true)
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
                let mapped = MeetingTemplatesPageLogic.importBanner(for: message)
                banner = TemplatesBannerMessage(message: mapped.message, isError: mapped.isError)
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
}

// MARK: - 10b. EDITOR CHROME
/// The box of the skeleton and prompt editors and of the preview text: the field radius and the
/// field edge of `TranscriberFieldStyle`, so they read as the same kind of box as the Name field.
private struct TemplateEditorChrome: ViewModifier {
    let isFocused: Bool
    let isInvalid: Bool

    func body(content: Content) -> some View {
        let edge = TranscriberFieldStyle.edge(chrome: .boxed, isFocused: isFocused, isInvalid: isInvalid)
        content
            .background(TranscriberTheme.backgroundBase)
            .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            .overlay {
                if let edge {
                    RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                        .strokeBorder(edge.color, lineWidth: edge.width)
                        .allowsHitTesting(false)
                }
            }
    }
}

// MARK: - 11. SCREENSHOT RENDER STATE
/// The state the screenshot reference opens the Templates page in, such as a selected template,
/// an edited draft or a chosen preview fixture. The app never sets one.
struct TemplatesPageRenderState: Equatable {
    var selection: String?
    var draft: MeetingTemplatesPageLogic.Draft?
    var previewFixtureID: String?
    var showInstructionTail = false
}

private struct TemplatesPageRenderStateKey: EnvironmentKey {
    static let defaultValue: TemplatesPageRenderState? = nil
}

extension EnvironmentValues {
    var templatesPageRenderState: TemplatesPageRenderState? {
        get { self[TemplatesPageRenderStateKey.self] }
        set { self[TemplatesPageRenderStateKey.self] = newValue }
    }
}
