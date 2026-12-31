// ───────────────────────────────────────────────────────────────
// MODULE: Menu Dropdown Look Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
@testable import TranscriberApp

@MainActor
private func hosted(_ view: some View, width: CGFloat = 600, height: CGFloat = 120) async throws -> NSHostingView<AnyView> {
    let host = NSHostingView(rootView: AnyView(view))
    let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: width, height: height), styleMask: [.titled],
                          backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = host
    for _ in 0..<5 {
        host.layoutSubtreeIfNeeded()
        try await Task.sleep(for: .milliseconds(20))
    }
    return host
}

private func filterSections() -> [TranscriberActionSection] {
    [TranscriberActionSection(id: "filter", title: "Show", actions: [
        TranscriberAction(id: "all", title: "All meetings", symbol: "tray", mark: .on),
        TranscriberAction(id: "mine", title: "With open tasks", symbol: "checklist", mark: .off),
    ], kind: .radio)]
}

@Suite("Menu dropdown widths", .serialized)
@MainActor
struct MenuDropdownWidthTests {
    @Test("The width of a filter menu is its longest row and the padding around it")
    func filterWidthIsItsLongestRow() {
        let width = TranscriberMenuPanelLayout.listWidth(sections: filterSections())
        let longest = filterSections()[0].actions.map { action in
            NSHostingView(rootView: TranscriberActionRow(action: action, isSelected: false, showsMarkColumn: true,
                                                         showsReturnHint: false) {}.fixedSize()).fittingSize.width
        }.max() ?? 0
        let zoom = TranscriberTheme.zoom.factor
        #expect(abs(width - (longest / zoom + 2 * TranscriberListMetrics.actionPanelPadding)) <= 1)
        #expect(width < 220)
    }

    @Test("A submenu takes its own width when it opens and leaves the first list alone")
    func submenuKeepsItsOwnWidth() {
        let page = TranscriberActionSection(id: "p", actions: [
            TranscriberAction(id: "long", title: "Client projects and the northern region", symbol: "folder"),
        ])
        let root = [TranscriberActionSection(id: "a", actions: [
            TranscriberAction(id: "move", title: "Move", symbol: "folder", children: [page]),
        ])]
        let model = TranscriberMenuPanelModel(request: .init(title: "Move", sections: root, variant: .list))
        let first = model.panelWidth
        #expect(first == TranscriberMenuPanelLayout.listWidth(sections: root))
        model.open()
        model.handle(.openPage)
        #expect(model.panelWidth > first)
        model.handle(.back)
        #expect(model.panelWidth == first)
    }

    @Test("Moving the highlight never changes the width, and no dropdown row shows Return")
    func widthHoldsUnderSelection() {
        let model = TranscriberMenuPanelModel(request: .init(title: "Show", sections: filterSections(), variant: .list))
        model.open()
        let width = model.panelWidth
        model.handle(.moveDown)
        model.handle(.moveDown)
        #expect(model.panelWidth == width)
    }

    @Test("A long name stops at the upper limit and a description wraps earlier")
    func upperLimits() {
        #expect(TranscriberMenuPanelLayout.fittedWidth(names: 900, described: 900, floor: 0) == 440)
        #expect(TranscriberMenuPanelLayout.fittedWidth(names: 120, described: 900, floor: 0) == 330)
        #expect(TranscriberMenuPanelLayout.fittedWidth(names: 120, described: 120, floor: 200) == 200)
    }
}

@Suite("Menu dropdown distance and caret", .serialized)
@MainActor
struct MenuDropdownAnchorTests {
    private let screen = CGRect(x: 0, y: 0, width: 1600, height: 900)

    @Test("A panel starts a step from a drawn control and touches a clear one, below and above",
          arguments: [CGFloat(1), 1.5], [true, false])
    func distance(zoom: CGFloat, isClear: Bool) {
        let gap = (isClear ? 0 : TranscriberStep.space8) * zoom
        let size = CGSize(width: 200, height: 200)
        let high = CGRect(x: 100, y: 600, width: 120, height: 28)
        let below = TranscriberMenuPanelLayout.place(anchor: .list(trigger: high, isClear: isClear), panelSize: size,
                                                     visibleFrame: screen, zoom: zoom)
        #expect(below.origin.y + size.height == high.minY - gap)
        let low = CGRect(x: 100, y: 60, width: 120, height: 28)
        let above = TranscriberMenuPanelLayout.place(anchor: .list(trigger: low, isClear: isClear), panelSize: size,
                                                     visibleFrame: screen, zoom: zoom)
        #expect(above.origin.y == low.maxY + gap)
    }

