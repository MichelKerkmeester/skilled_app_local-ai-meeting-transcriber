// ───────────────────────────────────────────────────────────────
// MODULE: Folder Drag Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import Observation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

private func folder(_ id: Int64, _ name: String, parent: Int64? = nil) -> MeetingFolder {
    MeetingFolder(id: id, name: name, parentID: parent, createdAt: "2026-01-01T00:00:00Z")
}

private func dragSource(_ relative: String) throws -> String {
    let root = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("sources/native-app")
    return try String(contentsOf: root.appendingPathComponent(relative), encoding: .utf8)
}

private let tree = [folder(1, "Clients"), folder(2, "Acme", parent: 1), folder(3, "Personal")]

@Suite("Folder drag rules")
struct FolderDragRulesTests {
    private func spot(_ id: Int64?, _ surface: FolderDragSurface = .page) -> FolderDropSpot {
        FolderDropSpot(surface: surface, folderID: id)
    }

    @Test("the upper surface wins where two places lie on each other, and empty room holds none")
    func targetOfAPoint() {
        let zones = [
            FolderDropZone(spot: spot(1, .emptyFolder), frame: CGRect(x: 0, y: 0, width: 400, height: 300)),
            FolderDropZone(spot: spot(2), frame: CGRect(x: 0, y: 100, width: 400, height: 30)),
            FolderDropZone(spot: spot(3, .sidebar), frame: CGRect(x: 0, y: 100, width: 100, height: 30)),
        ]
        #expect(FolderDragRules.spot(at: CGPoint(x: 50, y: 110), in: zones) == spot(3, .sidebar))
        #expect(FolderDragRules.spot(at: CGPoint(x: 200, y: 110), in: zones) == spot(2))
        #expect(FolderDragRules.spot(at: CGPoint(x: 200, y: 20), in: zones) == spot(1, .emptyFolder))
        #expect(FolderDragRules.spot(at: CGPoint(x: 500, y: 20), in: zones) == nil)
        // Between its rows the floating sidebar hides the page, and its own row still takes the drop.
        #expect(FolderDragRules.spot(at: CGPoint(x: 200, y: 110), in: zones, under: .sidebar) == nil)
        #expect(FolderDragRules.spot(at: CGPoint(x: 50, y: 110), in: zones, under: .sidebar) == spot(3, .sidebar))
    }

    @Test("a drop stores what it stored before, and a refused one says why")
    func verdicts() {
        let meetings: [FolderMeetingRow] = []
        func verdict(_ source: FolderDragSession.Source, _ target: FolderDropSpot) -> FolderDropVerdict {
            FolderDragRules.verdict(source: source, spot: target, folders: tree, meetings: meetings)
        }
        #expect(verdict(.meeting(7, from: 3), spot(3)) == .refuse(.alreadyThere))
        #expect(verdict(.meeting(7, from: nil), spot(nil)) == .refuse(.alreadyThere))
        // A meeting the library no longer holds in that folder moves nowhere.
        #expect(verdict(.meeting(7, from: 3), spot(1)) == .ignore)
        #expect(verdict(.meeting(7, from: 3), spot(nil, .emptyFolder)) == .ignore)
        #expect(verdict(.folder(3), spot(1)) == .order([3, 1, 2], .before))
        #expect(verdict(.folder(1), spot(3)) == .order([3, 1, 2], .after))
        #expect(verdict(.folder(2), spot(3)) == .refuse(.otherLevel))
        #expect(verdict(.folder(3), spot(nil)) == .refuse(.meetingsOnly))
        #expect(verdict(.folder(3), spot(3)) == .ignore)
        #expect(verdict(.folder(3), spot(1, .emptyFolder)) == .ignore)
    }

