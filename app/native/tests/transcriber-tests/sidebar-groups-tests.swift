// ───────────────────────────────────────────────────────────────
// MODULE: Sidebar Groups Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
@testable import TranscriberApp
import TranscriberCore

private let startRows: [DashboardTab] = [
    .insights, .calendar, .meetings, .people, .dictionary, .templates, .dictations,
]

/// A repeatable source, so a failing run of random steps can be run again.
private struct SidebarRandomSteps: RandomNumberGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var value = state
        value = (value ^ (value >> 30)) &* 0xBF58476D1CE4E5B9
        value = (value ^ (value >> 27)) &* 0x94D049BB133111EB
        return value ^ (value >> 31)
    }
}

// MARK: - 1. THE LAYOUT
@MainActor
@Suite("Sidebar groups")
struct SidebarGroupsTests {
    @Test("Everybody starts with one list in the owner's order and no group")
    func startOrder() {
        #expect(SidebarLayout.start.menu == startRows)
        #expect(SidebarLayout.start.groups.isEmpty)
        #expect(SidebarWords.menu == "Menu")
        #expect(SidebarGroupsPresentation(layout: .start, edit: nil).railBlocks.map(\.rows) == [startRows])
    }

    @Test("Chat and Terminal are fixed: no step moves them or puts them in a group")
    func fixedRows() {
        #expect(SidebarFixedRows.tabs(privateMode: false) == [.meetingChat, .terminal])
        #expect(!SidebarLayout.rows.contains(.meetingChat) && !SidebarLayout.rows.contains(.terminal))
        let grouped = SidebarLayout.start.addingGroup(named: "Work", with: .people)
        for tab in [DashboardTab.meetingChat, .terminal] {
            #expect(grouped.moving(tab, toEndOf: 1) == grouped)
            #expect(grouped.moving(tab, relativeTo: .people, after: true) == grouped)
            #expect(grouped.moving(.people, relativeTo: tab, after: true) == grouped)
            #expect(grouped.stepping(tab, by: 1) == grouped)
            #expect(grouped.addingGroup(named: "Other", with: tab).group(2)?.rows == [])
        }
        #expect(!SidebarRailLogic.scrollingTabs(in: grouped).contains(.meetingChat))
    }

    @Test("A new group stands last with the row it was made with")
    func makeAGroup() {
        let one = SidebarLayout.start.addingGroup(named: "  Client work ", with: .meetings)
        #expect(one.groups.map(\.name) == ["Client work"])
        #expect(one.groups[0].rows == [.meetings])
        #expect(!one.menu.contains(.meetings))
        let two = one.addingGroup(named: "writing")
        #expect(two.groups.map(\.name) == ["Client work", "writing"])
        #expect(two.groups[1].rows.isEmpty)
    }