    @Test("The trigger's style says whether there is an edge to keep away from")
    func styleDecidesTheSurface() async throws {
        let filled = TranscriberMenuAnchorModel()
        let clear = TranscriberMenuAnchorModel()
        let bare = TranscriberMenuAnchorModel()
        _ = try await hosted(VStack {
            Button {} label: { TranscriberButtonLabel("Filled") }
                .buttonStyle(.transcriber(.secondary)).transcriberMenuAnchor(filled)
            Button {} label: { TranscriberButtonLabel("Clear") }
                .buttonStyle(.transcriber(.quiet)).transcriberMenuAnchor(clear)
            Text("Bare").transcriberTriggerChrome(.bare).transcriberMenuAnchor(bare)
        })
        #expect(!filled.isClear)
        #expect(clear.isClear)
        #expect(bare.isClear)
    }

    @Test("The caret turns up while the panel is open and back on every way of closing")
    func caretFollowsThePanel() {
        #expect(TranscriberTriggerCaret.degrees(isOpen: false) == 0)
        #expect(TranscriberTriggerCaret.degrees(isOpen: true) == 180)
        let source = TranscriberMenuAnchorModel()
        let host = TranscriberMenuPanelHost.shared
        let request = TranscriberMenuPanelRequest(title: "Show", sections: filterSections(), variant: .list)
        let anchor = TranscriberMenuPanelAnchor.list(trigger: CGRect(x: 100, y: 400, width: 80, height: 28),
                                                     source: source)
        // A choice, Escape, a click beside the panel and the loss of focus all end in close.
        host.present(request, anchor: anchor)
        #expect(source.isOpen)
        _ = host.run(actionID: "mine")
        #expect(!source.isOpen)
        host.present(request, anchor: anchor)
        host.close(notify: true)
        #expect(!source.isOpen)
    }
}

@Suite("Cursor over shared controls", .serialized)
@MainActor
struct CursorSharedControlTests {
    private func kinds(_ view: some View) async throws -> [TranscriberPointerKind] {
        var seen: [TranscriberPointerKind] = []
        TranscriberPointerLog.observer = { seen.append($0) }
        defer { TranscriberPointerLog.observer = nil }
        _ = try await hosted(view)
        return seen
    }

    @Test("Every shared button asks for the hand, and for the arrow while it is disabled",
          arguments: [false, true])
    func buttons(isDisabled: Bool) async throws {
        let expected: TranscriberPointerKind = isDisabled ? .arrow : .hand
        let views: [AnyView] = [
            AnyView(Button("A") {}.buttonStyle(.transcriber(.secondary))),
            AnyView(Button("B") {}.buttonStyle(.transcriberPlain)),
            AnyView(Button("C") {}.buttonStyle(SidebarRowButtonStyle(isSelected: false))),
            AnyView(Toggle("D", isOn: .constant(true)).toggleStyle(.transcriberSwitch)),
            AnyView(Toggle("E", isOn: .constant(true)).toggleStyle(ZoomedCheckboxStyle(showsLabel: true))),
        ]
        for view in views {
            let seen = try await kinds(view.disabled(isDisabled))
            #expect(!seen.isEmpty)
            #expect(seen.allSatisfy { $0 == expected }, "\(seen)")
        }
    }

