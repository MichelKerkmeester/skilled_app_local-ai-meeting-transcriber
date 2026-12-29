// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Folder And Columns Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

/// The Meetings folder of the app over the person's folders, and the columns a person pulls.
@Suite("Meetings folder and columns")
struct MeetingsFolderAndColumnsTests {
    private let folders = [
        MeetingFolder(id: 1, name: "Client projects", parentID: nil, createdAt: ""),
        MeetingFolder(id: 2, name: "Vantor", parentID: 1, createdAt: ""),
    ]

    private var meetings: [FolderMeetingRow] {
        (1...8).map { day in
            FolderMeetingRow(id: Int64(day), title: "Meeting \(day)",
                             startTime: "2026-12-\(String(format: "%02d", day))T10:00:00",
                             durationSeconds: 60, folderID: day == 8 ? nil : day == 7 ? 2 : 1)
        }
    }

    private func project(_ state: FoldersPageState, sort: FolderSort? = nil, query: String = "",
                         folders: [MeetingFolder]? = nil, scope: FoldersScope = .all) -> FoldersProjection {
        let library = FolderSummaryLogic.librarySummary(meetings: meetings, now: Date(timeIntervalSince1970: 1_798_000_000),
                                                        name: FoldersCopy.meetings)
        return FoldersTreeIndex(folders: folders ?? self.folders, summaries: [], library: library,
                                meetings: meetings, sort: sort, revision: 1)
            .project(query: query, state: state, scope: scope)
    }

    // MARK: - FOLDER

