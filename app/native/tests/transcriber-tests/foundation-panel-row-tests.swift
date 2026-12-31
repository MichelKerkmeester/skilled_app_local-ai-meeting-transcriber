// ───────────────────────────────────────────────────────────────
// MODULE: Foundation Panel Row Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import SwiftUI
import Testing
@testable import TranscriberApp

extension TranscriberZoomGlobalTests {
    /// Move to folder as the list's panel draws it: a mark column, a key cap and a chevron.
    private func moveRow(shortcut: TranscriberShortcut?) -> TranscriberActionRow {
        TranscriberActionRow(action: TranscriberAction(id: "move", title: "Move to folder", symbol: "folder",
                                                       shortcut: shortcut,
                                                       children: [TranscriberActionSection(id: "folders", actions: [])]),
                             isSelected: false, showsMarkColumn: true, onRun: {})
    }

    private func idealRowWidth(_ content: some View) async -> CGFloat {
        let (window, view) = host(content.fixedSize())
        defer { window.contentView = nil }
        await settle(view)
        return view.fittingSize.width
    }

    @Test("a row asks for no gap of its own between its name and what trails it")
    func emptyRoomCostsNoGap() async {
        setGlobalZoom(.percent150)
        defer { setGlobalZoom(.actualSize) }
        let m = TranscriberTheme.metrics
        let shortcut = TranscriberShortcut("m", [.command, .shift])
        let title = await idealRowWidth(Text("Move to folder").font(m.calloutMedium()))
        let cap = await idealRowWidth(TranscriberShortcutHint(shortcut: shortcut))
        let chevron = await idealRowWidth(TranscriberIcon(.caretRight, size: m.glyphSmall))
        // The two sides, the icon slot of 15, the tick's slot of 14 at the end, and one gap each after the icon,
        // the name and the chevron.
        let parts = 2 * m.rem(TranscriberListMetrics.menuRowSidePadding) + m.rem(15)
            + m.rem(14) + 3 * m.spacing10
            + title + cap + m.spacing4 + chevron
        let row = await idealRowWidth(moveRow(shortcut: shortcut))
        #expect(abs(row - parts) <= m.spacing4, "\(row) against \(parts)")
    }

    @Test("A typed filter that hides the ticked row keeps the mark column")
    func filterKeepsTheMarkColumn() async throws {
        func picture(ticked: Bool) async throws -> Data {
            let sections = [TranscriberActionSection(id: "rows", actions: [
                TranscriberAction(id: "rename", title: "Rename", symbol: "pencil"),
                TranscriberAction(id: "person", title: "In person", symbol: "person.2", mark: ticked ? .on : .none),
            ])]
            let panel = TranscriberActionPanel(sections: sections, selectedID: "rename", query: .constant("ren"),
                                               showsFilterField: false, onRun: { _ in })
            let probe = RenderedViewProbe(panel, width: 300, height: 120)
            defer { probe.close() }
            await probe.settle()
            let view = try #require(probe.window.contentView)
            let bitmap = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
            view.cacheDisplay(in: view.bounds, to: bitmap)
            return try #require(bitmap.tiffRepresentation)
        }
        // Only Rename is drawn in both. It stands further right where a listed row is ticked.
        let marked = try await picture(ticked: true)
        let plain = try await picture(ticked: false)
        #expect(marked != plain)
    }

    @Test("a row keeps its key cap in exactly the room it asks for, and drops it before the name is cut")
    func keyCapStaysWhereItFits() async throws {
        setGlobalZoom(.percent150)
        defer { setGlobalZoom(.actualSize) }
        let shortcut = TranscriberShortcut("m", [.command, .shift])
        let asked = await idealRowWidth(moveRow(shortcut: shortcut)).rounded(.up)
        func picture(_ shortcut: TranscriberShortcut?, width: CGFloat) async throws -> Data {
            let probe = RenderedViewProbe(moveRow(shortcut: shortcut), width: width, height: 60)
            defer { probe.close() }
            await probe.settle()
            let view = try #require(probe.window.contentView)
            let bitmap = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
            view.cacheDisplay(in: view.bounds, to: bitmap)
            return try #require(bitmap.tiffRepresentation)
        }
        // A row that dropped its cap draws exactly as the row that never had a key.
        #expect(try await picture(shortcut, width: asked) != picture(nil, width: asked))
        #expect(try await picture(shortcut, width: asked - 12) == picture(nil, width: asked - 12))
    }
}
