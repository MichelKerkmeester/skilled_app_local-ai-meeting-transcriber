// ───────────────────────────────────────────────────────────────
// MODULE: Veil Displays
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Combine
import SwiftUI

// MARK: - 1. DISPLAY VALUE
/// One display the veil covers, as a value so tests and layouts give the set invented frames
/// without a real monitor. Mirrored displays share a frame and count once.
struct VeilDisplay: Equatable {
    let id: Int
    let frame: CGRect
    let scale: CGFloat

    init(id: Int, frame: CGRect, scale: CGFloat = 1) {
        self.id = id
        self.frame = frame
        self.scale = scale
    }

    /// The displays macOS lists, with mirrored screens counted once and in the listed order.
    static func system(from screens: [NSScreen] = NSScreen.screens) -> [VeilDisplay] {
        var result: [VeilDisplay] = []
        for screen in screens {
            let number = (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value
            if let number {
                if CGDisplayMirrorsDisplay(number) != kCGNullDirectDisplay { continue }
                if result.contains(where: { $0.id == Int(number) }) { continue }
            }
            if result.contains(where: { $0.frame == screen.frame }) { continue }
            let id = number.map { Int($0) } ?? -(result.count + 1)
            result.append(VeilDisplay(id: id, frame: screen.frame, scale: screen.backingScaleFactor))
        }
        return result
    }

    /// Removes a display whose identifier or frame repeats an earlier one, so a mirrored pair
    /// draws one panel.
    static func deduplicated(_ displays: [VeilDisplay]) -> [VeilDisplay] {
        var result: [VeilDisplay] = []
        for display in displays {
            guard !result.contains(where: { $0.id == display.id || $0.frame == display.frame }) else { continue }
            result.append(display)
        }
        return result
    }
}

// MARK: - 2. PANEL STATE
/// What one panel of the veil set reads to know whether it holds the keyboard. The key panel
/// animates the artwork and speaks for the set while the others hold the same card still.
final class VeilPanelState: ObservableObject {
    @Published var isKey: Bool

    init(isKey: Bool = false) {
        self.isKey = isKey
    }

    /// The single-panel route outside a set, where there is no owner to change the state.
    static let active = VeilPanelState(isKey: true)
}

// MARK: - 3. SHARED CLOCK
/// One countdown clock for every card in the set. One timer wakes once a second and publishes
/// the moment to all panels, instead of one timeline for each card.
@MainActor
final class VeilClock: ObservableObject {
    @Published private(set) var now = Date()
    private var timer: Timer?

    var isRunning: Bool { timer != nil }

    func start() {
        guard timer == nil else { return }
        now = Date()
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in self?.tick() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    func tick(at date: Date = Date()) {
        now = date
    }

    deinit {
        timer?.invalidate()
    }
}

private struct VeilClockKey: EnvironmentKey {
    static let defaultValue: VeilClock? = nil
}

extension EnvironmentValues {
    /// The one clock shared by every card in a veil set. A single card without a set keeps its
    /// own timeline.
    var meetingNowClock: VeilClock? {
        get { self[VeilClockKey.self] }
        set { self[VeilClockKey.self] = newValue }
    }
}

// MARK: - 4. OWNER OF THE SET
/// Owns one veil panel per display for a due meeting. The controller asks the set to show, hide,
/// and which frames it covers; the meeting state stays in `AppState`. Exactly one panel holds the
/// keyboard, the one under the pointer at the start and then the one that was clicked, and the
/// set keeps one sound, one VoiceOver speaker, one countdown clock and one click monitor.
@MainActor
final class VeilDisplays {
    /// What stays after a set was torn down, for the lifecycle check.
    struct ResourceCounts: Equatable {
        var panels = 0
        var views = 0
        var keyMonitors = 0
        var observers = 0
        var timers = 0
        var clickMonitors = 0
    }

    private(set) var displays: [VeilDisplay] = []
    private(set) var panels: [Int: MeetingDisplayPanel] = [:]
    private(set) var panelStates: [Int: VeilPanelState] = [:]
    private(set) var keyDisplayID: Int?
    private(set) var isShown = false
    private(set) var orderedOnScreen = false
    let clock = VeilClock()

    weak var appState: AppState?
    weak var controller: TranscriberController?
    var onAlert: (() -> Void)?
    var onKeyboardCheck: (() -> Void)?

    private let displayProvider: () -> [VeilDisplay]
    private let pointerProvider: () -> CGPoint
    private let panelFactory: (CGRect, AnyView) -> MeetingDisplayPanel
    private let contentDecorator: (AnyView) -> AnyView
    private let soundOpen: ((String, OverlayTheme, Date?) -> Void)?
    private let soundClose: (() -> Void)?
    private var screenObserver: NSObjectProtocol?
    private var activationObserver: NSObjectProtocol?
    private var clickMonitor: Any?
    private var soundOccurrence: String?

