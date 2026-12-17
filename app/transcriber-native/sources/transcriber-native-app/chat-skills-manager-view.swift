// ───────────────────────────────────────────────────────────────
// MODULE: Chat Skills Manager View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: MIT
// The Manage skills sheet of the Chat window: every skill grouped by source with a Show in menu
// box and a drag handle, and a detail pane that says what the selected skill reads, where else
// it is used, its instructions and the actions its source allows.
// MARK: - 1. IMPORTS
import AppKit
import TranscriberCore
import SwiftUI
import UniformTypeIdentifiers

// MARK: - 2. KEYS
/// The sheet's keys, kept apart from the view so a test can read them. Drag to reorder has a
/// keyboard twin, Option-Command with an arrow, as a list's move-up and move-down commands do.
enum ChatSkillsManagerKeys {
    enum Action: Equatable {
        case select(Int)
        case move(Int)
        case toggleShown
        case close
    }

    static let moveUp = TranscriberShortcut(key: .upArrow, [.command, .option])
    static let moveDown = TranscriberShortcut(key: .downArrow, [.command, .option])

    static func action(for command: TranscriberListCommand) -> Action? {
        switch command {
        case .moveUp: .select(-1)
        case .moveDown: .select(1)
        case .escape: .close
        case .shortcut(let shortcut) where shortcut == moveUp: .move(-1)
        case .shortcut(let shortcut) where shortcut == moveDown: .move(1)
        case .shortcut(let shortcut) where shortcut == TranscriberShortcut(" "): .toggleShown
        default: nil
        }
    }
}

// MARK: - 3. VIEW
struct ChatSkillsManagerView: View {
    let appState: AppState
    let controller: TranscriberController
    let onClose: () -> Void
    /// The skill selected when the sheet opens, set by tests and the screenshot reference.
    var initialSelection: String? = nil

    @State private var selectedID: String?
    @State private var query = ""
    @FocusState private var queryFocused: Bool
    @State private var editor: SkillEditorDraft?
    @State private var deleting: TranscriberHistoryTask?
    @State private var dropTarget: String?