    @Test("Meetings stands on top and lists the newest first, whatever folder holds them",
          arguments: [nil, FolderSort(key: .name, ascending: false), FolderSort(key: .lastMeeting, ascending: true)])
    func meetingsStandsOnTop(sort: FolderSort?) {
        let state = FoldersPageState(open: [FoldersTree.libraryKey])
        let rows = project(state, sort: sort).rows
        #expect(rows.first?.item == .library)
        #expect(rows.first?.folder?.name == "Meetings" && rows.first?.folder?.count == 8)
        #expect(rows.dropFirst().prefix(6).map(\.item)
            == [.recent(8), .recent(7), .recent(6), .recent(5), .recent(4), .older(FoldersTree.libraryKey)])
        #expect(rows[6].hiddenCount == 3)
    }

    @Test("the row for the older ones shows them all")
    func showsAll() {
        let state = FoldersPageState(open: [FoldersTree.libraryKey], showsAll: [FoldersTree.libraryKey])
        let rows = project(state).rows
        #expect(rows.filter { $0.parent == .library }.compactMap(\.item.meetingID) == [8, 7, 6, 5, 4, 3, 2, 1])
    }

    @Test("a meeting has its own row in Meetings and in its folder, and the steps follow the one chosen")
    func twoRowsForOneMeeting() {
        var state = FoldersPageState(open: [FoldersTree.libraryKey, nil])
        #expect(Set(project(state).rows.map(\.item)).count == project(state).rows.count)
        state.choose(.recent(8))
        #expect(project(state).chosen?.item == .recent(8))
        #expect(project(state).meetingOrder == [8, 7, 6, 5, 4])
        state.choose(.meeting(8))
        #expect(project(state).meetingOrder == [8])
        #expect(FoldersTree.Item.recent(8).meetingID == 8 && FoldersTree.Item.meeting(8).meetingID == 8)
    }

    @Test("Meetings opens on a first use, folds as a folder does and stays through a folder change")
    func opensAndFolds() {
        var state = FoldersPageState.firstUse(folders: folders)
        #expect(state.open.contains(FoldersTree.libraryKey))
        state.choose(.recent(8))
        state.reconcile(folderIDs: [1], meetingIDs: [8])
        #expect(state.open.contains(FoldersTree.libraryKey) && state.chosen == .recent(8))
        let closed = FoldersTree.toggled(FoldersTree.libraryKey, in: state, rows: project(state).rows)
        #expect(!closed.open.contains(FoldersTree.libraryKey) && closed.chosen == .library)
        state.reconcile(folderIDs: [1], meetingIDs: [])
        #expect(state.chosen == nil)
    }

    @Test("a search, a scoped page and a library without folders list each meeting once")
    func listsOnce() {
        let state = FoldersPageState(open: [FoldersTree.libraryKey, nil, 1])
        #expect(!project(state, query: "Meeting").rows.contains { $0.item == .library })
        #expect(!project(state, scope: .folder(1)).rows.contains { $0.item == .library })
        #expect(!project(state, folders: []).rows.contains { $0.item == .library })
    }

    @Test("the panel of Meetings counts every meeting")
    func panelCountsAll() {
        #expect(FolderPanelLogic.subtreeMeetings(root: FoldersTree.libraryKey, folders: folders, meetings: meetings).count == 8)
        let stats = FolderPanelLogic.stats(root: FoldersTree.libraryKey, folders: folders, meetings: meetings,
                                           peopleByMeeting: [:], tasks: [], now: Date(timeIntervalSince1970: 1_798_000_000))
        #expect(stats.meetingCount == 8)
    }

    // MARK: - COLUMNS

    private let least: [FoldersColumn: CGFloat] = [.name: 200, .people: 80, .dateTime: 100, .length: 50]
    private var layout: TranscriberTableColumnLayout<FoldersColumn> {
        TranscriberTableColumnLayout(
            columns: [FoldersColumn.name, .people, .dateTime, .length].map { TranscriberTableColumn(key: $0, title: $0.title) },
            widths: [.name: 300, .people: 110, .dateTime: 150, .length: 50])
    }
    private func total(_ layout: TranscriberTableColumnLayout<FoldersColumn>) -> CGFloat { layout.widths.values.reduce(0, +) }

    @Test("a pull widens one column with the room of the next ones, and the table keeps its width")
    func pullTakesFromTheNext() {
        let wide = layout.pulled(edge: 0, by: 60, least: least)
        #expect(wide.widths == [.name: 360, .people: 80, .dateTime: 120, .length: 50])
        #expect(total(wide) == total(layout))
        let back = layout.pulled(edge: 1, by: -20, least: least)
        #expect(back.widths == [.name: 300, .people: 90, .dateTime: 170, .length: 50])
    }

    @Test("no column goes under its least width, however far the pull goes")
    func pullStops() {
        for edge in 0..<3 {
            for delta in [CGFloat(-5_000), 5_000] {
                let pulled = layout.pulled(edge: edge, by: delta, least: least)
                #expect(total(pulled) == total(layout))
                for (key, width) in pulled.widths { #expect(width >= least[key] ?? 0, "\(key) is \(width)") }
            }
        }
        #expect(layout.pulled(edge: 3, by: 20, least: least) == layout)
    }

    @Test("pulled widths come back in a narrow window without cutting a column, and none leaves the table as it was")
    func appliesPulledWidths() {
        #expect(layout.applying([:], least: least) == layout)
        let wide = layout.applying([.people: 160], least: least)
        #expect(wide.widths[.people] == 160 && wide.widths[.name] == 250 && total(wide) == total(layout))
        let narrow = layout.applying([.people: 400, .dateTime: 400], least: least)
        #expect(total(narrow) == total(layout))
        for (key, width) in narrow.widths { #expect(width >= (least[key] ?? 0) - 1, "\(key) is \(width)") }
    }

    @Test("the widths are stored in unzoomed points and a double click forgets them")
    @MainActor
    func storesWidths() {
        let stored = TranscriberColumnWidths.write([FoldersColumn.people: rem(120)])
        let read: [FoldersColumn: CGFloat] = TranscriberColumnWidths.read(stored)
        #expect(abs((read[.people] ?? 0) - rem(120)) < 0.01)
        let none: [FoldersColumn: CGFloat]? = nil
        let forgotten = TranscriberColumnWidths.write(none)
        #expect(forgotten == "")
        let broken: [FoldersColumn: CGFloat] = TranscriberColumnWidths.read("{\"people\":-4,\"gone\":9}")
        #expect(broken.isEmpty)
    }
}
