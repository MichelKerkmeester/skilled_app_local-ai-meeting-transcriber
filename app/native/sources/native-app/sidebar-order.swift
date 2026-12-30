// ───────────────────────────────────────────────────────────────
// MODULE: Sidebar Order
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import AppKit
import SwiftUI
import UniformTypeIdentifiers

// MARK: - 1a. SIDEBAR WORDS
/// The visible words of the sidebar, its groups and their menus.
enum SidebarWords {
    static let searchLabel = "Search all history"
    static let menu = "Menu"
    static let newGroup = "New group"
    static let groupName = "Group name"
    static let nameInUse = "Name already in use"
    static let dragHere = "Drag a row here"
    static let rename = "Rename"
    static let foldGroup = "Fold group"
    static let openGroup = "Open group"
    static let removeGroup = "Remove group"
    static let moveUp = "Move up"
    static let moveDown = "Move down"
    static let moveGroupUp = "Move group up"
    static let moveGroupDown = "Move group down"
    static let moveToGroup = "Move to group"
    static let removeFromGroup = "Remove from group"
    static let resetSidebar = "Reset sidebar"
    static let resetDone = "Sidebar reset."
    static let undo = "Undo"
    static let groupActions = "Group actions"
    static let rowReorderHint = "Drag to move it, also into a group, or use its actions."
    static let groupReorderHint = "Click to fold or open, drag to move the group."

    static func newGroup(with row: String) -> String { "\(newGroup) with \(row)" }
    static func moveTo(_ group: String) -> String { "Move to \(group)" }

    static func removed(_ group: String, hadRows: Bool) -> String {
        hadRows ? "\(group) removed. Its rows are in \(menu)." : "\(group) removed."
    }

    /// What VoiceOver reads for a group heading.
    static func groupLabel(_ name: String, rows: Int, isFolded: Bool) -> String {
        "\(name), group, \(rows) \(rows == 1 ? "row" : "rows"), \(isFolded ? "folded" : "open")"
    }

    /// The tooltip of a rail icon, which has no room for the row's name or its group's.
    static func railHelp(_ row: String, group: String?, shortcut: TranscriberShortcut?) -> String {
        let name = group.map { "\(row), in \($0)" } ?? row
        return shortcut.map { "\(name) (\($0.label))" } ?? name
    }
}

// MARK: - 2. FIXED ROWS
/// Chat and Terminal stand at the foot above Settings. They do not move, scroll or join a group.
enum SidebarFixedRows {
    static func tabs(privateMode: Bool) -> [DashboardTab] {
        AgentTerminalScreenPolicy.sidebarItemVisible(privateMode: privateMode)
            ? [.meetingChat, .terminal] : [.meetingChat]
    }
}

// MARK: - 2a. SIDEBAR METRICS
/// The numbers of the sidebar column: Raycast's 28 point rows.
enum SidebarMetrics {
    static let rowHeight: CGFloat = TranscriberRowHeight.sidebar.height
    /// The line that shows where a dragged destination would land, and how far it reaches past
    /// the row's edge to stand between two rows.
    static let dropMarkerHeight: CGFloat = 3
    static let dropMarkerReach: CGFloat = 2
}

// MARK: - 2b. SIDEBAR SHORTCUTS
/// The keys of the View menu that open each destination, which the sidebar shows as hints on
/// hover. A key belongs to its destination and stays with it wherever the person puts the row,
/// so no key a person knows moves. Settings keeps Command-comma and Terminal has no key.
enum SidebarShortcuts {
    static let search = TranscriberShortcut("f", .command)

    /// Whether the Find key goes to the settings field, which the Settings header advertises,
    /// rather than to the global search of the sidebar's Search row.
    static func findsInSettings(on tab: DashboardTab) -> Bool { tab == .settings }

    /// Whether the Find key goes to the open chat's find bar on the Chat page.
    static func findsInChat(on tab: DashboardTab) -> Bool { tab == .meetingChat }

