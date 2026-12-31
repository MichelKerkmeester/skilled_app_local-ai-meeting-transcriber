// ───────────────────────────────────────────────────────────────
// MODULE: Shortcuts Table Layout
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The Shortcuts page grouped by area: every shortcut of the app stands with one line of help,
// the four global ones record, clear and add in their own row, and the rest stay fixed so the
// page is a complete reference.
// MARK: - 1. IMPORTS
import AppKit

// MARK: - 2. AREAS
/// The groups of the table, in the order the page lists them.
enum ShortcutsArea: String, CaseIterable, Identifiable {
    case recording = "Recording"
    case dictation = "Dictation"
    case computerUse = "Computer Use"
    case chat = "Chat"
    case meetings = "Meetings"
    case meetingPage = "Meeting page"
    case lists = "Lists"
    case people = "People"
    case navigation = "Navigation"
    case editing = "Editing"
    case appAndWindow = "App and window"

    var id: String { rawValue }
}

// MARK: - 3. ENTRY
/// One line of the table: what the shortcut does, its key and where it works.
struct ShortcutsTableEntry: Identifiable, Equatable {
    enum Binding: Equatable {
        /// A global shortcut the page records, saved in the app's settings.
        case editable(ShortcutAssignment)
        /// A key the app answers that cannot be changed: a menu item or a list key.
        case fixed(TranscriberShortcut)
    }

    let id: String
    let area: ShortcutsArea
    let title: String
    /// The one line of help under the title, in the words the row carries everywhere.
    let help: String
    let scope: String
    let binding: Binding

    var assignment: ShortcutAssignment? {
        if case .editable(let assignment) = binding { return assignment }
        return nil
    }

    var isFixed: Bool { assignment == nil }
}

struct ShortcutsTableSection: Identifiable, Equatable {
    let area: ShortcutsArea
    let entries: [ShortcutsTableEntry]
    var id: String { area.rawValue }
}

/// Which rows the page lists beside the search: every row, only the global shortcuts a person
/// changed, or only the global shortcuts that are off and hold no key.
enum ShortcutsFilter: String, CaseIterable, Identifiable {
    case all, changed, free

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "All"
        case .changed: "Changed"
        case .free: "Free"
        }
    }
}

// MARK: - 4. SCOPES AND TITLES
enum ShortcutsScope {
    static let global = "Global"
    static let inApp = "In app"
    static let lists = "In lists"
    static let meetingPage = "On a meeting"
    static let chat = "In chat"
}

extension ShortcutAssignment {
    /// The action a global shortcut runs, as the table names it.
    func tableTitle(dictationToggles: Bool) -> String {
        switch self {
        case .meetingRecording: "Start or stop meeting recording"
        case .dictation: dictationToggles ? "Start or stop dictation" : "Hold to dictate"
        case .computerUse: "Hold for a computer use command"
        }
    }

    var tableArea: ShortcutsArea {
        switch self {
        case .meetingRecording: .recording
        case .dictation: .dictation
        case .computerUse: .computerUse
        }
    }

    /// The Options row of the switch that turns this shortcut on or off.
    var switchTitle: String {
        switch self {
        case .meetingRecording: "Meeting recording shortcut"
        case .dictation: "Push to talk dictation"
        case .computerUse: "Computer use shortcut"
        }
    }

    /// The settings switch that turns this shortcut on or off.
    var enableSettingID: String {
        switch self {
        case .dictation: "push_to_talk"
        case .computerUse: "cua_shortcut"
        case .meetingRecording: "meeting_shortcut"
        }
    }

    var enableKeyPath: KeyPath<AppConfig, Bool> {
        switch self {
        case .dictation: \.enablePushToTalk
        case .computerUse: \.enableComputerUseHotkey
        case .meetingRecording: \.enableMeetingRecordingHotkey
        }
    }

    /// Whether a fresh install starts with the shortcut on, which the Changed filter reads.
    var defaultEnabled: Bool {
        switch self {
        case .dictation: true
        case .computerUse, .meetingRecording: false
        }
    }

    /// The line of help under the title of a global shortcut row.
    var helpLine: String {
        switch self {
        case .meetingRecording: "Start or stop recording from any app."
        case .dictation: "Speak and insert text where you type."
        case .computerUse: "Say a task for the computer to carry out."
        }
    }

    /// The key a fresh install starts with, which Reset to default puts back.
    var defaultHotkey: HotkeyConfig {
        switch self {
        case .dictation: .default
        case .computerUse: .computerUseDefault
        case .meetingRecording: .meetingRecordingDefault
        }
    }

    /// The page's table order of the three global shortcuts.
    static let tableOrder: [ShortcutAssignment] = [.meetingRecording, .dictation, .computerUse]
}

