// ───────────────────────────────────────────────────────────────
// MODULE: Hover Tip Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// When a tooltip ends, where it stands, what it takes from the app and what VoiceOver hears.
import AppKit
import SwiftUI
import Testing
@testable import TranscriberApp

/// A window that says it is on the screen without ever being ordered there.
private final class StandingWindow: NSWindow {
    var stands = true
    override var isVisible: Bool { stands }
}

@Suite("Hover tip", .serialized)
@MainActor
struct HoverTipTests {
    private final class Control {}

    private func window() -> StandingWindow {
        let window = StandingWindow(contentRect: .zero, styleMask: [.borderless], backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        return window
    }

    private func shownTip(in window: NSWindow, control: Control) async throws -> TranscriberHoverTipOwner {
        let owner = TranscriberHoverTipOwner(delay: .zero, show: { _ in }, hide: {}, windowUnderPointer: { window })
        owner.enter(ObjectIdentifier(control), text: "Close")
        for _ in 0..<200 where owner.shown == nil { try await Task.sleep(for: .milliseconds(10)) }
        #expect(owner.shown == "Close")
        return owner
    }

    @Test("A tip ends when its window stops being key or closes, and when the app is left",
          arguments: [NSWindow.didResignKeyNotification, NSWindow.willCloseNotification,
                      NSApplication.didResignActiveNotification])
    func lostWindow(name: Notification.Name) async throws {
        _ = NSApplication.shared
        let window = window(), control = Control()
        let owner = try await shownTip(in: window, control: control)
        NotificationCenter.default.post(name: name, object: name == NSApplication.didResignActiveNotification ? NSApp : window)
        #expect(owner.shown == nil)
    }

    @Test("A tip ends when its panel is ordered out, which tells no control")
    func orderedOutWindow() async throws {
        _ = NSApplication.shared
        let window = window(), control = Control()
        let owner = try await shownTip(in: window, control: control)
        window.stands = false
        for _ in 0..<200 where owner.shown != nil { try await Task.sleep(for: .milliseconds(10)) }
        #expect(owner.shown == nil)
    }

    @Test("A tip of the notch panel comes out under the menu bar, also when the bar hides itself")
    func notch() {
        let frame = CGRect(x: 0, y: 0, width: 1000, height: 800), size = CGSize(width: 200, height: 30)
        for visible in [CGRect(x: 0, y: 0, width: 1000, height: 762), frame] {
            let room = TranscriberHoverTipLayout.usable(frame: frame, visible: visible, topInset: 38)
            #expect(room.maxY == 762)
            let origin = TranscriberHoverTipLayout.origin(pointer: CGPoint(x: 500, y: 799), size: size, screen: room)
            #expect(origin.y + size.height <= room.maxY - 8)
        }
    }

    @Test("A tip takes no click and no key, and VoiceOver reads nothing of it")
    func takesNothing() {
        _ = NSApplication.shared
        let panel = TranscriberHoverTipWindow.shared
        #expect(panel.ignoresMouseEvents && !panel.canBecomeKey && !panel.canBecomeMain)
        #expect(panel.styleMask.contains(.nonactivatingPanel) && !panel.isAccessibilityElement())
        let probe = RenderedViewProbe(TranscriberHoverTip(text: "Close"), width: 200, height: 60)
        defer { probe.close() }
        #expect(!probe.strings.contains("Close"))
    }

    @Test("The shared icon button and the close cross give their words as help, once")
    func iconButtonWords() async {
        let view = VStack {
            Button {} label: { TranscriberIcon(.plus, size: 12) }
                .transcriberIconButton(help: "Add a person")
                .accessibilityLabel("Add")
            TranscriberCloseButton(action: {}, help: "Close the panel")
            Button {} label: { TranscriberIcon(.x, size: 12) }
                .buttonStyle(.transcriberPlain)
                .transcriberHelp("Help from outside")
        }
        let probe = RenderedViewProbe(view, width: 200, height: 120)
        await probe.settle()
        defer { probe.close() }
        let tree = probe.nodes.map { "\($0.role ?? "-") label=\($0.label ?? "-") help=\($0.help ?? "-")" }
        for words in ["Add a person", "Close the panel", "Help from outside"] {
            let buttons = probe.nodes.filter { $0.help == words && $0.role == "AXButton" }
            #expect(buttons.count == 1, "\(words): \(tree.joined(separator: " | "))")
        }
    }

    @Test("An AppKit control keeps its words and takes one tracking area")
    func appKitControl() {
        let button = NSButton(frame: NSRect(x: 0, y: 0, width: 28, height: 28))
        button.transcriberClickHelp("Dismiss")
        button.transcriberClickHelp("Cancel dictation")
        #expect(button.toolTip == "Cancel dictation")
        // AppKit adds areas of its own for a tooltip, so only the ones of the tip are counted.
        let tracks = button.trackingAreas.filter { area in
            area.owner.map { String(describing: type(of: $0)).contains("HoverTrack") } ?? false
        }
        #expect(tracks.count == 1)
    }
}
