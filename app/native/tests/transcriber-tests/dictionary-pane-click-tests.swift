// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Pane Click Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// One click on a row of the word pane opens that row ready to use: a field takes typed letters
// and a choice opens its list. Every word here is invented.
import AppKit
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
@testable import TranscriberApp

/// The Dictionary page with the pane of one word open.
@MainActor
private struct PanePage {
    let library: SampleLibrary
    let probe: RenderedViewProbe<AnyView>

    static func open() async throws -> PanePage {
        let library = SampleLibrary.preview()
        DictionaryBrowserState.shared.reset()
        let view = DictionaryView(appState: library.controller.appState, controller: library.controller)
        let probe = RenderedViewProbe(AnyView(view), width: 1225, height: 900, actsAsKey: true)
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        let page = PanePage(library: library, probe: probe)
        await probe.settle(30)
        // The row's own press action opens its pane, so the tests below start from an open pane.
        let row = try #require(probe.nodes.first { $0.label?.hasPrefix("Brennix Labs") == true }, "\(probe.strings)")
        #expect(row.press(), "the word row takes no press")
        await probe.settle(30)
        return page
    }

    func close() {
        TranscriberMenuPanelHost.shared.close(notify: false)
        TranscriberCustomPanelHost.shared.close(notify: false)
        DictionaryBrowserState.shared.reset()
        probe.close()
        try? FileManager.default.removeItem(at: library.support)
    }

    func click(_ node: RenderedAccessibilityNode) async throws {
        let point = probe.window.convertPoint(fromScreen: NSPoint(x: node.frame.midX, y: node.frame.midY))
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            probe.window.sendEvent(try #require(NSEvent.mouseEvent(
                with: type, location: point, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
                context: nil, eventNumber: 0, clickCount: 1, pressure: 1)))
        }
        await probe.settle(30)
    }

    func row(_ label: String) throws -> RenderedAccessibilityNode {
        try #require(probe.nodes.first { $0.label?.hasPrefix("\(label), ") == true },
                     "no \(label) row in \(probe.strings)")
    }

    func type(_ text: String) async throws {
        for character in text {
            let editor = try #require(probe.window.firstResponder as? NSTextView, "nothing to type into")
            editor.insertText(String(character), replacementRange: editor.selectedRange())
            await probe.settle(1)
        }
        await probe.settle(8)
    }
}

@Suite("Dictionary pane clicks", .serialized)
struct DictionaryPaneClickTests {
    @Test("One click on Heard as and typed letters stand after its words")
    @MainActor
    func heardAsTypes() async throws {
        let page = try await PanePage.open()
        defer { page.close() }
        try await page.click(page.row(DictionaryPageCopy.WordDetail.heardAs))
        try await page.type("s")
        let spelling = DictionaryBrowserState.shared.draft?.forms.first?.spelling
        #expect(spelling == "brenix labss", "\(spelling ?? "no draft")")
    }

    @Test("One click on Category opens its menu")
    @MainActor
    func categoryOpens() async throws {
        let page = try await PanePage.open()
        defer { page.close() }
        try await page.click(page.row(DictionaryPageCopy.WordDetail.category))
        #expect(TranscriberMenuPanelHost.shared.isOpen)
    }

    @Test("One click on Tags opens the tag picker ready to type")
    @MainActor
    func tagsOpen() async throws {
        let page = try await PanePage.open()
        defer { page.close() }
        try await page.click(page.row(DictionaryPageCopy.WordDetail.tags))
        #expect(TranscriberCustomPanelHost.shared.isOpen)
    }
}
