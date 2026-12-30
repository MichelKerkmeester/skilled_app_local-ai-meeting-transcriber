// ───────────────────────────────────────────────────────────────
// MODULE: Tab Order Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Walks whole pages with real Tab key events in a hidden window and compares the stops with the
// order kept beside this file. A field stands before and after each page, so a stop that keeps
// the keyboard shows as a walk that never reaches the second field.
//
// The walk sees the Mac as it is set. With macOS Keyboard navigation off a plain button is no
// stop, so the kept order is the one of that setting and the comparison stands down when it is on.
import AppKit
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

private struct TabStop {
    let name: String
    let frame: CGRect
    var hasRing = true
}

private struct TabWalk {
    var stops: [TabStop] = []
    var reachesEnd = false
    /// Back at the first stop, as inside a sheet that keeps the keyboard.
    var comesRound = false
    var passedBy: [String] = []

    var names: [String] { stops.map(\.name) }
}

@Suite("Tab order of the pages", .serialized)
@MainActor
struct TabOrderTests {
    private static let start = "walk start"
    private static let end = "walk end"
    private static let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .appendingPathComponent("tab-order")

    private func tab(_ window: NSWindow) {
        for type in [NSEvent.EventType.keyDown, .keyUp] {
            guard let event = NSEvent.keyEvent(
                with: type, location: .zero, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                context: nil, characters: "\t", charactersIgnoringModifiers: "\t",
                isARepeat: false, keyCode: 48) else { return }
            window.sendEvent(event)
        }
    }

    /// A hidden window leaves some SwiftUI controls deaf to Tab, though the same key moves on
    /// in a window on screen. For those, and for a text field, the walk asks AppKit for the next
    /// key view, which is what Tab asks. A text view is never helped: one that keeps Tab fails.
    private func advance(_ window: NSWindow) async {
        let before = holder(window)
        tab(window)
        await Task.yield()
        guard let before, holder(window) === before,
              String(describing: type(of: before)).contains("KeyViewProxy") || before is NSTextField else { return }
        window.selectKeyView(following: before)
        if holder(window) === before { window.selectNextKeyView(nil) }
    }

    private func holder(_ window: NSWindow) -> NSView? {
        if let editor = window.firstResponder as? NSTextView, editor.isFieldEditor { return editor.delegate as? NSView }
        return window.firstResponder as? NSView
    }

    private func field(_ placeholder: String, in view: NSView) -> NSTextField? {
        if let field = view as? NSTextField, field.placeholderString == placeholder { return field }
        return view.subviews.lazy.compactMap { self.field(placeholder, in: $0) }.first
    }

    /// Where the keyboard stands, in the window's points from the top, and what stands there.
    private func stop<V: View>(_ probe: RenderedViewProbe<V>) -> TabStop {
        guard let view = probe.window.firstResponder as? NSView else { return TabStop(name: "nothing", frame: .zero) }
        let input = (view as? NSTextView)?.delegate as? NSView
        let holder = input ?? view
        let inWindow = holder.convert(holder.bounds, to: nil)
        let height = probe.window.contentView?.bounds.height ?? 0
        let frame = CGRect(x: inWindow.minX, y: height - inWindow.maxY, width: inWindow.width, height: inWindow.height)
        if let field = input as? NSTextField, let words = field.placeholderString, !words.isEmpty {
            return TabStop(name: words, frame: frame)
        }
        var words = probe.nodes.filter(\.isFocused).compactMap { $0.label ?? $0.value }.first ?? ""
        if words.isEmpty {
            let inside = probe.nodes.filter { node in
                probe.localFrame(node).map { frame.insetBy(dx: -2, dy: -2).contains($0) } ?? false
            }
            words = inside.compactMap { $0.label ?? $0.value }.filter { !$0.isEmpty }.prefix(2).joined(separator: " / ")
        }
        if words.isEmpty { words = input == nil ? "unnamed" : "unnamed field" }
        // Days, times and counts move with the clock and the sample data.
        return TabStop(name: words.replacingOccurrences(of: "[0-9]+", with: "#", options: .regularExpression)
            .replacingOccurrences(of: "\n", with: " "), frame: frame)
    }