    /// The key the sidebar's Search row shows: none on Settings, where the key finds a setting,
    /// and none on Chat, where the key finds in the open chat.
    static func search(on tab: DashboardTab) -> TranscriberShortcut? {
        findsInSettings(on: tab) || findsInChat(on: tab) ? nil : search
    }

    /// The tooltip of the icon rail's Search button, which has no room for the key cap.
    static func searchHelp(on tab: DashboardTab) -> String {
        search(on: tab).map { "\(searchLabel) (\($0.label))" } ?? searchLabel
    }

    static let searchLabel = SidebarWords.searchLabel

    /// The Settings row's key, the app menu's Settings item.
    static let settings = TranscriberShortcut(",", .command)

    static let calendar = TranscriberShortcut("8", .command)

    private static let numbers: [DashboardTab: Int] = [
        .meetings: 1, .templates: 2, .people: 3, .dictionary: 4,
        .dictations: 5, .insights: 6, .meetingChat: 7
    ]

    static func shortcut(for tab: DashboardTab) -> TranscriberShortcut? {
        if tab == .calendar { return calendar }
        return numbers[tab].map { TranscriberShortcut(String($0), .command) }
    }

    /// Every numbered destination from the top of the sidebar, for the View menu.
    static func destinations(in layout: SidebarLayout) -> [(tab: DashboardTab, shortcut: TranscriberShortcut)] {
        (layout.allRows + [.meetingChat]).compactMap { tab in shortcut(for: tab).map { (tab, $0) } }
    }

    /// A row's tooltip: its name and, when it has one, its key.
    static func help(for tab: DashboardTab, label: String) -> String {
        shortcut(for: tab).map { "\(label) (\($0.label))" } ?? label
    }
}

/// What a destination row shows on its right, beside any New badge. The mark takes the room it
/// draws and keeps none while it draws nothing, so the count beside the word gives way only to
/// a key sign or tag really on show.
enum SidebarRowAccessory: Equatable {
    case none
    case shortcut(TranscriberShortcut)

    /// The View menu key while the pointer is over the row or the keyboard rests on it, else
    /// nothing. The count of a row stands beside its word, not at the right.
    static func accessory(for tab: DashboardTab, isHovered: Bool, isFocused: Bool = false) -> SidebarRowAccessory {
        if (isHovered || isFocused), let shortcut = SidebarShortcuts.shortcut(for: tab) {
            return .shortcut(shortcut)
        }
        return .none
    }

    /// The count a destination row draws directly beside its word, where the page has one:
    /// Dictations counts its dictations, Dictionary its words and Calendar the meetings still
    /// to come today, and a page that shows no count draws none. Meetings keeps its own count.
    static func count(for tab: DashboardTab, dictationCount: Int, dictionaryCount: Int = 0,
                      calendarCount: Int = 0) -> Int? {
        if tab == .dictations, dictationCount > 0 { return dictationCount }
        if tab == .dictionary, dictionaryCount > 0 { return dictionaryCount }
        if tab == .calendar, calendarCount > 0 { return calendarCount }
        return nil
    }
}

/// The Settings row's update capsule: the icon column and gap the row reserves before its label,
/// and the accessibility value it carries while an update is waiting. The row tries the label
/// size first in a horizontal fit and drops the capsule to its indicator before the label could
/// wrap or truncate.
enum SidebarUpdateRowLogic {
    static let iconColumnWidth: CGFloat = TranscriberStep.glyph20
    static let rowGap: CGFloat = TranscriberStep.space8

    /// The Accessibility value the row carries while an update is waiting, so the availability is
    /// announced on the Settings row itself.
    static func accessibilityValue(updateLabel: String?, tooltip: String?) -> String {
        guard let updateLabel else { return "" }
        return [updateLabel, tooltip].compactMap { $0 }.joined(separator: ". ")
    }
}

