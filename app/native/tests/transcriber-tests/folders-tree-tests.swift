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
        #expect(TranscriberFolderTreeRowMetrics.height == .menu)
        #expect(TranscriberFolderTreeRowMetrics.height.height == 32)
    }

    // Folder, meeting and older names share one type step here, and the rows stand one menu
    // step apart, editor row included.
    @Test("folder, meeting and older names share one type step at the menu height")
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
        #expect(abs(abs(meeting.frame.minY - folder.frame.minY) - rem(32)) <= 1,
                "folder \(folder.frame) meeting \(meeting.frame)")
        #expect(abs(abs(more.frame.minY - meeting.frame.minY) - rem(64)) <= 1,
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
