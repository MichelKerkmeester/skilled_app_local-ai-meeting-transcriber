// ───────────────────────────────────────────────────────────────
// MODULE: Hover Tip
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The tooltip of the app. The one of the system never showed in the main window, so every tip is
// shown from the hover, in a small window of its own that takes no click and no key. The `help`
// of a control stays for VoiceOver, and the drawn system tip is put off so two never show. A tip
// ends at a press, a key or a scroll, when its window stops being the key one or leaves the
// screen, and when the app or its control goes away.
import AppKit
import SwiftUI

// MARK: - 1. PLACE

enum TranscriberHoverTipLayout {
    static let delay = Duration.milliseconds(500)
    /// A tip that follows another one at once comes without the wait.
    static let followWindow: TimeInterval = 0.4
    static let maxWidth: CGFloat = 320
    /// The room below the pointer, so the hand never covers the words.
    static let drop: CGFloat = 22

    /// How often a shown tip looks whether its window still stands.
    static let windowCheck = Duration.milliseconds(200)

    /// The part of a screen a tip may stand on: under the menu bar and under the camera housing,
    /// which stays when the menu bar hides itself.
    static func usable(frame: CGRect, visible: CGRect, topInset: CGFloat) -> CGRect {
        let top = min(visible.maxY, frame.maxY - topInset)
        return CGRect(x: visible.minX, y: visible.minY, width: visible.width, height: top - visible.minY)
    }

    /// The corner of a tip that knows no control: under the pointer, over it at the foot of the
    /// screen, inside its sides and never over its top.
    static func origin(pointer: CGPoint, size: CGSize, screen: CGRect) -> CGPoint {
        let margin = TranscriberStep.space8
        let x = min(max(pointer.x, screen.minX + margin), max(screen.minX + margin, screen.maxX - margin - size.width))
        let below = pointer.y - drop - size.height
        let y = below >= screen.minY + margin ? below : pointer.y + margin
        return CGPoint(x: x, y: min(y, screen.maxY - margin - size.height))
    }

    /// The corner of a tip by its control: centred under a control narrower than the tip, under
    /// the pointer inside a control wider than the tip, slid just enough to stay inside the
    /// screen's sides, and over the control when the foot of the screen leaves no room below it.
    static func origin(control: CGRect, pointer: CGPoint, size: CGSize, screen: CGRect) -> CGPoint {
        let margin = TranscriberStep.space8
        let x: CGFloat
        if control.width >= size.width {
            // A wide row or a calendar block keeps the pointer's place across, inside the control.
            x = min(max(pointer.x - size.width / 2, control.minX), control.maxX - size.width)
        } else {
            x = control.midX - size.width / 2
        }
        let slid = min(max(x, screen.minX + margin), max(screen.minX + margin, screen.maxX - margin - size.width))
        let below = control.minY - drop - size.height
        let y = below >= screen.minY + margin ? below : control.maxY + margin
        return CGPoint(x: slid, y: min(y, screen.maxY - margin - size.height))
    }
}

// MARK: - 2. OWNER

/// Shows one tip at a time. The control entered last is the innermost one, and its words win.
@MainActor
final class TranscriberHoverTipOwner {
    static let shared = TranscriberHoverTipOwner()

    private let show: @MainActor (String, CGRect?) -> Void
    private let hide: @MainActor () -> Void
    private let delay: Duration
    private var tips: [(id: ObjectIdentifier, text: String, control: CGRect?, isPlaced: Bool)] = []
    private var waiting: Task<Void, Never>?
    private(set) var shown: String?
    private var shownControl: CGRect?
    private var hiddenAt = Date.distantPast
    private var monitor: Any?
    /// Finds the window of the control the pointer just came over.
    private let windowUnderPointer: @MainActor () -> NSWindow?
    private weak var host: NSWindow?
    private var observers: [NSObjectProtocol] = []
    private var watching: Task<Void, Never>?