// MARK: - 5. KEY CAP TEXT
extension HotkeyConfig {
    /// The parts of a global shortcut, one per key cap: modifiers in the macOS order, then
    /// the key, or a bare modifier by its side ("Right ⌥", "fn") as one wide part.
    var capParts: [String] {
        guard isCombination, let modifiers = resolvedCombinationModifiers, let code = combinationKeyCode else {
            return [displayLabel]
        }
        var parts: [String] = []
        if modifiers.contains(.control) { parts.append("⌃") }
        if modifiers.contains(.option) { parts.append("⌥") }
        if modifiers.contains(.shift) { parts.append("⇧") }
        if modifiers.contains(.command) { parts.append("⌘") }
        parts.append(Self.keyLabel(for: code) ?? "?")
        return parts
    }

    /// The text of the one key cap a global shortcut draws: modifiers in the macOS order, then
    /// the key ("⌃⌥R"), or a bare modifier by its side ("Right ⌥", "fn").
    var capText: String {
        guard isCombination, let modifiers = resolvedCombinationModifiers, let code = combinationKeyCode else {
            return displayLabel
        }
        var text = ""
        if modifiers.contains(.control) { text += "⌃" }
        if modifiers.contains(.option) { text += "⌥" }
        if modifiers.contains(.shift) { text += "⇧" }
        if modifiers.contains(.command) { text += "⌘" }
        return text + (Self.keyLabel(for: code) ?? "?")
    }

    /// The same chord as a list shortcut, so it can be matched against the menu bar and the
    /// list keys. Nil for a bare modifier, which no menu item or list key uses.
    var listShortcut: TranscriberShortcut? {
        guard isCombination, let modifiers = resolvedCombinationModifiers, let code = combinationKeyCode,
              let label = Self.keyLabel(for: code), label.count == 1 else { return nil }
        return TranscriberShortcut(label, TranscriberShortcut.modifiers(from: modifiers))
    }
}

// MARK: - 6. TABLE
enum ShortcutsTableLogic {
    /// Every row of the page: the four global shortcuts, the menu bar's key equivalents and the
    /// keys the list screens answer themselves.
    static func entries(config: AppConfig, menu: NSMenu?) -> [ShortcutsTableEntry] {
        let editable = ShortcutAssignment.tableOrder.map { assignment in
            ShortcutsTableEntry(id: "global-\(assignment.rawValue)", area: assignment.tableArea,
                                title: assignment.tableTitle(dictationToggles: config.isDictationCombinationToggle),
                                help: assignment.helpLine,
                                scope: ShortcutsScope.global, binding: .editable(assignment))
        }
        return editable + menuEntries(menu) + screenEntries
    }

    /// The table's sections in area order, each with the rows that match every word of `query`
    /// and pass `filter`, so the filter and the search narrow the rows together.
    static func sections(_ entries: [ShortcutsTableEntry], query: String, config: AppConfig,
                         filter: ShortcutsFilter = .all) -> [ShortcutsTableSection] {
        let words = query.split(whereSeparator: \.isWhitespace).map(String.init)
        return ShortcutsArea.allCases.compactMap { area in
            let rows = entries.filter {
                $0.area == area && matches($0, words: words, config: config) && filterMatches($0, filter: filter, config: config)
            }
            return rows.isEmpty ? nil : ShortcutsTableSection(area: area, entries: rows)
        }
    }

    /// Whether a row passes a filter: every row under All, a global shortcut whose key or on
    /// state differs from its default under Changed, and a global shortcut that is off under Free.
    static func filterMatches(_ entry: ShortcutsTableEntry, filter: ShortcutsFilter, config: AppConfig) -> Bool {
        switch filter {
        case .all: true
        case .changed: isChanged(entry, config: config)
        case .free: entry.assignment.map { !config[keyPath: $0.enableKeyPath] } == true
        }
    }

    /// The rows a selection can stand on, in table order: the ones whose shortcut can change.
    /// A fixed row is read, not chosen, so the arrows walk over it and no click selects it.
    static func selectableRowIDs(in sections: [ShortcutsTableSection]) -> [String] {
        sections.flatMap { section in section.entries.filter { !$0.isFixed }.map(\.id) }
    }

    /// Whether a global shortcut differs from its default in its key or its on state.
    static func isChanged(_ assignment: ShortcutAssignment, config: AppConfig) -> Bool {
        config[keyPath: assignment.keyPath] != assignment.defaultHotkey
            || config[keyPath: assignment.enableKeyPath] != assignment.defaultEnabled
    }

    static func isChanged(_ entry: ShortcutsTableEntry, config: AppConfig) -> Bool {
        entry.assignment.map { isChanged($0, config: config) } == true
    }

    /// The parts of one shortcut as the columns draw them, right aligned: a shortcut with more
    /// parts than columns joins its leading modifiers into one cap, so its last modifier and
    /// its key keep their columns.
    static func keyColumns(_ parts: [String]) -> [String] {
        guard parts.count > 3 else { return parts }
        return [parts.dropLast(2).joined(separator: " ")] + parts.suffix(2)
    }

