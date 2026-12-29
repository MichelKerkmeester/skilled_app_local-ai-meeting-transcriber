// ───────────────────────────────────────────────────────────────
// MODULE: Dashboard Sidebar Presentation
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Observation
import SwiftUI
import TranscriberCore

// MARK: - 1. STYLE AND MODE
/// How the sidebar is drawn in the dashboard layout.
enum DashboardSidebarPresentationStyle: String, CaseIterable {
    case inline
    case rail
    case overlay
}

/// Whether the compact overlay is open or closed.
enum DashboardSidebarOverlayState: String, CaseIterable {
    case closed
    case open
}

/// Whether the window is wide enough for the inline sidebar or narrow enough for the compact one.
enum DashboardSidebarMode: Equatable {
    case regular
    case compact
}

// MARK: - 2. FOCUS TARGETS
/// The sidebar toggles the layout can focus: the rail's when the compact overlay closes, and the
/// overlay's own when it opens on a page without a row.
enum DashboardSidebarFocus: Hashable {
    case railToggle
    case overlayToggle
}

// MARK: - 3. PRESENTATION MODEL
/// One model for the responsive sidebar: the window mode, the remembered regular collapse choice
/// and the compact overlay open state. The sidebar and the layout read it and call its actions,
/// so neither holds a second copy of the state.
@Observable
final class DashboardSidebarPresentation {
    /// The window mode last reported by the layout. A window starts regular until its first
    /// layout reports the width. The width pass draws the next mode before this catch-up write.
    /// Style readers use the revision below, so an equal form does not wake them.
    @ObservationIgnored private(set) var mode: DashboardSidebarMode = .regular
    /// The user's own collapse choice in regular mode. Compact transitions never write it.
    private(set) var isWideCollapsed = false
    /// True while the compact overlay is open. Always false in regular mode.
    private(set) var isOverlayOpen = false
    /// True while the layout hides the whole sidebar, as compact quick notes does for an open
    /// meeting in a very narrow window. The toggle has nothing to show then, so it does nothing.
    private(set) var isHiddenByLayout = false
    /// True when the overlay last closed without a choice in it, so the keyboard goes back to the
    /// toggle. A chosen destination takes the reader to its page instead.
    private(set) var returnsFocusToToggle = false
    /// True while the shown page takes the side nav as its rail. It is never stored, and the
    /// remembered collapse choice stays as it is under it.
    private(set) var requiresRail = false
    /// True while a person has pulled that rail open on such a page. Leaving the page forgets it.
    private(set) var isRailPulledOpen = false
    /// Counts the openings. An overlay reopened while it still slides out would otherwise keep the
    /// leaving view, which never appears again and so never takes the keyboard.
    private(set) var overlayOpenings = 0
    /// Tells style readers that an action changed the form. A mode catch-up that keeps the same
    /// form leaves this unchanged, so those readers do no new work.
    private var styleRevision = 0
    /// Folders the person opened in the sidebar's tree. Empty at first, so a folder nobody opened
    /// starts closed, also a new folder or one that gains its first subfolder later. The store
    /// keeps the choice between starts.
    private(set) var openFolderIDs: Set<Int64>
    /// Whether the tree itself is open. It starts open and stays open between starts.
    var showsMeetingFolders = true
    /// The rows and groups as the person arranged them, read once and kept between starts.
    private(set) var layout: SidebarLayout
    /// The group whose name is being typed, shared by the inline sidebar and the overlay.
    private(set) var groupEdit: SidebarGroupEdit?
    /// The last removal or reset, which one Undo takes back.
    private(set) var layoutNotice: SidebarLayoutNotice?
    private let store: UserDefaults
    /// Runs right before the overlay opens, while the page still holds the keyboard.
    @ObservationIgnored var overlayWillOpen: () -> Void = {}

    /// Starts from a given state. Tests and reference pictures pass a store of their own, so they
    /// never read or write the operator's preferences.
    init(
        mode: DashboardSidebarMode = .regular,
        isWideCollapsed: Bool = false,
        isOverlayOpen: Bool = false,
        store: UserDefaults
    ) {
        self.mode = mode
        self.isWideCollapsed = isWideCollapsed
        self.isOverlayOpen = isOverlayOpen
        self.store = store
        self.openFolderIDs = SidebarOpenFolders.ids(
            from: store.string(forKey: SidebarOpenFolders.preferenceKey) ?? "")
        self.layout = SidebarLayout(stored: store.string(forKey: SidebarLayout.preferenceKey) ?? "")
    }

