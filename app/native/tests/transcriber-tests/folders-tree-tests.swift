// ───────────────────────────────────────────────────────────────
// MODULE: Folders Tree Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

private var appRoot: URL {
    URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent()
}

private func appSource(_ relative: String) throws -> String {
    try String(contentsOf: appRoot.appendingPathComponent(relative), encoding: .utf8)
}

private func folder(_ id: Int64, _ name: String, parent: Int64? = nil) -> MeetingFolder {
    MeetingFolder(id: id, name: name, parentID: parent, createdAt: "2026-01-01T00:00:00Z")
}

@Suite("Folders tree")
struct FoldersTreeTests {
    private let folders = [
        MeetingFolder(id: 1, name: "Client projects", parentID: nil, createdAt: ""),
        MeetingFolder(id: 2, name: "Vantor", parentID: 1, createdAt: ""),
    ]

    private func meeting(_ id: Int64, _ day: Int, folder: Int64?) -> FolderMeetingRow {
        FolderMeetingRow(id: id, title: "Meeting \(id)", startTime: "2026-12-\(String(format: "%02d", day))T10:00:00",
                         durationSeconds: 60, folderID: folder)
    }

    private var meetings: [FolderMeetingRow] {
        (1...6).map { meeting(Int64($0), $0, folder: 1) } + [meeting(7, 7, folder: 2), meeting(8, 8, folder: nil)]
    }

    private func rows(_ state: FoldersPageState, query: String = "", sort: FolderSort? = nil) -> [FoldersTree.Row] {
        FoldersTree.rows(folders: folders, summaries: [], meetings: meetings, state: state, sort: sort, query: query)
    }

    @Test("a meeting's place counts the meetings of its folder, the held back ones too")
    func placeWithinFolder() {
        var state = FoldersPageState()
        state.open = [1]
        let shown = rows(state)
        let places = FoldersTree.positions(shown)
        let newest = shown.first { $0.meeting != nil && $0.parent == .folder(1) }!
        #expect(places[newest.item]?.index == 1)
        #expect(places[newest.item]?.count == 6, "two shown and four held back")
    }

    @Test("the last value of a row stands a cell inset inside its plate, and a row is as wide as its list")
    @MainActor
    func lastValueStandsInsideThePlate() {
        let layout = TranscriberFolderTreeRowLayout(
            gap: 8, horizontalInset: 8, trailingInset: TranscriberFolderTreeRowMetrics.trailingInset,
            trailing: [.init(width: 110, alignment: .trailing), .init(width: 50, alignment: .trailing)],
            intrinsicNameWidth: 200)
        let total: CGFloat = 900
        let widths = layout.columnWidths(totalWidth: total)
        let valueEnd = 8 + widths.reduce(0, +) + CGFloat(widths.count - 1) * 8
        #expect(total - TranscriberPageGrid.listPlateInset - valueEnd == TranscriberInlineTableMetrics.cellInset)
    }

    @Test("closed folders list Unfiled first, then the top folders")
    func closed() {
        #expect(rows(FoldersPageState()).map(\.item) == [.unfiled, .folder(1)])
    }

    @Test("an open folder shows its folders, its two newest meetings and a row for the older ones")
    func open() {
        let found = rows(FoldersPageState(open: [1]))
        #expect(found.map(\.item) == [.unfiled, .folder(1), .folder(2), .meeting(6), .meeting(5), .older(1)])
        #expect(found.map(\.depth) == [0, 0, 1, 1, 1, 1])
        #expect(found.last?.hiddenCount == 4)
        #expect(FoldersTree.olderTitle(1) == "Show 1 older meeting")
        #expect(FoldersTree.olderTitle(4) == "Show 4 older meetings")
    }

    @Test("showing the older meetings lists all of them and drops the row")
    func showsAll() {
        let found = rows(FoldersPageState(open: [1], showsAll: [1]))
        #expect(found.compactMap { $0.meeting?.id } == [6, 5, 4, 3, 2, 1])
        #expect(!found.contains { $0.item == .older(1) })
    }

    @Test("a search opens the folders that hold a match")
    func search() {
        let found = rows(FoldersPageState(), query: "Meeting 7")
        #expect(found.map(\.item) == [.folder(1), .folder(2), .meeting(7)])
        #expect(found.first?.isOpen == true)
        #expect(rows(FoldersPageState(), query: "nothing").isEmpty)
    }

    @Test("closing a folder moves a choice inside it up to the folder")
    func closing() {
        let state = FoldersPageState(open: [1, 2], chosen: .meeting(7))
        let next = FoldersTree.toggled(1, in: state, rows: rows(state))
        #expect(next.open == [2])
        #expect(next.chosen == .folder(1))
    }