    /// Whether Reset all has nothing to restore: every shortcut key, the dictation mode, the
    /// on states it resets and every activation delay at its default, with no save pending.
    static func isResetAllDisabled(config: AppConfig, isPending: Bool) -> Bool {
        isPending ||
            config.dictationHotkey == .default
                && config.dictationCombinationActivation == .pushToTalk
                && config.computerUseHotkey == .computerUseDefault
                && !config.enableComputerUseHotkey
                && config.meetingRecordingHotkey == .meetingRecordingDefault
                && !config.enableMeetingRecordingHotkey
                && config.hotkeyTriggerThresholdMS == HotkeyTriggerTiming.defaultThresholdMilliseconds
                && config.computerUseHotkeyTriggerThresholdMS == HotkeyTriggerTiming.defaultThresholdMilliseconds
                && config.meetingRecordingHotkeyTriggerThresholdMS == HotkeyTriggerTiming.defaultMeetingThresholdMilliseconds
    }

    /// The selection after the search text changes. A row the screen chose as it cleared the
    /// search stays selected, and so does the row a capture runs on. Any other edit drops the
    /// selection, so the first matching row takes it.
    static func selectionAfterSearchEdit(current: String?, held: String?, capturing: Bool) -> String? {
        held ?? (capturing ? current : nil)
    }