    init(delay: Duration = TranscriberHoverTipLayout.delay,
         show: (@MainActor (String, CGRect?) -> Void)? = nil, hide: (@MainActor () -> Void)? = nil,
         windowUnderPointer: (@MainActor () -> NSWindow?)? = nil) {
        self.delay = delay
        self.show = show ?? { TranscriberHoverTipWindow.shared.show($0, control: $1) }
        self.hide = hide ?? { TranscriberHoverTipWindow.shared.orderOut(nil) }
        self.windowUnderPointer = windowUnderPointer ?? {
            NSApp?.window(withWindowNumber: NSWindow.windowNumber(at: NSEvent.mouseLocation,
                                                                 belowWindowWithWindowNumber: 0))
        }
    }

    /// A control whose frame is still to come enters with `isPlaced` false and waits for `place`.
    func enter(_ id: ObjectIdentifier, text: String, control: CGRect? = nil, isPlaced: Bool = true) {
        tips.removeAll { $0.id == id }
        tips.append((id, text, control, isPlaced))
        // A shown tip is over no control, so the window found is never the tip itself.
        if let window = windowUnderPointer(), window !== host {
            stopWatching()
            host = window
        }
        refresh()
    }

    /// Puts the drawn system tip off for this app alone. Called once at the start.
    static func putOffSystemTips(_ defaults: UserDefaults = .standard) {
        defaults.register(defaults: ["NSInitialToolTipDelay": 86_400_000])
    }

    /// The words of a cut name are known only after the pointer came in.
    func update(_ id: ObjectIdentifier, text: String) {
        guard let index = tips.firstIndex(where: { $0.id == id }), tips[index].text != text else { return }
        tips[index].text = text
        refresh()
    }

    /// The frame of a control that came in without one, or moved under the pointer.
    func place(_ id: ObjectIdentifier, control: CGRect) {
        guard let index = tips.firstIndex(where: { $0.id == id }), tips[index].control != control else { return }
        tips[index].control = control
        tips[index].isPlaced = true
        refresh()
    }

    func leave(_ id: ObjectIdentifier) {
        guard tips.contains(where: { $0.id == id }) else { return }
        tips.removeAll { $0.id == id }
        refresh()
    }

    /// A click, a key, a scroll or a lost window ends the tip until the pointer comes back.
    func dismiss() {
        tips.removeAll()
        refresh()
    }

    private func refresh() {
        let wanted = tips.last { !$0.text.isEmpty }
        // The same words over another control still move the tip to that control.
        guard wanted == nil || wanted!.text != shown || wanted!.control != shownControl else { return }
        waiting?.cancel()
        waiting = nil
        let follows = shown != nil || Date().timeIntervalSince(hiddenAt) < TranscriberHoverTipLayout.followWindow
        if shown != nil {
            shown = nil
            shownControl = nil
            hiddenAt = Date()
            hide()
        }
        guard let wanted else {
            stopWatching()
            return
        }
        startWatching()
        guard wanted.isPlaced else { return }
        let delay = follows ? Duration.zero : delay
        waiting = Task { [weak self] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled, let self else { return }
            self.shown = wanted.text
            self.shownControl = wanted.control
            self.show(wanted.text, wanted.control)
        }
    }

    private func startWatching() {
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown, .keyDown, .scrollWheel]) { [weak self] event in
            MainActor.assumeIsolated { self?.dismiss() }
            return event
        }
        observe(NSApplication.didResignActiveNotification, of: nil)
        guard let host else { return }
        observe(NSWindow.didResignKeyNotification, of: host)
        observe(NSWindow.willCloseNotification, of: host)
        // A panel that is only ordered out keeps its views, so no control says it left.
        guard host.isVisible else { return }
        watching = Task { [weak self, weak host] in
            while !Task.isCancelled {
                try? await Task.sleep(for: TranscriberHoverTipLayout.windowCheck)
                guard !Task.isCancelled else { return }
                if host?.isVisible != true { self?.dismiss() }
            }
        }
    }

    private func observe(_ name: Notification.Name, of window: NSWindow?) {
        observers.append(NotificationCenter.default.addObserver(forName: name, object: window,
                                                                queue: nil) { [weak self] _ in
            MainActor.assumeIsolated { self?.dismiss() }
        })
    }

    private func stopWatching() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        observers.forEach { NotificationCenter.default.removeObserver($0) }
        observers = []
        watching?.cancel()
        watching = nil
    }
}