    init(displayProvider: @escaping () -> [VeilDisplay] = { VeilDisplay.system() },
         pointerProvider: @escaping () -> CGPoint = { NSEvent.mouseLocation },
         panelFactory: @escaping (CGRect, AnyView) -> MeetingDisplayPanel = { frame, content in
             MeetingDisplayPanel(frame: frame, content: content)
         },
         contentDecorator: @escaping (AnyView) -> AnyView = { $0 },
         soundOpen: ((String, OverlayTheme, Date?) -> Void)? = nil,
         soundClose: (() -> Void)? = nil) {
        self.displayProvider = displayProvider
        self.pointerProvider = pointerProvider
        self.panelFactory = panelFactory
        self.contentDecorator = contentDecorator
        self.soundOpen = soundOpen
        self.soundClose = soundClose
    }

    var frames: [CGRect] {
        displays.compactMap { panels[$0.id]?.frame }
    }

    var keyPanel: MeetingDisplayPanel? {
        keyDisplayID.flatMap { panels[$0] }
    }

    /// Whether one of the set hides a point or the middle of a window.
    func covers(_ window: CGRect?) -> Bool {
        let veils = frames
        guard !veils.isEmpty else { return false }
        return MeetingDisplayPanel.covers(window, veils: veils)
    }

    /// Shows one panel on every listed display in the same turn, and brings back panels for
    /// displays that arrived while the set was up.
    @discardableResult
    func show(appState: AppState, controller: TranscriberController,
              orderFront: Bool = true) -> Bool {
        self.appState = appState
        self.controller = controller
        let first = !isShown
        isShown = true
        if orderFront { orderedOnScreen = true }
        installObservers()
        reconcile(VeilDisplay.deduplicated(displayProvider()), pointer: pointerProvider(), initial: first)
        syncSound()
        return true
    }

    /// The controller may set the display frames as a value before presenting, and a test moves
    /// displays by handing the set their new frames while it stays up.
    func updateDisplays(_ displays: [VeilDisplay], pointer: CGPoint? = nil) {
        guard isShown else { return }
        reconcile(VeilDisplay.deduplicated(displays), pointer: pointer ?? pointerProvider(), initial: false)
        syncSound()
    }

    func refreshDisplays() {
        guard isShown else { return }
        reconcile(VeilDisplay.deduplicated(displayProvider()), pointer: pointerProvider(), initial: false)
        syncSound()
    }

    /// Hides every panel and frees its view, monitors, observers and clock.
    func hide() {
        guard isShown || !panels.isEmpty else { return }
        isShown = false
        orderedOnScreen = false
        let oldPanels = Array(panels.values)
        panels.removeAll()
        panelStates.removeAll()
        displays = []
        keyDisplayID = nil
        clock.stop()
        removeObservers()
        for panel in oldPanels { panel.teardown() }
        if soundOccurrence != nil {
            if let soundClose { soundClose() } else { OverlaySoundSession.shared.overlayDidClose() }
            soundOccurrence = nil
        }
        onAlert = nil
        onKeyboardCheck = nil
        self.appState = nil
        self.controller = nil
    }

    var resourceCounts: ResourceCounts {
        ResourceCounts(
            panels: panels.count,
            views: panels.values.filter { $0.contentView != nil }.count,
            keyMonitors: panels.values.filter { $0.keyGate?.isMonitoring == true }.count,
            observers: (screenObserver == nil ? 0 : 1) + (activationObserver == nil ? 0 : 1)
                + panels.values.reduce(0) { $0 + $1.observerCount },
            timers: clock.isRunning ? 1 : 0,
            clickMonitors: clickMonitor == nil ? 0 : 1
        )
    }

    /// Called by a panel that just became the key window, on a click or after a display left.
    func panelDidBecomeKey(_ panel: MeetingDisplayPanel) {
        guard panels[panel.displayID] === panel else { return }
        guard keyDisplayID != panel.displayID else { return }
        let previous = keyPanel
        keyDisplayID = panel.displayID
        refreshPanelStates()
        previous?.keyGate?.waitForTab()
        panel.keyGate?.waitForTab()
    }

    func noteOutsideClick(_ reading: VeilClickReading) {
        for panel in panels.values { panel.noteOutsideClick(reading) }
    }

    func noteApplicationActivated(_ notification: Notification) {
        for panel in panels.values { panel.applicationActivated(notification) }
    }

