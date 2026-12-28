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
    func storedValues() {
        var store = FolderBrowserStore()
        store = MeetingsFolderBrowserMemory.sortingFolders(store, by: FolderSort(key: .name, ascending: true))
        let decoded = MeetingsFolderBrowserMemory.decode(MeetingsFolderBrowserMemory.encode(store))
        #expect(decoded.foldersSort == FolderSort(key: .name, ascending: true))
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
        #expect(state.open == [nil, 1, 2])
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
}