    /// A row matches when every word appears in its action name, its area, its scope or its key,
    /// so "meeting" also finds the rows under Meeting page. A key can be typed as its glyphs
    /// ("⌘J") or spelled out ("cmd j", "command j").
    static func matches(_ entry: ShortcutsTableEntry, words: [String], config: AppConfig) -> Bool {
        if let chord = spelledChord(words) {
            return keyCapText(for: entry, config: config) == chord
        }
        let haystack = [entry.title, entry.area.rawValue, entry.scope, keySearchText(for: entry, config: config)]
            .joined(separator: " ")
        return words.allSatisfy { haystack.range(of: $0, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
    }

    /// A search made only of modifier names and one key, such as "command j" or "ctrl opt r",
    /// read as that exact key cap ("⌘J", "⌃⌥R"), so it finds the rows with that chord rather
    /// than every title holding the letter. Nil for any other search.
    static func spelledChord(_ words: [String]) -> String? {
        let glyphs: [String: Character] = [
            "control": "⌃", "ctrl": "⌃", "option": "⌥", "opt": "⌥", "alt": "⌥",
            "shift": "⇧", "command": "⌘", "cmd": "⌘",
        ]
        var held: Set<Character> = []
        var key: String?
        for word in words.map({ $0.lowercased() }) {
            if let glyph = glyphs[word] {
                held.insert(glyph)
            } else if key == nil, word.count == 1 {
                key = word.uppercased()
            } else {
                return nil
            }
        }
        guard !held.isEmpty, let key else { return nil }
        return String("⌃⌥⇧⌘".filter(held.contains)) + key
    }

    /// What the key cap of a row reads.
    static func keyCapText(for entry: ShortcutsTableEntry, config: AppConfig) -> String {
        switch entry.binding {
        case .editable(let assignment): config[keyPath: assignment.keyPath].capText
        case .fixed(let shortcut): shortcut.label
        }
    }

    /// The key cap text with the modifier names spelled out, so "command k" finds ⌘K.
    static func keySearchText(for entry: ShortcutsTableEntry, config: AppConfig) -> String {
        let cap = keyCapText(for: entry, config: config)
        var words = [cap]
        for (glyph, names) in modifierNames where cap.contains(glyph) { words.append(names) }
        return words.joined(separator: " ")
    }

    private static let modifierNames: [(String, String)] = [
        ("⌃", "control ctrl"), ("⌥", "option opt alt"), ("⇧", "shift"), ("⌘", "command cmd"),
        ("↵", "return enter"), ("esc", "escape"), ("↑", "up arrow"), ("↓", "down arrow"),
    ]

    // MARK: Page bar

    /// How many rows the table lists, and out of how many while a search filters it, worded as
    /// the Models count is.
    static func countLabel(_ count: Int, of total: Int? = nil) -> String {
        if let total { return "\(count) of \(total) \(total == 1 ? "shortcut" : "shortcuts")" }
        return count == 1 ? "1 shortcut" : "\(count) shortcuts"
    }

    /// The bar the Settings page draws for Shortcuts. While a key is being recorded every key
    /// belongs to the capture, so the count gives way to the instruction and Clear shows in
    /// the place Reset all otherwise holds beside Actions.
    @MainActor
    static func sectionBar(count: Int, total: Int? = nil, isRecording: Bool, offersClear: Bool,
                           offersReset: Bool = false, resetEnabled: Bool = true, primaryLabel: String?,
                           toast: String?,
                           perform: @escaping @MainActor (SettingsSectionBar.Command) -> Void) -> SettingsSectionBar {
        SettingsSectionBar(
            title: "Shortcuts",
            count: isRecording ? "Recording: press the new keys" : countLabel(count, of: total),
            primary: primaryLabel.map { SettingsSectionBar.Button(label: $0, shortcut: .returnKey) },
            secondary: offersClear
                ? SettingsSectionBar.Button(label: "Clear", shortcut: TranscriberShortcut(key: .delete))
                : offersReset
                    ? SettingsSectionBar.Button(label: "Reset all", shortcut: nil, isEnabled: resetEnabled)
                    : nil,
            toast: toast,
            isRecordingKeys: isRecording,
            perform: perform
        )
    }

    // MARK: Page numbers

    /// The line under the Navigation heading. The rows follow the sidebar, so their numbers can
    /// stand out of order, and this says why.
    static let pageNumberNote = "Each page keeps its number when you move it in the sidebar."

    /// Whether a row opens a sidebar page by its number, Command-1 to Command-8. The View menu
    /// lists these together, in the sidebar's order.
    static func isPageRow(_ entry: ShortcutsTableEntry) -> Bool {
        guard entry.area == .navigation, case .fixed(let shortcut) = entry.binding,
              shortcut.modifiers == .command, case .character(let key) = shortcut.key else { return false }
        return key.count == 1 && "123456789".contains(key)
    }

    /// The note shows only while the listed rows hold a page number.
    static func showsPageNumberNote(_ section: ShortcutsTableSection) -> Bool {
        section.entries.contains(where: isPageRow)
    }

    // MARK: Menu bar

    /// The key equivalents of the menu bar, one row each, named by their menu item. Hidden
    /// alternates such as the plain Command = of Zoom In are left out: they repeat a visible item.
    static func menuEntries(_ menu: NSMenu?) -> [ShortcutsTableEntry] {
        guard let menu else { return [] }
        var entries: [ShortcutsTableEntry] = []
        for (index, top) in menu.items.enumerated() {
            guard let submenu = top.submenu else { continue }
            for item in submenu.items where !item.isHidden && !item.isSeparatorItem && !item.keyEquivalent.isEmpty {
                guard let shortcut = shortcut(of: item) else { continue }
                let title = rowTitle(of: item)
                let area = area(ofMenu: index == 0 ? nil : submenu.title, item: item)
                entries.append(ShortcutsTableEntry(
                    id: "menu-\(index)-\(title)-\(shortcut.label)",
                    area: area,
                    title: title, help: menuHelpLine(title: title, shortcut: shortcut, area: area),
                    scope: ShortcutsScope.inApp, binding: .fixed(shortcut)))
            }
        }
        return entries
    }

    /// The line of help under a menu row, named by its row title. A numbered sidebar page
    /// reads as one kind of row, and the app name after Hide and Quit keeps its spelling in
    /// the title while the help names the act.
    static func menuHelpLine(title: String, shortcut: TranscriberShortcut, area: ShortcutsArea) -> String {
        if area == .navigation, shortcut.modifiers == .command, case .character(let key) = shortcut.key,
           key.count == 1, "123456789".contains(key) {
            return "Go to that page."
        }
        switch title {
        case "Settings": return "Open the settings."
        case "Hide others": return "Hide every other app."
        case "Undo": return "Take back the last change."
        case "Redo": return "Do that change again."
        case "Cut": return "Remove the selection and keep a copy."
        case "Copy": return "Copy the selection."
        case "Paste": return "Insert what you copied."
        case "Select all": return "Select everything in the field."
        case "Find": return "Go to the search field."
        case DashboardSidebarCommand.tableTitle: return "Make more or less room for the page."
        case "Zoom in": return "Make everything larger."
        case "Zoom out": return "Make everything smaller."
        case "Actual size": return "Return to 100 percent."
        case "Stop recording": return "End the meeting recording."
        case "Stop and discard recording": return "Stop without keeping the meeting."
        case "Minimize": return "Put the window in the Dock."
        case "Close window": return "Close the front window."
        default:
            if title.hasPrefix("Hide ") { return "Hide the app." }
            if title.hasPrefix("Quit ") { return "Close the app." }
            return "Use the key for this action."
        }
    }

    /// A menu item's row title. A toggle item whose menu title follows its state, such as the
    /// sidebar's Hide Sidebar and Show Sidebar, gets one stable name for both states, so the row
    /// and its id do not change with whatever the menu last showed.
    static func rowTitle(of item: NSMenuItem) -> String {
        if item.action == #selector(AppDelegate.toggleDashboardSidebar(_:)) {
            return DashboardSidebarCommand.tableTitle
        }
        return rowTitle(menuTitle: item.title.replacingOccurrences(of: "…", with: ""))
    }

    /// A menu item's title as a table row: the menu bar keeps the macOS title case ("Zoom In"),
    /// while every row of the table reads in sentence case ("Zoom in"), like the screen's own rows.
    /// The app's own name keeps its spelling, even when it spans several words, so
    /// "Hide Skilled Transcriber" and a dev lane's "Hide Transcriber" both read as the menu shows them.
    static func rowTitle(menuTitle: String) -> String {
        let words = menuTitle.split(separator: " ", omittingEmptySubsequences: false)
        guard let first = words.first, words.count > 1 else { return menuTitle }
        let appName = AppIdentity.displayName
        let rest = words.dropFirst().joined(separator: " ")
            .components(separatedBy: appName)
            .map { $0.lowercased() }
            .joined(separator: appName)
        return String(first) + " " + rest
    }

    private static func area(ofMenu title: String?, item: NSMenuItem) -> ShortcutsArea {
        if item.action == #selector(AppDelegate.openPreferences(_:)) || item.action == #selector(AppDelegate.focusSearch(_:)) {
            return .navigation
        }
        switch title {
        case "Edit": return .editing
        case "View": return .navigation
        case "Meeting": return .recording
        default: return .appAndWindow
        }
    }