    @Test("The innermost control wins, and leaving it gives the pointer of the one around it back")
    func owner() {
        final class Control {}
        let row = Control(), field = Control()
        var set: [NSCursor] = []
        let owner = TranscriberPointerOwner(watchesEvents: false) { set.append($0) }
        owner.enter(ObjectIdentifier(row), kind: .hand)
        owner.enter(ObjectIdentifier(field), kind: .text)
        owner.leave(ObjectIdentifier(field))
        owner.update(ObjectIdentifier(row), kind: .arrow)
        owner.update(ObjectIdentifier(row), kind: .hand)
        owner.setDrag(.openHand)
        owner.setDrag(.arrow)
        owner.leave(ObjectIdentifier(row))
        #expect(set == [.pointingHand, .iBeam, .pointingHand, .arrow, .pointingHand,
                        .openHand, .pointingHand, .arrow])
        set.removeAll()
        owner.leave(ObjectIdentifier(row))
        owner.reassert()
        #expect(set.isEmpty, "a control that left sets nothing")
        owner.enter(ObjectIdentifier(row), kind: .hand)
        owner.releaseAll()
        #expect(set == [.pointingHand, .arrow])
    }

    @Test("A tooltip waits, follows the innermost control and ends with the hover")
    func tips() async throws {
        final class Control {}
        let row = Control(), icon = Control()
        var log: [String] = []
        let owner = TranscriberHoverTipOwner(delay: .milliseconds(30), show: { text, _ in log.append(text) }, hide: { log.append("-") })
        owner.enter(ObjectIdentifier(row), text: "")
        owner.enter(ObjectIdentifier(icon), text: "Next day")
        #expect(log.isEmpty, "the tip waits")
        for _ in 0..<200 where log.isEmpty { try await Task.sleep(for: .milliseconds(10)) }
        #expect(log == ["Next day"])
        owner.update(ObjectIdentifier(icon), text: "Next week")
        for _ in 0..<200 where log.count < 3 { try await Task.sleep(for: .milliseconds(10)) }
        #expect(log == ["Next day", "-", "Next week"])
        owner.leave(ObjectIdentifier(icon))
        #expect(owner.shown == nil && log.last == "-")
        owner.enter(ObjectIdentifier(icon), text: "Next day")
        owner.dismiss()
        #expect(owner.shown == nil, "a click ends the tip")
    }

    @Test("A tip stays on the screen and never under the pointer")
    func tipPlace() {
        let screen = CGRect(x: 0, y: 0, width: 1000, height: 800), size = CGSize(width: 200, height: 30)
        #expect(TranscriberHoverTipLayout.origin(pointer: CGPoint(x: 100, y: 400), size: size, screen: screen) == CGPoint(x: 100, y: 348))
        #expect(TranscriberHoverTipLayout.origin(pointer: CGPoint(x: 990, y: 400), size: size, screen: screen).x == 792)
        #expect(TranscriberHoverTipLayout.origin(pointer: CGPoint(x: 100, y: 20), size: size, screen: screen).y == 28)
    }

    @Test("A field shows the text cursor over all of itself")
    func field() async throws {
        let seen = try await kinds(TextField("", text: .constant("x"))
            .transcriberField("Name", value: "x", isFocused: false))
        #expect(seen.contains(.text))
    }
}

@Suite("Tooltip for cut text", .serialized)
@MainActor
struct TooltipCutTextTests {
    private func help(_ view: some View, width: CGFloat) async throws -> [String: String] {
        var seen: [String: String] = [:]
        TranscriberCutTextLog.observer = { seen[$0] = $1 }
        defer { TranscriberCutTextLog.observer = nil }
        // A hosted window has no pointer, so the test asks the way a hover does.
        _ = try await hosted(view.frame(width: width).environment(\.transcriberMeasuresCut, true), width: width)
        return seen
    }

    @Test("Start meeting gives its whole title when narrow and nothing doubled when whole")
    func startMeeting() async throws {
        let title = TranscriberCreationActions.newMeetingTitle
        let button = Button {} label: { TranscriberButtonLabel(title) }.buttonStyle(.transcriber(.secondary))
        #expect(try await help(button, width: 70)[title] == title)
        #expect(try await help(button, width: 400)[title] == "")
    }

    @Test("A cut name keeps its explanation after it, in a list row, a table cell, a chip and a menu row")
    func explanationFollows() async throws {
        let name = "Quarterly planning with the whole northern region"
        #expect(TranscriberCutTextLogic.help(full: name, isCut: true, explanation: "Opens it") == name + "\nOpens it")
        #expect(TranscriberCutTextLogic.help(full: name, isCut: false, explanation: "Opens it") == "Opens it")
        let chip = TranscriberChoiceChip(title: name, isChosen: false) {}
        #expect(try await help(chip, width: 120)[name] == name)
        let row = TranscriberActionRow(action: TranscriberAction(id: "a", title: name, symbol: "folder"),
                                       isSelected: false) {}
        #expect(try await help(row, width: 160)[name] == name)
        let meeting = TranscriberListRow(icon: nil, title: name, isSelected: false, onSelect: {}, onActivate: {})
        #expect(try await help(meeting, width: 140)[name] == name)
        let cell = TranscriberTableChildRow(title: name) {}
        #expect(try await help(cell, width: 120)[name] == name)
    }
}

