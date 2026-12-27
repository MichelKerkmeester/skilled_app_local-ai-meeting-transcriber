// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Page Grid
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
//
// Section Index:
// 1. ROWS              2. EDGES AND GAPS    3. COLUMNS
// 4. BREAKPOINTS
// ───────────────────────────────────────────────────────────────

import SwiftUI

/// The lines every page of the main window stands on, so the edge of the content does not move
/// from page to page. Every value is in plain points: pass it through `rem(_:)`, except in a pure
/// layout function that takes a zoom factor of its own.
enum TranscriberPageGrid {
    // ═══════════════════════════════════════════════════════════
    // MARK: - 1. ROWS - Rows under the window title
    // ═══════════════════════════════════════════════════════════
    /// The page bar, always the first row, and the inset of its title.
    static let barHeight: CGFloat = 38
    static let barTitleInset: CGFloat = TranscriberStep.space12
    /// The path row, always the second row of a page that has a path.
    static let pathRowHeight: CGFloat = TranscriberBrowserMetrics.header
    static let actionsRowHeight: CGFloat = 36
    static let searchRowHeight: CGFloat = 48
    /// The room over and under a large control in the page bar, and the height that makes.
    static let pageBarInset: CGFloat = TranscriberStep.space10
    static let pageBarHeight: CGFloat = TranscriberControlSize.large.height + 2 * pageBarInset

    // ═══════════════════════════════════════════════════════════
    // MARK: - 2. EDGES AND GAPS - Side margins and gaps between page parts
    // ═══════════════════════════════════════════════════════════
    /// The side margin of cards and forms, at every window width.
    static let gutter: CGFloat = TranscriberStep.space24
    /// A list page runs its plates closer to the edge, with the text on a line of its own.
    static let listPlateInset: CGFloat = TranscriberStep.space6
    static let listTextInset: CGFloat = TranscriberStep.space16
    /// The plates of a side list column, as Settings and Templates draw it, on both sides.
    static let sideListInset: CGFloat = TranscriberStep.space12
    /// The first content under the bar on a page of cards, and the gap between two cards.
    static let contentTop: CGFloat = TranscriberStep.space20
    static let cardGap: CGFloat = TranscriberStep.space16

    // ═══════════════════════════════════════════════════════════
    // MARK: - 3. COLUMNS - Column widths and their limits
    // ═══════════════════════════════════════════════════════════
    static let readingColumn: CGFloat = MeetingPageMetrics.contentColumnWidth
    static let readingText: CGFloat = MeetingPageMetrics.readingMaxWidth
    static let formColumn: CGFloat = 784
    /// The widest list, table or chart page, centred beyond it.
    static let wideColumn: CGFloat = 1240
    /// The least a main list keeps while other panes stand beside it.
    static let mainListMinimum: CGFloat = 400
    /// The preview pane: compact, regular, then a share of the pane above `previewGrowthStart`.
    static let previewCompact: CGFloat = TranscriberBrowserMetrics.compactPreview
    static let preview: CGFloat = TranscriberBrowserMetrics.preview
    static let previewMaximum: CGFloat = 520
    static let previewGrowthStart: CGFloat = 1243
    static let previewGrowth: CGFloat = 0.28

    // ═══════════════════════════════════════════════════════════
    // MARK: - 4. BREAKPOINTS - Widths where a page changes its layout
    // ═══════════════════════════════════════════════════════════
    /// One column below this page width. Insights and Templates change at `twoColumnBreakpoint`.
    static let narrowBreakpoint: CGFloat = 760
    static let twoColumnBreakpoint: CGFloat = 900

    /// Whether a pane is under a breakpoint. `width` is the raw width of the pane, so the
    /// breakpoint grows with the zoom: at 150 percent a pane of 930 points is a pane of 620.
    static func isBelow(_ breakpoint: CGFloat, width: CGFloat,
                        factor: CGFloat = TranscriberTheme.zoom.factor) -> Bool {
        width < breakpoint * factor
    }
}
