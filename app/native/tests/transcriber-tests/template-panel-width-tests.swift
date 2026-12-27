// ───────────────────────────────────────────────────────────────
// MODULE: Template Panel Width Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

@Suite("Template panel widths")
struct TemplatePanelWidthTests {
    @Test("the limits stand as the page sizes its panels")
    func limits() {
        #expect(TemplatePanelLayout.blocksLeast == 160)
        #expect(TemplatePanelLayout.blocksMost == 280)
        #expect(TemplatePanelLayout.editorLeast == 360)
        #expect(TemplatePanelLayout.exampleLeast == 240)
        #expect(TemplatePanelLayout.exampleMost == 560)
        #expect(TranscriberFluidLength.blockColumn.minimum == TemplatePanelLayout.blocksLeast)
        #expect(TranscriberFluidLength.exampleColumn.minimum == 284)
        #expect(TemplatePanelLayout.standardBlocks(pageUnzoomed: 700) == 160)
        #expect(TemplatePanelLayout.standardBlocks(pageUnzoomed: 850) == 170)
        #expect(TemplatePanelLayout.standardBlocks(pageUnzoomed: 1000) == 180)
        #expect(TemplatePanelLayout.standardExample(pageUnzoomed: 600) == 284)
        #expect(TemplatePanelLayout.standardExample(pageUnzoomed: 800) == 300)
        #expect(TemplatePanelLayout.standardExample(pageUnzoomed: 1000) == 344)
    }

    @Test("without a chosen width the panels take their standards and the editor takes the rest")
    func standards() {
        let fit = TemplatePanelLayout.fit(pageWidth: 1120, storedBlocks: nil, storedExample: nil,
                                          showsPalette: true, showsExampleInline: true, factor: 1)
        #expect(fit == TemplatePanelLayout.Widths(blocks: 180, editor: 596, example: 344))
        let folded = TemplatePanelLayout.fit(pageWidth: 800, storedBlocks: nil, storedExample: 300,
                                             showsPalette: true, showsExampleInline: false, factor: 1)
        #expect(folded.blocks == 160)
        #expect(folded.example == 0)
        #expect(folded.editor == 640)
        let alone = TemplatePanelLayout.fit(pageWidth: 500, storedBlocks: 200, storedExample: 300,
                                            showsPalette: false, showsExampleInline: false, factor: 1)
        #expect(alone == TemplatePanelLayout.Widths(blocks: 0, editor: 500, example: 0))
    }

    @Test("a chosen width stands inside its limits and a width outside them takes the standard")
    func storedWidths() {
        let chosen = TemplatePanelLayout.fit(pageWidth: 1120, storedBlocks: 200, storedExample: 296,
                                             showsPalette: true, showsExampleInline: true, factor: 1)
        #expect(chosen == TemplatePanelLayout.Widths(blocks: 200, editor: 624, example: 296))
        let outside = TemplatePanelLayout.fit(pageWidth: 1120, storedBlocks: 281, storedExample: 239,
                                              showsPalette: true, showsExampleInline: true, factor: 1)
        #expect(outside.blocks == 180)
        #expect(outside.example == 344)
        let broken = TemplatePanelLayout.fit(pageWidth: 1120, storedBlocks: .nan, storedExample: .infinity,
                                             showsPalette: true, showsExampleInline: true, factor: 1)
        #expect(broken.blocks == 180)
        #expect(broken.example == 344)
    }

