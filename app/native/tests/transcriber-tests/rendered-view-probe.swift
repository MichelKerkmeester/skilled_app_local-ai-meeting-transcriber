// ───────────────────────────────────────────────────────────────
// MODULE: Rendered View Probe
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Hosts a SwiftUI view in a hidden dark window so tests read the labels, values and controls its
// accessibility tree exposes and can press its buttons.
import AppKit
import Observation
import SwiftUI
import Testing
@testable import TranscriberApp

// MARK: - 1. ACCESSIBILITY NODE
/// One element of a rendered view's accessibility tree. SwiftUI's accessibility nodes answer
/// these selectors without declaring the protocol, so they are asked through selectors.
@MainActor
struct RenderedAccessibilityNode {
    let node: NSObject

    private func object(_ name: String) -> Any? {
        let selector = NSSelectorFromString(name)
        return node.responds(to: selector) ? node.perform(selector)?.takeUnretainedValue() : nil
    }

    var label: String? { object("accessibilityLabel") as? String }
    var identifier: String? { object("accessibilityIdentifier") as? String }
    var hint: String? { object("accessibilityHint") as? String }
    var value: String? { object("accessibilityValue") as? String }
    /// The tooltip, or the hint of a control that sets one.
    var help: String? { object("accessibilityHelp") as? String }
    var role: String? { object("accessibilityRole") as? String }
    var children: [Any] { object("accessibilityChildren") as? [Any] ?? [] }
    /// Whether the control holds the keyboard focus.
    var isFocused: Bool {
        let selector = NSSelectorFromString("isAccessibilityFocused")
        guard node.responds(to: selector) else { return false }
        return unsafeBitCast(node.method(for: selector), to: (@convention(c) (AnyObject, Selector) -> Bool).self)(node, selector)
    }

    /// Whether accessibility reports the control as enabled. A node without the selector counts
    /// as enabled, since a view that is not disabled stays usable.
    var isEnabledForAccessibility: Bool {
        let selector = NSSelectorFromString("isAccessibilityEnabled")
        guard node.responds(to: selector) else { return true }
        return unsafeBitCast(node.method(for: selector), to: (@convention(c) (AnyObject, Selector) -> Bool).self)(node, selector)
    }

    /// The names of the custom actions a control offers, such as Rename on a person row.
    var customActionNames: [String] {
        let actions = object("accessibilityCustomActions") as? [NSAccessibilityCustomAction] ?? []
        return actions.map(\.name)
    }

    /// Moves the keyboard focus to the control, as an assistive app does.
    func focus() {
        let selector = NSSelectorFromString("setAccessibilityFocused:")
        guard node.responds(to: selector) else { return }
        unsafeBitCast(node.method(for: selector), to: (@convention(c) (AnyObject, Selector, Bool) -> Void).self)(node, selector, true)
    }
    var text: [String] { [label, value].compactMap { $0 } }

    /// Whether the element carries the selected trait.
    var isSelected: Bool {
        let selector = NSSelectorFromString("isAccessibilitySelected")
        guard node.responds(to: selector) else { return false }
        let method = unsafeBitCast(node.method(for: selector), to: (@convention(c) (AnyObject, Selector) -> Bool).self)
        return method(node, selector)
    }

    /// The element's frame in screen coordinates.
    var frame: CGRect {
        let selector = NSSelectorFromString("accessibilityFrame")
        guard node.responds(to: selector) else { return .null }
        let method = unsafeBitCast(node.method(for: selector), to: (@convention(c) (AnyObject, Selector) -> CGRect).self)
        return method(node, selector)
    }

    /// Runs the control's own press action.
    func press() -> Bool {
        let selector = NSSelectorFromString("accessibilityPerformPress")
        guard node.responds(to: selector) else { return false }
        let method = unsafeBitCast(node.method(for: selector), to: (@convention(c) (AnyObject, Selector) -> Bool).self)
        return method(node, selector)
    }

    /// Runs a named action of the control, as VoiceOver offers it in its actions menu.
    func runAction(named name: String) -> Bool {
        let actions = object("accessibilityCustomActions") as? [NSAccessibilityCustomAction] ?? []
        guard let action = actions.first(where: { $0.name == name }) else { return false }
        if let handler = action.handler { return handler() }
        guard let target = action.target as? NSObject, let selector = action.selector else { return false }
        _ = target.perform(selector, with: action)
        return true
    }

    static func all(_ node: Any) -> [RenderedAccessibilityNode] {
        guard let node = node as? NSObject else { return [] }
        let element = RenderedAccessibilityNode(node: node)
        return [element] + element.children.flatMap { all($0) }
    }
}

