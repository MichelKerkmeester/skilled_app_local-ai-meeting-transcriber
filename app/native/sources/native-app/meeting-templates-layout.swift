// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Templates Layout
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// The panel widths of the Templates page as pure values: the least and most width of the
/// block list and the example, the least width of the editor between them, and the fit that
/// stands the three panels inside a page width. Widths stand in unzoomed points, so a stored
/// width keeps its share at every zoom, and the page width and every drawn width a view
/// takes are points as drawn at the zoom factor the caller reads.
enum TemplatePanelLayout {
    /// The three panel widths in unzoomed points. A panel that does not stand takes zero.
    struct Widths: Equatable {
        let blocks: CGFloat
        let editor: CGFloat
        let example: CGFloat
    }

    /// The least width of the template list, so a long template name ends in an ellipsis
    /// instead of pushing the Default badge off the row.
    static let libraryLeast: CGFloat = 180
    /// The standard width of the template list in unzoomed points.
    static let libraryStandard: CGFloat = 224
    /// The most width of the template list, past which the editor loses more than the list gains.
    static let libraryMost: CGFloat = 304
    /// The least width of the block list, so the longest block name stands whole.
    static let blocksLeast: CGFloat = 160
    /// The most width of the block list, past which the editor loses more than the list gains.
    static let blocksMost: CGFloat = 280
    /// The least width of the editor, so a card keeps a readable measure in three panels.
    static let editorLeast: CGFloat = 360
    /// The least width of the example, so its task lines wrap instead of cutting.
    static let exampleLeast: CGFloat = 240
    /// The most width of the example, past which the editor falls under its least width.
    static let exampleMost: CGFloat = 560
    /// The standard width of the block list at a page width in unzoomed points: its fluid
    /// role between its least and its most.
    static func standardBlocks(pageUnzoomed: CGFloat) -> CGFloat {
        let role = TranscriberFluidLength.blockColumn
        return TranscriberFluidLength.clamp(role.minimum, pageUnzoomed * role.share, role.maximum)
    }

    /// The standard width of the example at a page width in unzoomed points: its fluid role
    /// between its least and its most.
    static func standardExample(pageUnzoomed: CGFloat) -> CGFloat {
        let role = TranscriberFluidLength.exampleColumn
        return TranscriberFluidLength.clamp(role.minimum, pageUnzoomed * role.share, role.maximum)
    }

    /// The three widths for a page width in points as drawn, at a zoom factor. The block list
    /// and the example take their stored width inside their limits, else their standard, and
    /// the editor takes the rest. When the rest falls under the editor least width the editor
    /// gives way first down to that width, then the example down to its least, then the block
    /// list down to its least, so a narrow page cuts the panel with the most room to spare
    /// first. Nothing is stored here, so the stored widths stand unchanged and return when
    /// the page widens again. A page that is not measured yet takes the widest standards.
    static func fit(pageWidth: CGFloat, storedBlocks: CGFloat?, storedExample: CGFloat?,
                    showsPalette: Bool, showsExampleInline: Bool,
                    factor: CGFloat = TranscriberTheme.zoom.factor) -> Widths {
        guard pageWidth > 0, factor > 0 else {
            return Widths(blocks: showsPalette ? TranscriberFluidLength.blockColumn.maximum : 0,
                          editor: 0,
                          example: showsExampleInline ? TranscriberFluidLength.exampleColumn.maximum : 0)
        }
        let page = pageWidth / factor
        var blocks = showsPalette
            ? TranscriberPanelWidthLogic.resolved(stored: storedBlocks, standard: standardBlocks(pageUnzoomed: page),
                                                  minimum: blocksLeast, maximum: blocksMost)
            : 0
        var example = showsExampleInline
            ? TranscriberPanelWidthLogic.resolved(stored: storedExample, standard: standardExample(pageUnzoomed: page),
                                                  minimum: exampleLeast, maximum: exampleMost)
            : 0
        var editor = page - blocks - example
        if editor < editorLeast {
            var deficit = editorLeast - editor
            let exampleGive = min(deficit, max(example - exampleLeast, 0))
            example -= exampleGive
            deficit -= exampleGive
            let blocksGive = min(deficit, max(blocks - blocksLeast, 0))
            blocks -= blocksGive
            editor = page - blocks - example
        }
        return Widths(blocks: blocks, editor: editor, example: example)
    }

    /// The most width the block list takes at a page width in points as drawn, beside an
    /// example of a fitted width in unzoomed points: its own most, or the width that leaves
    /// the editor its least width, whichever is smaller. A pull stops there, so the third
    /// panel never moves for a pull on this edge.
    static func blocksMaximum(pageWidth: CGFloat, example: CGFloat,
                              factor: CGFloat = TranscriberTheme.zoom.factor) -> CGFloat {
        guard pageWidth > 0, factor > 0 else { return blocksMost }
        return max(blocksLeast, min(blocksMost, pageWidth / factor - example - editorLeast))
    }

    /// The most width the example takes at a page width in points as drawn, beside a block
    /// list of a fitted width in unzoomed points: its own most, or the width that leaves the
    /// editor its least width, whichever is smaller.
    static func exampleMaximum(pageWidth: CGFloat, blocks: CGFloat,
                               factor: CGFloat = TranscriberTheme.zoom.factor) -> CGFloat {
        guard pageWidth > 0, factor > 0 else { return exampleMost }
        return max(exampleLeast, min(exampleMost, pageWidth / factor - blocks - editorLeast))
    }

    /// A width in unzoomed points as drawn at a zoom factor, stepped to a whole point as a
    /// fluid length stands.
    static func drawnWidth(_ unzoomed: CGFloat, factor: CGFloat) -> CGFloat {
        (unzoomed * factor).rounded()
    }

    /// The template list width the library edge names while pulled, in unzoomed points,
    /// with the room the editor and example stand in.
    static func libraryReadout(library: CGFloat, rest: CGFloat) -> String {
        "Templates list \(Int(library.rounded())) · Editor \(Int(rest.rounded()))"
    }

    /// The two widths the block edge names while pulled, in unzoomed points.
    static func blocksReadout(blocks: CGFloat, editor: CGFloat) -> String {
        "Blocks \(Int(blocks.rounded())) · Editor \(Int(editor.rounded()))"
    }

    /// The two widths the example edge names while pulled, in unzoomed points.
    static func exampleReadout(editor: CGFloat, example: CGFloat) -> String {
        "Editor \(Int(editor.rounded())) · Example \(Int(example.rounded()))"
    }
}
