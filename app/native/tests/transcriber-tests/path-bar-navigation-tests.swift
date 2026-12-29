// ───────────────────────────────────────────────────────────────
// MODULE: Path Bar Navigation Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

/// Clicks the parts of the path in the whole dashboard and reads where the app is afterwards.
/// Reading the titles of the parts alone would pass on a path that opens a menu or does nothing,
/// so every test here sends the mouse events a person's click sends.
@MainActor
@Suite("Path bar navigation", .serialized)
struct PathBarNavigationTests {
    // MARK: - 1. FIXTURE

    private static let clients = "Synthetic clients"
    private static let workshops = "Workshops"
    private static let older = "Older workshop review"
    private static let newer = "Newer workshop review"
    private static let loose = "Loose planning call"
    private static let guest = "Robin Vale"

    @MainActor
    private final class Page {
        let controller: TranscriberController
        let support: URL
        let window: NSWindow
        let host: NSView
        let clientsID: Int64
        let workshopsID: Int64
        let olderID: Int64
        let newerID: Int64
        let looseID: Int64

        var state: AppState { controller.appState }
        var databaseURL: URL { support.appendingPathComponent("transcriber.db") }

        init(width: CGFloat = 1225, clients: String = PathBarNavigationTests.clients,
             workshops: String = PathBarNavigationTests.workshops, filling: Int = 0,
             prepare: (Page) -> Void = { _ in }) throws {
            support = FileManager.default.temporaryDirectory
                .appendingPathComponent("transcriber-path-bar-\(UUID().uuidString)", isDirectory: true)
            let library = try SampleLibrary.make(support: support, vault: TestCredentialVault.forDirectory(support))
            controller = library.controller
            let store = library.store
            clientsID = try store.createFolder(name: clients)
            workshopsID = try store.createFolder(name: workshops, parentID: clientsID)
            func insert(_ title: String, hoursAgo: Double, folderID: Int64?) throws -> Int64 {
                let start = Date().addingTimeInterval(-hoursAgo * 3_600)
                return try store.insertMeeting(
                    title: title, calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(1_200),
                    rawTranscript: "", formattedNotes: "", micAudioPath: nil, systemAudioPath: nil, folderID: folderID)
            }
            olderID = try insert(PathBarNavigationTests.older, hoursAgo: 0.2, folderID: workshopsID)
            newerID = try insert(PathBarNavigationTests.newer, hoursAgo: 0.1, folderID: workshopsID)
            looseID = try insert(PathBarNavigationTests.loose, hoursAgo: 0.3, folderID: nil)
            // Enough rows in both folders that each list runs well past the window.
            for index in 0..<filling {
                for folder in [clientsID, workshopsID] {
                    _ = try insert("Filler \(index)", hoursAgo: 1 + Double(index), folderID: folder)
                }
            }
            try store.attachMeetingParticipant(meetingID: olderID, participant: MeetingParticipantDraft(
                participantIdentifier: "contact:path-bar-guest", displayName: PathBarNavigationTests.guest, emailAddress: nil))
            controller.appState.selectedTab = .meetings
            controller.syncAppState()
            controller.openFolderBrowser(.all)
            NSApp.accessibilitySetValue(true, forAttribute: NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface"))
            let hosting = NSHostingView(rootView: DashboardRootView(appState: library.controller.appState,
                                                                    controller: library.controller,
                                                                    sidebarPresentation: makeSidebarPresentation()))
            hosting.sizingOptions = []
            host = hosting
            window = NSWindow(contentRect: NSRect(x: 120, y: 80, width: width, height: 800),
                              styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                              backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            // The main window's own titlebar, since an opened meeting draws its path underneath it.
            window.titlebarAppearsTransparent = true
            window.titlebarSeparatorStyle = .none
            window.titleVisibility = .hidden
            window.appearance = NSAppearance(named: .darkAqua)
            window.contentView = hosting
            prepare(self)
            // SwiftUI answers a synthetic click only in a window the WindowServer holds. This one is
            // fully transparent and lets every pointer event through.
            TranscriberHeadlessPresentationOrderInTransparent(window)
        }

        func close() {
            TranscriberMenuPanelHost.shared.close(notify: false)
            window.contentView = nil
            window.close()
            try? FileManager.default.removeItem(at: support)
        }

        /// Lets the page lay out and answer. It waits four rounds at least, so a change a click or
        /// key started has begun, then stops once the path row, the place, the chosen row, the
        /// list's scroll and the Menu panel stood still for three rounds in a row. It never waits
        /// longer than `rounds`, the fixed wait it replaces.
        func settle(_ rounds: Int = 12) async {
            var last = ""
            var still = 0
            for round in 0..<rounds {
                host.layoutSubtreeIfNeeded()
                await Task.yield()
                try? await Task.sleep(for: .milliseconds(25))
                guard round >= 3 else { continue }
                let mark = quietMark
                still = mark == last ? still + 1 : 0
                last = mark
                if still >= 3 { return }
            }
        }

        /// What the tests read after a settle, in one line.
        private var quietMark: String {
            let parts = row
            let words = parts.map { $0.label ?? $0.value ?? "" }
            let edges = parts.map { Self.frame($0) }
            return "\(words) \(edges) \(state.meetingsNavigationState) \(state.folderBrowserLocation) "
                + "\(String(describing: state.foldersPage.chosen)) \(state.foldersPage.open.map { "\($0 ?? -1)" }.sorted()) "
                + "\(TranscriberMenuPanelHost.shared.isOpen) \(listOffset ?? -1)"
        }

        /// Waits until the page answers yes. The deadline is generous because a loaded machine lays
        /// the dashboard out late, and that must lengthen the wait and never fail the test.
        func reaches(_ condition: () -> Bool) async -> Bool {
            for _ in 0..<200 {
                if condition() { return true }
                await settle(2)
            }
            return condition()
        }

        // MARK: Reading the row

        private var nodes: [RenderedAccessibilityNode] { RenderedAccessibilityNode.all(host) }

        static func frame(_ node: RenderedAccessibilityNode) -> CGRect {
            let selector = NSSelectorFromString("accessibilityFrame")
            guard node.node.responds(to: selector) else { return .null }
            let method = unsafeBitCast(node.node.method(for: selector), to: (@convention(c) (AnyObject, Selector) -> CGRect).self)
            return method(node.node, selector)
        }

        /// The parts drawn in the path row, left to right: everything beside the Forward chevron.
        var row: [RenderedAccessibilityNode] {
            guard let forward = nodes.first(where: { $0.label == "Forward" && $0.role == "AXButton" }) else { return [] }
            let edge = Self.frame(forward)
            return nodes.filter {
                let frame = Self.frame($0)
                return !frame.isNull && frame.height < 40 && abs(frame.midY - edge.midY) < 6 && frame.minX >= edge.maxX - 1
                    && !($0.label ?? $0.value ?? "").isEmpty
            }
        }

        /// The part that names a place, whether it reads as the bare name or as "Open <name>".
        func part(_ title: String) -> RenderedAccessibilityNode? {
            row.first { [title, "Open \(title)"].contains($0.label ?? $0.value ?? "") }
        }

        func click(_ node: RenderedAccessibilityNode) async {
            let frame = window.convertFromScreen(Self.frame(node))
            await click(at: NSPoint(x: frame.midX, y: frame.midY))
        }

        func click(at point: NSPoint) async {
            for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                if let event = NSEvent.mouseEvent(
                    with: type, location: point, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                    windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1
                ) { window.sendEvent(event) }
            }
            await settle()
        }

        /// Clicks a part of the path: directly when the row draws it, and through the fold's list
        /// when the row folds the part whole, as a person would.
        func clickPart(_ title: String) async throws {
            _ = await reaches { part(title) != nil || row.contains { ($0.label ?? "").hasPrefix("Hidden path parts:") } }
            if let part = part(title) {
                await click(part)
                return
            }
            let fold = try #require(row.first { ($0.label ?? "").hasPrefix("Hidden path parts:") },
                                    "no part \(title) and no fold in \(row.map { $0.label ?? $0.value ?? "" })")
            await click(fold)
            let panel = try #require(TranscriberMenuPanelHost.shared.window?.contentView, "the fold opened no list")
            #expect(RenderedAccessibilityNode.all(panel).contains { ($0.label ?? "").contains(title) && $0.press() })
            await settle()
        }