    @Test("a pull of one edge never moves the third panel and stops where the editor keeps its least width")
    func coupledPull() {
        let examplePulled = TemplatePanelLayout.fit(pageWidth: 924, storedBlocks: nil, storedExample: 296,
                                                    showsPalette: true, showsExampleInline: true, factor: 1)
        #expect(examplePulled == TemplatePanelLayout.Widths(blocks: 180, editor: 448, example: 296))
        let blocksPulled = TemplatePanelLayout.fit(pageWidth: 924, storedBlocks: 200, storedExample: nil,
                                                   showsPalette: true, showsExampleInline: true, factor: 1)
        #expect(blocksPulled == TemplatePanelLayout.Widths(blocks: 200, editor: 380, example: 344))
        #expect(TemplatePanelLayout.blocksMaximum(pageWidth: 1120, example: 344, factor: 1) == 280)
        #expect(TemplatePanelLayout.blocksMaximum(pageWidth: 860, example: 240, factor: 1) == 260)
        #expect(TemplatePanelLayout.exampleMaximum(pageWidth: 1120, blocks: 180, factor: 1) == 560)
        #expect(TemplatePanelLayout.exampleMaximum(pageWidth: 900, blocks: 280, factor: 1) == 260)
        #expect(TemplatePanelLayout.exampleMaximum(pageWidth: 900, blocks: 0, factor: 1) == 540)
    }

    @Test("a narrow page gives way from the editor, then the example, then the block list, and stored widths return")
    func narrowOrder() {
        func fit(_ page: CGFloat) -> TemplatePanelLayout.Widths {
            TemplatePanelLayout.fit(pageWidth: page, storedBlocks: 280, storedExample: 560,
                                    showsPalette: true, showsExampleInline: true, factor: 1)
        }
        #expect(fit(1120) == TemplatePanelLayout.Widths(blocks: 280, editor: 360, example: 480))
        #expect(fit(900) == TemplatePanelLayout.Widths(blocks: 280, editor: 360, example: 260))
        #expect(fit(860) == TemplatePanelLayout.Widths(blocks: 260, editor: 360, example: 240))
        #expect(fit(800) == TemplatePanelLayout.Widths(blocks: 200, editor: 360, example: 240))
        // The stored widths stand unchanged, so a wide page again takes them whole. The
        // editor least width still bounds the example there, as a pull would be bounded.
        #expect(fit(1400) == TemplatePanelLayout.Widths(blocks: 280, editor: 560, example: 560))
        let twoPanels = TemplatePanelLayout.fit(pageWidth: 600, storedBlocks: 280, storedExample: nil,
                                                showsPalette: true, showsExampleInline: false, factor: 1)
        #expect(twoPanels == TemplatePanelLayout.Widths(blocks: 240, editor: 360, example: 0))
        let textPanels = TemplatePanelLayout.fit(pageWidth: 600, storedBlocks: nil, storedExample: 300,
                                                 showsPalette: false, showsExampleInline: true, factor: 1)
        #expect(textPanels == TemplatePanelLayout.Widths(blocks: 0, editor: 360, example: 240))
    }