    // MARK: Layout

    /// Draws and stores a changed layout. An unchanged one writes nothing.
    func setLayout(_ next: SidebarLayout) {
        guard next != layout else { return }
        layout = next
        store.set(next.storedValue, forKey: SidebarLayout.preferenceKey)
    }

    func removeGroup(_ id: Int) {
        guard let group = layout.group(id) else { return }
        offerUndo(SidebarWords.removed(group.name, hadRows: !group.rows.isEmpty))
        if groupEdit == .rename(id) { groupEdit = nil }
        setLayout(layout.removingGroup(id))
    }

    /// Brings the start back and removes every group.
    func resetLayout() {
        guard layout != .start else { return }
        offerUndo(SidebarWords.resetDone)
        groupEdit = nil
        setLayout(.start)
    }

    private func offerUndo(_ message: String) {
        layoutNotice = SidebarLayoutNotice(message: message, previous: layout)
    }

    func undoLayout() {
        guard let notice = layoutNotice else { return }
        layoutNotice = nil
        groupEdit = nil
        setLayout(notice.previous)
    }

    func dismissLayoutNotice(_ id: UUID? = nil) {
        guard id == nil || layoutNotice?.id == id else { return }
        layoutNotice = nil
    }

    /// Starts a new group and its name field. The rail has no room for a name, so the full
    /// sidebar opens first.
    func requestNewGroup(with tab: DashboardTab? = nil) {
        guard canToggle else { return }
        if style == .rail { toggle() }
        groupEdit = .new(tab)
    }

    func renameGroup(_ id: Int) {
        groupEdit = .rename(id)
    }

    /// Saves the typed name and ends the typing. An empty name changes nothing, so a new group
    /// that was never named is gone again. A name in use keeps the field and returns the reason.
    func commitGroupName(_ name: String) -> String? {
        guard let edit = groupEdit else { return nil }
        let typed = SidebarLayout.trimmed(name)
        guard !typed.isEmpty else {
            groupEdit = nil
            return nil
        }
        switch edit {
        case .new(let tab):
            guard !layout.isNameTaken(typed) else { return SidebarWords.nameInUse }
            groupEdit = nil
            setLayout(layout.addingGroup(named: typed, with: tab))
        case .rename(let id):
            guard !layout.isNameTaken(typed, excluding: id) else { return SidebarWords.nameInUse }
            groupEdit = nil
            setLayout(layout.renamingGroup(id, to: typed))
        }
        return nil
    }

    func cancelGroupEdit() {
        groupEdit = nil
    }

    /// Opens or closes one folder and stores the opened set.
    func setFolder(_ folderID: Int64, isOpen: Bool, in folders: [MeetingFolder]) {
        var next = openFolderIDs
        if isOpen {
            next.insert(folderID)
        } else {
            next.remove(folderID)
        }
        setOpenFolderIDs(next, in: folders)
    }

    func openFolder(_ folderID: Int64, in folders: [MeetingFolder]) {
        setFolder(folderID, isOpen: true, in: folders)
    }

    func closeFolder(_ folderID: Int64, in folders: [MeetingFolder]) {
        setFolder(folderID, isOpen: false, in: folders)
    }

    /// Replaces the opened set and stores it. Ids of folders that are gone leave the stored value
    /// at this write. An empty folder list keeps every id, since the folders may not have loaded.
    func setOpenFolderIDs(_ ids: Set<Int64>, in folders: [MeetingFolder]) {
        let next = Self.remaining(ids, in: folders)
        openFolderIDs = next
        store.set(SidebarOpenFolders.storedValue(next), forKey: SidebarOpenFolders.preferenceKey)
    }

    /// Drops the open ids of folders that are gone from the open set alone. The stored value keeps
    /// them until the next write. An empty folder list changes nothing.
    func reconcileOpenFolders(with folders: [MeetingFolder]) {
        guard !folders.isEmpty else { return }
        let next = Self.remaining(openFolderIDs, in: folders)
        guard next != openFolderIDs else { return }
        openFolderIDs = next
    }

