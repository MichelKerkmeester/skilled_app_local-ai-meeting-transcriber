// ───────────────────────────────────────────────────────────────
// MODULE: Menu Panel Trigger Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: MIT
import AppKit
import Foundation
import Testing
@testable import TranscriberNativeApp

@Suite("Menu panel triggers")
struct MenuPanelTriggerTests {
    private func choices() -> [TranscriberAction] {
        [
            TranscriberAction(id: "custom", title: "Custom value", symbol: "gearshape", isEnabled: false),
            TranscriberAction(id: "alpha", title: "Alpha", symbol: "a"),
            TranscriberAction(id: "beta", title: "Beta", symbol: "b"),
            TranscriberAction(id: "beta-two", title: "Beta", symbol: "b"),
        ]
    }

    @Test("A pop-up reports its selection by index, never by a duplicate title")
    func popUpSelectsByIndex() {
        var picked: [Int] = []
        let actions = TranscriberMenuTriggerLogic.popUpActions(choices: choices(), selectedIndex: 1) { picked.append($0) }
        #expect(actions[1].mark == .on)
        #expect(actions[2].mark == .off)
        #expect(!actions[0].isEnabled)
        actions[2].perform()
        actions[3].perform()
        #expect(picked == [2, 3])
        #expect(TranscriberMenuTriggerLogic.selectedID(choices: choices(), selectedIndex: 3) == "beta-two")
        #expect(TranscriberMenuTriggerLogic.selectedID(choices: choices(), selectedIndex: 9) == nil)
    }

    @Test("A pop-up fits its widest choice and honours a fixed width")
    func popUpWidth() {
        let rows = [TranscriberAction(id: "a", title: "Short", symbol: "a")]
        #expect(TranscriberMenuTriggerLayout.popUpWidth(choices: rows, width: nil) == 80)
        let long = [TranscriberAction(id: "a", title: String(repeating: "x", count: 30), symbol: "a")]
        #expect(TranscriberMenuTriggerLayout.popUpWidth(choices: long, width: nil) > 200)
        #expect(TranscriberMenuTriggerLayout.popUpWidth(choices: long, width: 140) == 140)
    }

    @Test("The pull-down variant picks the List variant without a field and the field variant when it has one")
    func variantResolution() {
        #expect(TranscriberMenuPanelVariant.resolved(placeholder: "Search actions…", footer: nil, notice: false) == .list)
        #expect(TranscriberMenuPanelVariant.resolved(placeholder: "Search models…", footer: nil, notice: false) == .listWithField)
        #expect(TranscriberMenuPanelVariant.resolved(placeholder: "Search actions…", footer: "Keys", notice: false) == .listWithField)
        #expect(TranscriberMenuPanelVariant.resolved(placeholder: "Search actions…", footer: nil, notice: true) == .listWithField)
    }

    @Test("A pop-up with a divider opens two radio sections and offsets rows below the separator")
    func popUpDivider() {
        var picked: [Int] = []
        let sections = TranscriberMenuTriggerLogic.popUpSections(id: "apps", choices: choices(), selectedIndex: 1,
                                                            dividerBeforeIndex: 1) { picked.append($0) }
        #expect(sections.count == 2)
        #expect(sections[0].actions.count == 1)
        #expect(sections[1].actions.count == 3)
        let ids = sections.flatMap(\.actions).map(\.id)
        #expect(ids == choices().map(\.id))
        #expect(TranscriberMenuTriggerLogic.separatorHeight(forRowIndex: 0, dividerBeforeIndex: 1) == 0)
        #expect(TranscriberMenuTriggerLogic.separatorHeight(forRowIndex: 1, dividerBeforeIndex: 1) > 0)
        let noDivider = TranscriberMenuTriggerLogic.popUpSections(id: "apps", choices: choices(), selectedIndex: 1,
                                                             dividerBeforeIndex: nil) { picked.append($0) }
        #expect(noDivider.count == 1)
    }

    @Test("A pop-up anchor puts the chosen row over the trigger even with a mark column")
    func popUpAnchor() {
        let trigger = CGRect(x: 100, y: 400, width: 180, height: 28)
        let rows = TranscriberMenuTriggerLogic.popUpActions(choices: choices(), selectedIndex: 2) { _ in }
        let sections = [TranscriberActionSection(id: "choices", actions: rows, kind: .radio)]
        let anchor = TranscriberMenuTriggerLayout.popUpAnchor(trigger: trigger, chosenRowIndex: 2, sections: sections)
        guard case .popUp(let anchorRect, let offset, let titleInset) = anchor else {
            Issue.record("pop-up anchor expected")
            return
        }
        #expect(anchorRect == trigger)
        #expect(titleInset == TranscriberMenuPanelLayout.popUpTitleOffset(showsMarkColumn: true))
        let placed = TranscriberMenuPanelLayout.place(anchor: anchor, panelSize: CGSize(width: 220, height: 200),
                                                  visibleFrame: CGRect(x: 0, y: 0, width: 1440, height: 900))
        let rowCenter = placed.origin.y + 200 - offset
        #expect(abs(rowCenter - trigger.midY) < 0.01)
    }

    @Test("The trigger registry opens the matching trigger in its own window")
    @MainActor
    func triggerRegistryOpensMatchingTrigger() {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 300, height: 200),
                              styleMask: [.titled], backing: .buffered, defer: false)
        let other = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 300, height: 200),
                             styleMask: [.titled], backing: .buffered, defer: false)
        let id = UUID()
        var opened = 0
        TranscriberMenuTriggerRegistry.shared.register(id: id, itemID: "chat.skills.window", window: window) {
            opened += 1
        }
        defer { TranscriberMenuTriggerRegistry.shared.unregister(id: id) }
        #expect(TranscriberMenuTriggerRegistry.shared.open(matching: { $0.hasPrefix("chat.skills.") }, in: window))
        #expect(opened == 1)
        #expect(!TranscriberMenuTriggerRegistry.shared.open(matching: { $0.hasPrefix("chat.skills.") }, in: other))
        #expect(!TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == "folder-sort-chip" }, in: window))
        #expect(opened == 1)
    }
}