    @Test("the sweep of page widths and zoom steps keeps the sums and the least widths")
    func sweep() {
        for factor in [CGFloat(1), 1.5, 2] {
            for page in stride(from: CGFloat(417), through: 1920, by: 37) {
                let showsExample = page >= 900
                let showsPalette = page >= 520
                let fit = TemplatePanelLayout.fit(pageWidth: page * factor, storedBlocks: 280,
                                                  storedExample: 560, showsPalette: showsPalette,
                                                  showsExampleInline: showsExample, factor: factor)
                let sum = fit.blocks + fit.editor + fit.example
                #expect(abs(sum - page) < 0.01, "page \(page) at \(factor)x sums to \(sum)")
                if showsPalette {
                    #expect(fit.blocks >= TemplatePanelLayout.blocksLeast - 0.01, "page \(page) blocks at \(factor)x")
                    #expect(fit.blocks <= TemplatePanelLayout.blocksMost + 0.01, "page \(page) blocks at \(factor)x")
                } else {
                    #expect(fit.blocks == 0, "page \(page) blocks at \(factor)x")
                }
                if showsExample {
                    #expect(fit.example >= TemplatePanelLayout.exampleLeast - 0.01, "page \(page) example at \(factor)x")
                    #expect(fit.example <= TemplatePanelLayout.exampleMost + 0.01, "page \(page) example at \(factor)x")
                } else {
                    #expect(fit.example == 0, "page \(page) example at \(factor)x")
                }
                if showsPalette || showsExample {
                    #expect(fit.editor >= TemplatePanelLayout.editorLeast - 0.01, "page \(page) editor at \(factor)x")
                }
                #expect(TemplatePanelLayout.drawnWidth(fit.example, factor: factor)
                    == (fit.example * factor).rounded(), "drawn example at \(factor)x")
            }
        }
        // Stored widths are unzoomed, so the same page at two zooms stands at the same widths.
        for factor in [1.0, 1.5, 2.0] {
            let fit = TemplatePanelLayout.fit(pageWidth: 924 * factor, storedBlocks: nil, storedExample: 296,
                                              showsPalette: true, showsExampleInline: true, factor: factor)
            #expect(fit == TemplatePanelLayout.Widths(blocks: 180, editor: 448, example: 296), "zoom \(factor)x")
        }
    }

    @Test("the readouts name the two panels of the edge in unzoomed points")
    func readouts() {
        #expect(TemplatePanelLayout.blocksReadout(blocks: 200, editor: 380) == "Blocks 200 · Editor 380")
        #expect(TemplatePanelLayout.exampleReadout(editor: 448, example: 296) == "Editor 448 · Example 296")
        #expect(TemplatePanelLayout.blocksReadout(blocks: 200.4, editor: 380.6) == "Blocks 200 · Editor 381")
        #expect(TranscriberPanelWidthLogic.accessibilityValue(width: 448) == "448 points")
    }

    @Test("a chosen width is kept in its own store, forgotten on reset, and a broken value takes the standard")
    @MainActor
    func storage() throws {
        let suite = "TemplatePanelWidthTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = TranscriberPanelWidthStore(defaults: defaults)

        #expect(store.storedWidth(panel: TranscriberPanelWidthID.templatesBlocks) == nil)
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.templatesExample) == nil)
        store.setWidth(200, panel: TranscriberPanelWidthID.templatesBlocks)
        store.setWidth(296, panel: TranscriberPanelWidthID.templatesExample)
        #expect(store.width(panel: TranscriberPanelWidthID.templatesBlocks, standard: 180,
                            minimum: 160, maximum: 280) == 200)
        #expect(store.width(panel: TranscriberPanelWidthID.templatesExample, standard: 344,
                            minimum: 240, maximum: 560) == 296)
        // A reset forgets the number, so the fit follows the fluid standard again.
        store.clear(panel: TranscriberPanelWidthID.templatesBlocks)
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.templatesBlocks) == nil)
        let afterReset = TemplatePanelLayout.fit(
            pageWidth: 924, storedBlocks: store.storedWidth(panel: TranscriberPanelWidthID.templatesBlocks),
            storedExample: store.storedWidth(panel: TranscriberPanelWidthID.templatesExample),
            showsPalette: true, showsExampleInline: true, factor: 1)
        #expect(afterReset.blocks == 180)
        #expect(afterReset.example == 296)

        defaults.set("broken", forKey: "panelWidth.\(TranscriberPanelWidthID.templatesExample)")
        store.reload()
        #expect(store.width(panel: TranscriberPanelWidthID.templatesExample, standard: 344,
                            minimum: 240, maximum: 560) == 344)
        defaults.set(Double.infinity, forKey: "panelWidth.\(TranscriberPanelWidthID.templatesBlocks)")
        store.reload()
        #expect(store.width(panel: TranscriberPanelWidthID.templatesBlocks, standard: 180,
                            minimum: 160, maximum: 280) == 180)
    }

    @Test("an unmeasured page takes the widest standards and no editor")
    func unmeasured() {
        let fit = TemplatePanelLayout.fit(pageWidth: 0, storedBlocks: 200, storedExample: 296,
                                          showsPalette: true, showsExampleInline: true, factor: 1)
        #expect(fit.blocks == 180)
        #expect(fit.example == 344)
        #expect(fit.editor == 0)
    }
}