/// What a sidebar drag carries. Row and group payloads stay apart, and releasing the provider
/// clears the session so a later outside drag inherits no marker.
@MainActor
enum SidebarDragSession {
    static var tab: DashboardTab?
    static var group: Int?
    private static var generation = UUID()

    static func begin(tab: DashboardTab) -> NSItemProvider {
        clear()
        Self.tab = tab
        SidebarDragState.shared.isDraggingRow = true
        return provider(payload: tab.rawValue, type: sidebarTabType)
    }

    static func begin(group: Int) -> NSItemProvider {
        clear()
        Self.group = group
        return provider(payload: String(group), type: sidebarGroupType)
    }

    static func clear() {
        generation = UUID()
        Self.tab = nil
        Self.group = nil
        if SidebarDragState.shared.isDraggingRow { SidebarDragState.shared.isDraggingRow = false }
    }

    private static func provider(payload: String, type: UTType) -> NSItemProvider {
        let dragID = generation
        let provider = NSItemProvider()
        let lifetime = DragLifetime {
            if Self.generation == dragID { Self.clear() }
        }
        provider.registerDataRepresentation(forTypeIdentifier: type.identifier, visibility: .ownProcess) { [lifetime] completion in
            withExtendedLifetime(lifetime) { completion(Data(payload.utf8), nil) }
            return nil
        }
        return provider
    }

    private final class DragLifetime: Sendable {
        let finish: @MainActor @Sendable () -> Void

        init(_ finish: @escaping @MainActor @Sendable () -> Void) {
            self.finish = finish
        }

        deinit {
            Task { @MainActor [finish] in finish() }
        }
    }
}

/// Whether a row is being dragged, which shows the places that only a drag needs.
@MainActor @Observable
final class SidebarDragState {
    static let shared = SidebarDragState()
    var isDraggingRow = false
}

// MARK: - 3. SIDEBAR DRAG TYPES
private let sidebarTabType = UTType(exportedAs: "com.skilled.transcriber.sidebar-tab", conformingTo: .data)
private let sidebarGroupType = UTType(exportedAs: "com.skilled.transcriber.sidebar-section", conformingTo: .data)

private struct SidebarDragPlate: View {
    let title: String

    var body: some View {
        Text(title)
            .font(TranscriberTheme.body())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .padding(TranscriberTheme.spacing8)
            .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
    }
}

// MARK: - 4. SIDEBAR DRAG SOURCES
/// The drag gesture belongs to the label, inside Button's click recognizer.
/// Putting it around the Button lets native button tracking consume the mouse drag.
struct SidebarDragSourceModifier: ViewModifier {
    let tab: DashboardTab
    let label: String

    func body(content: Content) -> some View {
        if SidebarLayout.rows.contains(tab) {
            content.onDrag {
                SidebarDragSession.begin(tab: tab)
            } preview: {
                SidebarDragPlate(title: label)
            }
        } else {
            content
        }
    }
}

/// The heading alone starts a group drag, so the rows inside it keep their own gestures.
struct SidebarGroupDragSourceModifier: ViewModifier {
    let group: Int
    let name: String

    func body(content: Content) -> some View {
        content
            .onDrag {
                SidebarDragSession.begin(group: group)
            } preview: {
                SidebarDragPlate(title: name)
            }
    }
}

// MARK: - 5. ROW MENU
/// The menu of a movable row, shared by the full sidebar, the rail and VoiceOver.
@MainActor
enum SidebarRowActions {
    struct Commands {
        let apply: (SidebarLayout) -> Void
        let newGroup: (DashboardTab) -> Void
        let reset: () -> Void
    }

    static let moveUpShortcut = TranscriberShortcut(key: .upArrow, [.command, .option])
    static let moveDownShortcut = TranscriberShortcut(key: .downArrow, [.command, .option])