// MARK: - 3. WINDOW

/// The words on the raised plate, wrapping at one width.
struct TranscriberHoverTip: View {
    let text: String

    var body: some View {
        TranscriberTextWrap(text, mode: .pretty)
            .font(TranscriberTheme.callout())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: rem(TranscriberHoverTipLayout.maxWidth), alignment: .leading)
            .fixedSize(horizontal: true, vertical: false)
            .padding(.horizontal, TranscriberTheme.spacing8)
            .padding(.vertical, TranscriberTheme.spacing6)
            .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerButton))
            .overlay {
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerButton)
                    .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
            }
            .preferredColorScheme(.dark)
            .accessibilityHidden(true)
    }
}

@MainActor
final class TranscriberHoverTipWindow: NSPanel {
    static let shared = TranscriberHoverTipWindow()

    private init() {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        ignoresMouseEvents = true
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        // Over the menus of the app, which stand at the pop-up level.
        level = NSWindow.Level(rawValue: NSWindow.Level.popUpMenu.rawValue + 1)
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        setAccessibilityElement(false)
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    func show(_ text: String, control: CGRect? = nil, pointer: CGPoint = NSEvent.mouseLocation) {
        // The screen of the control, else of the pointer: a tip belongs to its control.
        let screen = control.flatMap { frame in
            NSScreen.screens.first { NSMouseInRect(CGPoint(x: frame.midX, y: frame.midY), $0.frame, false) }
        } ?? NSScreen.screens.first { NSMouseInRect(pointer, $0.frame, false) } ?? NSScreen.main
        guard let screen else { return }
        let hosting = NSHostingView(rootView: TranscriberHoverTip(text: text))
        let size = hosting.fittingSize
        contentView = hosting
        let room = TranscriberHoverTipLayout.usable(frame: screen.frame, visible: screen.visibleFrame,
                                                    topInset: screen.safeAreaInsets.top)
        let origin = control.map {
            TranscriberHoverTipLayout.origin(control: $0, pointer: pointer, size: size, screen: room)
        } ?? TranscriberHoverTipLayout.origin(pointer: pointer, size: size, screen: room)
        setFrame(NSRect(origin: origin, size: size), display: true)
        orderFrontRegardless()
    }
}

// MARK: - 4. APPKIT CONTROL

/// Reports the hover of a control AppKit draws to the tip and pointer owners.
@MainActor
private final class TranscriberHoverTrack: NSResponder {
    var text = ""
    private weak var view: NSView?
    private var hidden: NSKeyValueObservation?

    func follow(_ view: NSView) {
        self.view = view
        view.addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
                                            owner: self))
        // A hidden control sends no exit, and its tip would stay.
        hidden = view.observe(\.isHidden) { [weak self] view, _ in
            MainActor.assumeIsolated { if view.isHidden { self?.leave() } }
        }
    }

    override func mouseEntered(with event: NSEvent) {
        // The tip places itself by the control's frame in screen coordinates, not under the pointer.
        let frame = view.flatMap { view in
            view.window.map { $0.convertToScreen(view.convert(view.bounds, to: nil)) }
        }
        TranscriberHoverTipOwner.shared.enter(ObjectIdentifier(self), text: text, control: frame)
        TranscriberPointerOwner.shared.enter(ObjectIdentifier(self), kind: .hand)
    }

    override func mouseExited(with event: NSEvent) { leave() }

    private func leave() {
        TranscriberHoverTipOwner.shared.leave(ObjectIdentifier(self))
        TranscriberPointerOwner.shared.leave(ObjectIdentifier(self))
    }
}

