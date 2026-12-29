// ───────────────────────────────────────────────────────────────
// MODULE: Folder Drag Session
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The drag of a meeting or a folder, run by the app itself. A system drag lets macOS choose the
// pointer, and the person wants a closed hand until the drag ends. One object holds what is held,
// where the pointer is, the one target, the spring timer and the hand, and every ending goes
// through one function that clears all of it.
import AppKit
import SwiftUI
import TranscriberCore

// MARK: - 1. ENDINGS
enum FolderDragEnding: Equatable {
    case dropped, escaped, releasedOutside, windowLost, viewGone, heldGone
}

/// How a drop place opens and closes, for a folder that a drag rests on.
struct FolderDropOpening {
    let isClosed: () -> Bool
    let open: () -> Void
    let close: () -> Void
}

/// What a row tells the drag about itself. `spot` is nil for a row that takes no drop and only
/// widens the branch of the folders above it, which is where the line of a new order stands.
/// `covers` is true for a surface that hides what lies under it, so nothing behind it takes a drop.
struct FolderDropPlate {
    var spot: FolderDropSpot?
    var surface: FolderDragSurface
    var branch: Set<Int64> = []
    var opening: FolderDropOpening?
    var covers = false
}

/// What the drag reads of the library and asks of it.
struct FolderDragLibrary {
    var folders: () -> [MeetingFolder]
    var meetings: () -> [FolderMeetingRow]
    var move: (Int64, Int64?) -> Void
    var reorder: ([Int64], Int64) -> Void
}

// MARK: - 2. SESSION
@MainActor @Observable
final class FolderDragSession {
    enum Source: Hashable {
        case folder(Int64)
        case meeting(Int64, from: Int64?)

        /// The thing held, whatever folder a meeting came from.
        var item: Item {
            switch self {
            case .folder(let id): return .folder(id)
            case .meeting(let id, _): return .meeting(id)
            }
        }
    }

    enum Item: Hashable {
        case folder(Int64), meeting(Int64)
    }

    struct Held: Equatable {
        let source: Source
        let title: String
    }

    static let handClaim = "folder-drag"
    /// The session with a drag under way, for the one key monitor of the lists.
    @ObservationIgnored private(set) static weak var running: FolderDragSession?

    private(set) var held: Held?
    /// Changes only when a drag starts or ends, so a view that waits for a drag reads nothing else.
    private(set) var isHeld = false
    private(set) var target: FolderDropSpot?
    private(set) var verdict: FolderDropVerdict = .ignore
    /// The pointer in the coordinates of the window.
    private(set) var pointer: CGPoint = .zero
    /// The line of a new folder order in the coordinates of the window.
    private(set) var line: CGRect?

    var source: Source? { held?.source }

    @ObservationIgnored weak var canvas: NSView?
    @ObservationIgnored var library: FolderDragLibrary?
    @ObservationIgnored var hand: DragHandCursorOwner = .shared
    @ObservationIgnored var springDelay = TranscriberBrowserMetrics.hoverDelay
    @ObservationIgnored var announce: (String) -> Void = { AccessibilityNotification.Announcement($0).post() }
    @ObservationIgnored var isButtonDown: () -> Bool = { NSEvent.pressedMouseButtons & 1 != 0 }
    /// True from the start of a drag until its mouse button is up, so a button under the pointer
    /// does not take the release of a drag as its click.
    @ObservationIgnored private(set) var tookThePress = false
    /// True after a drag ended under a button that is still down, so the same press cannot start
    /// another one.
    @ObservationIgnored private var isSpent = false
    @ObservationIgnored private weak var window: NSWindow?
    @ObservationIgnored private let anchors = NSHashTable<FolderDropAnchorView>.weakObjects()
    @ObservationIgnored private var itemMarks: [Item: TranscriberDragMark] = [:]
    @ObservationIgnored private var spotMarks: [FolderDropSpot: TranscriberDragMark] = [:]
    @ObservationIgnored private var sprung: [(spot: FolderDropSpot, close: () -> Void)] = []
    @ObservationIgnored private var spring: Task<Void, Never>?
    @ObservationIgnored private var scrolling: Task<Void, Never>?
    @ObservationIgnored private var resolvePending = false
    @ObservationIgnored private var monitor: Any?
    @ObservationIgnored private var observers: [NSObjectProtocol] = []