    @Test("Left goes to the folder, then closes it, and Right opens it")
    func arrows() throws {
        let state = FoldersPageState(open: [1], chosen: .meeting(6))
        let list = rows(state)
        let row = try #require(list.first { $0.item == .meeting(6) })
        let up = try #require(FoldersTree.left(of: row, state: state, rows: list))
        #expect(up.chosen == .folder(1))
        let folder = try #require(list.first { $0.item == .folder(1) })
        let closed = try #require(FoldersTree.left(of: folder, state: up, rows: list))
        #expect(closed.open.isEmpty)
        let shut = try #require(rows(closed).first { $0.item == .folder(1) })
        #expect(FoldersTree.right(of: shut, state: closed, rows: rows(closed))?.open == [1])
    }

    @Test("revealing a folder opens it with the folders above it and chooses it")
    func reveal() {
        var state = FoldersPageState()
        state.reveal(2, folders: folders)
        #expect(state.open == [1, 2])
        #expect(state.chosen == .folder(2))
    }

    @Test("a meeting chosen from outside stands in the rows once its folder is revealed")
    func revealBringsMeetingIntoRows() {
        var state = FoldersPageState()
        state.reveal(2, folders: folders)
        state.chosen = .meeting(7)
        let found = rows(state)
        #expect(found.contains { $0.item == .meeting(7) })
        #expect(found.first { $0.item == .folder(1) }?.isOpen == true)
        #expect(state.reveals == 1)
    }