    /// A menu item's key equivalent as a list shortcut. An uppercase equivalent needs Shift.
    static func shortcut(of item: NSMenuItem) -> TranscriberShortcut? {
        let equivalent = item.keyEquivalent
        guard !equivalent.isEmpty else { return nil }
        var modifiers = TranscriberShortcut.modifiers(from: item.keyEquivalentModifierMask)
        if equivalent != equivalent.lowercased() { modifiers.insert(.shift) }
        if equivalent == "\r" { return TranscriberShortcut(key: .returnKey, modifiers) }
        return TranscriberShortcut(equivalent, modifiers)
    }

    /// The menu item that answers `shortcut`, matched the way `TranscriberShortcut.isOwned(by:)` does.
    static func menuItem(owning shortcut: TranscriberShortcut, in menu: NSMenu?) -> NSMenuItem? {
        guard let menu else { return nil }
        for item in menu.items {
            if let submenu = item.submenu, let owner = menuItem(owning: shortcut, in: submenu) { return owner }
            if !item.keyEquivalent.isEmpty, Self.shortcut(of: item) == shortcut { return item }
        }
        return nil
    }

    // MARK: Screen keys

    /// The keys the list screens and the meeting page answer themselves, named by their action
    /// with the one line of help under the title.
    static var screenEntries: [ShortcutsTableEntry] {
        func row(_ area: ShortcutsArea, _ title: String, _ shortcut: TranscriberShortcut, _ help: String,
                 _ scope: String = ShortcutsScope.lists) -> ShortcutsTableEntry {
            ShortcutsTableEntry(id: "screen-\(area.rawValue)-\(title)", area: area, title: title, help: help,
                                scope: scope, binding: .fixed(shortcut))
        }
        return [
            row(.recording, "Mark this moment", MeetingDetailShortcuts.mark, "Bookmark this point in the meeting.", ShortcutsScope.meetingPage),
            row(.recording, "Switch Live meeting or In person", MeetingDetailShortcuts.captureMode, "Change how this meeting is captured.", ShortcutsScope.meetingPage),
            row(.chat, "Ask about meetings", MeetingsBottomEdge.askShortcut, "Ask a question about your meetings."),
            row(.chat, "Find in chat", ChatPopoverKeys.find, "Search the open chat.", ShortcutsScope.chat),
            row(.chat, "Choose the chat model", ChatPopoverKeys.modelPicker, "Pick the model that answers.", ShortcutsScope.chat),
            row(.chat, "Show chat settings", ChatPopoverKeys.chatSettings, "Open the settings of the chat.", ShortcutsScope.chat),
            // The window owns this key, so it answers on every page.
            row(.meetings, TranscriberCreationActions.newMeetingTitle, MeetingsBottomEdge.newMeetingShortcut, "Create a meeting.", ShortcutsScope.inApp),
            row(.meetings, "Join next meeting", MeetingsBottomEdge.todayShortcut, "Join the next meeting on your calendar."),
            row(.meetings, "Switch Live meeting or In person", MeetingsBottomEdge.captureModeShortcut, "Change how the next recording is captured."),
            row(.meetings, "Rename", MeetingsBottomEdge.renameShortcut, "Rename the selected meeting."),
            row(.meetings, "Move to folder", MeetingsBottomEdge.moveShortcut, "Move the selected meeting."),
            row(.meetings, "Delete", MeetingsBottomEdge.deleteShortcut, "Delete the selected meeting."),
            row(.meetings, "Show person card", MeetingsBottomEdge.personShortcut, "See who a person is."),
            row(.meetingPage, "Show notes", MeetingDetailShortcuts.notes, "Go to the notes of this meeting.", ShortcutsScope.meetingPage),
            row(.meetingPage, "Show transcript", MeetingDetailShortcuts.transcript, "Go to the transcript of this meeting.", ShortcutsScope.meetingPage),
            row(.meetingPage, "Copy notes", MeetingDetailShortcuts.copy, "Copy the meeting notes.", ShortcutsScope.meetingPage),
            row(.meetingPage, "Edit transcript", MeetingDetailShortcuts.edit, "Correct the words of the transcript.", ShortcutsScope.meetingPage),
            row(.meetingPage, "Rename", MeetingDetailShortcuts.rename, "Rename this meeting.", ShortcutsScope.meetingPage),
            row(.meetingPage, "Regenerate summary", MeetingDetailShortcuts.regenerate, "Write the summary again.", ShortcutsScope.meetingPage),
            row(.meetingPage, "Change template", MeetingDetailShortcuts.template, "Pick another summary template.", ShortcutsScope.meetingPage),
            row(.meetingPage, "Export", MeetingDetailShortcuts.export, "Save this meeting as a file.", ShortcutsScope.meetingPage),
            row(.meetingPage, "Edit people", MeetingDetailShortcuts.people, "Change who was in the meeting.", ShortcutsScope.meetingPage),
            row(.meetingPage, "Resume recording", MeetingDetailShortcuts.resume, "Continue the same recording.", ShortcutsScope.meetingPage),
            row(.meetingPage, "Play or pause recording", MeetingDetailShortcuts.playPause, "Listen to the saved audio.", ShortcutsScope.meetingPage),
            row(.lists, "Run the selected action", ActivityShortcuts.primary, "Do what the selected item offers first."),
            row(.lists, "Open actions", MeetingsBottomEdge.actionsShortcut, "List the actions for the selection."),
            row(.lists, "Select the previous item", .upArrow, "Move up in a list."),
            row(.lists, "Select the next item", .downArrow, "Move down in a list."),
            row(.lists, "Close a panel or clear the search", .escape, "Step back."),
            row(.lists, "Paste to front app", ActivityShortcuts.paste, "Paste the selection into the app in front."),
            row(.lists, "Show details", ActivityShortcuts.details, "Open the details of the selection."),
            row(.people, "Edit the selected name or email", PeopleShortcuts.primary, "Correct a person."),
            row(.people, "Play a voice sample", PeopleShortcuts.play, "Hear the voice of a person."),
            row(.people, "Show a person's meetings", .rightArrow, "Open the list under a person."),
            row(.people, "Hide a person's meetings", .leftArrow, "Close the list under a person."),
            row(.people, "Merge with another person", PeopleShortcuts.merge, "Join two entries of one person."),
        ]
    }