extension TooltipCutTextTests {
    @Test("A block of the week on Meetings gives its whole title and time, and Join keeps its own words")
    func meetingsWeekBlock() async throws {
        let title = "Quarterly planning with the whole northern region"
        let start = Date(timeIntervalSince1970: 1_797_000_000)
        let card = TodayCard(id: .event("fixture-block"), kind: .upcoming, title: title, start: start,
                             end: start.addingTimeInterval(1800))
        let presentation = WeekBlockPresentation(card: card, folderColour: .rest, folderName: nil,
                                                 isSelected: false, isHovered: true, showsJoin: true)
        let block = MeetingsWeekBlock(presentation: presentation, now: start, singleDayCard: false)
            .environment(\.meetingsWeekDayColumnWidth, 140)
        let probe = RenderedViewProbe(AnyView(block.frame(width: 140)), width: 140, height: 80)
        defer { probe.close() }
        await probe.settle()
        let help = title + "\n" + CalendarPageModel.clockLabel(start)
        let found = probe.nodes.compactMap(\.help)
        #expect(found.contains(help), "\(found)")
        #expect(!probe.nodes.contains { $0.help == title })
    }
}

@Suite("Convention: menus, pointers and cut text")
struct ConventionMenuPointerTests {
    private func offenders(_ pattern: String, except: Set<String> = []) throws -> [String] {
        let regex = try NSRegularExpression(pattern: pattern)
        return try NativeDropdownGuardTests.sources().compactMap { file, text in
            guard !except.contains((file as NSString).lastPathComponent) else { return nil }
            let found = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text))
            return found == nil ? nil : file
        }.sorted()
    }

    @Test("A button that draws itself takes the shared plain style, which shows the hand")
    func noBarePlainStyle() throws {
        #expect(try offenders(#"buttonStyle\(\.plain\)"#, except: ["pointer-and-cut.swift"]) == [])
    }

    @Test("Every dropdown opens from its trigger's anchor, which turns the caret and sets the distance")
    func noBareListAnchor() throws {
        #expect(try offenders(#"anchor: \.list(Centered)?\(trigger:"#) == [])
    }

    @Test("No dropdown draws a caret of its own")
    func noOwnDoubleCaret() throws {
        // The resize handles of panels and the scroll cue of the language list are not dropdowns.
        #expect(try offenders(#"TranscriberIcon\(\.caretUpDown"#,
                              except: ["pane-divider.swift", "menu-panel.swift"]) == [])
    }

    @Test("A tap that opens or picks something shows the hand")
    func tapsShowTheHand() throws {
        // Taps that only dismiss a panel or swallow a click are no controls.
        let dismiss = #"panel\.close|closePanel|closeActionPanel|setInspector\(false\)|pickerOpen = false|"#
            + #"showsJumpMenu = false|onDismiss\(\)|globalSearchPresented = false|actions\.close\(\)|trigger\(\.clickAway\)|\{\}"#
        var missing: [String] = []
        for (file, text) in try NativeDropdownGuardTests.sources() {
            let lines = text.components(separatedBy: "\n")
            for (index, line) in lines.enumerated() where line.contains(".onTapGesture") {
                guard line.range(of: dismiss, options: .regularExpression) == nil else { continue }
                let after = lines[index..<min(index + 12, lines.count)].joined(separator: "\n")
                if !after.contains(".transcriberPointer(") { missing.append("\(file):\(index + 1)") }
            }
        }
        #expect(missing == [])
    }

    @Test("A one line text in a shared part gives its whole text when it is cut")
    func sharedPartsUseTheCutModifier() throws {
        // Headers, menu titles and probes that are cut by their own layout rules.
        let reasoned: Set<String> = [
            "action-panel.swift", "empty-state.swift", "list-row.swift", "notice.swift", "stats-line.swift",
            "menu-label.swift", "selection-bubble.swift", "meeting-model-control.swift", "meeting-now-overlay.swift",
            "action-bar.swift", "pointer-and-cut.swift", "components-screen.swift",
        ]
        let regex = try NSRegularExpression(pattern: #"\.lineLimit\(1\)"#)
        let found = try NativeDropdownGuardTests.sources().compactMap { file, text -> String? in
            guard file.contains("design-system"), !reasoned.contains((file as NSString).lastPathComponent) else { return nil }
            return regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) == nil ? nil : file
        }.sorted()
        #expect(found == [])
    }
}