    @Test("a spoken folder and meeting name their parts and their level")
    func spoken() {
        #expect(FoldersTree.spoken(folder: "Vantor", count: 2, newest: "Today", isOpen: false, depth: 1)
            == "Vantor folder, 2 meetings, newest Today, closed, level 2")
        #expect(FoldersTree.spoken(meeting: "Review", marks: [], open: 2, people: ["Avery"],
                                   dateTime: "09.12.2026 9:53", length: "25m", depth: 0)
            == "Review, 2 open, Avery, 09.12.2026 9:53, 25m, level 1")
    }

    @Test("the preview leaves first, then the columns fold in their order")
    func folding() {
        let widths: [FoldersColumn: CGFloat] = [.tasks: 60, .people: 80, .dateTime: 138, .length: 60]
        func plan(_ page: CGFloat) -> FoldersPagePlan {
            FoldersPagePlan.plan(page: page, preview: 300, widths: widths, nameLeast: 200, gap: 8, insets: 40)
        }
        #expect(plan(920).showsPreview)
        #expect(!plan(700).showsPreview)
        #expect(plan(700).columns == FoldersColumn.allCases)
        #expect(plan(560).columns == [.name, .people, .dateTime, .length])
        #expect(plan(200).columns == [.name])
    }

    @Test("a tree row takes the menu step height")
    func rowHeightStep() {
        #expect(TranscriberFolderTreeRowMetrics.height == .sidebar)
        #expect(TranscriberFolderTreeRowMetrics.height.height == 28)
    }

    // Folder, meeting and older names share one type step here, and the rows stand one sidebar
    // step apart, editor row included.
    @Test("a row without tasks or people keeps every column in its place")
    @MainActor
    func emptyCellsKeepTheirColumn() {
        let keys: [FoldersColumn] = [.name, .tasks, .people, .dateTime, .length]
        let layout = TranscriberTableColumnLayout(
            columns: keys.map { TranscriberTableColumn(key: $0, title: $0.title, alignsTrailing: $0 != .name) },
            widths: [.name: rem(320), .tasks: rem(64), .people: rem(80), .dateTime: rem(140), .length: rem(56)])
        func width<People: View>(openTasks: Int, @ViewBuilder people: @escaping () -> People) -> CGFloat {
            NSHostingView(rootView: TranscriberFolderTreeRow(
                content: TranscriberFolderTreeRowContent(
                    kind: .meeting(glyph: .symbol("waveform")), depth: 1,
                    name: "Hiring plan", dateTime: "01.12.2026 14:30", length: "20m", openTasks: openTasks,
                    spoken: "Hiring plan spoken"),
                layout: layout, isSelected: false, onSelect: {}, onOpen: {}, onToggle: {},
                marks: { EmptyView() }, people: people, editor: EmptyView?.none)
                .fixedSize(horizontal: true, vertical: false)).fittingSize.width
        }
        let full = width(openTasks: 2) { Text("AQ") }
        #expect(full >= rem(660), "the full row must take all its columns, got \(full)")
        #expect(abs(width(openTasks: 0) { Text("AQ") } - full) <= 0.5)
        #expect(abs(width(openTasks: 2) { EmptyView() } - full) <= 0.5)
        #expect(abs(width(openTasks: 0) { EmptyView() } - full) <= 0.5)
    }

    @Test("folder, meeting and older names share one type step at the sidebar height")
    @MainActor
    func rowNamesShareOneStep() throws {
        let keys: [FoldersColumn] = [.name, .people, .dateTime, .length]
        let layout = TranscriberTableColumnLayout(
            columns: keys.map { TranscriberTableColumn(key: $0, title: $0.title, alignsTrailing: $0 != .name) },
            widths: [.name: rem(320), .people: rem(80), .dateTime: rem(140), .length: rem(56)])
        let probe = RenderedViewProbe(VStack(alignment: .leading, spacing: 0) {
            TranscriberFolderTreeRow(
                content: TranscriberFolderTreeRowContent(
                    kind: .folder(isOpen: true, symbol: .folderSimple), depth: 0,
                    name: "Client projects", count: 6, dateTime: "09.12.2026 9:53", length: "7h 26m",
                    spoken: "Client projects folder spoken"),
                layout: layout, isSelected: false, onSelect: {}, onOpen: {}, onToggle: {},
                marks: { EmptyView() }, people: { EmptyView() }, editor: EmptyView?.none)
            TranscriberFolderTreeRow(
                content: TranscriberFolderTreeRowContent(
                    kind: .meeting(glyph: .symbol("waveform")), depth: 1,
                    name: "Zorvane quarterly planning", dateTime: "09.12.2026 9:53", length: "25m", openTasks: 2,
                    spoken: "Zorvane quarterly planning spoken"),
                layout: layout, isSelected: true, onSelect: {}, onOpen: {}, onToggle: {},
                marks: { EmptyView() }, people: { Text("Person") }, editor: EmptyView?.none)
            TranscriberFolderTreeRow(
                content: TranscriberFolderTreeRowContent(
                    kind: .folder(isOpen: false, symbol: .folderSimple), depth: 1,
                    name: "New Folder", spoken: "New Folder spoken"),
                layout: layout, isSelected: false, onSelect: {}, onOpen: {}, onToggle: {},
                marks: { EmptyView() }, people: { EmptyView() }, editor: Text("New Folder"))
            TranscriberFolderTreeRow(
                content: TranscriberFolderTreeRowContent(
                    kind: .more, depth: 1, name: "Show 4 older meetings",
                    spoken: "Show 4 older meetings spoken"),
                layout: layout, isSelected: false, onSelect: {}, onOpen: {}, onToggle: {},
                marks: { EmptyView() }, people: { Text("Person") }, editor: EmptyView?.none)
        }
        .padding(TranscriberTheme.spacing12)
        .background(TranscriberTheme.backgroundBase), width: rem(640), height: rem(220))
        defer { probe.close() }
        // The name of each row as VoiceOver reads it, the element that carries the spoken label.
        // A row container can carry the same words whole when the name stands alone in it, so
        // the name element itself is the shortest of the matches, the same kind on every row.
        // The people cell of the meeting and older rows stands beside the name, as it does for
        // a meeting with people, and keeps the name element separate from its container.
        func nameNode(_ spoken: String) -> RenderedAccessibilityNode? {
            probe.nodes.filter { $0.label?.contains(spoken) == true }.min { $0.frame.height < $1.frame.height }
        }
        let folder = try #require(nameNode("Client projects folder spoken"))
        let meeting = try #require(nameNode("Zorvane quarterly planning spoken"))
        let more = try #require(nameNode("Show 4 older meetings spoken"))
        #expect(abs(folder.frame.height - meeting.frame.height) <= 1,
                "folder \(folder.frame) meeting \(meeting.frame)")
        #expect(abs(more.frame.height - meeting.frame.height) <= 1,
                "more \(more.frame) meeting \(meeting.frame)")
        #expect(abs(abs(meeting.frame.minY - folder.frame.minY) - rem(28)) <= 1,
                "folder \(folder.frame) meeting \(meeting.frame)")
        #expect(abs(abs(more.frame.minY - meeting.frame.minY) - rem(56)) <= 1,
                "meeting \(meeting.frame) more \(more.frame)")
    }

    @Test("an old stored view reads as no pick and keeps the sort of the Folders page")
    func storedValues() throws {
        var store = FolderBrowserStore()
        store = MeetingsFolderBrowserMemory.sortingFolders(store, by: FolderSort(key: .name, ascending: true))
        let decoded = MeetingsFolderBrowserMemory.decode(MeetingsFolderBrowserMemory.encode(store))
        #expect(decoded.foldersSort == FolderSort(key: .name, ascending: true))
        for view in ["icons", "list", "columns", "desk", "cards", "timeline"] {
            let stored = "{\"defaults\":{\"pickedView\":\"\(view)\",\"sort\":{\"key\":\"name\",\"ascending\":true},\"iconSize\":\"large\"},\"folders\":{}}"
            let page = MeetingsFolderBrowserMemory.decode(stored)
            #expect(page.defaults.sort == FolderSort(key: .name, ascending: true), "\(view)")
            let encoded = MeetingsFolderBrowserMemory.encode(page)
            #expect(!encoded.contains("pickedView") && !encoded.contains("iconSize"), "\(view)")
            #expect(encoded.contains("\"sort\""), "\(view)")
        }
        #expect(MeetingsFolderBrowserMemory.decode("cannot be read") == FolderBrowserStore())
    }

    @Test("one choice at a time over rows and week events")
    func oneChoiceAtATime() {
        var state = FoldersPageState(chosen: .meeting(7))
        state.chooseWeekEvent("week-event-1")
        #expect(state.chosen == nil)
        #expect(state.chosenWeekEvent == "week-event-1")
        state.choose(.folder(1))
        #expect(state.chosen == .folder(1))
        #expect(state.chosenWeekEvent == nil)
        state.chooseWeekEvent("week-event-2")
        state.clearChoice()
        #expect(state.chosen == nil)
        #expect(state.chosenWeekEvent == nil)
        state.chooseWeekEvent("week-event-3")
        state.reveal(2, folders: folders)
        #expect(state.chosen == .folder(2))
        #expect(state.chosenWeekEvent == nil)
    }

    @Test("reconcile drops a gone scope, choice and open state")
    func reconcileDropsGoneState() {
        var scoped = FoldersPageState(
            open: [nil, 1, 2, 99], showsAll: [1, 99], chosen: .meeting(7),
            chosenWeekEvent: "week-event-1", scope: .folder(2), panelOpen: true)
        scoped.reconcile(folderIDs: [1], meetingIDs: [7, 8])
        #expect(scoped.scope == .all)
        #expect(scoped.chosen == nil)
        #expect(scoped.chosenWeekEvent == nil)
        #expect(scoped.panelOpen == false)
        #expect(scoped.open == [nil, 1])
        #expect(scoped.showsAll == [1])

        var kept = FoldersPageState(
            open: [1], showsAll: [1], chosen: .meeting(7), scope: .folder(1),
            panelOpen: true)
        kept.reconcile(folderIDs: [1, 2], meetingIDs: [7, 8])
        #expect(kept.scope == .folder(1))
        #expect(kept.chosen == .meeting(7))
        #expect(kept.panelOpen == true)

        var meetingGone = FoldersPageState(
            chosen: .meeting(7), scope: .all, panelOpen: true)
        meetingGone.reconcile(folderIDs: [1], meetingIDs: [8])
        #expect(meetingGone.chosen == nil)
        #expect(meetingGone.panelOpen == false)
    }

    @Test("a first use keeps the stored sort of an older library")
    func firstUseSort() {
        var old = FolderBrowserStore()
        old.defaults.sort = FolderSort(key: .recordedTime, ascending: true)
        #expect(MeetingsFolderBrowserMemory.firstUseSort(store: old, storedText: "{}")
            == FolderSort(key: .recordedTime, ascending: true))
        #expect(MeetingsFolderBrowserMemory.firstUseSort(store: old, storedText: "")
            == FolderSort(key: .name, ascending: true))
        var current = FolderBrowserStore()
        current.foldersSort = FolderSort(key: .people, ascending: false)
        #expect(MeetingsFolderBrowserMemory.firstUseSort(store: current, storedText: "{}")
            == FolderSort(key: .people, ascending: false))
    }

    @Test("a new folder stands in the place the page shows")
    func newFolderScope() {
        let tree = folders + [folder(9, "Other place")]
        #expect(FoldersScope.newFolderScope(parent: nil, current: .all, folders: tree) == .all)
        #expect(FoldersScope.newFolderScope(parent: 9, current: .all, folders: tree) == .all)
        #expect(FoldersScope.newFolderScope(parent: nil, current: .unfiled, folders: tree) == .all)
        #expect(FoldersScope.newFolderScope(parent: 9, current: .unfiled, folders: tree) == .folder(9))
        #expect(FoldersScope.newFolderScope(parent: 1, current: .folder(1), folders: tree) == .folder(1))
        #expect(FoldersScope.newFolderScope(parent: 2, current: .folder(1), folders: tree) == .folder(1))
        #expect(FoldersScope.newFolderScope(parent: nil, current: .folder(1), folders: tree) == .all)
        #expect(FoldersScope.newFolderScope(parent: 9, current: .folder(1), folders: tree) == .folder(9))
    }

    @Test("the older meetings row opens through its VoiceOver default action")
    func olderRowOpensThroughVoiceOver() throws {
        let source = try appSource("native/sources/native-app/folders-page.swift")
        #expect(source.contains("onOpen: { activateFolders(row.item, context: context) }"))
        #expect(!source.contains("onOpen: {}, onToggle: {}"))
    }

    @Test("an empty folder opens to nothing and keeps its count of zero")
    func emptyFolderOpensToNothing() throws {
        let only = [folder(9, "Archive")]
        let summaries = FolderSummaryLogic.summaries(meetings: [], folders: only, now: Date())
        let found = FoldersTree.rows(folders: only, summaries: summaries, meetings: [],
                                     state: FoldersPageState(open: [9]), sort: nil)
        #expect(found.map(\.item) == [.unfiled, .folder(9)])
        let archive = try #require(found.last)
        #expect(archive.isOpen)
        #expect(archive.hiddenCount == 0)
        #expect(archive.folder?.count == 0)
    }

    @Test("two thousand meetings show two until the older row is pressed")
    func manyMeetings() throws {
        let only = [folder(1, "Archive")]
        let many = (0..<2_000).map { index in
            FolderMeetingRow(id: Int64(index + 1), title: "Meeting \(index)",
                             startTime: "2026-12-\(String(format: "%02d", index % 28 + 1))T10:00:00",
                             durationSeconds: 60, folderID: 1)
        }
        let summaries = FolderSummaryLogic.summaries(meetings: many, folders: only, now: Date())
        func rows(_ state: FoldersPageState) -> [FoldersTree.Row] {
            FoldersTree.rows(folders: only, summaries: summaries, meetings: many,
                             state: state, sort: nil, scope: .folder(1))
        }
        let closed = rows(FoldersPageState(open: [1]))
        #expect(closed.compactMap { $0.meeting?.id }.count == 2)
        #expect(closed.last?.item == .older(1))
        #expect(closed.last?.hiddenCount == 1_998)
        let all = rows(FoldersPageState(open: [1], showsAll: [1]))
        #expect(all.compactMap { $0.meeting?.id }.count == 2_000)
        #expect(!all.contains { if case .older = $0.item { return true }; return false })
        let page = try appSource("native/sources/native-app/folders-page.swift")
        #expect(page.contains("LazyVStack(alignment: .leading, spacing: 0)"))
        #expect(page.contains("ForEach(context.rows)"))
    }

    @Test("a folder deleted while open leaves the list and its meetings show under Unfiled")
    func deletedOpenFolder() throws {
        let folders = [folder(1, "Clients")]
        let orphan = FolderMeetingRow(id: 7, title: "Orphan", startTime: "2026-12-10T10:00:00",
                                      durationSeconds: 60, folderID: 2)
        let summaries = FolderSummaryLogic.summaries(meetings: [orphan], folders: folders, now: Date())
        #expect(FolderSummaryLogic.summary(for: nil, in: summaries)?.count == 1)
        let found = FoldersTree.rows(folders: folders, summaries: summaries, meetings: [orphan],
                                     state: FoldersPageState(open: [nil, 2]), sort: nil)
        #expect(!found.contains { $0.item == .folder(2) })
        let meetingRow = try #require(found.first { $0.item == .meeting(orphan.id) })
        #expect(meetingRow.parent == .unfiled)
    }
}