        /// Moves the pointer over a part and leaves it there.
        func point(at node: RenderedAccessibilityNode) async {
            let frame = window.convertFromScreen(Self.frame(node))
            let point = NSPoint(x: frame.midX, y: frame.midY)
            window.acceptsMouseMovedEvents = true
            let time = ProcessInfo.processInfo.systemUptime
            for area in host.trackingAreas {
                if let event = NSEvent.enterExitEvent(
                    with: .mouseEntered, location: point, modifierFlags: [], timestamp: time,
                    windowNumber: window.windowNumber, context: nil, eventNumber: 0,
                    trackingNumber: Int(bitPattern: ObjectIdentifier(area)), userData: nil
                ) { host.mouseEntered(with: event) }
            }
            if let event = NSEvent.mouseEvent(
                with: .mouseMoved, location: point, modifierFlags: [], timestamp: time,
                windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 0, pressure: 0
            ) {
                host.mouseMoved(with: event)
                window.sendEvent(event)
            }
            await settle()
        }

        /// The pixels of the path row alone, so a blinking caret in the search field is no change.
        func rowPicture() -> Data? {
            let frames = row.map { window.convertFromScreen(Self.frame($0)) }
            guard let first = frames.first else { return nil }
            let area = host.convert(frames.dropFirst().reduce(first) { $0.union($1) }.insetBy(dx: 0, dy: -4), from: nil)
            guard let bitmap = host.bitmapImageRepForCachingDisplay(in: area) else { return nil }
            host.cacheDisplay(in: area, to: bitmap)
            return bitmap.representation(using: .png, properties: [:])
        }

        /// Where each part starts and ends, in the order of the row.
        var rowEdges: [CGFloat] { row.flatMap { [Self.frame($0).minX, Self.frame($0).maxX] } }

        /// True when a tree row of the one page carries the meeting. Week blocks stand
        /// outside the tree, so a tree row is read by its spoken level instead.
        func treeLists(_ meeting: String) -> Bool {
            let path = Set(row.map { ObjectIdentifier($0.node) })
            return nodes.contains {
                !path.contains(ObjectIdentifier($0.node))
                    && ($0.label ?? "").hasPrefix(meeting) && ($0.label ?? "").contains(", level")
            }
        }