    private static func remaining(_ ids: Set<Int64>, in folders: [MeetingFolder]) -> Set<Int64> {
        guard !folders.isEmpty else { return ids }
        let known = Set(folders.map(\.id))
        return ids.filter { known.contains($0) }
    }

    /// How the layout draws the sidebar now.
    var style: DashboardSidebarPresentationStyle {
        _ = styleRevision
        switch mode {
        case .regular:
            return regularStyle(requiresRail: requiresRail)
        case .compact:
            return isOverlayOpen ? .overlay : .rail
        }
    }

    private func regularStyle(requiresRail: Bool) -> DashboardSidebarPresentationStyle {
        if requiresRail { return isRailPulledOpen ? .inline : .rail }
        return isWideCollapsed ? .rail : .inline
    }

    /// The form to draw for the width reported in this pass. Nil keeps the model-driven behavior
    /// for hosts that do not report a width. The form is computed from the mode the catch-up will
    /// reach and the choices that decide it, never from the observed style, so a layout that draws
    /// from this answer is not woken again when the catch-up writes the mode.
    func drawnStyle(isCompact: Bool?, requiresRail: Bool? = nil) -> DashboardSidebarPresentationStyle {
        let effective: DashboardSidebarMode = isCompact.map { $0 ? .compact : .regular } ?? mode
        switch effective {
        case .regular:
            // The page reports its need for the rail in the same pass that first draws it, so
            // the side nav never stands wide for one frame.
            return regularStyle(requiresRail: requiresRail ?? self.requiresRail)
        case .compact:
            // A catch-up into compact closes the overlay, so its form is the rail. Only a page
            // already compact keeps an open overlay. The overlay value is read in the catch-up
            // branch too, so the first toggle in the new mode, which writes it, wakes the layout
            // that drew the rail.
            guard effective == mode else {
                _ = isOverlayOpen
                return .rail
            }
            return isOverlayOpen ? .overlay : .rail
        }
    }

    /// Publishes one change when an action alters the form. Equal forms stay quiet during catch-up.
    private func changingStyle(_ change: () -> Void) {
        let previous = style
        change()
        guard style != previous else { return }
        styleRevision += 1
    }

    var overlayState: DashboardSidebarOverlayState {
        isOverlayOpen ? .open : .closed
    }

    /// True while the sidebar is in its rail form. The regular collapsed column and the compact
    /// rail are both collapsed. The compact overlay is the expanded form.
    var isCollapsed: Bool { style == .rail }

    /// True while the full sidebar is on screen, inline or as the overlay. The shortcut's menu
    /// item, tooltip and panel row read Hide when this is true and Show when it is false.
    var isShown: Bool { !isHiddenByLayout && style != .rail }

    /// Whether the toggle can act now. A sidebar the layout hides cannot be shown or hidden.
    var canToggle: Bool { !isHiddenByLayout }

    /// Updates the mode from the window width. Entering compact starts as the rail and leaving
    /// compact closes the overlay and restores the remembered regular choice.
    func update(isCompact: Bool) {
        let next: DashboardSidebarMode = isCompact ? .compact : .regular
        guard next != mode else { return }
        changingStyle {
            mode = next
            if isOverlayOpen { isOverlayOpen = false }
            if returnsFocusToToggle { returnsFocusToToggle = false }
        }
    }

    /// Records whether the shown page needs the rail. A page that stops needing it gets the
    /// person's own choice back.
    func update(requiresRail next: Bool) {
        guard next != requiresRail else { return }
        changingStyle {
            requiresRail = next
            if isRailPulledOpen { isRailPulledOpen = false }
        }
    }

    /// Records whether the layout hides the whole sidebar. Hiding it closes the overlay, so an
    /// overlay can never be open behind a layout that does not draw it.
    func update(isHidden: Bool) {
        guard isHidden != isHiddenByLayout else { return }
        changingStyle {
            isHiddenByLayout = isHidden
            if isHidden {
                if isOverlayOpen { isOverlayOpen = false }
                if returnsFocusToToggle { returnsFocusToToggle = false }
            }
        }
    }

    /// Updates the mode from the window content width with the same unzoomed points rule as the
    /// layout breakpoint.
    func update(width: CGFloat, factor: CGFloat = TranscriberTheme.zoom.factor) {
        update(isCompact: DashboardWindowLayout.usesCompactSidebar(width: width, factor: factor))
    }