    @Test("the words name the target, the blocked level and the side of a new order")
    func words() {
        #expect(FolderDragRules.spoken(.move(3), spot: spot(3), folders: tree) == "Move to Personal")
        #expect(FolderDragRules.spoken(.move(nil), spot: spot(nil), folders: tree) == "Move to Unfiled")
        #expect(FolderDragRules.spoken(.refuse(.alreadyThere), spot: spot(3), folders: tree) == "Already in this folder")
        #expect(FolderDragRules.spoken(.order([], .before), spot: spot(1), folders: tree) == "Place before Clients")
        #expect(FolderDragRules.spoken(.order([], .after), spot: spot(3), folders: tree) == "Place after Personal")
        #expect(FolderDragRules.spoken(.refuse(.otherLevel), spot: spot(3), folders: tree)
            == "Only folders at the same level can swap places")
        #expect(FolderDragRules.spoken(.ignore, spot: spot(3), folders: tree) == nil)
        #expect(FolderDragRules.cellWords(.move(3)) == "Drop here to move")
        #expect(FolderDragRules.cellWords(.refuse(.alreadyThere)) == "Already in this folder")
        #expect(FolderDragRules.cellWords(.order([], .after)) == nil)
    }

    @Test("a sprung folder stays open only when the drop went into it or a folder inside it")
    func keepsOpen() {
        #expect(FolderDragRules.keepsOpen(1, droppedInto: .some(1), folders: tree))
        #expect(FolderDragRules.keepsOpen(1, droppedInto: .some(2), folders: tree))
        #expect(FolderDragRules.keepsOpen(nil, droppedInto: .some(nil), folders: tree))
        #expect(!FolderDragRules.keepsOpen(1, droppedInto: .some(3), folders: tree))
        #expect(!FolderDragRules.keepsOpen(1, droppedInto: .some(nil), folders: tree))
        #expect(!FolderDragRules.keepsOpen(nil, droppedInto: nil, folders: tree))
        #expect(!FolderDragRules.keepsOpen(1, droppedInto: nil, folders: tree))
    }

    @Test("a list scrolls only near its edges, faster the nearer the pointer is")
    func edgeSteps() {
        #expect(FolderDragRules.scrollStep(y: 150, height: 300, zone: 30, fastest: 10) == 0)
        #expect(FolderDragRules.scrollStep(y: 0, height: 300, zone: 30, fastest: 10) == -10)
        #expect(FolderDragRules.scrollStep(y: 15, height: 300, zone: 30, fastest: 10) == -5)
        #expect(FolderDragRules.scrollStep(y: 300, height: 300, zone: 30, fastest: 10) == 10)
        // A list lower than three bands keeps a still middle.
        #expect(FolderDragRules.scrollStep(y: 30, height: 60, zone: 30, fastest: 10) == 0)
    }

    @Test("under Reduce Motion a sprung folder opens with no animation")
    func reduceMotionReveal() throws {
        #expect(FolderDropReveal.animation(reduceMotion: true) == nil)
        #expect(FolderDropReveal.animation(reduceMotion: false) == TranscriberMotion.reveal)
        let drag = try dragSource("folders-page-drag.swift")
        #expect(drag.contains("withAnimation(FolderDropReveal.animation(reduceMotion: reduceMotion))"))
        #expect(!drag.contains("withAnimation(TranscriberMotion.reveal)"))
        #expect(drag.contains("TranscriberMotion.animation(TranscriberMotion.reveal, reduceMotion: reduceMotion)"))
        // The target light is a plain mark, so it never animates under either setting.
        let session = try dragSource("folder-drag-session.swift")
        let start = try #require(session.range(of: "private func light("))
        let end = try #require(session.range(of: "\n    /// The line", range: start.upperBound..<session.endIndex))
        #expect(!session[start.lowerBound..<end.lowerBound].contains("withAnimation"))
    }
}

/// A session with a window of its own, a fixture library and a hand that records the pointer it sets.
@MainActor
private final class DragBench {
    let fixture: Fixture
    let session: FolderDragSession
    let window: NSWindow
    var pointers: [DragHandCursorPointer] = []
    var spoken: [String] = []
    var buttonDown = false
    private var anchors: [FolderDropAnchorView] = []
    let first: Int64
    let second: Int64
    var meeting: Int64 { fixture.openMeetingID }
    var source: FolderDragSession.Source { .meeting(meeting, from: original) }
    private(set) var original: Int64?

