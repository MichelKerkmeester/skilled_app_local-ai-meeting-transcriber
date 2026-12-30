// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Step
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
//
// Section Index:
// 1. SPACE             2. CORNER            3. TEXT
// 4. GLYPH             5. STROKE            6. OPACITY
// 7. STROKE ROLES      8. LABEL AND WASH ROLES  9. PRINTED PAGE
// 10. TOKEN TRIAL
// ───────────────────────────────────────────────────────────────

import Foundation
import SwiftUI

/// Plain points with no meaning and no scaling. The theme scales a step once into a role,
/// and a component metric reads a step as the plain length its caller scales. A step never
/// reads the palette, and a length read from a step is never scaled twice.
enum TranscriberStep {
    // ═══════════════════════════════════════════════════════════
    // MARK: - 1. SPACE - Plain lengths with no meaning and no scaling
    // ═══════════════════════════════════════════════════════════
    static let space2: CGFloat = TranscriberTokenTrial.space(2)
    static let space3: CGFloat = TranscriberTokenTrial.space(3)
    static let space4: CGFloat = TranscriberTokenTrial.space(4)
    static let space5: CGFloat = TranscriberTokenTrial.space(5)
    static let space6: CGFloat = TranscriberTokenTrial.space(6)
    static let space8: CGFloat = TranscriberTokenTrial.space(8)
    static let space9: CGFloat = TranscriberTokenTrial.space(9)
    static let space10: CGFloat = TranscriberTokenTrial.space(10)
    static let space12: CGFloat = TranscriberTokenTrial.space(12)
    static let space14: CGFloat = TranscriberTokenTrial.space(14)
    static let space16: CGFloat = TranscriberTokenTrial.space(16)
    static let space20: CGFloat = TranscriberTokenTrial.space(20)
    static let space24: CGFloat = TranscriberTokenTrial.space(24)
    static let space32: CGFloat = TranscriberTokenTrial.space(32)

    // ═══════════════════════════════════════════════════════════
    // MARK: - 2. CORNER - Plain corner lengths before a role names them
    // ═══════════════════════════════════════════════════════════
    static let corner1: CGFloat = TranscriberTokenTrial.corner(1)
    static let corner2: CGFloat = TranscriberTokenTrial.corner(2)
    static let corner3: CGFloat = TranscriberTokenTrial.corner(3)
    static let corner4: CGFloat = TranscriberTokenTrial.corner(4)
    static let corner6: CGFloat = TranscriberTokenTrial.corner(6)
    static let corner8: CGFloat = TranscriberTokenTrial.corner(8)
    static let corner12: CGFloat = TranscriberTokenTrial.corner(12)
    static let corner14: CGFloat = TranscriberTokenTrial.corner(14)
    static let corner16: CGFloat = TranscriberTokenTrial.corner(16)
    static let corner20: CGFloat = TranscriberTokenTrial.corner(20)

    // ═══════════════════════════════════════════════════════════
    // MARK: - 3. TEXT - Plain text sizes before a role names them
    // ═══════════════════════════════════════════════════════════
    static let text11: CGFloat = TranscriberTokenTrial.text(11)
    static let text13: CGFloat = TranscriberTokenTrial.text(13)
    static let text16: CGFloat = TranscriberTokenTrial.text(16)
    static let text20: CGFloat = TranscriberTokenTrial.text(20)

    /// A width that holds words, so it grows with their size, and with the spacing step once
    /// for each gap that stands in it. At the standard steps it is the width given.
    static func roomFor(_ width: CGFloat, gaps: CGFloat = 0) -> CGFloat {
        width * text13 / 13 + gaps * (space8 - 8)
    }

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

// ═══════════════════════════════════════════════════════════════
// MARK: - 10. TOKEN TRIAL - One changed family for a picture
// ═══════════════════════════════════════════════════════════════

/// One changed token family, for a picture that shows what follows it. A Debug build reads
/// `TRANSCRIBER_TOKEN_TRIAL` once, such as `spacing=1.5,accent=FF7A00`. A release build reads
/// nothing, so every function here gives back the value it is given.
///
/// `spacing`, `corner` and `type` multiply their steps, `control` adds points to the three
/// control heights, `accent` and `hairline` are colors as six hex digits.
enum TranscriberTokenTrial {
    static func values(_ text: String) -> [String: String] {
        var values: [String: String] = [:]
        for part in text.split(separator: ",") {
            let pair = part.split(separator: "=")
            if pair.count == 2 { values[String(pair[0])] = String(pair[1]) }
        }
        return values
    }

    static func scaled(_ value: CGFloat, by factor: String?) -> CGFloat {
        value * (factor.flatMap(Double.init).map { CGFloat($0) } ?? 1)
    }

    static func added(_ value: CGFloat, _ points: String?) -> CGFloat {
        value + (points.flatMap(Double.init).map { CGFloat($0) } ?? 0)
    }

    static func color(_ hex: Int, as digits: String?) -> Int {
        digits.flatMap { Int($0, radix: 16) } ?? hex
    }

#if DEBUG
    private static let current = values(ProcessInfo.processInfo.environment["TRANSCRIBER_TOKEN_TRIAL"] ?? "")

    static func space(_ value: CGFloat) -> CGFloat { scaled(value, by: current["spacing"]) }
    static func corner(_ value: CGFloat) -> CGFloat { scaled(value, by: current["corner"]) }
    static func text(_ value: CGFloat) -> CGFloat { scaled(value, by: current["type"]) }
    static func control(_ value: CGFloat) -> CGFloat { added(value, current["control"]) }
    static func accent(_ hex: Int) -> Int { color(hex, as: current["accent"]) }
    static func hairline(_ hex: Int) -> Int { color(hex, as: current["hairline"]) }
#else
    @inline(__always) static func space(_ value: CGFloat) -> CGFloat { value }
    @inline(__always) static func corner(_ value: CGFloat) -> CGFloat { value }
    @inline(__always) static func text(_ value: CGFloat) -> CGFloat { value }
    @inline(__always) static func control(_ value: CGFloat) -> CGFloat { value }
    @inline(__always) static func accent(_ hex: Int) -> Int { hex }
    @inline(__always) static func hairline(_ hex: Int) -> Int { hex }
#endif
}