nonisolated(unsafe) private var transcriberHoverTrackKey: UInt8 = 0

extension NSView {
    /// The tooltip and the hand of a clickable AppKit control. `toolTip` keeps the words for
    /// VoiceOver, and a second call only changes them.
    func transcriberClickHelp(_ text: String) {
        toolTip = text
        if let track = objc_getAssociatedObject(self, &transcriberHoverTrackKey) as? TranscriberHoverTrack {
            track.text = text
            TranscriberHoverTipOwner.shared.update(ObjectIdentifier(track), text: text)
            return
        }
        let track = TranscriberHoverTrack()
        track.text = text
        track.follow(self)
        objc_setAssociatedObject(self, &transcriberHoverTrackKey, track, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}

// MARK: - 5. MODIFIER

/// The owner a hosted tip reports to; the shared one unless a test or a surface sets its own.
private struct TranscriberHoverTipOwnerKey: EnvironmentKey {
    static let defaultValue: TranscriberHoverTipOwner? = nil
}

extension EnvironmentValues {
    var transcriberHoverTipOwner: TranscriberHoverTipOwner? {
        get { self[TranscriberHoverTipOwnerKey.self] }
        set { self[TranscriberHoverTipOwnerKey.self] = newValue }
    }
}

/// Reports the frame of the view it stands behind in screen coordinates, so the tip places
/// itself by the control and not by the pointer. It never takes a click.
private struct TranscriberHoverFrameReader: NSViewRepresentable {
    let report: (CGRect) -> Void

    func makeNSView(context: Context) -> FrameView { FrameView(report: report) }

    func updateNSView(_ view: FrameView, context: Context) {
        view.report = report
        view.reportFrame()
    }

    final class FrameView: NSView {
        var report: (CGRect) -> Void
        private var last: CGRect?

        init(report: @escaping (CGRect) -> Void) {
            self.report = report
            super.init(frame: .zero)
        }

        required init?(coder: NSCoder) {
            report = { _ in }
            super.init(coder: coder)
        }

        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            reportFrame()
        }

        override func layout() {
            super.layout()
            reportFrame()
        }

        /// A layout pass that moves nothing reports nothing, so a standing control costs no work.
        func reportFrame() {
            guard let window else { return }
            let frame = window.convertToScreen(convert(bounds, to: nil))
            guard frame != last else { return }
            last = frame
            report(frame)
        }
    }
}

private struct TranscriberHoverTipModifier: ViewModifier {
    private final class Claim {}
    let text: String
    @State private var claim = Claim()
    @State private var isInside = false
    @Environment(\.transcriberHoverTipOwner) private var tipOwner

    func body(content: Content) -> some View {
        let id = ObjectIdentifier(claim)
        let owner = tipOwner ?? TranscriberHoverTipOwner.shared
        content
            // Only the control under the pointer is measured. A reader behind every control took
            // words from VoiceOver, and a continuous hover took the focus ring from every button.
            .background {
                if isInside { TranscriberHoverFrameReader { owner.place(id, control: $0) } }
            }
            .onHover { inside in
                isInside = inside
                if inside { owner.enter(id, text: text, isPlaced: false) } else { owner.leave(id) }
            }
            .onChange(of: text) { _, next in owner.update(id, text: next) }
            .onDisappear { owner.leave(id) }
    }
}

extension View {
    /// The words shown while the pointer rests here, without a word for VoiceOver. A control takes
    /// `transcriberHelp`, which tells both.
    func transcriberHoverTip(_ text: String) -> some View {
        modifier(TranscriberHoverTipModifier(text: text))
    }
}