    private var catalog: [TranscriberHistoryTask] { TranscriberHistoryTask.catalog(custom: appState.config.customMeetingTemplates) }
    private var hidden: [String] { appState.config.chatHiddenSkillIDs }
    private var order: [String] { appState.config.chatSkillOrder }
    private var groups: [ChatSkillGroup] {
        ChatSkillsMenu.groups(catalog.filter { ChatSkillsMenu.matches($0, query: query) }, order: order,
                              hidden: hidden, includeHidden: true)
    }
    private var rows: [TranscriberHistoryTask] { groups.flatMap(\.skills) }
    private var selected: TranscriberHistoryTask? {
        rows.first { $0.id == selectedID } ?? rows.first
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Rectangle().fill(TranscriberTheme.listHairline).frame(height: TranscriberTheme.hairline)
            HStack(spacing: 0) {
                list
                    .frame(width: rem(ChatSkillsManagerMetrics.listWidth))
                Rectangle().fill(TranscriberTheme.listHairline).frame(width: TranscriberTheme.hairline)
                detail
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
        .frame(width: rem(ChatSkillsManagerMetrics.width), height: rem(ChatSkillsManagerMetrics.height))
        .background(TranscriberTheme.backgroundBase)
        .onAppear { selectedID = initialSelection ?? selectedID }
        .transcriberKeyMonitor(isActive: editor == nil && deleting == nil) { command, focus in
            handle(command, focus: focus)
        }
        .sheet(item: $editor) { draft in
            MeetingTemplatesManagerView(appState: appState, controller: controller, onClose: { editor = nil },
                                        initialDraft: draft, onSaved: { id in
                selectedID = "template-" + id
                editor = nil
            })
        }
        .alert(deleting.map { "Delete “\($0.title)”?" } ?? "",
               isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } })) {
            // Cancel is the default for a destructive choice; Delete takes Command-Backspace.
            Button("Cancel", role: .cancel) { deleting = nil }
            Button("Delete", role: .destructive) { deleteSelected() }
                .keyboardShortcut(.delete, modifiers: .command)
        } message: {
            Text("It is also a meeting template, so it is removed from the template picker too. Meetings already summarized keep their notes.")
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Manage skills")
        .accessibilityIdentifier(ChatPopoverIdentifiers.skillsManager)
    }

    // MARK: Header
    private var header: some View {
        HStack(alignment: .center, spacing: rem(12)) {
            Text(ChatSkillsMenu.menuTitle)
                .font(TranscriberTheme.title2())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(ChatSkillsMenu.sheetSubtitle)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            button("Import SKILL.md…", kind: .secondary) { importSkill() }
            button("New skill", kind: .primary) { editor = SkillEditorDraft() }
            button("Done", kind: .quiet) { onClose() }
                .keyboardShortcut(.cancelAction)
        }
        .padding(.horizontal, rem(16))
        .padding(.vertical, rem(12))
    }

    // MARK: List
    private var list: some View {
        VStack(spacing: 0) {
            TranscriberSearchField("Search", text: $query, isFocused: $queryFocused,
                              accessibilityLabel: "Search skills")
                .padding(rem(8))
            Rectangle().fill(TranscriberTheme.listHairline).frame(height: TranscriberTheme.hairline)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if rows.isEmpty {
                            Text("No matching skills")
                                .font(TranscriberTheme.callout())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .padding(rem(10))
                        }
                        ForEach(groups) { group in
                            TranscriberActionSectionHeader(title: group.title)
                            ForEach(group.skills) { skill in
                                listRow(skill).id(skill.id)
                            }
                            // The end of a group takes a drop too, so a skill can move to the last place.
                            Color.clear.frame(height: rem(6))
                                .dropDestination(for: String.self) { ids, _ in
                                    drop(ids.first, before: nil)
                                }
                        }
                    }
                    .padding(rem(TranscriberListMetrics.actionPanelPadding))
                }
                .onChange(of: selectedID) { _, id in
                    if let id { proxy.scrollTo(id) }
                }
            }
        }
    }

    private func listRow(_ skill: TranscriberHistoryTask) -> some View {
        let isSelected = skill.id == selected?.id
        let isShown = !hidden.contains(skill.id)
        return HStack(spacing: rem(8)) {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: rem(10), weight: .medium))
                .foregroundStyle(TranscriberTheme.textTertiary)
                .frame(width: rem(12))
                .help("Drag to reorder. Option-Command-Up and Down move the selected skill.")
                .accessibilityHidden(true)
            Toggle("", isOn: Binding(get: { isShown }, set: { setShown(skill, $0) }))
                .toggleStyle(.checkbox)
                .labelsHidden()
                .accessibilityLabel("Show \(skill.title) in the menu")
            Text(skill.title)
                .font(TranscriberTheme.font(size: 13))
                .foregroundStyle(isShown ? TranscriberTheme.textPrimary : TranscriberTheme.textSecondary)
                .lineLimit(1)
                .truncationMode(.tail)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, rem(8))
        .frame(maxWidth: .infinity, minHeight: rem(TranscriberListMetrics.actionPanelRowHeight), alignment: .leading)
        .background(TranscriberSelectionPlate(isSelected: isSelected, radius: rem(7)))
        .overlay(alignment: .top) {
            // A drop line above the row the dragged skill would land in front of.
            if dropTarget == skill.id {
                Rectangle().fill(TranscriberTheme.accentText).frame(height: rem(2)).allowsHitTesting(false)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { selectedID = skill.id }
        .draggable(skill.id)
        .dropDestination(for: String.self) { ids, _ in
            drop(ids.first, before: skill.id)
        } isTargeted: { targeted in
            dropTarget = targeted ? skill.id : (dropTarget == skill.id ? nil : dropTarget)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(skill.title)
        .accessibilityValue(isShown ? "Shown in menu" : "Hidden from menu")
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
        .accessibilityAction { selectedID = skill.id }
        .accessibilityAction(named: isShown ? "Hide from menu" : "Show in menu") { setShown(skill, !isShown) }
        .accessibilityAction(named: "Move up") { move(skill, by: -1) }
        .accessibilityAction(named: "Move down") { move(skill, by: 1) }
    }

    // MARK: Detail
    @ViewBuilder
    private var detail: some View {
        if let skill = selected {
            ScrollView {
                VStack(alignment: .leading, spacing: rem(14)) {
                    HStack(spacing: rem(10)) {
                        Image(systemName: skill.icon)
                            .font(.system(size: rem(14), weight: .medium))
                            .foregroundStyle(TranscriberTheme.accentText)
                            .frame(width: rem(28), height: rem(28))
                            .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                            .accessibilityHidden(true)
                        Text(skill.title)
                            .font(TranscriberTheme.font(size: 17, weight: .semibold))
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .lineLimit(1)
                            .accessibilityAddTraits(.isHeader)
                        TranscriberBadge(text: ChatSkillsMenu.kind(of: skill), tone: .neutral, neutralInk: TranscriberTheme.textSecondary)
                        TranscriberBadge(text: ChatSkillsMenu.origin(of: skill), tone: .neutral, neutralInk: TranscriberTheme.textSecondary)
                    }
                    Text(skill.summary)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    VStack(alignment: .leading, spacing: rem(8)) {
                        fact("Shown in menu") {
                            Toggle(isOn: Binding(get: { !hidden.contains(skill.id) }, set: { setShown(skill, $0) })) {
                                Text(hidden.contains(skill.id) ? "No. A search still finds it, and Chat may still choose it."
                                     : "Yes, in the sparkle menu and in /")
                                    .font(TranscriberTheme.callout())
                                    .foregroundStyle(TranscriberTheme.textPrimary)
                            }
                            .toggleStyle(.transcriberSwitch)
                        }
                        fact("Reads") { factText(ChatSkillsMenu.reads(skill).prefix(1).uppercased() + ChatSkillsMenu.reads(skill).dropFirst()) }
                        fact("Also used for") { factText(ChatSkillsMenu.alsoUsedFor(skill)) }
                        fact("Tag") {
                            Text(ChatSkillsMenu.tag(of: skill))
                                .font(TranscriberTheme.font(size: 13, weight: .semibold))
                                .foregroundStyle(TranscriberTheme.textPrimary)
                                .textSelection(.enabled)
                        }
                    }
                    Text("Instructions")
                        .font(TranscriberTheme.captionMedium())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text((try? skill.loadInstructions()) ?? "These instructions could not be read.")
                        .font(TranscriberTheme.font(size: 12, design: .monospaced))
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .textSelection(.enabled)
                        .lineLimit(9)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(rem(10))
                        .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
                        .overlay(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                            .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1).allowsHitTesting(false))
                    actions(for: skill)
                }
                .padding(rem(18))
            }
        } else {
            Text("No skill selected")
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func fact<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: rem(12)) {
            Text(label)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .frame(width: rem(ChatSkillsManagerMetrics.factLabelWidth), alignment: .leading)
            content()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private func factText(_ text: String) -> some View {
        Text(text)
            .font(TranscriberTheme.callout())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func actions(for skill: TranscriberHistoryTask) -> some View {
        VStack(alignment: .leading, spacing: rem(8)) {
            HStack(spacing: rem(8)) {
                if skill.personal {
                    button("Edit…", kind: .secondary) { edit(skill, duplicate: false) }
                }
                button(skill.personal ? "Duplicate…" : "Duplicate to edit…", kind: .secondary) { edit(skill, duplicate: true) }
                if skill.source != .history {
                    button("Open in Templates", kind: .secondary) { openInTemplates() }
                }
                if skill.personal {
                    button("Delete…", kind: .destructive) { deleting = skill }
                }
            }
            Text(skill.personal ? ChatSkillsMenu.yoursNote : ChatSkillsMenu.builtInNote)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// A labelled button: the label carries the padding and height, the style the fills.
    private func button(_ title: String, kind: TranscriberButtonStyle.Kind, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(TranscriberTheme.font(size: 12, weight: .medium))
                .lineLimit(1)
                .padding(.horizontal, rem(10))
                .frame(minHeight: TranscriberTheme.controlHeight)
        }
        .buttonStyle(.transcriber(kind))
        .fixedSize()
    }

    // MARK: Changes
    private func handle(_ command: TranscriberListCommand, focus: TranscriberKeyRouting.Focus) -> Bool {
        guard let action = ChatSkillsManagerKeys.action(for: command) else { return false }
        switch action {
        case .select(let offset):
            selectedID = TranscriberListSelection.moved(selected?.id, in: rows.map(\.id), by: offset)
        case .move(let offset):
            guard let skill = selected else { return true }
            move(skill, by: offset)
        case .toggleShown:
            guard focus == .none, let skill = selected else { return false }
            setShown(skill, hidden.contains(skill.id))
        case .close:
            onClose()
        }
        return true
    }

    private func setShown(_ skill: TranscriberHistoryTask, _ isShown: Bool) {
        controller.updateConfig { $0.chatHiddenSkillIDs = ChatSkillsMenu.settingHidden(skill.id, !isShown, in: $0.chatHiddenSkillIDs) }
    }

    private func move(_ skill: TranscriberHistoryTask, by offset: Int) {
        selectedID = skill.id
        controller.updateConfig { $0.chatSkillOrder = ChatSkillsMenu.moved(skill.id, by: offset, catalog: catalog, order: $0.chatSkillOrder) }
    }

    private func drop(_ id: String?, before target: String?) -> Bool {
        dropTarget = nil
        guard let id, catalog.contains(where: { $0.id == id }) else { return false }
        controller.updateConfig { $0.chatSkillOrder = ChatSkillsMenu.dropped(id, before: target, catalog: catalog, order: $0.chatSkillOrder) }
        selectedID = id
        return true
    }

    private func edit(_ skill: TranscriberHistoryTask, duplicate: Bool) {
        editor = try? ChatSkillsMenu.editorDraft(for: skill, duplicate: duplicate, custom: appState.config.customMeetingTemplates)
    }

    private func deleteSelected() {
        guard let skill = deleting, let id = ChatSkillsMenu.templateID(of: skill) else { deleting = nil; return }
        deleting = nil
        controller.deleteCustomMeetingTemplate(id: id)
        // The deleted skill's id leaves the hidden list and the order, so neither keeps a ghost.
        controller.updateConfig {
            $0.chatHiddenSkillIDs.removeAll { $0 == skill.id }
            $0.chatSkillOrder.removeAll { $0 == skill.id }
        }
        selectedID = nil
    }

    private func openInTemplates() {
        onClose()
        controller.openHistoryWindow(tab: .templates)
    }

    private func importSkill() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        panel.allowsMultipleSelection = false
        panel.prompt = "Review skill"
        panel.begin { result in
            guard result == .OK, let url = panel.url else { return }
            editor = try? SkillEditorDraft(importing: url)
        }
    }
}

// MARK: - 4. METRICS
enum ChatSkillsManagerMetrics {
    static let width: CGFloat = 760
    static let height: CGFloat = 600
    static let listWidth: CGFloat = 260
    static let factLabelWidth: CGFloat = 100
}
