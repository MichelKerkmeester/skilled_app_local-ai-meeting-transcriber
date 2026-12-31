// ───────────────────────────────────────────────────────────────
// MODULE: Hover Tip Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// When a tooltip ends, where it stands, what it takes from the app and what VoiceOver hears.
import AppKit
import HeadlessPresentationTestSupport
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
        let owner = TranscriberHoverTipOwner(delay: .zero, show: { _, _ in }, hide: {}, windowUnderPointer: { window })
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

    @Test("The tip stands centred under its control, slides at the edges and stands above at the foot")
    func placementByControl() {
        let screen = CGRect(x: 0, y: 0, width: 1000, height: 800)
        let size = CGSize(width: 200, height: 30)
        // Centred under a button when there is room at both sides.
        // The control's frame follows from where the pointer stands on the screen and inside it.
        #expect(TranscriberHoverTipLayout.control(pointer: CGPoint(x: 404, y: 420), inside: CGPoint(x: 4, y: 4),
                                                  size: CGSize(width: 100, height: 24))
            == CGRect(x: 400, y: 400, width: 100, height: 24))
        var origin = TranscriberHoverTipLayout.origin(control: CGRect(x: 400, y: 400, width: 100, height: 24),
                                                      pointer: CGPoint(x: 450, y: 412), size: size, screen: screen)
        #expect(origin == CGPoint(x: 350, y: 348))
        // At the left edge it slides just enough to stay inside.
        origin = TranscriberHoverTipLayout.origin(control: CGRect(x: 2, y: 400, width: 100, height: 24),
                                                  pointer: CGPoint(x: 52, y: 412), size: size, screen: screen)
        #expect(origin.x == 8)
        // At the right edge likewise.
        let rightEdge: CGFloat = 1000 - 8 - 200
        origin = TranscriberHoverTipLayout.origin(control: CGRect(x: 898, y: 400, width: 100, height: 24),
                                                  pointer: CGPoint(x: 948, y: 412), size: size, screen: screen)
        #expect(origin.x == rightEdge)
        // At the foot of the screen it stands above the control.
        origin = TranscriberHoverTipLayout.origin(control: CGRect(x: 400, y: 10, width: 100, height: 24),
                                                  pointer: CGPoint(x: 450, y: 22), size: size, screen: screen)
        #expect(origin == CGPoint(x: 350, y: 42))
        // A wide row keeps the pointer's place across, inside the control.
        let row = CGRect(x: 100, y: 400, width: 600, height: 24)
        origin = TranscriberHoverTipLayout.origin(control: row, pointer: CGPoint(x: 250, y: 412), size: size, screen: screen)
        #expect(origin.x == 150)
        origin = TranscriberHoverTipLayout.origin(control: row, pointer: CGPoint(x: 110, y: 412), size: size, screen: screen)
        #expect(origin.x == 100)
        origin = TranscriberHoverTipLayout.origin(control: row, pointer: CGPoint(x: 690, y: 412), size: size, screen: screen)
        #expect(origin.x == 500)
        // Under the menu bar at the top of the screen.
        let room = TranscriberHoverTipLayout.usable(frame: CGRect(x: 0, y: 0, width: 1000, height: 800),
                                                    visible: CGRect(x: 0, y: 0, width: 1000, height: 762), topInset: 38)
        origin = TranscriberHoverTipLayout.origin(control: CGRect(x: 400, y: 730, width: 100, height: 24),
                                                  pointer: CGPoint(x: 450, y: 742), size: size, screen: room)
        #expect(origin.y + size.height <= room.maxY - 8)
    }

    @Test("The owner hands the control's frame to the tip, and a neighbour moves it along")
    func ownerPassesTheFrame() async throws {
        var shown: [(String, CGRect?)] = []
        let owner = TranscriberHoverTipOwner(delay: .zero, show: { text, control in shown.append((text, control)) },
                                             hide: {}, windowUnderPointer: { nil })
        defer { owner.dismiss() }
        let a = ObjectIdentifier(NSObject()), b = ObjectIdentifier(NSObject())
        let frameA = CGRect(x: 100, y: 100, width: 60, height: 20)
        let frameB = CGRect(x: 300, y: 100, width: 60, height: 20)
        owner.enter(a, text: "Close", control: frameA)
        for _ in 0..<100 where shown.isEmpty { try await Task.sleep(for: .milliseconds(10)) }
        #expect(shown.count == 1)
        #expect(shown[0].0 == "Close" && shown[0].1 == frameA)
        // The same words over the neighbour still move the tip to that control, at once.
        owner.enter(b, text: "Close", control: frameB)
        for _ in 0..<100 where shown.count < 2 { try await Task.sleep(for: .milliseconds(10)) }
        #expect(shown.count == 2)
        #expect(shown[1].1 == frameB)
    }

    @Test("A real button's tip stands centred under the button, not under the pointer")
    func hostedButtonTipCentred() async throws {
        _ = NSApplication.shared
        let screen = try #require(NSScreen.main)
        let visible = screen.visibleFrame
        let window = NSWindow(contentRect: NSRect(x: visible.midX - 200, y: visible.midY - 150,
                                                  width: 400, height: 300),
                              styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.acceptsMouseMovedEvents = true
        window.appearance = NSAppearance(named: .darkAqua)
        defer { window.close() }
        final class Pointer { var point: CGPoint = .zero }
        let pointer = Pointer()
        // Words longer than the button make the tip the wider of the two, so it takes the
        // narrow-control branch and centres on the button whatever the pointer's place across.
        let words = "Closes the meeting without keeping the recording"
        var shownFrame: CGRect?
        let owner = TranscriberHoverTipOwner(delay: .zero, show: { text, control in
            shownFrame = control
            TranscriberHoverTipWindow.shared.show(text, control: control, pointer: pointer.point)
        }, hide: { TranscriberHoverTipWindow.shared.orderOut(nil) }, windowUnderPointer: { nil },
        pointer: { pointer.point })
        defer { owner.dismiss(); TranscriberHoverTipWindow.shared.orderOut(nil) }
        let host = NSHostingView(rootView: Button(action: {}) { Text("Close") }
            .frame(width: 100)
            .transcriberHoverTip(words)
            .environment(\.transcriberHoverTipOwner, owner))
        host.frame = NSRect(x: 0, y: 0, width: 400, height: 300)
        window.contentView = host
        TranscriberHeadlessPresentationOrderInTransparent(window)
        for _ in 0..<5 { host.layoutSubtreeIfNeeded(); await Task.yield() }
        // The real button, and the pointer resting at its left edge, where a hand enters.
        NSApp.accessibilitySetValue(true, forAttribute: NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface"))
        let button = try #require(RenderedAccessibilityNode.all(host).first { $0.role == "AXButton" && $0.label == "Close" })
        let frame = button.frame
        pointer.point = CGPoint(x: frame.minX + 4, y: frame.midY)
        let point = window.convertPoint(fromScreen: pointer.point)
        let time = ProcessInfo.processInfo.systemUptime
        for area in host.trackingAreas {
            if let event = NSEvent.enterExitEvent(with: .mouseEntered, location: point, modifierFlags: [], timestamp: time,
                windowNumber: window.windowNumber, context: nil, eventNumber: 0,
                trackingNumber: Int(bitPattern: ObjectIdentifier(area)), userData: nil) {
                host.mouseEntered(with: event)
            }
        }
        let move = try #require(NSEvent.mouseEvent(with: .mouseMoved, location: point, modifierFlags: [], timestamp: time,
            windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 0, pressure: 0))
        host.mouseMoved(with: move)
        window.sendEvent(move)
        for _ in 0..<100 where owner.shown == nil { try await Task.sleep(for: .milliseconds(10)) }
        #expect(owner.shown == words)
        // The frame is the real button's, and the real tip window centres under it.
        let control = try #require(shownFrame)
        #expect(abs(control.midX - frame.midX) < 2)
        let tip = TranscriberHoverTipWindow.shared
        #expect(tip.isVisible)
        // A whole point of slack: the window snaps its frame to whole pixels.
        #expect(abs(tip.frame.midX - control.midX) < 1)
        #expect(tip.frame.maxY <= control.minY)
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