    /// The sidebar's toggle action. In regular mode it flips the remembered collapse choice. In
    /// compact mode it opens the overlay from the rail or closes it from the overlay.
    func toggle() {
        guard canToggle else { return }
        switch mode {
        case .regular:
            changingStyle {
                if requiresRail {
                    isRailPulledOpen.toggle()
                } else {
                    isWideCollapsed.toggle()
                }
            }
        case .compact:
            if isOverlayOpen {
                closeOverlay()
            } else {
                openOverlay()
            }
        }
    }

    func openOverlay() {
        guard mode == .compact, canToggle else { return }
        if !isOverlayOpen { overlayWillOpen() }
        changingStyle {
            if !isOverlayOpen { isOverlayOpen = true }
            overlayOpenings += 1
            if !returnsFocusToToggle { returnsFocusToToggle = true }
        }
    }

    /// Whether the rail that just appeared takes the keyboard, which it does once for a close.
    func takesFocusReturn() -> Bool {
        guard returnsFocusToToggle, style == .rail else { return false }
        returnsFocusToToggle = false
        return true
    }

    func closeOverlay() {
        changingStyle {
            if isOverlayOpen { isOverlayOpen = false }
        }
    }

    /// An interaction outside the overlay closes it. Regular mode and the remembered choice are
    /// untouched.
    func outsideInteraction() {
        guard mode == .compact else { return }
        closeOverlay()
    }

    /// Escape closes the compact overlay.
    func escapePressed() {
        guard mode == .compact else { return }
        closeOverlay()
    }

    /// Choosing a destination in the compact overlay closes it before the destination opens.
    func destinationChosen() {
        guard mode == .compact else { return }
        changingStyle {
            if returnsFocusToToggle { returnsFocusToToggle = false }
            if isOverlayOpen { isOverlayOpen = false }
        }
    }
}

// MARK: - 3a. GROUP EDIT
/// Which group name is being typed.
enum SidebarGroupEdit: Equatable {
    /// A group that does not exist yet, with the row it was made with.
    case new(DashboardTab?)
    case rename(Int)
}

/// What a removal or a reset did, and the layout one Undo brings back.
struct SidebarLayoutNotice: Equatable, Identifiable {
    let id = UUID()
    let message: String
    let previous: SidebarLayout
}

// MARK: - 3b. OPEN FOLDERS
/// The folders opened in the sidebar's tree, stored as comma separated ids under their own
/// preference key like the sidebar order.
enum SidebarOpenFolders {
    static let preferenceKey = "dashboard.sidebar.openFolders.v1"

    static func ids(from stored: String) -> Set<Int64> {
        Set(stored.split(separator: ",").compactMap { Int64($0) })
    }

    static func storedValue(_ ids: Set<Int64>) -> String {
        ids.sorted().map(String.init).joined(separator: ",")
    }
}

// MARK: - 4. COVERED PAGE KEYBOARD
/// Takes the keyboard from the text a page is typing in when the overlay covers it, and gives it
/// back afterwards. Disabling the page is not enough on its own: a text field loses its place, and
/// a native text view goes on typing under the scrim.
@MainActor
final class CoveredPageKeyboard {
    weak var window: NSWindow?
    private weak var editor: NSView?
    private var selection = NSRange(location: 0, length: 0)

    var holdsEditor: Bool { editor != nil }

    func suspend() {
        editor = nil
        guard let window, let text = window.firstResponder as? NSTextView else { return }
        // A text field types through an editor the whole window shares, so the field is what returns.
        editor = text.isFieldEditor ? text.delegate as? NSView : text
        selection = text.selectedRange()
        window.makeFirstResponder(nil)
    }

    /// False while the text cannot take the keyboard yet, or when its page is gone.
    func resume() -> Bool {
        guard let window, let editor, editor.window === window, !editor.isHiddenOrHasHiddenAncestor,
              editor.acceptsFirstResponder, window.makeFirstResponder(editor) else { return false }
        self.editor = nil
        let text = editor as? NSTextView ?? (editor as? NSTextField)?.currentEditor() as? NSTextView
        if let text, NSMaxRange(selection) <= (text.string as NSString).length { text.setSelectedRange(selection) }
        return true
    }
}