        /// True when the page draws the text anywhere outside the path row.
        func shows(_ text: String) -> Bool {
            let path = Set(row.map { ObjectIdentifier($0.node) })
            return nodes.contains { node in
                !path.contains(ObjectIdentifier(node.node)) && node.text.contains { $0.contains(text) }
            }
        }

        /// True when the page has a row of its own for a meeting. A folder names its newest meeting too,
        /// but behind the folder's name.
        func lists(_ meeting: String) -> Bool {
            let path = Set(row.map { ObjectIdentifier($0.node) })
            return nodes.contains { !path.contains(ObjectIdentifier($0.node)) && ($0.label ?? "").hasPrefix(meeting) }
        }

        /// The scroll view with the most hidden below its edge, which is the filled list.
        var list: NSScrollView? {
            func scrolls(_ view: NSView) -> [NSScrollView] {
                ((view as? NSScrollView).map { [$0] } ?? []) + view.subviews.flatMap(scrolls)
            }
            func hidden(_ view: NSScrollView) -> CGFloat {
                (view.documentView?.bounds.height ?? 0) - view.contentView.bounds.height
            }
            return scrolls(host).filter { hidden($0) > 400 }.max { hidden($0) < hidden($1) }
        }

        /// How far the filled list stands below its top, nil without one.
        var listOffset: CGFloat? { list.map { ZoomScrollRecord.topOffset($0) } }

        /// Scrolls the filled list down as the wheel does, which leaves the selected row alone.
        func scrollListDown() async throws {
            #expect(await reaches { list != nil })
            let view = try #require(list, "no list long enough to scroll")
            #expect(try #require(view.documentView).isFlipped)
            view.contentView.scroll(to: NSPoint(x: view.contentView.bounds.minX, y: 300))
            view.reflectScrolledClipView(view.contentView)
            await settle()
            #expect((listOffset ?? 0) > 200)
        }

        /// Clicks a control of the page by its VoiceOver name.
        func clickControl(_ label: String) async throws {
            _ = await reaches { nodes.contains { $0.label == label && Self.frame($0).height > 0 } }
            await click(try #require(nodes.first { $0.label == label && Self.frame($0).height > 0 }, "no control \(label)"))
        }

        /// Runs a row of the open Menu panel.
        func pick(_ title: String) async throws {
            #expect(await reaches { TranscriberMenuPanelHost.shared.isOpen })
            let panel = try #require(TranscriberMenuPanelHost.shared.window?.contentView, "no open menu")
            let row = RenderedAccessibilityNode.all(panel).first { ($0.label ?? "").contains(title) && $0.role != "AXStaticText" }
            #expect(try #require(row, "no menu row \(title)").press())
            await settle()
        }

        /// The page's search field, the only field these pages let a person type in.
        var searchField: NSTextField? {
            func fields(_ view: NSView) -> [NSTextField] {
                ((view as? NSTextField).map { [$0] } ?? []) + view.subviews.flatMap(fields)
            }
            return fields(host).first { $0.isEditable }
        }

        /// Types into the search field through its field editor.
        func search(_ text: String) async throws {
            let field = try #require(searchField, "no search field")
            window.makeFirstResponder(field)
            let editor = try #require(field.currentEditor() as? NSTextView)
            editor.insertText(text, replacementRange: editor.selectedRange())
            await settle()
        }

        /// One press of the down arrow, which chooses the first row of a page at rest.
        func arrowDown() async throws {
            NSApp.sendEvent(try #require(NSEvent.keyEvent(
                with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: window.windowNumber,
                context: nil, characters: "\u{F701}", charactersIgnoringModifiers: "\u{F701}", isARepeat: false,
                keyCode: 125)))
            await settle()
        }

        /// Arrow presses until the path carries the named meeting as its chosen part.
        func arrowDown(untilPart title: String) async throws {
            for _ in 0..<24 where part(title) == nil { try await arrowDown() }
        }