@MainActor
func renderedText(_ view: NSView) -> [String] {
    NSApp.accessibilitySetValue(true, forAttribute: NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface"))
    return RenderedAccessibilityNode.all(view).flatMap(\.text)
}

/// Presses the rendered control whose spoken label matches, in a hidden window's content.
@MainActor
func pressRendered(_ label: String, in window: NSWindow) {
    guard let content = window.contentView else { return }
    NSApp.accessibilitySetValue(true, forAttribute: NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface"))
    _ = RenderedAccessibilityNode.all(content).first { $0.label == label }?.press()
}

// MARK: - 2. VIEW PROBE
/// A window that behaves as key without ever being ordered to the front, so SwiftUI gives it the
/// real keyboard focus while the Mac's own key window stays where it is.
private final class RenderedKeyWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var isKeyWindow: Bool { true }
    override var isVisible: Bool { true }
}

/// A view hosted at a fixed size in a hidden dark window. Call `close()` when done.
@MainActor
final class RenderedViewProbe<Content: View> {
    private let host: NSHostingView<Content>
    let window: NSWindow
    private let enhancedAttribute = NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface")
    private let previousEnhanced: Any?
    private var closed = false

    init(_ view: Content, width: CGFloat, height: CGFloat, actsAsKey: Bool = false) {
        _ = NSApplication.shared
        let attribute = NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface")
        previousEnhanced = NSApp.accessibilityAttributeValue(attribute)
        NSApp.accessibilitySetValue(true, forAttribute: attribute)
        host = NSHostingView(rootView: view)
        host.sizingOptions = []
        host.appearance = NSAppearance(named: .darkAqua)
        host.frame = NSRect(x: 0, y: 0, width: width, height: height)
        window = (actsAsKey ? RenderedKeyWindow.self : NSWindow.self)
            .init(contentRect: host.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = host
        host.layoutSubtreeIfNeeded()
    }

    var nodes: [RenderedAccessibilityNode] {
        NSApp.accessibilitySetValue(true, forAttribute: enhancedAttribute)
        return RenderedAccessibilityNode.all(host)
    }

    /// The accessibility nodes with whether each stands whole inside the window and every
    /// scroll area around it. A node scrolled out of its clip is laid out and exposed but not
    /// drawn where its frame says, so a picture sample there would read other content.
    func nodesWithVisibility(strictClip: Bool = false)
        -> [(node: RenderedAccessibilityNode, frame: CGRect?, visible: Bool)] {
        NSApp.accessibilitySetValue(true, forAttribute: enhancedAttribute)
        let size = window.contentView?.bounds.size ?? host.frame.size
        let bounds = CGRect(origin: .zero, size: size)
        func walk(_ any: Any, clip: CGRect)
            -> [(node: RenderedAccessibilityNode, frame: CGRect?, visible: Bool)] {
            guard let object = any as? NSObject else { return [] }
            let node = RenderedAccessibilityNode(node: object)
            let local = localFrame(node)
            var childClip = clip
            if node.role == "AXScrollArea", let local, local.width > 0.5, local.height > 0.5 {
                childClip = clip.intersection(local)
                if childClip.isNull { childClip = .zero }
            }
            let visible: Bool
            if let local {
                let room = childClip.insetBy(dx: -1, dy: -1)
                visible = local.width > 0.5 && local.height > 0.5
                    && room.minX <= local.minX && room.minY <= local.minY
                    && room.maxX >= local.maxX && room.maxY >= local.maxY
            } else {
                visible = true
            }
            var out: [(node: RenderedAccessibilityNode, frame: CGRect?, visible: Bool)] =
                [(node, local, visible)]
            for child in node.children {
                out.append(contentsOf: walk(child, clip: childClip))
            }
            return out
        }
        let entries = walk(host, clip: bounds)
        guard strictClip else { return entries }
        // A gallery canvas clips its scrolled examples; SwiftUI lays the clipped rows beside the
        // AXScrollArea rather than below it, so clip frames after a scroll area by its x span.
        let areas: [(index: Int, frame: CGRect)] = entries.enumerated().compactMap { item in
            guard item.element.node.role == "AXScrollArea", let frame = item.element.frame,
                  frame.width > 0.5, frame.height > 0.5 else { return nil }
            return (item.offset, frame)
        }
        return entries.enumerated().map { item in
            guard item.element.visible, let frame = item.element.frame,
                  frame.width > 0.5, frame.height > 0.5 else { return item.element }
            if let area = areas.last(where: { area in
                area.index < item.offset && frame.midX >= area.frame.minX
                    && frame.midX <= area.frame.maxX
            }) {
                let room = area.frame.insetBy(dx: -1, dy: -1)
                let inside = room.minX <= frame.minX && room.minY <= frame.minY
                    && room.maxX >= frame.maxX && room.maxY >= frame.maxY
                return (item.element.node, item.element.frame, inside)
            }
            return item.element
        }
    }
    var strings: [String] { nodes.flatMap(\.text) }

    func node(label: String) -> RenderedAccessibilityNode? {
        nodes.first { $0.label == label }
    }

    func node(containing text: String) -> RenderedAccessibilityNode? {
        nodes.first { ($0.label ?? $0.value ?? "").contains(text) }
    }

    var scrollViews: [NSScrollView] {
        func find(_ view: NSView) -> [NSScrollView] {
            if let scroll = view as? NSScrollView { return [scroll] + view.subviews.flatMap(find) }
            return view.subviews.flatMap(find)
        }
        return find(host)
    }

    /// Lets SwiftUI run its lifecycle updates and lay out the hosted view again.
    func settle(_ rounds: Int = 8, milliseconds: Int = 20) async {
        for _ in 0..<rounds {
            host.layoutSubtreeIfNeeded()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(milliseconds))
        }
    }

#if DEBUG
    /// The facts the render tree reported while the finder held its gate open.
    var facts: [InterfaceFactRecord] {
        InterfaceFactCenter.shared.facts
    }
#endif

    /// A snapshot of the hidden window's content, for a finding picture.
    func snapshot() -> NSBitmapImageRep? {
        guard let view = window.contentView else { return nil }
        view.layoutSubtreeIfNeeded()
        let bounds = view.bounds
        guard bounds.width > 0, bounds.height > 0,
              let rep = view.bitmapImageRepForCachingDisplay(in: bounds) else { return nil }
        view.cacheDisplay(in: bounds, to: rep)
        return rep
    }

    /// Whether the window hands the keyboard to a text input right now.
    var isTypingTarget: Bool {
        if let text = window.firstResponder as? NSTextView {
            return text.isEditable || text.isFieldEditor
        }
        return window.firstResponder is NSTextField || window.firstResponder is NSTextView
    }

    /// The window's first responder, named for a finding.
    var responderName: String {
        guard let responder = window.firstResponder else { return "none" }
        return String(describing: type(of: responder))
    }

    /// A node's frame in the hosted view's top-left coordinates, matching the fact records.
    func localFrame(_ node: RenderedAccessibilityNode) -> CGRect? {
        let screen = node.frame
        guard !screen.isNull, screen.width > 0, screen.height > 0 else { return nil }
        let local = window.convertFromScreen(screen)
        return CGRect(x: local.minX - host.frame.minX,
                      y: host.frame.maxY - local.maxY,
                      width: local.width, height: local.height)
    }

    func close() {
        guard !closed else { return }
        closed = true
        window.contentView = nil
        window.close()
        NSApp.accessibilitySetValue(previousEnhanced, forAttribute: enhancedAttribute)
    }
}

// MARK: - 3. ACTION PANEL SCROLL BEHAVIOR
@MainActor
@Observable
private final class ActionPanelScrollSelection {
    var selectedID: String?
}

private struct ActionPanelScrollProbe: View {
    let sections: [TranscriberActionSection]
    let model: ActionPanelScrollSelection

    var body: some View {
        TranscriberActionPanel(sections: sections, selectedID: model.selectedID, query: .constant(""), onRun: { _ in })
    }
}

/// Renders the shared action panel with enough rows to scroll, changes the selected row and
/// checks that the rendered scroll view moves the selected row whole into view and centers it.
@MainActor
func expectRenderedActionPanelCentersSelection() async throws {
    let rowCount = 20
    let selectedIndex = 10
    let sections = [TranscriberActionSection(id: "rows", actions: (0..<rowCount).map { index in
        TranscriberAction(id: "row-\(index)", title: "Row \(index)", symbol: "circle")
    })]
    let model = ActionPanelScrollSelection()
    let probe = RenderedViewProbe(ActionPanelScrollProbe(sections: sections, model: model), width: 300, height: 420)
    await probe.settle()
    defer { probe.close() }
    let scroll = try #require(probe.scrollViews.first)
    let before = scroll.contentView.bounds.origin.y
    model.selectedID = "row-\(selectedIndex)"
    await probe.settle(20, milliseconds: 25)
    let after = scroll.contentView.bounds.origin.y
    let padding = rem(TranscriberListMetrics.actionPanelPadding)
    let rowHeight = rem(TranscriberListMetrics.actionPanelRowHeight)
    let contentHeight = padding * 2 + CGFloat(rowCount) * rowHeight
    let viewportHeight = scroll.contentView.bounds.height
    #expect(contentHeight > viewportHeight)
    let rowTop = padding + CGFloat(selectedIndex) * rowHeight
    let rowCenter = rowTop + rowHeight / 2
    let maxOffset = max(0, contentHeight - viewportHeight)
    let expected = min(max(rowCenter - viewportHeight / 2, 0), maxOffset)
    #expect(abs((after - before) - expected) <= 1)
    let rowTopInView = rowTop - after
    #expect(rowTopInView >= -1 && rowTopInView + rowHeight <= viewportHeight + 1)
    #expect(abs(rowCenter - after - viewportHeight / 2) <= rowHeight / 2 + 1)
}