    static func sections(for tab: DashboardTab, label: String, in layout: SidebarLayout,
                         commands: Commands) -> [TranscriberActionSection] {
        let current = layout.group(of: tab)?.id
        var actions = [
            TranscriberAction(id: "move-up", title: SidebarWords.moveUp, symbol: "arrow.up",
                              shortcut: moveUpShortcut, isEnabled: layout.canStep(tab, by: -1),
                              shortcutIsMenuOwned: true) {
                commands.apply(layout.stepping(tab, by: -1))
            },
            TranscriberAction(id: "move-down", title: SidebarWords.moveDown, symbol: "arrow.down",
                              shortcut: moveDownShortcut, isEnabled: layout.canStep(tab, by: 1),
                              shortcutIsMenuOwned: true) {
                commands.apply(layout.stepping(tab, by: 1))
            },
        ]
        if !layout.groups.isEmpty {
            actions.append(TranscriberAction(id: "move-to-group", title: SidebarWords.moveToGroup, symbol: "folder",
                                             children: destinations(for: tab, current: current, in: layout,
                                                                    apply: commands.apply),
                                             filtersPage: false) {})
        }
        actions.append(TranscriberAction(id: "new-group", title: SidebarWords.newGroup(with: label), symbol: "plus") {
            commands.newGroup(tab)
        })
        return [
            TranscriberActionSection(id: "tab", title: label, actions: actions),
            resetSection(commands.reset),
        ]
    }

    static func resetSection(_ reset: @escaping () -> Void) -> TranscriberActionSection {
        TranscriberActionSection(id: "sidebar-reset", actions: [
            TranscriberAction(id: "reset-sidebar", title: SidebarWords.resetSidebar,
                              symbol: "arrow.counterclockwise", perform: reset)
        ])
    }

    private static func destinations(for tab: DashboardTab, current: Int?, in layout: SidebarLayout,
                                     apply: @escaping (SidebarLayout) -> Void) -> [TranscriberActionSection] {
        func row(_ id: Int?, _ title: String) -> TranscriberAction {
            TranscriberAction(id: "move-to-\(id.map(String.init) ?? "menu")", title: title,
                              symbol: "", isChosen: id == current) {
                if id != current { apply(layout.moving(tab, toEndOf: id)) }
            }
        }
        return [
            TranscriberActionSection(id: "move-to-groups", actions: layout.groups.map { row($0.id, $0.name) }),
            TranscriberActionSection(id: "move-to-menu", actions: [row(nil, SidebarWords.menu)]),
        ]
    }
}

/// The right click menu, the VoiceOver actions and the drop target of a movable row.
struct SidebarReorderModifier: ViewModifier {
    let tab: DashboardTab
    let label: String
    let layout: SidebarLayout
    let commands: SidebarRowActions.Commands
    var acceptsDrop = true
    /// How far the drop marker stands in from the sides, so it follows the row's plate.
    var markerInset: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .modifier(SidebarRowDropModifier(tab: tab, layout: layout, apply: commands.apply,
                                             enabled: acceptsDrop, markerInset: markerInset))
            .transcriberItemContextMenu(
                itemID: SidebarItemMenu.itemID(tab: tab),
                title: label,
                lazySections: { SidebarRowActions.sections(for: tab, label: label, in: layout, commands: commands) }
            )
            .accessibilityHint(SidebarWords.rowReorderHint)
            .accessibilityActions {
                if layout.canStep(tab, by: -1) {
                    Button(SidebarWords.moveUp) { commands.apply(layout.stepping(tab, by: -1)) }
                }
                if layout.canStep(tab, by: 1) {
                    Button(SidebarWords.moveDown) { commands.apply(layout.stepping(tab, by: 1)) }
                }
                ForEach(layout.groups.filter { !$0.rows.contains(tab) }) { group in
                    Button(SidebarWords.moveTo(group.name)) { commands.apply(layout.moving(tab, toEndOf: group.id)) }
                }
                if layout.group(of: tab) != nil {
                    Button(SidebarWords.removeFromGroup) { commands.apply(layout.moving(tab, toEndOf: nil)) }
                }
                Button(SidebarWords.newGroup(with: label)) { commands.newGroup(tab) }
            }
    }
}

