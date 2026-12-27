// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Step
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
//
// Section Index:
// 1. SPACE             2. CORNER            3. TEXT
// 4. GLYPH             5. STROKE            6. OPACITY
// 7. STROKE ROLES      8. LABEL AND WASH ROLES  9. PRINTED PAGE
// ───────────────────────────────────────────────────────────────

import SwiftUI

/// Plain points with no meaning and no scaling. The theme scales a step once into a role,
/// and a component metric reads a step as the plain length its caller scales. A step never
/// reads the palette, and a length read from a step is never scaled twice.
enum TranscriberStep {
    // ═══════════════════════════════════════════════════════════
    // MARK: - 1. SPACE - Plain lengths with no meaning and no scaling
    // ═══════════════════════════════════════════════════════════
    static let space2: CGFloat = 2
    static let space3: CGFloat = 3
    static let space4: CGFloat = 4
    static let space5: CGFloat = 5
    static let space6: CGFloat = 6
    static let space8: CGFloat = 8
    static let space9: CGFloat = 9
    static let space10: CGFloat = 10
    static let space12: CGFloat = 12
    static let space14: CGFloat = 14
    static let space16: CGFloat = 16
    static let space20: CGFloat = 20
    static let space24: CGFloat = 24
    static let space32: CGFloat = 32

    // ═══════════════════════════════════════════════════════════
    // MARK: - 2. CORNER - Plain corner lengths before a role names them
    // ═══════════════════════════════════════════════════════════
    static let corner1: CGFloat = 1
    static let corner2: CGFloat = 2
    static let corner4: CGFloat = 4
    static let corner6: CGFloat = 6
    static let corner8: CGFloat = 8
    static let corner12: CGFloat = 12
    static let corner14: CGFloat = 14
    static let corner16: CGFloat = 16
    static let corner20: CGFloat = 20

    // ═══════════════════════════════════════════════════════════
    // MARK: - 3. TEXT - Plain text sizes before a role names them
    // ═══════════════════════════════════════════════════════════
    static let text11: CGFloat = 11
    static let text12: CGFloat = 12
    static let text13: CGFloat = 13
    static let text14: CGFloat = 14
    static let text15: CGFloat = 15
    static let text16: CGFloat = 16
    static let text18: CGFloat = 18
    static let text20: CGFloat = 20
    static let text24: CGFloat = 24
    static let text32: CGFloat = 32

    // ═══════════════════════════════════════════════════════════
    // MARK: - 4. GLYPH - Plain glyph sizes before a role names them
    // ═══════════════════════════════════════════════════════════
    static let glyph10: CGFloat = 10
    static let glyph12: CGFloat = 12
    static let glyph14: CGFloat = 14
    static let glyph16: CGFloat = 16
    static let glyph18: CGFloat = 18
    static let glyph20: CGFloat = 20
    static let glyph32: CGFloat = 32

    // ═══════════════════════════════════════════════════════════
    // MARK: - 5. STROKE - Plain stroke widths before a role names them
    // ═══════════════════════════════════════════════════════════
    static let strokeHalf: CGFloat = 0.5
    static let strokeHairline: CGFloat = 1
    static let strokeMedium: CGFloat = 1.5
    static let strokeStrong: CGFloat = 2
    static let stroke3: CGFloat = 3

    // ═══════════════════════════════════════════════════════════
    // MARK: - 6. OPACITY - Plain opacity steps before a role names them
    // ═══════════════════════════════════════════════════════════
    static let opacityFaint: Double = 0.05
    static let opacitySubtle: Double = 0.10
    static let opacityLight: Double = 0.20
    static let opacityMedium: Double = 0.40
    static let opacityStrong: Double = 0.60
    static let opacityHeavy: Double = 0.80
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 7. STROKE ROLES - Stroke roles in the metrics scale
// ═══════════════════════════════════════════════════════════════
extension TranscriberMetrics {
    /// A stroke of half a step above the hairline. It follows the zoom once.
    var strokeMedium: CGFloat { rem(TranscriberStep.strokeMedium) }
    /// A stroke of two points. It follows the zoom once.
    var strokeStrong: CGFloat { rem(TranscriberStep.strokeStrong) }
    /// The ring stroke of the computer use cursor. It follows the zoom once, and a surface
    /// that keeps actual size reads it from `TranscriberTheme.fixed`.
    var strokeCursorRing: CGFloat { rem(TranscriberStep.stroke3) }
    /// Half a hairline, for the edge of a drawn notes table box. It never follows the zoom,
    /// like the hairline itself.
    var strokeHairlineHalf: CGFloat { TranscriberStep.strokeHalf }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 8. LABEL AND WASH ROLES - Label and wash roles in the theme
// ═══════════════════════════════════════════════════════════════
extension TranscriberTheme {
    /// Raycast Ash for labels in a detail pane and a keyboard list. It stays lighter than the
    /// tertiary text step, so it keeps its contrast on a selected row.
    static let textLabelHex = TranscriberPalette.ashHex
    static let textLabel = Color(hex: textLabelHex)
    /// Raycast Iron for initials, an icon square and the label on a Mist fill.
    static let surfaceMarkHex = TranscriberPalette.ironHex
    static let surfaceMark = Color(hex: surfaceMarkHex)

    /// The wash a meeting in progress takes over its fill.
    static let liveWash: Double = 0.08
    /// The wash a meeting still to come takes over its fill.
    static let upcomingWash: Double = 0.08
    /// The wash a today row takes over the page under its day cell and lanes.
    static let todayRowWash: Double = 0.03
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 9. PRINTED PAGE - Exported page sizes
// ═══════════════════════════════════════════════════════════════
/// The lengths of the printed page. Paper keeps its own points at every zoom, so the exporter
/// reads these lengths and never a screen step.
enum ExportPageMetrics {
    /// The width of a printed US Letter page.
    static let pageWidth: CGFloat = 612
    /// The height of a printed US Letter page.
    static let pageHeight: CGFloat = 792
    /// The margin on every side of the printed page.
    static let margin: CGFloat = 72
    /// The type size of the empty line that stands for a horizontal rule.
    static let ruleGapSize: CGFloat = 4
    /// The type size of the body words of a printed meeting.
    static let bodySize: CGFloat = 13
    /// The type size of the first heading level of a printed meeting.
    static let heading1Size: CGFloat = 22
    /// The type size of the second heading level of a printed meeting.
    static let heading2Size: CGFloat = 17
    /// The type size of the third heading level of a printed meeting.
    static let heading3Size: CGFloat = 14
}