    // MARK: 4a. RECONCILE
    private func reconcile(_ next: [VeilDisplay], pointer: CGPoint, initial: Bool) {
        guard let appState, let controller else { return }
        let oldIDs = Set(panels.keys)
        let nextIDs = Set(next.map(\.id))
        let removedIDs = oldIDs.subtracting(nextIDs)
        let addedIDs = nextIDs.subtracting(oldIDs)
        let removedKey = keyDisplayID.map { removedIDs.contains($0) } ?? false

        if !removedIDs.isEmpty {
            let oldPanels = removedIDs.compactMap { panels[$0] }
            for id in removedIDs {
                panels[id] = nil
                panelStates[id] = nil
            }
            if let keyDisplayID, removedIDs.contains(keyDisplayID) { self.keyDisplayID = nil }
            for panel in oldPanels { panel.teardown() }
        }

        displays = next
        for display in next {
            if let panel = panels[display.id] {
                if panel.frame != display.frame {
                    panel.setFrame(display.frame, display: orderedOnScreen)
                }
            } else {
                let state = VeilPanelState(isKey: false)
                let content = MeetingDisplayContent(appState: appState, controller: controller, panelState: state)
                    .environment(\.meetingNowClock, clock)
                let panel = panelFactory(display.frame, contentDecorator(AnyView(content)))
                panel.adopt(owner: self, displayID: display.id)
                panel.onAlert = { [weak self] in self?.onAlert?() }
                panel.onKeyboardCheck = { [weak self] in self?.onKeyboardCheck?() }
                panels[display.id] = panel
                panelStates[display.id] = state
            }
        }

        guard !next.isEmpty else {
            keyDisplayID = nil
            clock.stop()
            refreshPanelStates()
            return
        }

        if !clock.isRunning { clock.start() }
        if keyDisplayID == nil || !nextIDs.contains(keyDisplayID ?? -1) {
            let underPointer = next.first { $0.frame.contains(pointer) } ?? next[0]
            keyDisplayID = underPointer.id
        }
        refreshPanelStates()

        guard orderedOnScreen else { return }
        for display in next {
            guard let panel = panels[display.id] else { continue }
            if display.id == keyDisplayID {
                if initial || addedIDs.contains(display.id) || removedKey || !panel.isVisible {
                    panel.makeKeyAndOrderFront(nil)
                }
            } else if initial || addedIDs.contains(display.id) || !panel.isVisible {
                panel.orderFrontRegardless()
            }
        }
    }

    private func refreshPanelStates() {
        for (id, state) in panelStates {
            let key = id == keyDisplayID
            if state.isKey != key { state.isKey = key }
        }
    }

    // MARK: 4b. OBSERVERS AND SOUND
    private func installObservers() {
        if screenObserver == nil {
            screenObserver = NotificationCenter.default.addObserver(
                forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated { self?.refreshDisplays() }
            }
        }
        if activationObserver == nil {
            activationObserver = NSWorkspace.shared.notificationCenter.addObserver(
                forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
            ) { [weak self] notification in
                MainActor.assumeIsolated { self?.noteApplicationActivated(notification) }
            }
        }
        if clickMonitor == nil {
            clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
                let point = NSEvent.mouseLocation
                MainActor.assumeIsolated {
                    self?.noteOutsideClick(VeilKeyboardReader.click(at: point))
                }
            }
        }
    }

    private func removeObservers() {
        if let screenObserver { NotificationCenter.default.removeObserver(screenObserver) }
        screenObserver = nil
        if let activationObserver { NSWorkspace.shared.notificationCenter.removeObserver(activationObserver) }
        activationObserver = nil
        if let clickMonitor { NSEvent.removeMonitor(clickMonitor) }
        clickMonitor = nil
    }

    private func syncSound() {
        guard orderedOnScreen else { return }
        guard let candidate = appState?.meetingNowOverlay else {
            if soundOccurrence != nil {
                if let soundClose { soundClose() } else { OverlaySoundSession.shared.overlayDidClose() }
                soundOccurrence = nil
            }
            return
        }
        guard !panels.isEmpty else { return }
        if soundOccurrence != candidate.occurrenceKey {
            let theme = OverlayThemeCatalog.selectedTheme()
            if let soundOpen {
                soundOpen(candidate.occurrenceKey, theme, candidate.event.startDate)
            } else {
                OverlaySoundSession.shared.overlayDidOpen(
                    occurrenceKey: candidate.occurrenceKey,
                    theme: theme,
                    meetingStart: candidate.event.startDate
                )
            }
            soundOccurrence = candidate.occurrenceKey
        }
    }

    deinit {
        if let screenObserver { NotificationCenter.default.removeObserver(screenObserver) }
        if let activationObserver { NSWorkspace.shared.notificationCenter.removeObserver(activationObserver) }
        if let clickMonitor { NSEvent.removeMonitor(clickMonitor) }
    }
}