        /// One press of Return, which activates the row the arrows chose.
        func activate() async throws {
            NSApp.sendEvent(try #require(NSEvent.keyEvent(
                with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: window.windowNumber,
                context: nil, characters: "\r", charactersIgnoringModifiers: "\r", isARepeat: false,
                keyCode: 36)))
            await settle()
        }

        /// The enclosing folder key, Command-Up, which opens the folder above the place.
        func enclosing() async throws {
            NSApp.sendEvent(try #require(NSEvent.keyEvent(
                with: .keyDown, location: .zero, modifierFlags: .command, timestamp: 0, windowNumber: window.windowNumber,
                context: nil, characters: "\u{F700}", charactersIgnoringModifiers: "\u{F700}", isARepeat: false,
                keyCode: 126)))
            await settle()
        }
    }

    private func open(width: CGFloat = 1225, clients: String = PathBarNavigationTests.clients,
                      workshops: String = PathBarNavigationTests.workshops, filling: Int = 0,
                      prepare: (Page) -> Void = { _ in }) async throws -> Page {
        let page = try Page(width: width, clients: clients, workshops: workshops, filling: filling, prepare: prepare)
        _ = await page.reaches { !page.row.isEmpty }
        await page.settle(24)
        return page
    }

    // MARK: - 1b. ROW PLAN

    @Test("The path folds its middle parts and keeps the current place whole before the model chip shortens, and the controls keep their width")
    func rowPlanKeepsWholeWordsFirst() {
        let ideal = TranscriberPathRowPlan.plan(available: nil, pathFull: 300, pathMinimal: 180,
                                                controlsFull: 260, controlsMinimum: 120, spacing: 4)
        #expect(ideal.path == 300 && ideal.controls == 260)
        let fullControls = TranscriberPathRowPlan.plan(available: 700, pathFull: 300, pathMinimal: 180,
                                                       controlsFull: 260, controlsMinimum: 120, spacing: 4)
        #expect(fullControls.controls == 260 && fullControls.path >= 180)
        // Room runs out with the full model chip first: the path folds its middle parts while the
        // controls stay whole and the minimal trail still carries the current place.
        let foldedMiddle = TranscriberPathRowPlan.plan(available: 400, pathFull: 300, pathMinimal: 180,
                                                       controlsFull: 260, controlsMinimum: 120, spacing: 4)
        #expect(foldedMiddle.path == 180 && foldedMiddle.controls == 216)
        // Then the controls shrink, the model chip takes its short name, while the place stays.
        let foldedChip = TranscriberPathRowPlan.plan(available: 310, pathFull: 300, pathMinimal: 180,
                                                     controlsFull: 260, controlsMinimum: 120, spacing: 4)
        #expect(foldedChip.path == 180 && foldedChip.controls == 126)
        // With no room left for the view switch the plan offers the path less than its narrowest
        // whole trail, and the row answers by folding a whole part rather than cutting a word.
        let truncatedCurrent = TranscriberPathRowPlan.plan(available: 280, pathFull: 300, pathMinimal: 180,
                                                           controlsFull: 260, controlsMinimum: 120, spacing: 4)
        #expect(truncatedCurrent.path == 156 && truncatedCurrent.controls == 120)
    }

    /// Guards a crumb that shortened its word to fit, where the row folds the part whole instead.
    /// Only the current part may shorten, and only in the narrowest forms.
    @Test("A crumb that does not fit leaves whole into the fold, and only the current one may shorten")
    func crumbFoldsWholeInsteadOfCutting() throws {
        let sources = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app")
        let source = try String(contentsOf: sources.appendingPathComponent("design-system/organisms/path-bar.swift"),
                                encoding: .utf8)
        // Every part keeps its true width, so a fit is never bought with a shortened word.
        #expect(source.contains(".fixedSize(horizontal: true, vertical: false)"))
        #expect(source.components(separatedBy: ".truncationMode(.tail)").count == 2)
        #expect(!source.contains("allowsTruncation"))
        // No form folds the current part away into a bare row of dots.
        #expect(!source.contains("fold(crumbs)"))
        #expect(source.contains("shrinks: isLast && shrinksCurrent"))
    }

    @Test("A row too narrow for the current part still names the place")
    @MainActor
    func narrowRowNamesThePlace() async {
        let title = "All meetings of the synthetic library"
        let bar = TranscriberPathBar(
            crumbs: [FolderBrowserCrumb(kind: .all, title: title, symbol: "person.wave.2",
                                        isLocation: true, hasMenu: false)],
            meta: "", onOpen: { _ in }, onBack: {}, onForward: {}, menuSections: { _ in [] },
            controls: { EmptyView() })
        let probe = RenderedViewProbe(bar, width: 180, height: 60)
        await probe.settle()
        defer { probe.close() }
        #expect(probe.strings.contains { $0.contains(title) })
        #expect(!probe.nodes.contains { ($0.label ?? "").hasPrefix("Hidden path parts:") })
    }

    @Test("A shortened place keeps at least three letters and the dots, also with the glyph gone")
    @MainActor
    func tightestRowNamesThePlace() async {
        #expect(FolderBrowserCrumbLabel.floorName("All meetings") == "All…")
        #expect(FolderBrowserCrumbLabel.floorName("Team") == "Team")
        let title = "All meetings of the synthetic library"
        let bar = TranscriberPathBar(
            crumbs: [FolderBrowserCrumb(kind: .all, title: title, symbol: "person.wave.2",
                                        isLocation: true, hasMenu: false)],
            meta: "", onOpen: { _ in }, onBack: {}, onForward: {}, menuSections: { _ in [] },
            controls: { EmptyView() })
        // The chevrons and insets take about 87 points, which leaves no room for the glyph.
        let probe = RenderedViewProbe(bar, width: 122, height: 60)
        await probe.settle()
        defer { probe.close() }
        #expect(probe.strings.contains { $0.contains(title) })
    }

    // MARK: - 2. CLICKS

    @Test("A click on a part opens its place without the old selection")
    func allMeetingsDropsSelection() async throws {
        let page = try await open { $0.controller.openFolderBrowser(.folder($0.workshopsID)) }
        defer { page.close() }
        for _ in 0..<8 where page.state.foldersPage.chosen != .meeting(page.olderID) {
            try await page.arrowDown()
        }
        #expect(page.state.foldersPage.chosen == .meeting(page.olderID))
        page.controller.showMeetingDocument(id: page.olderID)
        await page.settle(20)
        try await page.clickPart(Self.clients)
        #expect(await page.reaches { page.state.folderBrowserLocation == .folder(page.clientsID) })
        // No meeting stands chosen in the new place, whichever row the arrows chose.
        #expect(page.state.foldersPage.chosen == nil)
        #expect(await page.reaches { page.part(Self.older) == nil && page.part(Self.newer) == nil })
    }

    @Test("The enclosing key chooses the folder above the row")
    func selectedFolder() async throws {
        let page = try await open()
        defer { page.close() }
        // Walk to Workshops and open it in place with Return, then down to its older meeting.
        for _ in 0..<12 where page.state.foldersPage.chosen != .folder(page.workshopsID) {
            try await page.arrowDown()
        }
        #expect(page.state.foldersPage.chosen == .folder(page.workshopsID))
        try await page.activate()
        #expect(page.state.foldersPage.open.contains(page.workshopsID))
        for _ in 0..<12 where page.state.foldersPage.chosen != .meeting(page.olderID) {
            try await page.arrowDown()
        }
        #expect(page.state.foldersPage.chosen == .meeting(page.olderID))
        // Command-Up chooses the folder above, and again the one above that, in the same place.
        try await page.enclosing()
        #expect(await page.reaches { page.state.foldersPage.chosen == .folder(page.workshopsID) })
        try await page.enclosing()
        #expect(await page.reaches { page.state.foldersPage.chosen == .folder(page.clientsID) })
        #expect(page.state.foldersPage.scope == .all)
    }

    @Test("On an opened meeting the root opens the library root and each folder its own page")
    func openedMeeting() async throws {
        let page = try await open()
        defer { page.close() }
        page.controller.showMeetingDocument(id: page.olderID)
        await page.settle(20)
        try await page.clickPart(Self.clients)
        #expect(await page.reaches { page.state.meetingsNavigationState == .folders })
        #expect(await page.reaches { page.state.folderBrowserLocation == .folder(page.clientsID) })
        page.controller.stepPage(forward: false)
        await page.settle(20)
        #expect(await page.reaches { page.state.meetingsNavigationState == .document(page.olderID) })
        try await page.clickPart("Meetings")
        #expect(await page.reaches { page.state.meetingsNavigationState == .folders })
        #expect(await page.reaches { page.state.folderBrowserLocation == .library })
        page.controller.stepPage(forward: false)
        await page.settle(20)
        #expect(await page.reaches { page.state.meetingsNavigationState == .document(page.olderID) })
    }

    @Test("Leaving an opened meeting through its folder drops the row that was selected")
    func openedMeetingDropsSelection() async throws {
        let page = try await open { $0.controller.openFolderBrowser(.folder($0.workshopsID)) }
        defer { page.close() }
        for _ in 0..<8 where page.state.foldersPage.chosen != .meeting(page.olderID) {
            try await page.arrowDown()
        }
        #expect(page.state.foldersPage.chosen == .meeting(page.olderID))
        page.controller.showMeetingDocument(id: page.olderID)
        await page.settle(20)
        try await page.clickPart(Self.workshops)
        #expect(await page.reaches { page.state.folderBrowserLocation == .folder(page.workshopsID) })
        #expect(page.state.foldersPage.chosen == nil)
        #expect(await page.reaches { page.part(Self.older) == nil })
        #expect(await page.reaches { page.treeLists(Self.newer) })
    }

    // MARK: - One history

    @Test("The mouse, the swipe and the arrows walk one history, whichever of them moved last")
    func oneHistory() async throws {
        let page = try await open()
        defer { page.close() }
        page.controller.openFolderBrowser(.folder(page.clientsID))
        await page.settle()
        page.controller.openFolderBrowser(.folder(page.workshopsID))
        await page.settle()
        page.controller.stepPage(forward: false)
        await page.settle()
        #expect(await page.reaches { page.state.folderBrowserLocation == .folder(page.clientsID) })
        page.controller.performPageHistoryAction(.pageBack)
        await page.settle()
        #expect(await page.reaches { page.state.folderBrowserLocation == .all })
        page.controller.performPageHistoryAction(.pageForward)
        await page.settle()
        page.controller.stepPage(forward: true)
        await page.settle()
        #expect(await page.reaches { page.state.folderBrowserLocation == .folder(page.workshopsID) })
        // Pages outside Meetings take the same step, Insights by its own Back too.
        page.state.selectedTab = .people
        await page.settle()
        page.controller.performPageHistoryAction(.pageBack)
        await page.settle()
        #expect(page.state.selectedTab == .meetings)
        page.controller.openInsights(section: .words)
        await page.settle()
        page.controller.closeInsights()
        await page.settle()
        #expect(page.state.selectedTab == .meetings)
        #expect(page.state.pageVisits.forward.last?.tab == .insights)
        // In Settings the sections come first, then the page before it.
        page.state.settingsSectionHistory = SettingsSectionHistory()
        page.state.selectedTab = .settings
        await page.settle()
        page.state.selectedSettingsTab = .models
        page.controller.performPageHistoryAction(.settingsBack)
        await page.settle()
        #expect(page.state.selectedTab == .settings && page.state.selectedSettingsTab != .models)
        page.controller.performPageHistoryAction(.settingsBack)
        await page.settle()
        #expect(page.state.selectedTab == .meetings)
    }

    @Test("Back skips a deleted meeting and a deleted folder, and never opens an empty page")
    func backSkipsWhatIsGone() async throws {
        let page = try await open()
        defer { page.close() }
        page.controller.openFolderBrowser(.folder(page.workshopsID))
        await page.settle()
        page.controller.openFolderBrowser(.unfiled)
        await page.settle()
        page.controller.showMeetingDocument(id: page.looseID)
        await page.settle(20)
        page.controller.deleteMeeting(id: page.looseID)
        await page.settle(20)
        #expect(page.state.meetingsNavigationState == .browser)
        page.controller.deleteFolder(id: page.workshopsID)
        await page.settle(20)
        page.controller.stepPage(forward: false)
        await page.settle(20)
        // No visit still opens the deleted meeting or the deleted folder.
        #expect(!page.state.pageVisits.all.contains {
            $0.page == .document(page.looseID) || $0.location.folderID == page.workshopsID
        })
        #expect(page.state.folderBrowserLocation == .unfiled,
                "Back landed on \(page.state.folderBrowserLocation), not the surviving Unfiled visit")
        #expect(!page.state.showsMeetingDocument)
        // A meeting the lists leave out is not gone.
        page.controller.showMeetingDocument(id: page.olderID)
        await page.settle(20)
        page.state.folderBrowserMeetings = []
        page.controller.openFolderBrowser(.library)
        await page.settle()
        page.controller.stepPage(forward: false)
        await page.settle(20)
        #expect(page.state.meetingsNavigationState == .document(page.olderID))
    }

    @Test("A meeting that opened first goes back to its list, and one from a chat goes back to the chat")
    func backFromAFirstMeetingAndAChatSource() async throws {
        let page = try await open { $0.controller.showMeetingDocument(id: $0.olderID) }
        defer { page.close() }
        defer { page.controller.closeMeetingChatWindow() }
        #expect(page.state.pageVisits.back.isEmpty)
        #expect(page.state.canStepBack)
        page.controller.stepPage(forward: false)
        await page.settle(20)
        #expect(await page.reaches { page.state.meetingsNavigationState == .folders })
        #expect(page.state.selectedTab == .meetings && !page.state.canStepBack)
        page.controller.stepPage(forward: true)
        await page.settle(20)
        #expect(page.state.meetingsNavigationState == .document(page.olderID))
        let evidence = try MeetingChatRetrieval(databaseURL: page.databaseURL)
            .retrieve(question: "planning", scope: .init())
        let citation = try #require(evidence.passages.first?.citation)
        for back in [{ page.controller.stepPage(forward: false) }, { page.controller.performPageHistoryAction(.pageBack) }] {
            page.controller.closeMeetingChatWindow()
            page.controller.showMeetingChatSource(.init(citation: citation, sessionID: UUID()))
            await page.settle(20)
            #expect(page.state.meetingChatDocumentTarget != nil)
            back()
            #expect(page.state.meetingChatDocumentTarget == nil)
            #expect(page.controller.isChatWindowShowing)
            #expect(page.state.meetingsNavigationState == .document(citation.meetingID))
        }
    }

    @Test("Under an open search or meeting reminder no key changes the page, and Command-N waits too")
    func coveredPageKeepsStill() async throws {
        let page = try await open()
        defer { page.close() }
        page.controller.openFolderBrowser(.folder(page.clientsID))
        await page.settle()
        func press(_ key: String, code: UInt16) throws {
            let event = try #require(NSEvent.keyEvent(
                with: .keyDown, location: .zero, modifierFlags: .command, timestamp: 0, windowNumber: page.window.windowNumber,
                context: nil, characters: key, charactersIgnoringModifiers: key, isARepeat: false, keyCode: code))
            _ = page.window.performKeyEquivalent(with: event)
        }
        let now = Date()
        let due = UnifiedCalendarEvent(id: "path-bar-due", title: "Synthetic due meeting", startDate: now.addingTimeInterval(30),
                                       endDate: now.addingTimeInterval(1_800), isAllDay: false, source: .eventKit,
                                       meetingURL: nil, attendees: [])
        let candidate = try #require(MeetingNowLogic.candidate(events: [due], now: now,
                                                               leadTime: MeetingNowLeadTime.oneMinute.seconds))
        for cover in [{ page.state.globalSearchPresented = true }, { page.state.meetingNowOverlay = candidate }] {
            cover()
            #expect(page.state.isPageCovered)
            await page.settle()
            try press("[", code: 33)
            page.controller.performPageHistoryAction(.pageBack)
            await page.settle()
            #expect(page.state.folderBrowserLocation == .folder(page.clientsID))
            page.state.globalSearchPresented = false
            page.state.meetingNowOverlay = nil
            await page.settle()
        }
        // The same key steps back once nothing covers the page, so the presses above did arrive.
        try press("[", code: 33)
        #expect(await page.reaches { page.state.folderBrowserLocation == .all })
        // A press of Command-N would start a real recording here, so its rule is read.
        let source = try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/dashboard-root-view.swift"), encoding: .utf8)
        let start = try #require(source.range(of: ".keyboardShortcut(\"n\", modifiers: .command)"))
        #expect(source[start.upperBound...].prefix(160).contains("|| appState.isPageCovered)"))
    }

    @Test("The folded middle lists the hidden parts, and each one goes to its place")
    func foldedMiddle() async throws {
        let clients = "Synthetic clients with a folder name so long that the row runs out of room beside its figures"
        let workshops = "Workshops with another folder name so long that the row runs out of room beside its figures"
        let page = try await open(clients: clients, workshops: workshops) {
            $0.controller.openFolderBrowser(.folder($0.workshopsID))
        }
        defer { page.close() }
        page.controller.showMeetingDocument(id: page.olderID)
        await page.settle(20)
        // The middle crumbs fold into one control, and picking a hidden part opens its place.
        #expect(await page.reaches {
            page.part(clients) != nil || page.row.first { ($0.label ?? "").contains("idden") } != nil
        })
        try await page.clickPart(clients)
        #expect(await page.reaches { page.state.folderBrowserLocation == .folder(page.clientsID) })
    }

    @Test("The narrow meeting page has the same clickable path")
    func narrowPage() async throws {
        let page = try await open(width: 760) { $0.controller.openFolderBrowser(.folder($0.workshopsID)) }
        defer { page.close() }
        page.controller.showMeetingDocument(id: page.olderID)
        await page.settle(20)
        try await page.clickPart(Self.clients)
        #expect(await page.reaches { page.state.folderBrowserLocation == .folder(page.clientsID) })
        #expect(page.state.foldersPage.scope == .folder(page.clientsID))
        page.controller.showMeetingDocument(id: page.newerID)
        await page.settle(20)
        try await page.clickPart("Meetings")
        #expect(await page.reaches { page.state.folderBrowserLocation == .library })
        // The root stands unscoped, with Unfiled and the top folders in its tree.
        #expect(page.state.foldersPage.scope == .all)
        #expect(await page.reaches { page.shows("Unfiled") && page.shows(Self.clients) })
    }

    @Test("Picking Unfiled in the Scope menu opens it at the top, without the row that was selected")
    func unfiled() async throws {
        let page = try await open()
        defer { page.close() }
        for _ in 0..<16 where page.state.foldersPage.chosen != .meeting(page.looseID) {
            try await page.arrowDown()
        }
        #expect(page.state.foldersPage.chosen == .meeting(page.looseID))
        page.controller.showMeetingDocument(id: page.looseID)
        await page.settle(20)
        try await page.clickPart("Meetings")
        #expect(await page.reaches { page.state.folderBrowserLocation == .library })
        #expect(page.state.foldersPage.chosen == nil)
        try await page.clickControl(MeetingsCopy.Controls.filterMeetings)
        try await page.pick("Unfiled")
        #expect(await page.reaches { page.state.folderBrowserLocation == .unfiled })
        #expect(page.state.foldersPage.chosen == nil)
        #expect(await page.reaches { page.part(Self.loose) == nil })
        #expect(await page.reaches { page.treeLists(Self.loose) })
    }

    // MARK: - 3. WHAT A CLICK LEAVES BEHIND

    @Test("A meeting opened from People goes to the library root or the folder, not back to People")
    func leavesPeople() async throws {
        let page = try await open()
        defer { page.close() }
        // People stands in the Filter menu of the reading bar.
        for part in ["Meetings", Self.clients] {
            try await page.clickControl(MeetingsCopy.Controls.filterMeetings)
            try await page.pick("People")
            #expect(await page.reaches { page.row.isEmpty })
            page.controller.showMeetingDocument(id: page.olderID)
            await page.settle(20)
            try await page.clickPart(part)
            #expect(await page.reaches { page.state.meetingsNavigationState == .folders })
            let place: MeetingsFolderLocation = part == "Meetings" ? .library : .folder(page.clientsID)
            #expect(await page.reaches { page.state.folderBrowserLocation == place }, "\(part) landed in People")
            #expect(await page.reaches { page.lists(Self.newer) }, "\(part) landed in People")
        }
    }

    @Test("A meeting opened from an activity feed goes to the place, not back to the feed")
    func leavesFeed() async throws {
        let page = try await open()
        defer { page.close() }
        page.state.meetingsActivity = .dictations
        // The feed draws its own path, Meetings then the scope on screen.
        #expect(await page.reaches { page.part("Dictations") != nil })
        page.controller.showMeetingDocument(id: page.olderID)
        await page.settle(20)
        try await page.clickPart(Self.workshops)
        #expect(await page.reaches { page.state.meetingsActivity == .meetings })
        #expect(await page.reaches { page.state.folderBrowserLocation == .folder(page.workshopsID) })
        #expect(await page.reaches { page.lists(Self.newer) })
    }

    @Test("A click on a part ends the search, so the place shows everything it holds")
    func leavesSearch() async throws {
        let page = try await open { $0.controller.openFolderBrowser(.folder($0.workshopsID)) }
        defer { page.close() }
        try await page.search("Older")
        #expect(await page.reaches { page.treeLists(Self.older) && !page.treeLists(Self.newer) })
        page.controller.showMeetingDocument(id: page.olderID)
        await page.settle(20)
        try await page.clickPart("Meetings")
        #expect(await page.reaches { page.state.folderBrowserLocation == .library })
        #expect(await page.reaches { page.searchField?.stringValue == "" })
        #expect(await page.reaches { page.shows("Unfiled") && page.shows(Self.clients) })
        page.controller.openFolderBrowser(.folder(page.workshopsID))
        await page.settle()
        try await page.search("Older")
        #expect(await page.reaches { !page.treeLists(Self.newer) })
        page.controller.showMeetingDocument(id: page.olderID)
        await page.settle(20)
        try await page.clickPart(Self.clients)
        #expect(await page.reaches { page.state.folderBrowserLocation == .folder(page.clientsID) })
        #expect(await page.reaches { page.searchField?.stringValue == "" })
    }

    @Test("A click on a part drops the person filter, so Meetings is the full list")
    func leavesPersonFilter() async throws {
        // The faces in the People column pick the filter, as they did on the cards.
        let page = try await open { $0.controller.openFolderBrowser(.folder($0.workshopsID)) }
        defer { page.close() }
        #expect(await page.reaches { page.treeLists(Self.older) })
        let chip = MeetingsCopy.Controls.removeFilter(Self.guest)
        let avatar = TranscriberAvatarStack.triggerID(meetingID: page.olderID, index: 0)
        // The faces carry their control on the row the person key acts on, so that row is
        // the selection first, as a person reaching its card by the keyboard does.
        try await page.search(Self.older)
        #expect(await page.reaches {
            TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == avatar }, in: page.window)
        })
        try await page.pick("Meetings with")
        #expect(await page.reaches { page.shows(chip) && page.treeLists(Self.older) && !page.treeLists(Self.newer) })
        page.controller.showMeetingDocument(id: page.olderID)
        await page.settle(20)
        try await page.clickPart("Meetings")
        #expect(await page.reaches { page.state.folderBrowserLocation == .library })
        #expect(await page.reaches { !page.shows(chip) })
    }

    // MARK: - 4. CARET

    @Test("A pick from the Scope menu opens its place and ends the search, like the caret did")
    func caret() async throws {
        let page = try await open { $0.controller.openFolderBrowser(.folder($0.workshopsID)) }
        defer { page.close() }
        try await page.search("Older")
        #expect(await page.reaches { !page.treeLists(Self.newer) })
        try await page.clickControl(MeetingsCopy.Controls.filterMeetings)
        try await page.pick(Self.clients)
        #expect(await page.reaches { page.state.folderBrowserLocation == .folder(page.clientsID) })
        #expect(await page.reaches { page.searchField?.stringValue == "" })
        #expect(page.state.foldersPage.scope == .folder(page.clientsID))
    }

    // MARK: - 5. POINTER

    @Test("Pointing at a part changes how it looks and moves nothing in the row")
    func pointingMovesNothing() async throws {
        let page = try await open { $0.controller.openFolderBrowser(.folder($0.workshopsID)) }
        defer { page.close() }
        page.controller.showMeetingDocument(id: page.olderID)
        await page.settle(20)
        // A loaded machine lays the row out late, so the resting row is read only once its edges
        // and pixels stood still for three reads in a row, at most four seconds.
        var still = 0
        var last = (page.rowEdges, page.rowPicture())
        for _ in 0..<80 where still < 3 {
            try? await Task.sleep(for: .milliseconds(50))
            let now = (page.rowEdges, page.rowPicture())
            still = now.0 == last.0 && now.1 == last.1 ? still + 1 : 0
            last = now
        }
        let edges = page.rowEdges
        let resting = page.rowPicture()
        #expect(edges.count > 6)
        _ = try #require(page.part("Meetings"))
        // A loaded machine can drop the first synthetic move, so the pointer is moved until it shows.
        // The part is read again each time: a row drawn again leaves an older node without a frame.
        for _ in 0..<20 where page.rowPicture() == resting {
            if let part = page.part("Meetings") { await page.point(at: part) }
        }
        // Without a visible change the pointer never reached the part and the edges prove nothing.
        #expect(page.rowPicture() != resting,
                "window shown \(page.window.isVisible), tracking areas \(page.host.trackingAreas.count), pointer \(NSEvent.mouseLocation)")
        #expect(page.rowEdges == edges)
    }

    // MARK: - 6. VOICEOVER

    @Test("VoiceOver hears where a part goes, and its press goes there")
    func voiceOver() async throws {
        let page = try await open { $0.controller.openFolderBrowser(.folder($0.workshopsID)) }
        defer { page.close() }
        page.controller.showMeetingDocument(id: page.olderID)
        await page.settle(20)
        let labels = page.row.compactMap(\.label)
        #expect(labels.contains("Open Meetings"))
        #expect(labels.contains("Open \(Self.clients)"))
        #expect(labels.contains("Open \(Self.workshops)"))
        #expect(!labels.contains("Open \(Self.older)"))
        #expect(page.row.contains { $0.label == "Open \(Self.clients)" && $0.press() })
        await page.settle()
        #expect(await page.reaches { page.state.folderBrowserLocation == .folder(page.clientsID) })
    }
}