    @Test("A name is kept as typed, and an empty name or a name in use makes nothing")
    func names() {
        let one = SidebarLayout.start.addingGroup(named: "Writing")
        #expect(one.groups[0].name == "Writing")
        #expect(one.addingGroup(named: "  ") == one)
        for taken in ["writing", " WRITING ", "menu", "Menu"] {
            #expect(one.isNameTaken(taken), "\(taken)")
            #expect(one.addingGroup(named: taken) == one, "\(taken)")
        }
        #expect(one.renamingGroup(1, to: "writing").groups[0].name == "writing",
                "A group's own name is no clash")
        #expect(!one.isNameTaken("writing", excluding: 1))
        #expect(one.renamingGroup(1, to: "Notes").groups[0].name == "Notes")
        #expect(one.renamingGroup(1, to: "") == one)
        #expect(one.renamingGroup(1, to: "Menu") == one)
    }

    @Test("A row goes into a group, along it, between groups and out again")
    func moveInAndOut() {
        var layout = SidebarLayout.start.addingGroup(named: "A").addingGroup(named: "B")
        layout = layout.moving(.people, toEndOf: 1)
        layout = layout.moving(.templates, relativeTo: .people, after: false)
        #expect(layout.group(1)?.rows == [.templates, .people])
        layout = layout.moving(.people, toStartOf: 2)
        #expect(layout.group(1)?.rows == [.templates] && layout.group(2)?.rows == [.people])
        layout = layout.moving(.people, relativeTo: .calendar, after: true)
        #expect(layout.menu.prefix(3) == [.insights, .calendar, .people])
        layout = layout.moving(.templates, toStartOf: nil)
        #expect(layout.menu.first == .templates && layout.group(1)?.rows == [])
    }

    @Test("Move up and Move down stay with the rows a row stands with, and groups swap places")
    func steps() {
        let layout = SidebarLayout.start.addingGroup(named: "A", with: .people).addingGroup(named: "B")
        #expect(layout.stepping(.calendar, by: -1).menu.prefix(2) == [.calendar, .insights])
        #expect(!layout.canStep(.insights, by: -1))
        #expect(!layout.canStep(.people, by: 1), "Alone in its group")
        #expect(layout.steppingGroup(2, by: -1).groups.map(\.name) == ["B", "A"])
        #expect(layout.steppingGroup(1, by: -1) == layout)
        #expect(layout.movingGroup(1, relativeTo: 2, after: true).groups.map(\.name) == ["B", "A"])
        #expect(layout.movingGroup(2, relativeTo: nil, after: false).groups.map(\.name) == ["B", "A"],
                "Dropped on the rows without a group, a group lands directly under them")
    }

    @Test("A removed group gives its rows to the end of Menu")
    func remove() {
        let layout = SidebarLayout.start.addingGroup(named: "A", with: .calendar).moving(.people, toEndOf: 1)
        let removed = layout.removingGroup(1)
        #expect(removed.groups.isEmpty)
        #expect(removed.menu.suffix(2) == [.calendar, .people])
    }

    @Test("No order of steps loses a row or draws one twice")
    func noStepLosesARow() {
        for seed in UInt64(1)...600 {
            var random = SidebarRandomSteps(state: seed)
            var layout = SidebarLayout.start
            for step in 0..<80 {
                let tab = DashboardTab.allCases.randomElement(using: &random)!
                let target = DashboardTab.allCases.randomElement(using: &random)!
                let group = Int.random(in: 0...5, using: &random)
                let other = Int.random(in: 0...5, using: &random)
                let offset = Bool.random(using: &random) ? 1 : -1
                let after = Bool.random(using: &random)
                let container: Int? = group == 0 ? nil : group
                switch Int.random(in: 0..<11, using: &random) {
                case 0: layout = layout.addingGroup(named: "G\(step)", with: after ? tab : nil)
                case 1: layout = layout.removingGroup(group)
                case 2: layout = layout.moving(tab, toEndOf: container)
                case 3: layout = layout.moving(tab, toStartOf: container)
                case 4: layout = layout.moving(tab, relativeTo: target, after: after)
                case 5: layout = layout.stepping(tab, by: offset)
                case 6: layout = layout.steppingGroup(group, by: offset)
                case 7: layout = layout.movingGroup(group, relativeTo: other == 0 ? nil : other, after: after)
                case 8: layout = layout.settingFold(group, after)
                case 9: layout = layout.renamingGroup(group, to: "R\(step)")
                default: layout = step.isMultiple(of: 7) ? .start : SidebarLayout(stored: layout.storedValue)
                }
                let rows = layout.allRows
                guard rows.count == startRows.count, Set(rows) == Set(startRows),
                      SidebarLayout(stored: layout.storedValue) == layout else {
                    Issue.record("seed \(seed), step \(step): \(layout)")
                    return
                }
            }
        }
    }

    @Test("A damaged or unknown stored value gives the start, and a new row joins the end of Menu")
    func damagedValues() {
        for value in ["", "garbage", "[1,2]", "{", "null", "{\"menu\":7}"] {
            #expect(SidebarLayout(stored: value) == .start, "\(value)")
        }
        #expect(SidebarLayout(stored: "{}") == .start)
        let value = """
        {"menu":["people","people","board","meetingChat"],
         "groups":[{"id":1,"name":"A","rows":["people","calendar","terminal"]},
                   {"id":1,"name":"Twice","rows":["insights"]},
                   {"id":2,"name":"   ","rows":["dictionary"]}],"later":true}
        """
        let layout = SidebarLayout(stored: value)
        #expect(layout.groups.map(\.name) == ["A"])
        #expect(layout.group(1)?.rows == [.people, .calendar])
        #expect(layout.menu == [.insights, .meetings, .dictionary, .templates, .dictations])
    }

    // MARK: - 2. KEPT BETWEEN STARTS

    @Test("The order saved before groups is not taken over and stays where it was")
    func oldOrderIsLeftAlone() {
        let store = makeSidebarStore()
        let old = "section:app,section:capture,section:library,dictionary,meetings"
        store.set(old, forKey: "dashboard.sidebar.order.v1")
        let presentation = DashboardSidebarPresentation(store: store)
        #expect(presentation.layout == .start)
        #expect(SidebarLayout.preferenceKey != "dashboard.sidebar.order.v1")
        presentation.setLayout(presentation.layout.moving(.people, toStartOf: nil))
        #expect(store.string(forKey: "dashboard.sidebar.order.v1") == old)
        #expect(store.string(forKey: SidebarLayout.preferenceKey) != nil)
    }

    @Test("Groups, rows and folds are remembered between starts")
    func remembered() {
        let store = makeSidebarStore()
        let first = DashboardSidebarPresentation(store: store)
        let layout = SidebarLayout.start.addingGroup(named: "Client work", with: .meetings).settingFold(1, true)
        first.setLayout(layout)
        let second = DashboardSidebarPresentation(store: store)
        #expect(second.layout == layout)
        #expect(second.layout.group(1)?.isFolded == true)
    }

    // MARK: - 3. NAMING

    @Test("A new name saves on Return, and an empty name or Escape leaves no group")
    func naming() {
        let store = makeSidebarStore()
        let presentation = DashboardSidebarPresentation(store: store)
        presentation.requestNewGroup(with: .people)
        #expect(presentation.groupEdit == .new(.people))
        let drawn = SidebarGroupsPresentation(layout: presentation.layout, edit: presentation.groupEdit)
        #expect(drawn.layout.groups.map(\.rows) == [[.people]])
        #expect(store.string(forKey: SidebarLayout.preferenceKey) == nil, "Nothing is stored while it is typed")
        #expect(presentation.commitGroupName("  ") == nil)
        #expect(presentation.layout == .start && presentation.groupEdit == nil)

        presentation.requestNewGroup(with: .people)
        presentation.cancelGroupEdit()
        #expect(presentation.layout == .start && presentation.groupEdit == nil)

        presentation.requestNewGroup(with: .people)
        #expect(presentation.commitGroupName("menu") == SidebarWords.nameInUse)
        #expect(presentation.groupEdit == .new(.people), "Editing goes on")
        #expect(presentation.commitGroupName("People work") == nil)
        #expect(presentation.layout.groups.map(\.name) == ["People work"])

        presentation.renameGroup(1)
        #expect(presentation.commitGroupName("") == nil)
        #expect(presentation.layout.groups.map(\.name) == ["People work"])
        presentation.renameGroup(1)
        #expect(presentation.commitGroupName("Team") == nil)
        #expect(presentation.layout.groups.map(\.name) == ["Team"])
    }

    @Test("Asking for a group on the rail opens the full sidebar first", arguments: [false, true])
    func newGroupOpensTheSidebar(isCompact: Bool) {
        let presentation = makeSidebarPresentation(mode: isCompact ? .compact : .regular,
                                                   isWideCollapsed: !isCompact)
        #expect(presentation.style == .rail)
        presentation.requestNewGroup()
        #expect(presentation.style == (isCompact ? .overlay : .inline))
        #expect(presentation.groupEdit == .new(nil))
    }

    // MARK: - 4. UNDO

    @Test("A removed group and a reset come back with one Undo")
    func undo() {
        let presentation = makeSidebarPresentation()
        let layout = SidebarLayout.start.addingGroup(named: "Writing", with: .dictionary).settingFold(1, true)
        presentation.setLayout(layout)
        presentation.removeGroup(1)
        #expect(presentation.layout.groups.isEmpty)
        #expect(presentation.layout.menu.last == .dictionary)
        #expect(presentation.layoutNotice?.message == "Writing removed. Its rows are in Menu.")
        presentation.undoLayout()
        #expect(presentation.layout == layout && presentation.layoutNotice == nil)

        presentation.resetLayout()
        #expect(presentation.layout == .start)
        #expect(presentation.layoutNotice?.message == SidebarWords.resetDone)
        presentation.undoLayout()
        #expect(presentation.layout == layout)
        presentation.undoLayout()
        #expect(presentation.layout == layout, "One Undo, once")
    }

    // MARK: - 5. KEYS AND MENUS

    @Test("Every number a person knows stays with its row, wherever the row stands")
    func numbers() {
        let expected: [(DashboardTab, String)] = [
            (.meetings, "⌘1"), (.templates, "⌘2"), (.people, "⌘3"), (.dictionary, "⌘4"),
            (.dictations, "⌘5"), (.insights, "⌘6"), (.meetingChat, "⌘7"), (.calendar, "⌘8"),
        ]
        for (tab, label) in expected {
            #expect(SidebarShortcuts.shortcut(for: tab)?.label == label, "\(tab)")
        }
        #expect(SidebarShortcuts.shortcut(for: .terminal) == nil)
        #expect(Set(expected.map(\.1)).count == expected.count, "No two rows share a number")
        let moved = SidebarLayout.start.moving(.dictations, toStartOf: nil)
        let listed = SidebarShortcuts.destinations(in: moved)
        #expect(listed.map(\.tab) == moved.allRows + [.meetingChat])
        #expect(listed.first?.shortcut.label == "⌘5")
    }

    @Test("A heading folds on Space, folds and opens by the side arrows, renames on Return")
    func headingKeys() {
        let move: EventModifiers = [.command, .option]
        #expect(SidebarGroupKeys.step(.space, modifiers: [], isFolded: false) == .toggle)
        #expect(SidebarGroupKeys.step(.leftArrow, modifiers: [], isFolded: false) == .toggle)
        #expect(SidebarGroupKeys.step(.leftArrow, modifiers: [], isFolded: true) == nil)
        #expect(SidebarGroupKeys.step(.rightArrow, modifiers: [], isFolded: true) == .toggle)
        #expect(SidebarGroupKeys.step(.rightArrow, modifiers: [], isFolded: false) == nil)
        #expect(SidebarGroupKeys.step(.return, modifiers: [], isFolded: false) == .rename)
        #expect(SidebarGroupKeys.step(.upArrow, modifiers: [], isFolded: false) == .focus(-1))
        #expect(SidebarGroupKeys.step(.downArrow, modifiers: move, isFolded: false) == .move(1))
        #expect(SidebarGroupKeys.step(.downArrow, modifiers: .command, isFolded: false) == nil)
    }

    @Test("A row's menu moves it, sends it to a group and makes one, and the heading's menu has its five")
    func menus() {
        let layout = SidebarLayout.start.addingGroup(named: "A").addingGroup(named: "B")
        var applied: SidebarLayout?
        var made: DashboardTab?
        let commands = SidebarRowActions.Commands(apply: { applied = $0 }, newGroup: { made = $0 }, reset: {})
        let sections = SidebarRowActions.sections(for: .people, label: "People", in: layout, commands: commands)
        #expect(sections.flatMap(\.actions).map(\.title)
            == ["Move up", "Move down", "Move to group", "New group with People", "Reset sidebar"])
        let places = sections[0].actions[2].children?.flatMap(\.actions) ?? []
        #expect(places.map(\.title) == ["A", "B", "Menu"])
        #expect(places.map(\.isChosen) == [false, false, true])
        places[1].perform()
        #expect(applied?.group(2)?.rows == [.people])
        sections[0].actions[3].perform()
        #expect(made == .people)
        let bare = SidebarRowActions.sections(for: .people, label: "People", in: .start, commands: commands)
        #expect(!bare.flatMap(\.actions).map(\.title).contains("Move to group"))

        let heading = SidebarGroupActions.sections(
            for: layout.groups[0], isFirst: true, isLast: false,
            commands: .init(rename: {}, toggle: {}, step: { _ in }, remove: {}, reset: {}))
        #expect(heading.flatMap(\.actions).map(\.title)
            == ["Rename", "Fold group", "Move up", "Move down", "Remove group", "Reset sidebar"])
        #expect(heading[0].actions[2].isEnabled == false && heading[0].actions[3].isEnabled)
    }

    @Test("Command-K and the View menu offer a new group")
    func commands() throws {
        let presentation = makeSidebarPresentation()
        let actions = DashboardSidebarCommand.panelSections(presentation).flatMap(\.actions)
        let newGroup = try #require(actions.first { $0.title == SidebarWords.newGroup })
        newGroup.perform()
        #expect(presentation.groupEdit == .new(nil))
        let view = try #require(AppDelegate().standardMenus().mainMenu.item(withTitle: "View")?.submenu)
        #expect(view.item(withTitle: DashboardSidebarCommand.newGroupMenuTitle) != nil)
    }

    @Test("The groups are worked out once per change and not per pass")
    func memo() {
        let memo = SidebarGroupsMemo()
        let layout = SidebarLayout.start.addingGroup(named: "A", with: .people)
        for _ in 0..<5 { _ = memo.presentation(layout: layout, edit: nil) }
        #expect(memo.buildCount == 1)
        #expect(memo.presentation(layout: layout, edit: nil).groupNames[.people] == "A")
        _ = memo.presentation(layout: layout, edit: .rename(1))
        _ = memo.presentation(layout: .start, edit: nil)
        #expect(memo.buildCount == 3)
    }

    @Test("The rail names the row and its group")
    func railWords() {
        #expect(SidebarWords.railHelp("Templates", group: "Writing",
                                      shortcut: SidebarShortcuts.shortcut(for: .templates))
            == "Templates, in Writing (⌘2)")
        #expect(SidebarWords.railHelp("Terminal", group: nil, shortcut: nil) == "Terminal")
        #expect(SidebarWords.groupLabel("Writing", rows: 2, isFolded: false) == "Writing, group, 2 rows, open")
    }

    @Test("A folded group carries the plate of the page it hides")
    func foldedSelection() {
        let order: [SidebarRowKey] = [.menu, .tab(.insights), .group(1)]
        #expect(SidebarFocusReveal.selectedRow(tab: .people, folderID: nil, folders: [], in: order, group: 1)
            == .group(1))
        #expect(SidebarFocusReveal.selectedRow(tab: .people, folderID: nil, folders: [], in: order) == nil)
    }

    @Test("Row and group payloads stay separate, the bundle exports both and a release clears the mark")
    func payloads() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: root.appendingPathComponent(
            "native/sources/native-app/sidebar-order.swift"), encoding: .utf8)
        let build = try String(contentsOf: root.appendingPathComponent("scripts/build_native_app.sh"),
                               encoding: .utf8)
        for type in ["com.skilled.transcriber.sidebar-tab", "com.skilled.transcriber.sidebar-section"] {
            #expect(source.contains(type))
            #expect(build.contains("<string>\(type)</string>"))
        }
        #expect(build.contains("<string>app.transcriber.local-filing</string>"))
        #expect(source.components(separatedBy: "NSEvent.pressedMouseButtons & 1 == 0").count == 2)
        #expect(source.components(separatedBy: ".modifier(SidebarDropMarkerReset(").count == 4)
    }

    @Test("A meeting held over a folded group gets no drop there, only the opening")
    func groupDropSpot() {
        let spot = FolderDropSpot(surface: .sidebar, folderID: nil, sidebarGroup: 1)
        #expect(FolderDragRules.verdict(source: .meeting(1, from: 2), spot: spot, folders: [], meetings: [])
            == .ignore)
    }
}

