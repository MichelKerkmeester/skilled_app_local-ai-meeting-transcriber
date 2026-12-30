// ───────────────────────────────────────────────────────────────
// MODULE: Sidebar Counts Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The count order of the sidebar rows: every count stands directly beside its word in the one
// shared count part, folder rows draw no count, and the arrows stand at the right end of their
// rows. The drawing decisions live in the view, so these read its source, as the layout suite does.
import AppKit
import Foundation
import Testing
@testable import TranscriberApp

@Suite("Sidebar counts")
struct SidebarCountsTests {
    private func sourceOfSidebar() throws -> String {
        try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/design-system/organisms/sidebar-view.swift"), encoding: .utf8)
    }

    private func sourceOfOrder() throws -> String {
        try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/sidebar-order.swift"), encoding: .utf8)
    }

    @Test("The Meetings count stands directly beside its word and yields before the word is cut")
    func meetingsCountBesideItsWord() throws {
        let source = try sourceOfSidebar()
        let header = try #require(source.range(of: "private var meetingsSection: some View {"))
        let tree = try #require(source.range(of: "if meetingsExpanded {", range: header.upperBound..<source.endIndex))
        let row = String(source[header.lowerBound..<tree.lowerBound])
        // The count is drawn in the row's own label, in one pair with the word that gives way
        // to the word alone on a narrow column.
        #expect(row.contains("ViewThatFits(in: .horizontal)"), "the count does not yield before the word is cut")
        #expect(row.contains("HStack(spacing: TranscriberTheme.spacing4)"), "the gap before the count is not the small spacing token")
        let word = try #require(row.range(of: "Text(\"Meetings\")"))
        let count = try #require(row.range(of: "meetingsCount", range: word.upperBound..<row.endIndex))
        let between = String(row[word.upperBound..<count.lowerBound])
        #expect(!between.contains("Color.clear"), "a gap still stands between the word and its count")
        // No unseen copy of the count places the new folder button and the arrow any more.
        #expect(!row.contains(".hidden()"), "an unseen copy of the count still stands in the row")
        // The room of the new folder button and the arrow is still kept at the right end.
        #expect(row.contains("meetingsHeaderActionWidth"), "the row no longer keeps the room of its buttons")
    }

    @Test("Folder rows draw no count, their arrow stands at the right end, and VoiceOver still reads the count")
    func folderRowsDrawNoCount() throws {
        let source = try sourceOfSidebar()
        let words = try #require(source.range(of: "private func meetingFilterRowWords("))
        let hover = try #require(source.range(of: "private func hoverFolder(", range: words.upperBound..<source.endIndex))
        let wordsBody = String(source[words.lowerBound..<hover.lowerBound])
        #expect(!wordsBody.contains("SidebarCount"), "a folder row still draws its count")
        let row = try #require(source.range(of: "private func meetingFilterRow("))
        let equatable = try #require(source.range(of: "EquatableSidebarFolderRow(", range: row.upperBound..<source.endIndex))
        let rowBody = String(source[row.lowerBound..<equatable.lowerBound])
        let trailing = try #require(rowBody.range(of: ".overlay(alignment: .trailing)"))
        let after = String(rowBody[trailing.upperBound...])
        #expect(!after.contains("SidebarCount"), "an unseen copy of the count still places the arrow")
        #expect(after.contains("disclosureAction"), "the arrow no longer stands at the right end of the row")
        // VoiceOver still reads how many meetings a folder holds.
        #expect(rowBody.contains("count == 1 ? \"meeting\""), "VoiceOver no longer reads the folder's count")
    }

    @Test("Every page count stands beside its word in the one shared count part")
    func pageCountsBesideTheirWords() throws {
        let source = try sourceOfSidebar()
        let tabRow = try #require(source.range(of: "struct SidebarTabRow: View, Equatable {"))
        let settings = try #require(source.range(of: "private var settingsFootItem", range: tabRow.upperBound..<source.endIndex))
        let body = String(source[tabRow.lowerBound..<settings.lowerBound])
        #expect(body.contains("SidebarCount(text:"), "a page count is not drawn by the shared count part")
        #expect(body.contains("ViewThatFits(in: .horizontal)"), "a page count does not yield before its word is cut")
        let order = try sourceOfOrder()
        #expect(!order.contains("case count("), "the row accessory still carries a count of its own")
        #expect(order.contains("static func count(for"), "no shared rule names the count a page draws beside its word")
    }

    @Test("A large count shortens so it keeps its room beside the word")
    func largeCountsShorten() {
        #expect(SidebarCount.formatted(999) == "999")
        #expect(SidebarCount.formatted(1_234) == "1.2k")
        #expect(SidebarCount.formatted(12_345) == "12k")
    }