// MARK: - 6. SHARED DROP FEEDBACK
/// Rows and groups use the same mark, so a whole group lands with the row's visual language.
struct SidebarDropMark: View {
    let after: Bool
    let inset: CGFloat

    var body: some View {
        Capsule()
            .fill(TranscriberTheme.accentText)
            .frame(height: rem(SidebarMetrics.dropMarkerHeight))
            .padding(.horizontal, inset)
            .offset(y: rem(after ? SidebarMetrics.dropMarkerReach : -SidebarMetrics.dropMarkerReach))
            .allowsHitTesting(false)
    }
}

/// SwiftUI can omit dropExited as rows move, or deliver a final dropUpdated after performDrop.
/// Physical release clears the marker without an idle poll when no drag is on foot.
private struct SidebarDropMarkerReset: ViewModifier {
    @Binding var insertionAfter: Bool?

    func body(content: Content) -> some View {
        content.task(id: insertionAfter != nil) { @MainActor in
            guard insertionAfter != nil else { return }
            while !Task.isCancelled {
                if NSEvent.pressedMouseButtons & 1 == 0 {
                    insertionAfter = nil
                    return
                }
                do {
                    try await Task.sleep(for: .milliseconds(50))
                } catch {
                    return
                }
            }
        }
    }
}

// MARK: - 6a. DROP TARGETS
/// A dragged row lands above or below the row it is over.
struct SidebarRowDropModifier: ViewModifier {
    let tab: DashboardTab
    let layout: SidebarLayout
    let apply: (SidebarLayout) -> Void
    var enabled = true
    var markerInset: CGFloat = 0
    @State private var insertionAfter: Bool?
    // The first geometry value replaces this seed with the measured height, which carries the zoom.
    @State private var rowHeight: CGFloat = 36

    func body(content: Content) -> some View {
        if enabled {
            content
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { rowHeight = $0 }
            .onDrop(of: [sidebarTabType], delegate: SidebarDropDelegate(
                type: sidebarTabType, height: rowHeight, insertionAfter: $insertionAfter,
                accepts: { MainActor.assumeIsolated { SidebarDragSession.tab != tab } },
                commit: { payload, after in
                    guard let source = DashboardTab(rawValue: payload) else { return }
                    apply(layout.moving(source, relativeTo: tab, after: after))
                }
            ))
            .overlay(alignment: insertionAfter == true ? .bottom : .top) {
                if let insertionAfter {
                    SidebarDropMark(after: insertionAfter, inset: markerInset)
                }
            }
            .onChange(of: layout) { _, _ in insertionAfter = nil }
            .modifier(SidebarDropMarkerReset(insertionAfter: $insertionAfter))
        } else {
            content
        }
    }
}

/// A place with one answer for a dragged row, such as a heading, an empty group or the New group
/// slot. The line stands under it, where the row lands.
struct SidebarPlaceDropModifier: ViewModifier {
    let drop: (DashboardTab) -> Void
    var markerInset: CGFloat = 0
    /// Draws the line in a reference picture, which cannot hold a drag.
    var renderedMark = false
    @State private var insertionAfter: Bool?

    func body(content: Content) -> some View {
        content
            .contentShape(Rectangle())
            .onDrop(of: [sidebarTabType], delegate: SidebarDropDelegate(
                type: sidebarTabType, height: 0, insertionAfter: $insertionAfter,
                accepts: { true },
                commit: { payload, _ in
                    if let source = DashboardTab(rawValue: payload) { drop(source) }
                }
            ))
            .overlay(alignment: .bottom) {
                if insertionAfter != nil || renderedMark {
                    SidebarDropMark(after: true, inset: markerInset)
                }
            }
            .modifier(SidebarDropMarkerReset(insertionAfter: $insertionAfter))
    }
}