    /// The screen keys a list answers itself, which the menu bar must leave free.
    static var screenShortcuts: [TranscriberShortcut] {
        screenEntries.compactMap { if case .fixed(let shortcut) = $0.binding { shortcut } else { nil } }
    }
}

// MARK: - 7. CONFLICTS
/// The amber note a global shortcut gets when its keys are already taken: by another Transcriber
/// shortcut, a menu item, a key a list answers, or a shortcut other apps commonly use. A
/// shortcut that is turned off listens to nothing, so it never conflicts.
enum ShortcutConflictLogic {
    static func note(for assignment: ShortcutAssignment, config: AppConfig, menu: NSMenu?,
                     screenEntries: [ShortcutsTableEntry] = ShortcutsTableLogic.screenEntries) -> String? {
        guard config[keyPath: assignment.enableKeyPath] else { return nil }
        let hotkey = config[keyPath: assignment.keyPath]
        for other in ShortcutAssignment.tableOrder where other != assignment && config[keyPath: other.enableKeyPath] {
            let otherKey = config[keyPath: other.keyPath]
            if ShortcutHotkeyPolicy.hotkeysConflict(hotkey, otherKey) {
                return "Conflicts with \(other.tableTitle(dictationToggles: config.isDictationCombinationToggle))"
            }
        }
        if let shortcut = hotkey.listShortcut {
            if let item = ShortcutsTableLogic.menuItem(owning: shortcut, in: menu) {
                return "Conflicts with \(ShortcutsTableLogic.rowTitle(of: item)) in the menu"
            }
            if let entry = screenEntries.first(where: { $0.binding == .fixed(shortcut) }) {
                return "Conflicts with \(entry.title) in \(entry.area.rawValue)"
            }
        }
        switch ShortcutHotkeyPolicy.commonGlobalShortcutWarning(for: hotkey) {
        case ShortcutHotkeyPolicy.commandSpaceWarning?: return "Conflicts with Spotlight"
        case .some:
            // The shipped meeting key is intentional and overlaps no fixed page key, so a fresh
            // installation does not report it as a conflict. A custom chord keeps the warning.
            if assignment == .meetingRecording && hotkey == .meetingRecordingDefault { return nil }
            return "Often used by other apps"
        case nil: return nil
        }
    }

    /// The global shortcuts with a note, in table order, for the count in the search bar.
    /// The whole reason under the row, for a clash with another global shortcut, Spotlight or the
    /// common keys of other apps. A fixed key of this app names itself in `fixedCompetitor`.
    static func sentence(for assignment: ShortcutAssignment, config: AppConfig, menu: NSMenu?,
                         screenEntries: [ShortcutsTableEntry] = ShortcutsTableLogic.screenEntries) -> String? {
        guard let note = note(for: assignment, config: config, menu: menu, screenEntries: screenEntries) else { return nil }
        let hotkey = config[keyPath: assignment.keyPath]
        let keys = hotkey.capText
        for other in ShortcutAssignment.tableOrder where other != assignment && config[keyPath: other.enableKeyPath] {
            if ShortcutHotkeyPolicy.hotkeysConflict(hotkey, config[keyPath: other.keyPath]) {
                let title = other.tableTitle(dictationToggles: config.isDictationCombinationToggle)
                return "\(keys) clashes with the keys of “\(title)”. Record other keys for one of them."
            }
        }
        if let competitor = fixedCompetitor(for: assignment, config: config, menu: menu, screenEntries: screenEntries) {
            return competitor.sentence
        }
        return note == "Conflicts with Spotlight"
            ? "\(keys) opens Spotlight. Record other keys, or change Spotlight in System Settings."
            : "\(keys) is often used by other apps. Record other keys if it does not respond."
    }