    init() throws {
        fixture = try Fixture.make()
        first = try fixture.store.createFolder(name: "First")
        second = try fixture.store.createFolder(name: "Second")
        fixture.controller.syncAppState()
        original = try fixture.store.meeting(id: fixture.openMeetingID)?.folderID
        session = fixture.appState.folderDrag
        window = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 400, height: 300), styleMask: [.borderless],
                          backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        session.connect(appState: fixture.appState, controller: fixture.controller)
        session.hand = DragHandCursorOwner(setPointer: { [weak self] in self?.pointers.append($0) })
        session.announce = { [weak self] in self?.spoken.append($0) }
        session.isButtonDown = { [weak self] in self?.buttonDown ?? false }
    }

    func tearDown() {
        session.end(.viewGone)
        try? FileManager.default.removeItem(at: fixture.support)
    }

    /// Rows are 30 high from the foot of the window.
    @discardableResult
    func add(_ row: Int, _ plate: FolderDropPlate) -> FolderDropAnchorView {
        let view = FolderDropAnchorView(session: session, plate: plate)
        view.frame = CGRect(x: 0, y: CGFloat(row) * 30, width: 200, height: 30)
        window.contentView?.addSubview(view)
        anchors.append(view)
        return view
    }

    func plate(_ folderID: Int64?, opening: FolderDropOpening? = nil) -> FolderDropPlate {
        FolderDropPlate(spot: FolderDropSpot(surface: .page, folderID: folderID), surface: .page,
                        branch: folderID.map { [$0] } ?? [], opening: opening)
    }

    func point(_ row: Int) -> CGPoint { CGPoint(x: 100, y: CGFloat(row) * 30 + 15) }

    func start(_ source: FolderDragSession.Source) {
        buttonDown = false
        session.begin(source, title: "Held", in: window, at: CGPoint(x: 300, y: 280))
    }

    func folderOfMeeting() throws -> Int64? { try fixture.store.meeting(id: meeting)?.folderID }

    func light(_ folderID: Int64?) -> TranscriberDropLight? {
        session.spotMark(FolderDropSpot(surface: .page, folderID: folderID)).light
    }
}

@Suite("Folder drag session", .serialized)
@MainActor
struct FolderDragSessionTests {
    @Test("a meeting over a folder lights that row alone, a drop moves it and undo puts it back")
    func dropAndUndo() throws {
        let bench = try DragBench()
        defer { bench.tearDown() }
        bench.add(0, bench.plate(bench.first))
        bench.add(1, bench.plate(bench.second))
        bench.start(bench.source)
        bench.session.move(to: bench.point(0))
        #expect(bench.light(bench.first) == .takes("Drop here to move"))
        #expect(bench.light(bench.second) == nil)
        bench.session.move(to: bench.point(1))
        #expect(bench.light(bench.first) == nil)
        #expect(bench.light(bench.second) == .takes("Drop here to move"))
        #expect(bench.spoken == ["Move to First", "Move to Second"])

        bench.session.drop(at: bench.point(1))
        #expect(try bench.folderOfMeeting() == bench.second)
        let notice = try #require(bench.fixture.appState.filingNotice)
        notice.perform()
        #expect(try bench.folderOfMeeting() == bench.original)
    }

    @Test("every ending stores nothing, clears the marks and gives the arrow back")
    func endings() throws {
        let bench = try DragBench()
        defer { bench.tearDown() }
        bench.add(0, bench.plate(bench.first))
        let endings: [(String, () -> Void)] = [
            ("escape", { _ = bench.session.cancelForEscape() }),
            ("released outside", { bench.session.drop(at: CGPoint(x: 900, y: 900)) }),
            ("released on no place", { bench.session.drop(at: CGPoint(x: 300, y: 280)) }),
            ("window lost", { NotificationCenter.default.post(name: NSWindow.didResignKeyNotification, object: bench.window) }),
            ("view gone", { bench.session.end(.viewGone) }),
        ]
        for (name, end) in endings {
            bench.start(bench.source)
            bench.session.move(to: bench.point(0))
            #expect(bench.session.heldMark(.meeting(bench.meeting)).isHeld, "\(name)")
            #expect(bench.pointers.last == .closedHand, "\(name)")
            end()
            #expect(!bench.session.isHeld, "\(name)")
            #expect(bench.session.target == nil && bench.session.line == nil, "\(name)")
            #expect(bench.light(bench.first) == nil, "\(name)")
            #expect(!bench.session.heldMark(.meeting(bench.meeting)).isHeld, "\(name)")
            #expect(bench.pointers.last == .arrow, "\(name)")
            #expect(try bench.folderOfMeeting() == bench.original, "\(name)")
        }
        #expect(!bench.session.cancelForEscape())
    }