// MARK: - 6. THE DRAWN SIDEBAR
@MainActor
@Suite("Sidebar groups drawn", .serialized)
struct SidebarGroupsDrawnTests {
    private func controller(_ directory: URL) throws -> TranscriberController {
        let store = DictationStore(databaseURL: directory.appendingPathComponent("test.db"))
        try store.migrateIfNeeded()
        return TranscriberController(
            runtime: RuntimePaths(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore(supportDirectory: directory))
    }

    private func drawn(_ layout: SidebarLayout, isCollapsed: Bool = false, height: CGFloat = 800,
                       tab: DashboardTab = .insights,
                       measure: Bool = false,
                       check: (RenderedViewProbe<AnyView>, [String: String]) throws -> Void) async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("sidebar-groups-\(UUID())")
        defer { try? FileManager.default.removeItem(at: directory) }
        let controller = try controller(directory)
        controller.appState.selectedTab = tab
        let presentation = makeSidebarPresentation(isWideCollapsed: isCollapsed)
        presentation.setLayout(layout)
        var help: [String: String] = [:]
        TranscriberCutTextLog.observer = { help[$0] = $1 }
        defer { TranscriberCutTextLog.observer = nil }
        let probe = RenderedViewProbe(AnyView(SidebarView(appState: controller.appState, controller: controller,
                                                          isCollapsed: isCollapsed)
                                      .environment(presentation)
                                      .environment(\.transcriberMeasuresCut, measure)),
                                      width: isCollapsed ? 68 : 196, height: height)
        defer { probe.close() }
        await probe.settle(12)
        try check(probe, help)
    }

