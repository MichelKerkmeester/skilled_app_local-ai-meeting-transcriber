// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Pane Metrics
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The width rules of the pane beside a meetings list. A pulled width stands inside fixed
// limits, gives way where the list beside it would fall under its least width, and keeps
// the share it was stored at under another zoom.
import Foundation
import SwiftUI
import TranscriberCore

// MARK: - 1. METRICS
enum MeetingsPaneMetrics {
    /// Under this page width, in unzoomed points, a pane beside the list folds away.
    static let foldsBelow: CGFloat = TranscriberPageGrid.narrowBreakpoint
    /// The least and the most width the pane beside a meetings list takes when its edge is
    /// pulled, in unzoomed points. Its standard is the side panel share of the page.
    static let previewMinimum: CGFloat = 240
    static let previewMaximum: CGFloat = 560
    /// The least and the most width the list beside a pane takes when its edge is pulled,
    /// in unzoomed points. Its standard is the side panel share of the page.
    static let listMinimum: CGFloat = 240
    static let listMaximum: CGFloat = 560

    /// The least width the main part beside a pulled edge keeps, in points as drawn.
    static func mainLeastWidth(factor: CGFloat) -> CGFloat {
        TranscriberMetrics(factor: factor).rem(TranscriberPageGrid.mainListMinimum)
    }

    /// The drawn width of the pane beside a list. A chosen width stands above the side
    /// panel share inside its limits and gives way where the main part beside it would
    /// fall under `mainLeast`, so the chosen width waits for a wider page.
    static func previewWidth(page: CGFloat, factor: CGFloat, chosenWidth: CGFloat?,
                             mainLeast: CGFloat) -> CGFloat {
        let standard = TranscriberFluidLength.sidePanel.points(width: page, factor: factor)
        guard let chosenWidth, factor > 0 else { return standard }
        let drawn = (TranscriberPanelWidthLogic.resolved(
            stored: chosenWidth, standard: standard / factor,
            minimum: previewMinimum, maximum: previewMaximum) * factor).rounded()
        return fitted(drawn, page: page, mainLeast: mainLeast)
    }

    /// The drawn width of the list beside a pane. A folded page gives the list the whole
    /// width. A chosen width stands inside its limits and gives way under the least width.
    static func listWidth(page: CGFloat, factor: CGFloat = TranscriberTheme.zoom.factor,
                          chosenWidth: CGFloat? = nil) -> CGFloat {
        if isFolded(page: page, factor: factor) { return page }
        let standard = TranscriberFluidLength.sidePanel.points(width: page, factor: factor)
        guard let chosenWidth, factor > 0 else { return standard }
        let drawn = (TranscriberPanelWidthLogic.resolved(
            stored: chosenWidth, standard: standard / factor,
            minimum: listMinimum, maximum: listMaximum) * factor).rounded()
        return fitted(drawn, page: page, mainLeast: mainLeastWidth(factor: factor))
    }

    /// The most width a pull of the list edge reaches in points as drawn, so the pane
    /// beside it keeps its least width while the edge moves.
    static func listPullMaximum(page: CGFloat, factor: CGFloat) -> CGFloat {
        pullMaximum(page: page, factor: factor, least: listMinimum, most: listMaximum,
                    mainLeast: mainLeastWidth(factor: factor))
    }

    /// The most width a pull of the pane edge reaches in points as drawn, so the list
    /// beside it keeps its least width while the edge moves.
    static func previewPullMaximum(page: CGFloat, factor: CGFloat, mainLeast: CGFloat) -> CGFloat {
        pullMaximum(page: page, factor: factor, least: previewMinimum, most: previewMaximum,
                    mainLeast: mainLeast)
    }

    private static func pullMaximum(page: CGFloat, factor: CGFloat, least: CGFloat, most: CGFloat,
                                    mainLeast: CGFloat) -> CGFloat {
        let metrics = TranscriberMetrics(factor: factor)
        return max(metrics.rem(least),
                   min(metrics.rem(most), fitted(metrics.rem(most), page: page, mainLeast: mainLeast)))
    }

    /// A drawn panel width held so the main part beside it keeps `mainLeast` and the hairline
    /// between them.
    private static func fitted(_ drawn: CGFloat, page: CGFloat, mainLeast: CGFloat) -> CGFloat {
        min(drawn, max(0, page - TranscriberTheme.hairline - mainLeast))
    }

    static func isFolded(page: CGFloat, factor: CGFloat = TranscriberTheme.zoom.factor) -> Bool {
        page / factor < foldsBelow
    }

    /// Whether an open pane covers the list below the week instead of standing beside it.
    /// Under this page width, in unzoomed points, a name beside the pane does not read
    /// whole, so the pane takes the whole room under the week and the list keeps its
    /// place under it. The width is the fold width plus the least pane width.
    static func panelCovers(page: CGFloat, factor: CGFloat = TranscriberTheme.zoom.factor) -> Bool {
        guard factor > 0 else { return false }
        return page / factor < foldsBelow + previewMinimum
    }
}

extension PerformanceCounters.Name {
    /// A meeting row of the list drew its body again.
    static let meetingRowBodyRuns = PerformanceCounters.Name(rawValue: "meetingRowBodyRuns")
    /// The action tree of the meetings page's action panel was built.
    static let meetingsActionTreeBuilds = PerformanceCounters.Name(rawValue: "meetingsActionTreeBuilds")
    /// The Today band shell described its band again.
    static let meetingsTodayBandRuns = PerformanceCounters.Name(rawValue: "meetingsTodayBandRuns")
    /// The path bar shell described its bar again.
    static let meetingsHeaderRuns = PerformanceCounters.Name(rawValue: "meetingsHeaderRuns")
    /// The Today overview was computed rather than read from its memory.
    static let meetingsTodayOverviewsMade = PerformanceCounters.Name(rawValue: "meetingsTodayOverviewsMade")
}