    @Test("a held folder or meeting that leaves the library ends its drag")
    func heldGone() throws {
        let bench = try DragBench()
        defer { bench.tearDown() }
        bench.start(.folder(bench.first))
        bench.session.checkHeld()
        #expect(bench.session.isHeld)
        bench.fixture.controller.deleteFolder(id: bench.first)
        bench.session.checkHeld()
        #expect(!bench.session.isHeld)
        #expect(bench.pointers.last == .arrow)
    }

    @Test("a press that was cancelled starts no second drag until its button is up")
    func spentPress() throws {
        let bench = try DragBench()
        defer { bench.tearDown() }
        bench.start(bench.source)
        bench.buttonDown = true
        bench.session.end(.escaped)
        #expect(!bench.session.begin(bench.source, title: "Held", in: bench.window, at: .zero))
        bench.buttonDown = false
        #expect(bench.session.begin(bench.source, title: "Held", in: bench.window, at: .zero))
    }

    @Test("a refused drop stores nothing and says why")
    func refusal() throws {
        let bench = try DragBench()
        defer { bench.tearDown() }
        bench.fixture.controller.moveMeeting(id: bench.meeting, toFolder: bench.first)
        bench.fixture.appState.filingNotice = nil
        bench.add(0, bench.plate(bench.first))
        bench.start(.meeting(bench.meeting, from: bench.first))
        bench.session.move(to: bench.point(0))
        #expect(bench.light(bench.first) == .refuses("Already in this folder"))
        bench.session.drop(at: bench.point(0))
        #expect(try bench.folderOfMeeting() == bench.first)
        #expect(bench.fixture.appState.filingNotice == nil)
        #expect(bench.spoken.last == "Already in this folder")
    }

    @Test("a folder over a sibling shows a line, lights no row, and its drop saves the order with undo")
    func reorder() throws {
        let bench = try DragBench()
        defer { bench.tearDown() }
        let before = bench.fixture.appState.folders.map(\.id)
        let foldersBefore = bench.fixture.appState.folders
        bench.add(2, bench.plate(bench.first))
        bench.add(1, bench.plate(bench.second))
        // A meeting row inside the second folder widens its branch below the folder's row.
        bench.add(0, FolderDropPlate(surface: .page, branch: [bench.second]))
        bench.start(.folder(bench.first))
        bench.session.move(to: bench.point(1))
        #expect(bench.light(bench.second) == nil)
        #expect(bench.session.line == CGRect(x: 0, y: 0, width: 200, height: 0))
        bench.session.drop(at: bench.point(1))
        let order = bench.fixture.appState.folders.map(\.id)
        // The order the drop saves is the one FolderOrder.moved makes in the folders as they
        // stood before it, a sibling branch carried over the other whole.
        let expected = try #require(FolderOrder.moved(bench.first, over: bench.second, in: foldersBefore))
        #expect(order == expected)
        #expect(order != before)
        let notice = try #require(bench.fixture.appState.filingNotice)
        notice.perform()
        #expect(bench.fixture.appState.folders.map(\.id) == before)
    }

    @Test("a change of target changes the old and the new row alone")
    func redraws() throws {
        let bench = try DragBench()
        defer { bench.tearDown() }
        let third = try bench.fixture.store.createFolder(name: "Third")
        bench.fixture.controller.syncAppState()
        let folders = [bench.first, bench.second, third]
        for (row, id) in folders.enumerated() { bench.add(row, bench.plate(id)) }
        bench.start(bench.source)
        bench.session.move(to: bench.point(0))
        var changed: Set<Int64> = []
        for id in folders {
            let mark = bench.session.spotMark(FolderDropSpot(surface: .page, folderID: id))
            withObservationTracking { _ = mark.light } onChange: {
                MainActor.assumeIsolated { _ = changed.insert(id) }
            }
        }
        bench.session.move(to: bench.point(1))
        #expect(changed == [bench.first, bench.second])
    }

    @Test("a closed folder under a resting meeting opens, and closes again when the drop goes elsewhere")
    func spring() async throws {
        let bench = try DragBench()
        defer { bench.tearDown() }
        var open = false
        let opening = FolderDropOpening(isClosed: { !open }, open: { open = true }, close: { open = false })
        bench.session.springDelay = .milliseconds(1)
        bench.add(0, bench.plate(bench.first, opening: opening))
        bench.add(1, bench.plate(bench.second))

        bench.start(bench.source)
        bench.session.move(to: bench.point(0))
        try await Task.sleep(for: .milliseconds(100))
        #expect(open)
        bench.session.drop(at: bench.point(1))
        #expect(!open)

        bench.fixture.controller.moveMeeting(id: bench.meeting, toFolder: bench.original)
        bench.start(bench.source)
        bench.session.move(to: bench.point(0))
        try await Task.sleep(for: .milliseconds(100))
        bench.session.drop(at: bench.point(0))
        #expect(open)
    }