    @Test("A whole heading has no tooltip and a cut one gives its name")
    func headingTooltip() async throws {
        let long = "Quarterly planning and reviews with everyone"
        let layout = SidebarLayout.start.addingGroup(named: "Capture", with: .dictations)
            .addingGroup(named: long, with: .people)
        try await drawn(layout, measure: true) { _, help in
            #expect(help["Capture"] == "")
            #expect(help[long] == long)
        }
    }

    @Test("Menu stands first, a folded group hides its rows and Chat and Terminal stand above Settings")
    func folded() async throws {
        let layout = SidebarLayout.start.addingGroup(named: "Writing", with: .dictionary).settingFold(1, true)
        try await drawn(layout) { probe, _ in
            #expect(probe.node(label: "Dictionary") == nil)
            #expect(probe.node(containing: "Writing, group, 1 row, folded") != nil)
            let menu = try #require(probe.node(label: SidebarWords.menu)).frame
            let insights = try #require(probe.node(containing: "Insights")).frame
            let chat = try #require(probe.node(label: "Chat")).frame
            let settings = try #require(probe.node(label: "Settings")).frame
            // The window counts from its foot.
            #expect(menu.midY > insights.midY && insights.midY > chat.midY && chat.midY > settings.midY)
        }
    }

    @Test("With every row in a group the Menu label hides")
    func emptyMenu() async throws {
        var layout = SidebarLayout.start.addingGroup(named: "All")
        for tab in SidebarLayout.rows { layout = layout.moving(tab, toEndOf: 1) }
        try await drawn(layout) { probe, _ in
            #expect(probe.node(label: SidebarWords.menu) == nil)
        }
    }

