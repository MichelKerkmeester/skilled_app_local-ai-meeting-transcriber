// ───────────────────────────────────────────────────────────────
// MODULE: Hover Tip
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The tooltip of the app. The one of the system never showed in the main window, so every tip is
// shown from the hover, in a small window of its own that takes no click and no key. The `help`
// of a control stays for VoiceOver, and the drawn system tip is put off so two never show.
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

    /// The corner of a tip: under the pointer, over it at the foot of the screen, inside its sides.
    static func origin(pointer: CGPoint, size: CGSize, screen: CGRect) -> CGPoint {
        let margin = TranscriberStep.space8
        let x = min(max(pointer.x, screen.minX + margin), max(screen.minX + margin, screen.maxX - margin - size.width))
        let below = pointer.y - drop - size.height
        return CGPoint(x: x, y: below >= screen.minY + margin ? below : pointer.y + margin)
    }
}

// MARK: - 2. OWNER

/// Shows one tip at a time. The control entered last is the innermost one, and its words win.
@MainActor
final class TranscriberHoverTipOwner {
    static let shared = TranscriberHoverTipOwner()

    private let show: @MainActor (String) -> Void
    private let hide: @MainActor () -> Void
    private let delay: Duration
    private var tips: [(id: ObjectIdentifier, text: String)] = []
    private var waiting: Task<Void, Never>?
    private(set) var shown: String?
    private var hiddenAt = Date.distantPast
    private var monitor: Any?

    init(delay: Duration = TranscriberHoverTipLayout.delay,
         show: (@MainActor (String) -> Void)? = nil, hide: (@MainActor () -> Void)? = nil) {
        self.delay = delay
        self.show = show ?? { TranscriberHoverTipWindow.shared.show($0) }
        self.hide = hide ?? { TranscriberHoverTipWindow.shared.orderOut(nil) }
    }

    func enter(_ id: ObjectIdentifier, text: String) {
        tips.removeAll { $0.id == id }
        tips.append((id, text))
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

    func leave(_ id: ObjectIdentifier) {
        guard tips.contains(where: { $0.id == id }) else { return }
        tips.removeAll { $0.id == id }
        refresh()
    }

    /// A click, a key or a scroll ends the tip until the pointer comes back.
    func dismiss() {
        tips.removeAll()
        refresh()
    }

    private func refresh() {
        let wanted = tips.last { !$0.text.isEmpty }?.text
        guard wanted != shown || wanted == nil else { return }
        waiting?.cancel()
        waiting = nil
        let follows = shown != nil || Date().timeIntervalSince(hiddenAt) < TranscriberHoverTipLayout.followWindow
        if shown != nil {
            shown = nil
            hiddenAt = Date()
            hide()
        }
        guard let wanted else {
            stopWatching()
            return
        }
        startWatching()
        let delay = follows ? Duration.zero : delay
        waiting = Task { [weak self] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled, let self else { return }
            self.shown = wanted
            self.show(wanted)
        }
    }

    private func startWatching() {
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown, .keyDown, .scrollWheel]) { [weak self] event in
            MainActor.assumeIsolated { self?.dismiss() }
            return event
        }
    }

    private func stopWatching() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
    }
}

// MARK: - 3. WINDOW

/// The words on the raised plate, wrapping at one width.
struct TranscriberHoverTip: View {
    let text: String

    var body: some View {
        Text(text)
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
private final class TranscriberHoverTipWindow: NSPanel {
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

    func show(_ text: String) {
        let pointer = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(pointer) }) ?? NSScreen.main else { return }
        let hosting = NSHostingView(rootView: TranscriberHoverTip(text: text))
        let size = hosting.fittingSize
        contentView = hosting
        setFrame(NSRect(origin: TranscriberHoverTipLayout.origin(pointer: pointer, size: size, screen: screen.visibleFrame),
                        size: size), display: true)
        orderFrontRegardless()
    }
}

// MARK: - 4. MODIFIER

private struct TranscriberHoverTipModifier: ViewModifier {
    private final class Claim {}
    let text: String
    @State private var claim = Claim()

    func body(content: Content) -> some View {
        let id = ObjectIdentifier(claim)
        content
            .onHover { inside in
                let owner = TranscriberHoverTipOwner.shared
                if inside { owner.enter(id, text: text) } else { owner.leave(id) }
            }
            .onChange(of: text) { _, next in TranscriberHoverTipOwner.shared.update(id, text: next) }
            .onDisappear { TranscriberHoverTipOwner.shared.leave(id) }
    }
}

extension View {
    /// The words shown while the pointer rests here, without a word for VoiceOver. A control takes
    /// `transcriberHelp`, which tells both.
    func transcriberHoverTip(_ text: String) -> some View {
        modifier(TranscriberHoverTipModifier(text: text))
    }
}