    static func conflicting(config: AppConfig, menu: NSMenu?) -> [ShortcutAssignment] {
        ShortcutAssignment.tableOrder.filter { note(for: $0, config: config, menu: menu) != nil }
    }

    /// The next conflict in table order, wrapping after the last. A selection outside the
    /// conflicts starts at the first, so every press has somewhere visible to go.
    static func nextConflict(after selected: ShortcutAssignment?,
                             in assignments: [ShortcutAssignment]) -> ShortcutAssignment? {
        let ordered = ShortcutAssignment.tableOrder.filter { assignments.contains($0) }
        guard let first = ordered.first else { return nil }
        guard let selected, let index = ordered.firstIndex(of: selected) else { return first }
        return ordered[(index + 1) % ordered.count]
    }
}

// MARK: - 8. ROW STATE AND AVAILABILITY
/// What a Shortcuts row's availability word means for its ink and its action, kept apart from
/// the display copy so a wording change never changes the colour or the enabled state.
enum ShortcutAvailabilityKind: Equatable {
    case fixed
    case on
    case off
    case blocked
}

/// One row of the Shortcuts page as the view draws it: its availability word and kind, its blocked
/// reason and the one recovery action that opens the missing permission, plus the conflict note
/// and replacement offer the selected row carries.
struct ShortcutRowState: Equatable {
    let availability: String
    let kind: ShortcutAvailabilityKind
    let reason: String?
    let recoveryTitle: String?
    let conflictNote: String?
    let replacementTitle: String?
    /// The missing grant's word, kept also for a switched off row, whose availability reads Off.
    var missingWord: String? = nil

    /// Whether the row offers a working access recovery action.
    var offersRecovery: Bool { recoveryTitle != nil }
}

enum ShortcutRowStateLogic {
    /// The whole row state a global or fixed row draws. The availability word, reason and
    /// recovery action all read the row's setting definition snapshot through the shared
    /// setting control availability API, so the word, switch and recovery never disagree.
    @MainActor
    static func state(for entry: ShortcutsTableEntry, config: AppConfig,
                      definitions: [TranscriberSetting],
                      permissions: OnboardingPermissionSnapshot? = nil,
                      conflictNote: String? = nil,
                      replacementTitle: String? = nil) -> ShortcutRowState {
        guard let assignment = entry.assignment else {
            return ShortcutRowState(availability: "Fixed", kind: .fixed, reason: nil, recoveryTitle: nil,
                                    conflictNote: conflictNote, replacementTitle: replacementTitle)
        }
        let availability = TranscriberSettingControl.availability(forSettingID: assignment.enableSettingID,
                                                              definitions: definitions, config: config,
                                                              permissions: permissions)
        let enabled = config[keyPath: assignment.enableKeyPath]
        let word: String
        let kind: ShortcutAvailabilityKind
        if enabled, let blockedWord = availability?.word {
            word = blockedWord
            kind = .blocked
        } else if enabled {
            word = "On"
            kind = .on
        } else {
            word = "Off"
            kind = .off
        }
        return ShortcutRowState(availability: word, kind: kind,
                                reason: availability?.reason,
                                recoveryTitle: availability?.recoveryTitle,
                                conflictNote: conflictNote,
                                replacementTitle: replacementTitle,
                                missingWord: availability?.word)
    }
}

/// The competing binding that already owns a global shortcut's chord: a fixed screen key or a
/// menu item, with the words the selected conflicted row names it by.
struct ShortcutFixedCompetitor: Equatable {
    let shortcutLabel: String
    let title: String
    let area: String

    /// The sentence the selected conflicted row prints, such as
    /// `⌘J is fixed for “Ask about meetings” in Chat.`
    var sentence: String {
        "\(shortcutLabel) is fixed for “\(title)” in \(area)."
    }
}

/// The amber conflict count and the replacement offer of the Shortcuts page.
struct ShortcutConflictSummary: Equatable {
    let count: Int
    let label: String
    let assignments: [ShortcutAssignment]
    let firstAssignment: ShortcutAssignment?
    let competitor: ShortcutFixedCompetitor?
    let replacementTitle: String?

    static let none = ShortcutConflictSummary(count: 0, label: "", assignments: [], firstAssignment: nil,
                                              competitor: nil, replacementTitle: nil)

    var firstRowID: String? { firstAssignment.map { "global-\($0.rawValue)" } }
}

extension ShortcutConflictLogic {
    /// The fixed action that already owns the chord of `assignment`, in table order, or nil when
    /// no fixed key competes.
    static func fixedCompetitor(for assignment: ShortcutAssignment, config: AppConfig, menu: NSMenu?,
                                screenEntries: [ShortcutsTableEntry] = ShortcutsTableLogic.screenEntries) -> ShortcutFixedCompetitor? {
        guard config[keyPath: assignment.enableKeyPath] else { return nil }
        let hotkey = config[keyPath: assignment.keyPath]
        guard let shortcut = hotkey.listShortcut else { return nil }
        for entry in screenEntries {
            guard case .fixed(let fixed) = entry.binding, fixed == shortcut else { continue }
            return ShortcutFixedCompetitor(shortcutLabel: shortcut.label, title: entry.title, area: entry.area.rawValue)
        }
        if let item = ShortcutsTableLogic.menuItem(owning: shortcut, in: menu) {
            return ShortcutFixedCompetitor(shortcutLabel: shortcut.label,
                                           title: ShortcutsTableLogic.rowTitle(of: item), area: "the menu bar")
        }
        return nil
    }