    @Test("At 600 high Chat, Terminal and Settings stay in the column while the list is cut")
    func shortColumn() async throws {
        let layout = SidebarLayout.start.addingGroup(named: "Work", with: .meetings)
            .addingGroup(named: "Writing", with: .dictionary).addingGroup(named: "Tools", with: .templates)
        try await drawn(layout, height: 480) { probe, _ in
            for label in ["Chat", "Terminal", "Settings"] {
                let frame = try #require(probe.node(label: label)).frame
                #expect(probe.window.frame.contains(CGPoint(x: frame.midX, y: frame.midY)), "\(label)")
                #expect(!probe.scrollViews.contains { scroll in
                    scroll.convert(scroll.bounds, to: nil).contains(CGPoint(x: frame.midX, y: frame.midY))
                }, "\(label) does not scroll")
            }
        }
    }

    @Test("The rail names each row with its group and shows the icons of a folded one")
    func rail() async throws {
        let layout = SidebarLayout.start.addingGroup(named: "Writing", with: .templates).settingFold(1, true)
        try await drawn(layout, isCollapsed: true) { probe, _ in
            #expect(probe.node(label: "Templates, in Writing") != nil)
            #expect(probe.node(label: "Chat") != nil && probe.node(label: "Terminal") != nil)
        }
    }
}