    @Test("leaving a row before the delay opens nothing")
    func noSpringWhenLeft() async throws {
        let bench = try DragBench()
        defer { bench.tearDown() }
        var open = false
        bench.session.springDelay = .milliseconds(200)
        bench.add(0, bench.plate(bench.first, opening: FolderDropOpening(
            isClosed: { !open }, open: { open = true }, close: { open = false })))
        bench.start(bench.source)
        bench.session.move(to: bench.point(0))
        bench.session.move(to: CGPoint(x: 300, y: 280))
        try await Task.sleep(for: .milliseconds(300))
        #expect(!open)
    }

    @Test("a meeting dropped on Unfiled lights Unfiled, moves there, and undo puts it back")
    func unfiledDrop() throws {
        let bench = try DragBench()
        defer { bench.tearDown() }
        bench.fixture.controller.moveMeeting(id: bench.meeting, toFolder: bench.first)
        bench.fixture.appState.filingNotice = nil
        bench.add(0, bench.plate(nil))
        bench.start(.meeting(bench.meeting, from: bench.first))
        bench.session.move(to: bench.point(0))
        #expect(bench.light(nil) == .takes("Drop here to move"))
        bench.session.drop(at: bench.point(0))
        #expect(try bench.folderOfMeeting() == nil)
        let notice = try #require(bench.fixture.appState.filingNotice)
        notice.perform()
        #expect(try bench.folderOfMeeting() == bench.first)
    }

    @Test("a meeting dropped on an empty folder state moves into that folder")
    func emptyFolderDrop() throws {
        let bench = try DragBench()
        defer { bench.tearDown() }
        let spot = FolderDropSpot(surface: .emptyFolder, folderID: bench.first)
        bench.add(0, FolderDropPlate(spot: spot, surface: .emptyFolder))
        bench.start(bench.source)
        bench.session.move(to: bench.point(0))
        #expect(bench.session.spotMark(spot).light == .takes("Drop here to move"))
        bench.session.drop(at: bench.point(0))
        #expect(try bench.folderOfMeeting() == bench.first)
        let page = try dragSource("folders-page.swift")
        #expect(page.contains("FolderDropSpot(surface: .emptyFolder, folderID: folderID)"))
        #expect(page.contains("FolderDropPlate(spot: spot, surface: .emptyFolder)"))
    }

    @Test("a meeting over a sidebar folder lights it and drops there")
    func sidebarDrop() throws {
        let bench = try DragBench()
        defer { bench.tearDown() }
        let spot = FolderDropSpot(surface: .sidebar, folderID: bench.second)
        bench.add(0, FolderDropPlate(spot: spot, surface: .sidebar))
        bench.start(bench.source)
        bench.session.move(to: bench.point(0))
        #expect(bench.session.spotMark(spot).light == .takes("Drop here to move"))
        bench.session.drop(at: bench.point(0))
        #expect(try bench.folderOfMeeting() == bench.second)
        let sidebar = try dragSource("design-system/organisms/sidebar-view.swift")
        #expect(sidebar.contains("FolderDropSpot(surface: .sidebar, folderID: id)"))
        #expect(sidebar.contains(".folderDropPlate(session: appState.folderDrag)"))
    }

    @Test("a folder over a folder at another level refuses in words and stores nothing")
    func folderOtherLevel() throws {
        let bench = try DragBench()
        defer { bench.tearDown() }
        let nested = try bench.fixture.store.createFolder(name: "Nested", parentID: bench.second)
        bench.fixture.controller.syncAppState()
        let before = bench.fixture.appState.folders.map(\.id)
        bench.add(0, bench.plate(nested))
        bench.start(.folder(bench.first))
        bench.session.move(to: bench.point(0))
        #expect(bench.light(nested) == .refuses("Same level only"))
        bench.session.drop(at: bench.point(0))
        #expect(bench.fixture.appState.folders.map(\.id) == before)
        #expect(bench.fixture.appState.filingNotice == nil)
        #expect(bench.spoken.last == "Only folders at the same level can swap places")
    }
}