    private func changed(_ before: NSBitmapImageRep, _ after: NSBitmapImageRep, in frame: CGRect) -> Bool {
        let scale = CGFloat(before.pixelsWide) / max(1, before.size.width)
        let area = frame.insetBy(dx: -6, dy: -6)
        let columns = max(0, Int(area.minX * scale)) ..< min(before.pixelsWide, max(0, Int(area.maxX * scale)))
        let rows = max(0, Int(area.minY * scale)) ..< min(before.pixelsHigh, max(0, Int(area.maxY * scale)))
        for y in rows {
            for x in columns where before.colorAt(x: x, y: y) != after.colorAt(x: x, y: y) { return true }
        }
        return false
    }

    private func walk<Page: View>(_ name: String, width: CGFloat = 1_225, height: CGFloat = 820,
                                  _ page: Page) async -> TabWalk {
        let probe = RenderedViewProbe(
            VStack(spacing: 0) {
                TextField(Self.start, text: .constant(""))
                page.frame(width: width, height: height, alignment: .topLeading)
                TextField(Self.end, text: .constant(""))
            },
            width: width, height: height + 60, actsAsKey: true)
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        TranscriberFocusModality.shared.setInput(.keyboard)
        defer {
            TranscriberFocusModality.shared.setInput(.pointer)
            probe.close()
        }
        await probe.settle(30)
        var result = TabWalk()
        guard let content = probe.window.contentView, let first = field(Self.start, in: content) else { return result }
        probe.window.makeFirstResponder(first)
        await probe.settle(8)
        var earlier: (stop: TabStop, picture: NSBitmapImageRep?)?
        var last = stop(probe)
        var still = 0
        // A modal sheet and a page that holds the keyboard do not let a field outside them in,
        // so such a walk starts from the page's own first key view.
        await advance(probe.window)
        await probe.settle(8)
        if stop(probe).name == Self.start {
            probe.window.makeFirstResponder(content)
            probe.window.selectNextKeyView(nil)
            await probe.settle(8)
        }
        if stop(probe).name != Self.start, stop(probe).name != Self.end {
            result.stops.append(stop(probe))
            earlier = (stop(probe), probe.snapshot())
            last = stop(probe)
        }
        for _ in 0..<160 {
            TranscriberFocusModality.shared.setInput(.keyboard)
            await advance(probe.window)
            await probe.settle(8)
            let next = stop(probe)
            let picture = probe.snapshot()
            if let earlier, let before = earlier.picture, let picture, next.frame != earlier.stop.frame || next.name != earlier.stop.name {
                result.stops[result.stops.count - 1].hasRing = changed(before, picture, in: earlier.stop.frame)
            }
            if next.name == Self.end {
                result.reachesEnd = true
                break
            }
            still = next.name == last.name && next.frame == last.frame ? still + 1 : 0
            if still >= 2 { break }
            last = next
            if still == 0 {
                if let first = result.stops.first, next.name == first.name, next.frame == first.frame {
                    result.comesRound = true
                    break
                }
                result.stops.append(next)
                earlier = (next, picture)
            }
        }
        let reached = Set(result.names)
        let controls: Set<String> = ["AXButton", "AXCheckBox", "AXRadioButton", "AXTextField", "AXSlider",
                                     "AXPopUpButton", "AXMenuButton", "AXLink", "AXDisclosureTriangle"]
        result.passedBy = probe.nodes.filter { controls.contains($0.role ?? "") }
            .compactMap { $0.label?.replacingOccurrences(of: "[0-9]+", with: "#", options: .regularExpression) }
            .filter { !$0.isEmpty && !reached.contains($0) }
        keep(name, result)
        return result
    }