    @Test("Every count draws the quiet tertiary ink, which keeps 4.5 to 1 on every plate a row takes")
    func countsDrawTheQuietInk() throws {
        let source = try sourceOfSidebar()
        let part = try #require(source.range(of: "struct SidebarCount: View {"))
        let next = try #require(source.range(of: "// MARK: - 4b.", range: part.upperBound..<source.endIndex))
        let body = String(source[part.lowerBound..<next.lowerBound])
        // The one shared count part draws the quiet ink, not the reading ink of the row's words.
        #expect(body.contains("TranscriberTheme.textTertiary"), "the count does not draw the quiet tertiary ink")
        #expect(!body.contains("TranscriberTheme.textRow"), "the count still draws the white reading ink")
        // The quiet ink keeps 4.5:1 on every plate a sidebar row takes: the column at rest, the
        // hover plate, the selected plate and the faint press overlay over the hover plate.
        let ink = TranscriberTheme.textTertiaryHex
        let pressed = TranscriberContrast.composite(TranscriberPalette.whiteHex,
                                                    opacity: TranscriberTheme.opacityFaint,
                                                    over: TranscriberTheme.backgroundHoverHex)
        let plates = [
            ("column", TranscriberTheme.backgroundBaseHex),
            ("hover", TranscriberTheme.backgroundHoverHex),
            ("selected", TranscriberTheme.surfaceSelectedHex),
            ("pressed", pressed),
        ]
        for (name, plate) in plates {
            #expect(TranscriberContrast.ratio(ink, plate) >= 4.5,
                    "the count ink falls below 4.5:1 on the \(name) plate")
        }
        // The next quieter gray misses 4.5:1 on the selected plate, so tertiary is the quietest
        // ink that does.
        #expect(TranscriberContrast.ratio(TranscriberPalette.smokeHex, TranscriberTheme.surfaceSelectedHex) < 4.5)
    }

    @Test("A count goes only when word, gap and count really do not fit, and no kept column narrows the pair")
    func countYieldsOnlyToRealRoom() throws {
        let source = try sourceOfSidebar()
        let tabRow = try #require(source.range(of: "struct SidebarTabRow: View, Equatable {"))
        let settings = try #require(source.range(of: "private var settingsFootItem", range: tabRow.upperBound..<source.endIndex))
        let body = String(source[tabRow.lowerBound..<settings.lowerBound])
        // No fixed column keeps room at the right for a key sign that is not drawn, and the
        // empty mark stays rigid at no width, so it cannot grow into the pair's room.
        #expect(!body.contains("trailingColumnWidth"), "a fixed column still keeps room for a mark not drawn")
        #expect(body.contains("Color.clear.frame(width: 0"), "the empty mark is not rigid at no width")

        // The room the pair really has at the narrowest column with the mark drawing nothing:
        // The column less its two paddings, the icon slot and the three gaps of the row.
        func room(at column: CGFloat) -> CGFloat {
            rem(column) - rem(TranscriberStep.space8) * 4 - rem(TranscriberStep.glyph20)
                - TranscriberTheme.spacing8 * 3
        }
        let word = AppFonts.font(size: TranscriberStep.text13, weight: .regular)
        let meta = AppFonts.font(size: TranscriberStep.text11, weight: .medium)
        func width(_ text: String, _ font: NSFont) -> CGFloat {
            (text as NSString).size(withAttributes: [.font: font]).width
        }
        func pair(_ label: String, _ count: String) -> CGFloat {
            width(label, word) + TranscriberTheme.spacing4 + width(count, meta)
        }
        // Dictionary and Dictations keep their count at the narrowest column while the mark is
        // empty: word, gap and count fit in the room that is really free.
        #expect(pair("Dictionary", "6") <= room(at: 168),
                "Dictionary loses its count although word, gap and count fit")
        #expect(pair("Dictations", "8") <= room(at: 168),
                "Dictations loses its count although word, gap and count fit")
        // A key sign really on show takes its own room, and only then does the count give way,
        // while the word stays whole.
        let key = max(rem(TranscriberKeyCap.Metrics.inlineMinWidth),
                      width("⌘4", meta) + TranscriberTheme.spacing5 * 2)
        let hovered = room(at: 168) - key
        #expect(pair("Dictionary", "6") > hovered, "the count should give way to a key sign on show")
        #expect(width("Dictionary", word) <= hovered, "the word is cut for its count")
        // At the standard column the count stays beside its word even with the key sign on show.
        #expect(pair("Dictionary", "6") + key <= room(at: 196),
                "the count moves on hover at the standard column")
    }
}