/// Tells the covered page's keyboard which window it belongs to.
struct CoveredPageWindowReader: NSViewRepresentable {
    let keyboard: CoveredPageKeyboard

    final class Reader: NSView {
        var keyboard: CoveredPageKeyboard?
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            keyboard?.window = window
        }
    }

    func makeNSView(context: Context) -> Reader {
        let view = Reader()
        view.keyboard = keyboard
        return view
    }

    func updateNSView(_ view: Reader, context: Context) {
        view.keyboard = keyboard
        if let window = view.window { keyboard.window = window }
    }
}

// MARK: - 5. TOGGLE COMMAND
/// The one sidebar toggle command. The View menu item, the toggle button tooltips and the
/// Command-K panel row all read their key and words from here, so the shortcut cannot drift
/// between the places that show it. Control-Command-S is the macOS key for showing and hiding
/// a sidebar.
enum DashboardSidebarCommand {
    static let shortcut = TranscriberShortcut("s", [.control, .command])
    static let panelActionID = "toggle-sidebar"
    static let newGroupActionID = "new-sidebar-group"
    static let newGroupMenuTitle = "New Sidebar Group"
    static let panelSectionID = "sidebar"
    static let panelSymbol = "sidebar.left"

    /// The View menu item's key equivalent and modifier mask, read from the one shortcut.
    static var menuKeyEquivalent: String {
        guard case .character(let key) = shortcut.key else { return "" }
        return key
    }

    static var menuModifierMask: NSEvent.ModifierFlags { shortcut.eventModifierFlags }

    /// The View menu title, in macOS title case.
    static func menuTitle(isShown: Bool) -> String {
        isShown ? "Hide Sidebar" : "Show Sidebar"
    }

    /// The Shortcuts table row, which names the action in both states, as the table's other
    /// toggles do ("Play or pause recording").
    static let tableTitle = "Show or hide sidebar"

    /// The toggle button label and the panel row title, in the app's sentence case.
    static func title(isShown: Bool) -> String {
        isShown ? "Hide sidebar" : "Show sidebar"
    }

    /// The toggle button tooltip: the label followed by the key that does the same.
    static func helpText(isShown: Bool) -> String {
        "\(title(isShown: isShown)) \(shortcut.label)"
    }

    /// Toggles the sidebar with the theme motion. The regular column animates its width with
    /// the navigation curve. The compact overlay draws its own entry and exit, so it toggles
    /// without a second animation. Reduce Motion removes the column animation.
    static func perform(_ presentation: DashboardSidebarPresentation) {
        if presentation.mode == .regular {
            TranscriberMotion.perform { presentation.toggle() }
        } else {
            presentation.toggle()
        }
    }

    /// The Command-K panel row. The menu item owns the key, so the panel draws the key cap and
    /// leaves the key press to the menu. Nil when the sidebar cannot be toggled.
    static func panelAction(_ presentation: DashboardSidebarPresentation?) -> TranscriberAction? {
        guard let presentation, presentation.canToggle else { return nil }
        return TranscriberAction(
            id: panelActionID,
            title: title(isShown: presentation.isShown),
            symbol: panelSymbol,
            shortcut: shortcut,
            shortcutIsMenuOwned: true
        ) {
            perform(presentation)
        }
    }

    /// The last sections of a dashboard page's Command-K panel: the sidebar row, and the
    /// setup row when the page hands over what runs it. A row whose command cannot run is
    /// left out, so a page never shows a row that does nothing.
    static func panelSections(
        _ presentation: DashboardSidebarPresentation?,
        setUpAgain: (() -> Void)? = nil
    ) -> [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = []
        if let presentation, let action = panelAction(presentation) {
            let newGroup = TranscriberAction(id: newGroupActionID, title: SidebarWords.newGroup, symbol: "plus") {
                presentation.requestNewGroup()
            }
            sections.append(TranscriberActionSection(id: panelSectionID, actions: [action, newGroup]))
        }
        if let setUpAgain {
            sections.append(TranscriberActionSection(id: "setup", actions: [
                TranscriberAction(
                    id: "setup-again",
                    title: SetupChecklistLogic.reopenActionTitle,
                    symbol: "checklist",
                    perform: setUpAgain
                ),
            ]))
        }
        return sections
    }
}