    /// The count the search bar shows and the replacement the selected conflicted row offers.
    /// Replacing keeps the competing fixed action in place, so the offer names it and stays
    /// available until the conflict clears.
    static func summary(config: AppConfig, menu: NSMenu?,
                        screenEntries: [ShortcutsTableEntry] = ShortcutsTableLogic.screenEntries) -> ShortcutConflictSummary {
        let conflicted = ShortcutAssignment.tableOrder.filter { note(for: $0, config: config, menu: menu, screenEntries: screenEntries) != nil }
        guard let first = conflicted.first else { return .none }
        let competitor = fixedCompetitor(for: first, config: config, menu: menu, screenEntries: screenEntries)
        let replacement = competitor == nil ? nil : "Replace shortcut"
        return ShortcutConflictSummary(count: conflicted.count,
                                       label: conflicted.count == 1 ? "1 conflict" : "\(conflicted.count) conflicts",
                                       assignments: conflicted,
                                       firstAssignment: first, competitor: competitor,
                                       replacementTitle: replacement)
    }
}

/// What Escape does in the Shortcuts page: it cancels an active capture before it clears the
/// search, and a page with neither lets the key go.
enum ShortcutsEscapeOrder {
    enum Action: Equatable { case cancelCapture, clearSearch, none }

    static func action(isCapturing: Bool, hasSearch: Bool) -> Action {
        if isCapturing { return .cancelCapture }
        if hasSearch { return .clearSearch }
        return .none
    }
}

// MARK: - 9. SEARCH RESULT
extension ShortcutsTableLogic {
    /// The parts one shortcut search result carries beside its highlighted title: its scope, its
    /// parent group, its availability word and its key cap. Settings search draws all four so a
    /// result reads as its row in the table does.
    struct SearchResult: Equatable {
        let title: String
        let scope: String
        let parentGroup: String
        let availability: String
        let availabilityKind: ShortcutAvailabilityKind
        let keyCap: String

        /// The one line VoiceOver and the result's detail read.
        var detail: String {
            [scope, parentGroup, availability].filter { !$0.isEmpty }.joined(separator: " · ")
        }
    }

    @MainActor
    static func searchResult(for entry: ShortcutsTableEntry, config: AppConfig,
                             definitions: [TranscriberSetting],
                             permissions: OnboardingPermissionSnapshot? = nil) -> SearchResult {
        let row = ShortcutRowStateLogic.state(for: entry, config: config, definitions: definitions,
                                               permissions: permissions)
        return SearchResult(title: entry.title,
                            scope: entry.scope,
                            parentGroup: entry.area.rawValue,
                            availability: row.availability,
                            availabilityKind: row.kind,
                            keyCap: keyCapText(for: entry, config: config))
    }
}

// MARK: - 10. METRICS
/// The numbers of the rows: two lines at the two-line row height, keys in three straight
/// columns of one-cap widths, and the capture field of a recording row.
enum ShortcutsTableMetrics {
    static let rowHeight: CGFloat = TranscriberRowHeight.twoLine.height
    static let recorderHeight: CGFloat = TranscriberControlSize.regular.height
    /// The width of the three key columns, right aligned so a modifier stands under itself.
    static let keysWidth: CGFloat = 128
    /// The box of one single-glyph key cap in a column.
    static let keyCapWidth: CGFloat = 24
    /// The width of the box of a shortcut that can be changed, at rest and while it records.
    static let captureWidth: CGFloat = 160
    /// The width of the two row buttons and the gaps around them, kept by every trailing form.
    static let buttonsWidth: CGFloat = 64
    /// Under this width the keys and buttons move under the text of a row.
    static let compactBreakpoint: CGFloat = 560
    static let optionRowHeight: CGFloat = 46
    static let optionControlWidth: CGFloat = 200
}

// MARK: - 11. WIDTH DECISIONS
/// What the Shortcuts table decides from the width of its page: the compact class and the
/// width itself, rounded down to a whole point for the one length drawn from it. The class is
/// read from the exact width, so a step that stays inside the class and one whole point decides
/// nothing new and writes nothing, and the rows are not built again for it.
struct ShortcutsTableWidthDecisions: Equatable {
    let compact: Bool
    let width: CGFloat

    /// An unmeasured width holds the wide class and the form column, as the page's fluid
    /// lengths do before their first measure.
    static func decided(width: CGFloat, factor: CGFloat = TranscriberTheme.zoom.factor) -> Self {
        guard width > 0 else {
            return Self(compact: false, width: TranscriberPageGrid.formColumn * factor)
        }
        return Self(compact: TranscriberPageGrid.isBelow(ShortcutsTableMetrics.compactBreakpoint, width: width, factor: factor),
                    width: width.rounded(.down))
    }
}