@Suite("Folders one page tree")
struct FoldersOnePageTreeTests {
    private let folders = [
        MeetingFolder(id: 1, name: "Client projects", parentID: nil, createdAt: ""),
        MeetingFolder(id: 2, name: "Workshops", parentID: nil, createdAt: ""),
        MeetingFolder(id: 3, name: "Halvik", parentID: 1, createdAt: ""),
        MeetingFolder(id: 4, name: "Brennix Labs", parentID: 1, createdAt: ""),
    ]

    private func meeting(_ id: Int64, _ title: String, _ day: Int, folder: Int64?) -> FolderMeetingRow {
        FolderMeetingRow(id: id, title: title, startTime: "2026-12-\(String(format: "%02d", day))T10:00:00",
                         durationSeconds: 60, folderID: folder)
    }

    private var meetings: [FolderMeetingRow] {
        [meeting(1, "Zorvane plan", 10, folder: 1), meeting(2, "Fen-Karu retro", 4, folder: 1),
         meeting(3, "Alpha sync", 2, folder: 1), meeting(4, "Beta sync", 8, folder: 3),
         meeting(5, "Loose", 9, folder: nil)]
    }

    private var summaries: [FolderSummary] {
        folders.map { folder in
            FolderSummary(id: folder.id, name: folder.name, directCount: 0, count: 0, subfolderCount: 0,
                          newestDate: nil, totalDuration: 0, people: [], newestMeetings: [],
                          recentMeetings: [],
                          timelineWindow: DateInterval(start: Date(timeIntervalSince1970: 0), duration: 60))
        }
    }

