// ───────────────────────────────────────────────────────────────
// MODULE: Search Row Edge Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The search row and the table under it share their edges at every window width.
import AppKit
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

private let edgeWidths: [CGFloat] = [1024, 1440, 1920, 2560]

/// The right edge of the last control on the line of the search field, from the window's left.
@MainActor
private func searchRowEnd(_ probe: RenderedViewProbe<AnyView>, search: String) throws -> CGFloat {
    let field = try #require(probe.node(label: search), "no search field in \(probe.strings)")
    let line = probe.nodes.map(\.frame).filter { frame in
        !frame.isNull && abs(frame.midY - field.frame.midY) < 4 && frame.width < probe.window.frame.width / 2
    }
    return (line.map(\.maxX).max() ?? 0) - probe.window.frame.minX
}

@Suite("Search row edges", .serialized)
struct SearchRowEdgeTests {
    @Test("The People filter ends on the page inset, with the panel open and closed",
          arguments: edgeWidths, [false, true])
    @MainActor
    func peopleFilterEnds(width: CGFloat, panel: Bool) async throws {
        let library = SampleLibrary.preview()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let person = try #require(library.store.searchMeetingPeople(query: "Jordan Vale").first?.personID)
        let view = PeopleView(appState: library.controller.appState, controller: library.controller,
                              chrome: MeetingsListChrome())
            .environment(\.peopleInitialSelection, panel ? PeopleListLogic.personItemID(person) : nil)
            .environment(\.peopleInitialPanel, panel ? .card : nil)
        let probe = RenderedViewProbe(AnyView(view), width: width, height: 700)
        defer { probe.close() }
        await probe.settle(30)
        let end = try searchRowEnd(probe, search: PeopleCopy.List.searchLabel)
        // The row ends where the table does, on the right inset that every table page shares.
        let edge = width - rem(TranscriberInlineTableMetrics.pageTrailing)
        #expect(abs(end - edge) <= 1, "the row ends at \(end) of \(width), the inset at \(edge)")
    }

    @Test("The People columns fill the table between the page insets", arguments: edgeWidths)
    func peopleColumnsFill(width: CGFloat) {
        let table = width - TranscriberInlineTableMetrics.pageLeading - TranscriberInlineTableMetrics.pageTrailing
        let layout = PeopleTable.layout(for: [], tableWidth: table, scale: 1)
        let columns = layout.columns.reduce(CGFloat(0)) { $0 + (layout.width($1.key) ?? 0) }
        let used = columns + PeopleTable.columnGap * CGFloat(layout.columns.count - 1)
        #expect(abs(used - table) <= 1, "\(used) of \(table)")
        // No one column opens a hole: the address grows with the name, not alone.
        let name = layout.width(.name) ?? 0
        let email = layout.width(.email) ?? 0
        if width >= 1920 { #expect(email <= name * 2, "email \(email), name \(name)") }
    }

    @Test("The Dictionary row and its table end on one edge", arguments: edgeWidths)
    @MainActor
    func dictionaryEdges(width: CGFloat) async throws {
        let library = SampleLibrary.preview()
        defer { try? FileManager.default.removeItem(at: library.support) }
        DictionaryBrowserState.shared.reset()
        let view = DictionaryView(appState: library.controller.appState, controller: library.controller)
        let probe = RenderedViewProbe(AnyView(view), width: width, height: 700)
        defer { probe.close() }
        await probe.settle(30)
        let end = try searchRowEnd(probe, search: DictionaryPageCopy.Page.searchLabel)
        let last = try #require(probe.node(label: DictionaryPageCopy.Page.sortBy(DictionaryGroupSortKey.corrections.title)),
                                "no header in \(probe.strings)")
        let tableEnd = last.frame.maxX - probe.window.frame.minX
        #expect(abs(end - tableEnd) <= 2, "row ends at \(end), table at \(tableEnd)")
    }
}