/// A whole group, or the rows without one, measures as one target for a dragged group.
struct SidebarGroupDropModifier: ViewModifier {
    /// Nil for the rows without a group, which stand first, so a group only lands under them.
    let group: Int?
    let layout: SidebarLayout
    let apply: (SidebarLayout) -> Void
    var markerInset: CGFloat = 0
    var renderedInsertionAfter: Bool? = nil
    @State private var insertionAfter: Bool?
    @State private var height: CGFloat = SidebarMetrics.rowHeight

    private var markerAfter: Bool? {
        renderedInsertionAfter ?? insertionAfter.map { group == nil ? true : $0 }
    }

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
            .onDrop(of: [sidebarGroupType], delegate: SidebarDropDelegate(
                type: sidebarGroupType, height: height, insertionAfter: $insertionAfter,
                accepts: { MainActor.assumeIsolated { SidebarDragSession.group != group } },
                commit: { payload, after in
                    guard let source = Int(payload) else { return }
                    apply(layout.movingGroup(source, relativeTo: group, after: after))
                }
            ))
            .overlay(alignment: markerAfter == true ? .bottom : .top) {
                if let markerAfter {
                    SidebarDropMark(after: markerAfter, inset: markerInset)
                }
            }
            .onChange(of: layout) { _, _ in insertionAfter = nil }
            .modifier(SidebarDropMarkerReset(insertionAfter: $insertionAfter))
    }
}

// MARK: - 6b. DROP DELEGATE
private struct SidebarDropDelegate: DropDelegate {
    let type: UTType
    let height: CGFloat
    @Binding var insertionAfter: Bool?
    let accepts: () -> Bool
    let commit: @MainActor (String, Bool) -> Void

    func validateDrop(info: DropInfo) -> Bool {
        info.hasItemsConforming(to: [type]) && accepts()
    }

    func dropEntered(info: DropInfo) {
        updateMarker(info: info)
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        updateMarker(info: info)
        return DropProposal(operation: validateDrop(info: info) ? .move : .forbidden)
    }

    private func updateMarker(info: DropInfo) {
        // A late destination update must not resurrect the marker after release.
        insertionAfter = NSEvent.pressedMouseButtons & 1 != 0 && validateDrop(info: info)
            ? info.location.y >= height / 2 : nil
    }

    func dropExited(info: DropInfo) { insertionAfter = nil }

    func performDrop(info: DropInfo) -> Bool {
        let after = info.location.y >= height / 2
        insertionAfter = nil
        guard validateDrop(info: info), let provider = info.itemProviders(for: [type]).first else { return false }
        provider.loadDataRepresentation(forTypeIdentifier: type.identifier) { [commit] data, _ in
            guard let data, let payload = String(data: data, encoding: .utf8) else { return }
            Task { @MainActor in
                commit(payload, after)
                SidebarDragSession.clear()
            }
        }
        return true
    }
}

// MARK: - 7. DASHBOARD TAB EXTENSION
extension DashboardTab {
    var sidebarLabel: String {
        switch self {
        case .dictations: "Dictations"
        case .meetings: "Meetings"
        case .calendar: "Calendar"
        case .templates: "Templates"
        case .meetingChat: "Chat"
        case .terminal: "Terminal"
        case .people: "People"
        case .insights: "Insights"
        case .dictionary: "Dictionary"
        case .models: "Models"
        case .shortcuts: "Shortcuts"
        case .settings: "Settings"
        case .about: "About"
        }
    }

    var sidebarIcon: String {
        switch self {
        case .dictations: "mic"
        case .meetings: "person.wave.2"
        case .calendar: "calendar"
        case .templates: "doc.text"
        case .meetingChat: "bubble.left.and.bubble.right"
        case .terminal: "terminal"
        case .people: "person.text.rectangle"
        case .insights: "chart.bar.xaxis"
        case .dictionary: "character.book.closed"
        case .models: "cpu"
        case .shortcuts: "command"
        case .settings: "gearshape"
        case .about: "info.circle"
        }
    }
}