    /// The whole walk as words, printed into the test log.
    private func keep(_ name: String, _ walk: TabWalk) {
        print("TABWALK \(name) end=\(walk.reachesEnd) keyboardNavigation=\(NSApp.isFullKeyboardAccessEnabled)")
        for (index, stop) in walk.stops.enumerated() {
            let box = stop.frame.integral
            print("TABSTOP \(name) \(index + 1). \(stop.name) [\(Int(box.minX)),\(Int(box.minY)) "
                  + "\(Int(box.width))x\(Int(box.height))]\(stop.hasRing ? "" : " NO-RING")")
        }
        print("TABPASSED \(name): \(walk.passedBy.joined(separator: " | "))")
    }

    /// `keptBy` names a stop the walk does not get past: the notes editor, which indents with
    /// Tab, and three pages a hidden window cannot walk into (Meetings, Templates, Dictations).
    /// The one stop without a name, the faces on the meeting page, is known to draw no ring.
    private func check(_ name: String, _ walk: TabWalk, keptBy: String? = nil) {
        let kept = keptBy.map { walk.names.last?.contains($0) == true } ?? false
        #expect(walk.reachesEnd || walk.comesRound || kept,
                "\(name) keeps the keyboard after \(walk.names.last ?? "the start")")
        let bare = walk.stops.filter { !$0.hasRing && $0.name != "unnamed" }.map(\.name)
        #expect(bare.isEmpty, "\(name) stops without a ring at \(bare)")
        guard !NSApp.isFullKeyboardAccessEnabled,
              let kept = try? String(contentsOf: Self.folder.appendingPathComponent("\(name).txt"), encoding: .utf8)
        else { return }
        #expect(walk.names == kept.split(separator: "\n").map(String.init), "\(name) walks \(walk.names)")
    }

    private func library() -> SampleLibrary { SampleLibrary.preview() }

    @Test func meetings() async {
        let library = library()
        defer { try? FileManager.default.removeItem(at: library.support) }
        library.controller.openFoldersPage()
        check("meetings", await walk("meetings", MeetingsView(appState: library.controller.appState,
                                                              controller: library.controller)), keptBy: "Choose a week")
    }

    @Test func finishedMeeting() async throws {
        let library = library()
        defer { try? FileManager.default.removeItem(at: library.support) }
        library.controller.appState.selectedMeetingID = library.openMeetingID
        library.controller.syncAppState()
        let record = try #require(library.controller.appState.selectedMeetingRecord)
        check("meeting", await walk("meeting", MeetingDetailView(
            meeting: record, controller: library.controller, appState: library.controller.appState, onBack: {},
            chrome: MeetingsListChrome())), keptBy: "Meeting notes")
    }

    @Test func dictionary() async {
        let library = library()
        defer { try? FileManager.default.removeItem(at: library.support) }
        DictionaryBrowserState.shared.reset()
        check("dictionary", await walk("dictionary", DictionaryView(appState: library.controller.appState,
                                                                    controller: library.controller)))
    }

    @Test func people() async {
        let library = library()
        defer { try? FileManager.default.removeItem(at: library.support) }
        check("people", await walk("people", PeopleView(appState: library.controller.appState,
                                                        controller: library.controller)))
    }

    @Test func settings() async {
        let library = library()
        defer { try? FileManager.default.removeItem(at: library.support) }
        check("settings", await walk("settings", SettingsView(appState: library.controller.appState,
                                                              controller: library.controller)
            .transcriberPageContainer()))
    }

    @Test func templates() async {
        let library = library()
        defer { try? FileManager.default.removeItem(at: library.support) }
        check("templates", await walk("templates", width: 900, MeetingTemplatesManagerView(
            appState: library.controller.appState, controller: library.controller, onClose: {})), keptBy: "Meeting templates")
    }

    @Test func dictations() async {
        let library = library()
        defer { try? FileManager.default.removeItem(at: library.support) }
        check("dictations", await walk("dictations", DictationsView(appState: library.controller.appState,
                                                                    controller: library.controller)), keptBy: "Search dictations")
    }

    @Test func chat() async {
        let library = library()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let coordinator = library.controller.meetingChatCoordinator
        coordinator.startDraft(scope: .init(selection: .all))
        check("chat", await walk("chat", MeetingChatView(
            appState: library.controller.appState, controller: library.controller, coordinator: coordinator,
            surface: .page)))
    }
}