    private func rows(_ state: FoldersPageState, sort: FolderSort?) -> [FoldersTree.Row] {
        FoldersTree.rows(folders: folders, summaries: summaries, meetings: meetings, state: state,
                         sort: sort, scope: state.scope)
    }

    @Test("First use opens the top folders, keeps children closed and sorts folders by name")
    func firstUse() {
        let state = FoldersPageState.firstUse(folders: folders)
        #expect(state.seeded)
        #expect(state.open == [FoldersTree.libraryKey, nil, 1, 2])
        #expect(!state.panelOpen)
        let found = rows(state, sort: FolderSort(key: .name, ascending: true))
        #expect(found.map(\.item) == [.folder(1), .folder(4), .folder(3), .meeting(1), .meeting(2), .older(1),
                                     .unfiled, .meeting(5), .folder(2)])
    }

    @Test("A scoped folder shows only its subfolders and its direct meetings")
    func scoped() {
        var state = FoldersPageState.firstUse(folders: folders)
        state.scope = .folder(1)
        let found = rows(state, sort: FolderSort(key: .name, ascending: true))
        #expect(found.map(\.item) == [.folder(4), .folder(3), .meeting(1), .meeting(2), .older(1)])
        #expect(found.filter { $0.meeting != nil }.allSatisfy { $0.depth == 0 })
    }

    @Test("An empty library welcomes, and the first meeting brings the tree back")
    func emptyLibraryWelcomes() {
        #expect(FoldersLibraryWelcomeLogic.shows(totalMeetingCount: 0, folderCount: 0, scope: .all, query: ""))
        #expect(FoldersLibraryWelcomeLogic.shows(totalMeetingCount: 0, folderCount: 0, scope: .all, query: "  "))
        #expect(!FoldersLibraryWelcomeLogic.shows(totalMeetingCount: 1, folderCount: 0, scope: .all, query: ""))
        // A folder made before the first meeting stays in sight.
        #expect(!FoldersLibraryWelcomeLogic.shows(totalMeetingCount: 0, folderCount: 1, scope: .all, query: ""))
    }

    @Test("A scoped empty folder and a search keep their states over the welcome")
    func scopedAndSearchedKeepTheirStates() {
        #expect(!FoldersLibraryWelcomeLogic.shows(totalMeetingCount: 0, folderCount: 0, scope: .folder(1), query: ""))
        #expect(!FoldersLibraryWelcomeLogic.shows(totalMeetingCount: 0, folderCount: 0, scope: .unfiled, query: ""))
        #expect(!FoldersLibraryWelcomeLogic.shows(totalMeetingCount: 0, folderCount: 0, scope: .all, query: "launch"))
        #expect(!FoldersLibraryWelcomeLogic.shows(totalMeetingCount: 3, folderCount: 0, scope: .folder(1), query: "launch"))
    }

    @Test("Sorting by date through the head orders meetings by their day")
    func dateSort() {
        var state = FoldersPageState(open: [1], seeded: true)
        state.showsAll.insert(1)
        let ascending = rows(state, sort: FolderSort(key: .lastMeeting, ascending: true))
        #expect(ascending.compactMap { $0.meeting?.id } == [3, 2, 1])
        let descending = rows(state, sort: FolderSort(key: .lastMeeting, ascending: false))
        #expect(descending.compactMap { $0.meeting?.id } == [1, 2, 3])
    }

    @Test("a folder name of two hundred characters is cut with its full text as the tooltip")
    @MainActor
    func longFolderNameCutWithTooltip() throws {
        let name = String(repeating: "Zorvane regional planning ", count: 10).prefix(200)
        let longName = String(name)
        let layout = TranscriberTableColumnLayout(
            columns: [TranscriberTableColumn(key: FoldersColumn.name, title: "Name", alignsTrailing: false)],
            widths: [.name: rem(240)])
        let row = TranscriberFolderTreeRow(
            content: TranscriberFolderTreeRowContent(kind: .folder(isOpen: false, symbol: .folderSimple),
                                                     depth: 0, name: longName, count: 0,
                                                     spoken: longName),
            layout: layout, isSelected: false, onSelect: {}, onOpen: {}, onToggle: {},
            marks: { EmptyView() }, people: { EmptyView() }, editor: EmptyView?.none)
            .frame(width: rem(260), height: rem(TranscriberFolderTreeRowMetrics.height.height))
        let probe = RenderedViewProbe(row, width: rem(260), height: rem(TranscriberFolderTreeRowMetrics.height.height))
        defer { probe.close() }
        let node = try #require(probe.nodes.first {
            ($0.label ?? "").contains("Zorvane regional planning") || ($0.help ?? "").contains("Zorvane regional planning")
        })
        #expect(node.frame.minX >= probe.window.frame.minX - 1 && node.frame.maxX <= probe.window.frame.maxX + 1)
        let source = try appSource("native/sources/native-app/design-system/organisms/folder-tree-row.swift")
        #expect(source.contains(".transcriberCut(content.name)"))
        // The row takes the hand through the same call as the shared list row, and no
        // tooltip repeats a name the row already shows whole; a cut name keeps its own.
        #expect(source.contains(".transcriberPointer()"))
        #expect(!source.contains(".transcriberHelp(content.name)"))
        #expect(TranscriberCutTextLogic.help(full: longName, isCut: true, explanation: "") == longName)
    }

    @Test("the older row claims the hand and no tooltip repeats its whole words")
    @MainActor
    func olderRowClaimsHandWithoutRepeatingTooltip() throws {
        let layout = TranscriberTableColumnLayout(
            columns: [TranscriberTableColumn(key: FoldersColumn.name, title: "Name", alignsTrailing: false)],
            widths: [.name: rem(320)])
        let title = "Show 4 older meetings"
        let row = TranscriberFolderTreeRow(
            content: TranscriberFolderTreeRowContent(kind: .more, depth: 1, name: title, spoken: title),
            layout: layout, isSelected: false, onSelect: {}, onOpen: {}, onToggle: {},
            marks: { EmptyView() }, people: { EmptyView() }, editor: EmptyView?.none)
            .frame(width: rem(360), height: rem(TranscriberFolderTreeRowMetrics.height.height))
        var kinds: [TranscriberPointerKind] = []
        TranscriberPointerLog.observer = { kinds.append($0) }
        defer { TranscriberPointerLog.observer = nil }
        let probe = RenderedViewProbe(row, width: rem(360),
                                      height: rem(TranscriberFolderTreeRowMetrics.height.height))
        defer { probe.close() }
        // The hand is claimed for the row, as for every clickable control.
        #expect(kinds.contains(.hand))
        // No tooltip repeats the words the row already shows whole.
        #expect(!probe.nodes.contains { ($0.help ?? "") == title })
        let source = try appSource("native/sources/native-app/design-system/organisms/folder-tree-row.swift")
        #expect(source.contains(".transcriberPointer()"))
        #expect(!source.contains(".transcriberHelp(content.name)"))
    }

    /// Every kind of row of the list goes through the one shared row, which claims the hand and
    /// repeats no whole words as a tooltip: library, folder, unfiled, recent, meeting, older.
    @Test("every kind of row claims the hand and repeats no whole words")
    @MainActor
    func everyRowKindClaimsTheHand() throws {
        let layout = TranscriberTableColumnLayout(
            columns: [TranscriberTableColumn(key: FoldersColumn.name, title: "Name", alignsTrailing: false)],
            widths: [.name: rem(320)])
        // The six kinds of the list and the row content the page builds for each.
        let kinds: [(String, TranscriberFolderTreeRowContent.Kind, String)] = [
            ("library", .folder(isOpen: true, symbol: .userSound), "Meetings"),
            ("folder", .folder(isOpen: false, symbol: .folderSimple), "Client projects"),
            ("unfiled", .folder(isOpen: true, symbol: .tray), "Unfiled"),
            ("recent", .meeting(glyph: .symbol("waveform")), "Zorvane plan"),
            ("meeting", .meeting(glyph: .symbol("waveform")), "Fen-Karu retro"),
            ("older", .more, "Show 4 older meetings"),
        ]
        for (label, kind, name) in kinds {
            let row = TranscriberFolderTreeRow(
                content: TranscriberFolderTreeRowContent(kind: kind, depth: 0, name: name, spoken: name),
                layout: layout, isSelected: false, onSelect: {}, onOpen: {}, onToggle: {},
                marks: { EmptyView() }, people: { EmptyView() }, editor: EmptyView?.none)
                .frame(width: rem(360), height: rem(TranscriberFolderTreeRowMetrics.height.height))
            var pointers: [TranscriberPointerKind] = []
            TranscriberPointerLog.observer = { pointers.append($0) }
            defer { TranscriberPointerLog.observer = nil }
            let probe = RenderedViewProbe(row, width: rem(360),
                                          height: rem(TranscriberFolderTreeRowMetrics.height.height))
            defer { probe.close() }
            #expect(pointers.contains(.hand), "\(label) claims the hand")
            #expect(!probe.nodes.contains { ($0.help ?? "") == name }, "\(label) repeats its words")
        }
        // The page routes every kind through the one shared row.
        let page = try appSource("native/sources/native-app/folders-page.swift")
        for branch in ["case .library, .unfiled, .folder:", "case .meeting, .recent:", "case .older:"] {
            #expect(page.contains(branch), "foldersRow covers \(branch)")
        }
    }

    @Test("a meeting that records shows its live glyph in the tree")
    func liveGlyphInTree() throws {
        let live = MeetingRecord(id: 1, title: "Standup", startTime: "2026-12-10T10:00:00",
                                 durationSeconds: 600, rawTranscript: "", formattedNotes: "",
                                 wordCount: 0, folderID: nil, status: .recording)
        let glyph = MeetingsListLogic.namedGlyph(for: live, recordingIsLive: true)
        #expect(glyph == .status("record.circle", .destructive, label: "Recording"))
        #expect(MeetingsListLogic.namedGlyph(for: live, recordingIsLive: false)
            == .status("record.circle", .warning, label: "Interrupted"))
        let page = try appSource("native/sources/native-app/folders-page.swift")
        #expect(page.contains("MeetingsListLogic.namedGlyph("))
        #expect(page.contains("recordingIsLive: MeetingsRecordingOwnership.isLive("))
    }

    @Test("a tick is refused when the notes change while the same meeting is open")
    @MainActor
    func tickRefusedWhenNotesChanged() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("folders-tick-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = DictationStore(databaseURL: root.appendingPathComponent("test.db"))
        try store.migrateIfNeeded()
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: root, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore(supportDirectory: root))
        let notes = "## Action items\n- [ ] Send the deck"
        let id = try store.insertMeeting(
            title: "Planning", calendarEventID: nil, startTime: Date(), endTime: Date().addingTimeInterval(60),
            rawTranscript: "", formattedNotes: notes, micAudioPath: nil, systemAudioPath: nil)
        let changed = try store.insertMeeting(
            title: "Review", calendarEventID: nil, startTime: Date(), endTime: Date().addingTimeInterval(60),
            rawTranscript: "", formattedNotes: notes, micAudioPath: nil, systemAudioPath: nil)
        controller.syncAppState()
        let read = try #require(controller.storedMeeting(id: id))
        let fresh = try #require(controller.storedMeeting(id: changed))
        #expect(MeetingsTaskTick.toggle(line: 1, of: read, controller: controller) == nil)
        #expect(try store.meeting(id: id)?.formattedNotes == "## Action items\n- [x] Send the deck")
        try store.updateMeetingNotes(id: changed, formattedNotes: notes + "\n- [ ] Added elsewhere")
        let warning = MeetingsTaskTick.toggle(line: 1, of: fresh, controller: controller)
        #expect(warning == "Not saved, the notes changed meanwhile")
        #expect(try store.meeting(id: changed)?.formattedNotes == notes + "\n- [ ] Added elsewhere")
    }

    @Test("the old views, icon grid and folder tiles are gone and the page offers its functions")
    @MainActor
    func pageOffersTheFunctionsWithoutTheOldViews() throws {
        let pageSource = try appSource("native/sources/native-app/folders-page.swift")
        let viewSource = try appSource("native/sources/native-app/meetings-view.swift")
        let treeSource = try appSource("native/sources/native-app/folders-tree.swift")
        let layoutSource = try appSource("native/sources/native-app/meetings-list-layout.swift")
        let removed = ["TranscriberBrowserColumns", "TranscriberBrowserPanes", "FolderBrowserColumn",
                       "TranscriberTileGrid", "FolderIconSize"]
        for name in removed {
            for source in [pageSource, viewSource, treeSource, layoutSource] {
                #expect(!source.contains(name), "\(name) still stands")
            }
        }
        #expect(!FileManager.default.fileExists(atPath: appRoot.appendingPathComponent("design-system/components/columns-browser").path))
        #expect(!FileManager.default.fileExists(atPath: appRoot.appendingPathComponent("design-system/components/tile-grid").path))
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("folders-actions-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = DictationStore(databaseURL: root.appendingPathComponent("test.db"))
        try store.migrateIfNeeded()
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: root, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore(supportDirectory: root))
        let view = MeetingsView(appState: controller.appState, controller: controller, chrome: MeetingsListChrome())
        let scope = view.scopeSections(showsMeetings: true, location: .all)
        let scoped = scope.flatMap(\.actions).map(\.title)
        #expect(scoped.prefix(2) == ["All meetings", "Unfiled"])
        let sort = view.folderSortMenuSections(FolderSort(key: .name, ascending: true))
        #expect(sort[0].actions.map(\.title) == ["Name", "Last meeting", "Recorded time", "Meetings", "People"])
        let screen = view.screenActions().map(\.title)
        #expect(screen.contains("Transcription models"))
        #expect(screen.contains("Import audio file…"))
        #expect(screen.contains("Meeting templates…"))
        let delegate = try appSource("native/sources/native-app/app-delegate.swift")
        for old in ["Icons", "List", "Columns", "Desk", "Cards", "Timeline"] {
            #expect(!screen.contains(old), "\(old) is still offered in Actions")
        }
        for key in ["1", "2", "3", "4", "5", "6"] {
            #expect(!MeetingsBottomEdge.listShortcuts.contains(TranscriberShortcut(key, [.control, .command])))
            #expect(!delegate.contains("Control-Command-\(key)"))
        }
        let meeting = MeetingRecord(id: 1, title: "Review", startTime: "2026-12-10T10:00:00",
                                    durationSeconds: 600, rawTranscript: "", formattedNotes: "## Summary\nDone",
                                    wordCount: 10, folderID: nil, status: .completed)
        let actions = view.meetingActions(meeting)
        for title in ["Open meeting", "Copy notes", "Rename…", "Move to folder", "Edit people…", "Delete meeting…"] {
            #expect(actions.values.contains { $0.title == title }, "\(title) missing")
        }
        let live = MeetingRecord(id: 2, title: "Standup", startTime: "2026-12-10T10:00:00",
                                 durationSeconds: 600, rawTranscript: "", formattedNotes: "",
                                 wordCount: 0, folderID: nil, status: .recording)
        controller.appState.isMeetingRecording = true
        controller.appState.activeMeetingCaptureID = live.id
        let liveActions = view.meetingActions(live)
        #expect(liveActions["stop"] != nil && liveActions["pause"] != nil && liveActions["discard"] != nil)
        #expect(treeSource.contains("var chosen: FoldersTree.Item?"))
        #expect(pageSource.contains("controller.importAudioFile(folderID: appState.selectedFolderID)"))
        #expect(pageSource.contains("pageAlerts("))
        let alerts = try appSource("native/sources/native-app/meetings-page-alerts.swift")
        #expect(alerts.contains(".dropDestination(for: URL.self)"))
        #expect(alerts.contains("controller.importAudioFileFromURL($0, folderID: folder)"))
    }
}