    // MARK: MARKS

    /// The mark of everything a row draws for a held item. A row reads its own mark alone, so a
    /// drag redraws only the rows that change.
    func heldMark(_ item: Item) -> TranscriberDragMark {
        if let mark = itemMarks[item] { return mark }
        let mark = TranscriberDragMark()
        itemMarks[item] = mark
        return mark
    }

    func spotMark(_ spot: FolderDropSpot) -> TranscriberDragMark {
        if let mark = spotMarks[spot] { return mark }
        let mark = TranscriberDragMark()
        spotMarks[spot] = mark
        return mark
    }

    // MARK: ANCHORS

    func register(_ anchor: FolderDropAnchorView) {
        anchors.add(anchor)
        setNeedsResolve()
    }

    func unregister(_ anchor: FolderDropAnchorView) {
        anchors.remove(anchor)
        setNeedsResolve()
    }

    /// Rows that open, scroll or leave change what lies under a resting pointer.
    func setNeedsResolve() {
        guard isHeld, !resolvePending else { return }
        resolvePending = true
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            resolvePending = false
            resolve()
        }
    }

    // MARK: DRAG

    /// Starts a drag in the window at the pointer. It answers false while another drag is held or
    /// the press already had one.
    @discardableResult
    func begin(_ source: Source, title: String, in window: NSWindow?, at point: CGPoint) -> Bool {
        if isSpent, !isButtonDown() { release() }
        guard held == nil, !isSpent else { return false }
        self.window = window
        pointer = point
        Self.running = self
        held = Held(source: source, title: title)
        isHeld = true
        tookThePress = true
        heldMark(source.item).isHeld = true
        hand.setDragging(true, for: Self.handClaim)
        watch(window)
        setNeedsResolve()
        return true
    }

    /// Starts a drag from the mouse event that moved far enough.
    @discardableResult
    func begin(_ source: Source, title: String) -> Bool {
        guard let event = NSApp.currentEvent, let window = event.window else { return false }
        return begin(source, title: title, in: window, at: event.locationInWindow)
    }

    func move(to point: CGPoint) {
        guard held != nil else { return }
        if pointer != point { pointer = point }
        hand.reassert(identifier: Self.handClaim)
        resolve()
        scrollAtEdge()
    }

    /// The release of the mouse button.
    func drop(at point: CGPoint) {
        guard let held else { return }
        move(to: point)
        if let window, !(window.contentView?.bounds.contains(point) ?? true) {
            finish(.releasedOutside)
            return
        }
        var destination: Int64??
        switch (verdict, held.source) {
        case (.move(let folderID), .meeting(let id, _)):
            library?.move(id, folderID)
            destination = .some(folderID)
        case (.order(let ids, _), .folder(let id)):
            library?.reorder(ids, id)
        case (.refuse, _):
            if let target, let words = FolderDragRules.spoken(verdict, spot: target, folders: library?.folders() ?? []) {
                announce(words)
            }
        default:
            break
        }
        finish(.dropped, droppedInto: destination)
    }

    /// Escape, for the key handlers of a page, which must not run their own Escape as well.
    @discardableResult
    func cancelForEscape() -> Bool {
        guard isHeld else { return false }
        finish(.escaped)
        return true
    }

    func end(_ ending: FolderDragEnding) {
        finish(ending)
    }

    /// A held meeting or folder that left the library takes its drag with it.
    func checkHeld() {
        guard let held, let library else { return }
        let isThere: Bool
        switch held.source {
        case .folder(let id): isThere = library.folders().contains { $0.id == id }
        case .meeting(let id, _): isThere = library.meetings().contains { $0.id == id }
        }
        if !isThere { finish(.heldGone) }
    }

    /// The one end of every drag.
    private func finish(_ ending: FolderDragEnding, droppedInto destination: Int64?? = nil) {
        guard let held else { return }
        spring?.cancel()
        spring = nil
        scrolling?.cancel()
        scrolling = nil
        let folders = library?.folders() ?? []
        for opened in sprung {
            // A group stays open once the meeting landed somewhere, since its folders stand in it.
            let stays = opened.spot.sidebarGroup != nil
                ? destination != nil
                : FolderDragRules.keepsOpen(opened.spot.folderID, droppedInto: destination, folders: folders)
            if !stays { opened.close() }
        }
        sprung = []
        light(nil, .ignore)
        line = nil
        heldMark(held.source.item).isHeld = false
        self.held = nil
        isHeld = false
        if Self.running === self { Self.running = nil }
        hand.remove(identifier: Self.handClaim)
        if isButtonDown() {
            isSpent = true
        } else {
            release()
        }
    }

    /// The button is up, so the next press may drag again.
    private func release() {
        isSpent = false
        stopWatching()
        window = nil
        // After the event that released it has reached the view under the pointer.
        DispatchQueue.main.async { [weak self] in
            guard let self, !isHeld else { return }
            tookThePress = false
        }
    }

    // MARK: TARGET

    private func rects() -> [(anchor: FolderDropAnchorView, frame: CGRect)] {
        anchors.allObjects.compactMap { anchor in
            guard anchor.window === window, !anchor.isHiddenOrHasHiddenAncestor else { return nil }
            // A view that does not clip reports a visible part far past its own edges.
            let visible = anchor.visibleRect.intersection(anchor.bounds)
            guard !visible.isEmpty else { return nil }
            return (anchor, anchor.convert(visible, to: nil))
        }
    }

    func resolve() {
        guard let held else { return }
        let placed = rects()
        let zones = placed.compactMap { item in item.anchor.plate.spot.map { FolderDropZone(spot: $0, frame: item.frame) } }
        let cover = placed.filter { $0.anchor.plate.covers && $0.frame.contains(pointer) }.map(\.anchor.plate.surface).max()
        let spot = FolderDragRules.spot(at: pointer, in: zones, under: cover)
        let next = spot.map {
            FolderDragRules.verdict(source: held.source, spot: $0, folders: library?.folders() ?? [],
                                    meetings: library?.meetings() ?? [])
        } ?? .ignore
        if spot != target || next != verdict {
            let moved = spot != target
            light(spot, next)
            if let spot, let words = FolderDragRules.spoken(next, spot: spot, folders: library?.folders() ?? []) {
                announce(words)
            }
            if moved { armSpring(placed) }
        }
        let nextLine = orderLine(placed)
        if nextLine != line { line = nextLine }
    }

    /// Where a drop place stands in the window, for a picture that has no pointer to aim with.
    func frame(of spot: FolderDropSpot) -> CGRect? {
        rects().first { $0.anchor.plate.spot == spot }?.frame
    }

    private func light(_ spot: FolderDropSpot?, _ next: FolderDropVerdict) {
        if let old = target, old != spot { spotMark(old).light = nil }
        target = spot
        verdict = next
        guard let spot else { return }
        let words = FolderDragRules.cellWords(next)
        switch next {
        case .move: spotMark(spot).light = words.map { .takes($0) }
        case .refuse: spotMark(spot).light = words.map { .refuses($0) }
        case .order, .ignore: spotMark(spot).light = nil
        }
    }

    /// The line stands above the target, or under the last row of the target's branch.
    private func orderLine(_ placed: [(anchor: FolderDropAnchorView, frame: CGRect)]) -> CGRect? {
        guard case .order(_, let edge) = verdict, let target, let folderID = target.folderID,
              let row = placed.first(where: { $0.anchor.plate.spot == target }) else { return nil }
        var y = row.frame.maxY
        if edge == .after {
            let branch = placed.filter {
                $0.anchor.plate.surface == target.surface && $0.anchor.plate.branch.contains(folderID)
            }
            // The window counts from its foot, so the lowest row of the branch has the least y.
            y = branch.map(\.frame.minY).min() ?? row.frame.minY
        }
        return CGRect(x: row.frame.minX, y: y, width: row.frame.width, height: 0)
    }

    // MARK: SPRING

    /// A closed folder that the pointer rests on opens, for a meeting only: a folder moves among
    /// its siblings, so opening one would only push them apart.
    private func armSpring(_ placed: [(anchor: FolderDropAnchorView, frame: CGRect)]) {
        spring?.cancel()
        spring = nil
        guard case .meeting = held?.source, let spot = target,
              let opening = placed.first(where: { $0.anchor.plate.spot == spot })?.anchor.plate.opening,
              opening.isClosed() else { return }
        let delay = springDelay
        spring = Task { [weak self] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled, let self, isHeld, target == spot, opening.isClosed() else { return }
            opening.open()
            sprung.append((spot, opening.close))
            setNeedsResolve()
        }
    }

    // MARK: EDGE SCROLL

    /// The scroll view under the pointer that holds drop places, with the step it asks for.
    private func edgeScroll() -> (NSScrollView, CGFloat)? {
        var seen: Set<ObjectIdentifier> = []
        for anchor in anchors.allObjects where anchor.window === window {
            guard let scroll = anchor.enclosingScrollView, seen.insert(ObjectIdentifier(scroll)).inserted else { continue }
            let frame = scroll.convert(scroll.bounds, to: nil)
            guard pointer.x >= frame.minX, pointer.x <= frame.maxX,
                  pointer.y >= frame.minY - FolderDragMetrics.edgeZone,
                  pointer.y <= frame.maxY + FolderDragMetrics.edgeZone else { continue }
            let step = FolderDragRules.scrollStep(y: frame.maxY - pointer.y, height: frame.height,
                                                  zone: FolderDragMetrics.edgeZone,
                                                  fastest: FolderDragMetrics.fastestStep)
            if step != 0 { return (scroll, step) }
        }
        return nil
    }

    private func scrollAtEdge() {
        guard scrolling == nil, edgeScroll() != nil else { return }
        scrolling = Task { [weak self] in
            while !Task.isCancelled, let self, isHeld, let (scroll, step) = edgeScroll() {
                if !Self.scroll(scroll, by: step) { break }
                resolve()
                try? await Task.sleep(for: FolderDragMetrics.scrollInterval)
            }
            self?.scrolling = nil
        }
    }

    /// Answers false at the end of the list.
    private static func scroll(_ scroll: NSScrollView, by step: CGFloat) -> Bool {
        guard let document = scroll.documentView else { return false }
        let clip = scroll.contentView
        var origin = clip.bounds.origin
        let most = max(0, document.frame.height - clip.bounds.height)
        let next = min(max(origin.y + (document.isFlipped ? step : -step), 0), most)
        guard next != origin.y else { return false }
        origin.y = next
        clip.scroll(to: origin)
        scroll.reflectScrolledClipView(clip)
        return true
    }

    // MARK: WATCHING

    private func watch(_ window: NSWindow?) {
        stopWatching()
        guard let window else { return }
        let mask: NSEvent.EventTypeMask = [.leftMouseDragged, .leftMouseUp, .leftMouseDown, .keyDown, .scrollWheel]
        monitor = NSEvent.addLocalMonitorForEvents(matching: mask) { [weak self] event in
            guard let self else { return event }
            return MainActor.assumeIsolated { self.handle(event) } ? nil : event
        }
        for (name, object) in [(NSWindow.didResignKeyNotification, window as AnyObject),
                               (NSWindow.willCloseNotification, window as AnyObject),
                               (NSApplication.didResignActiveNotification, NSApp as AnyObject)] {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: object, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.finish(.windowLost) }
            })
        }
    }

    private func stopWatching() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        for observer in observers { NotificationCenter.default.removeObserver(observer) }
        observers = []
    }

    /// Answers true for an event the drag keeps for itself.
    private func handle(_ event: NSEvent) -> Bool {
        let point = window?.convertPoint(fromScreen: NSEvent.mouseLocation) ?? pointer
        switch event.type {
        case .leftMouseDragged:
            move(to: point)
        case .leftMouseUp:
            if isHeld { drop(at: point) }
            if isSpent { release() }
        case .leftMouseDown:
            // A new press proves that the old one ended without its release.
            if isHeld { finish(.releasedOutside) }
            release()
        case .keyDown where event.keyCode == 53:
            return cancelForEscape()
        case .scrollWheel:
            setNeedsResolve()
        default:
            break
        }
        return false
    }
}

// MARK: - 3. METRICS
enum FolderDragMetrics {
    /// The distance the pointer travels before a press becomes a drag, so a click, a double click
    /// and the choice of a row stay what they are.
    static var startDistance: CGFloat { 5 }
    /// The band at the top and foot of a list where a resting drag scrolls it.
    static var edgeZone: CGFloat { rem(32) }
    static var fastestStep: CGFloat { rem(12) }
    static let scrollInterval: Duration = .milliseconds(16)
    /// How far the plate reaches past the pointer, so the hand holds it near its end.
    static var plateReach: CGFloat { TranscriberTheme.spacing24 }
}
