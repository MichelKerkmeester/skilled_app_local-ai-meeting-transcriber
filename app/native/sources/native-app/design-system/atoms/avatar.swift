// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Avatar
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// A person's initials in an Iron circle: 22 points with 11 point type in a row, larger in a
/// detail header. Both sizes are plain points, the view scales them itself and keeps actual size
/// on a floating surface.
struct TranscriberAvatar: View {
    let name: String
    var size = TranscriberAvatarSize.row.side
    var fontSize = TranscriberAvatarSize.row.initialsSize
    /// A voice nobody has named: an empty circle with a dashed edge in place of the filled face.
    var isUnknown = false
    @Environment(\.transcriberZoomExempt) private var exempt
    private var m: TranscriberMetrics { exempt ? .fixed : .live }

    private static let unknownDash: CGFloat = 2

    /// The first letters of up to two words, uppercased, or a question mark when the name has no
    /// letters. One case serves every surface that draws the shared face.
    static func initials(_ name: String) -> String {
        let letters = name.split(whereSeparator: \.isWhitespace).prefix(2).compactMap(\.first)
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }

    var body: some View {
        Text(Self.initials(name))
            .textCase(.uppercase)
            .font(m.font(size: fontSize))
            // Wide letters shrink to fit the circle instead of losing the second one to an ellipsis.
            .transcriberCut(Self.initials(name))
            .minimumScaleFactor(0.7)
            .foregroundStyle(TranscriberTheme.textPrimary)
            .frame(width: m.rem(size), height: m.rem(size))
            .background(isUnknown ? Color.clear : TranscriberTheme.surfaceMark, in: Circle())
            .overlay {
                if isUnknown {
                    Circle().strokeBorder(TranscriberTheme.borderStrong,
                                          style: StrokeStyle(lineWidth: TranscriberTheme.hairline,
                                                             dash: [m.rem(Self.unknownDash)]))
                }
            }
            .accessibilityHidden(true)
    }
}

