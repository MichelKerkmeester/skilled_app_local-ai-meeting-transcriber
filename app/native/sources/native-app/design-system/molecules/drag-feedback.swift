// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Drag Feedback
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What a drag of a meeting or folder draws: the plate under the pointer and the outline and fill
// of the row that takes the drop. The line of a new order is the list row's drop line.
import SwiftUI

// MARK: - 1. MARK
/// What a drop on a row would do, in the words of the row.
enum TranscriberDropLight: Equatable {
    case takes(String)
    case refuses(String)

    var words: String {
        switch self {
        case .takes(let words), .refuses(let words): return words
        }
    }

    var takesDrop: Bool {
        if case .takes = self { return true }
        return false
    }
}

/// What a running drag asks one row to draw. Each row reads its own, so only that row redraws.
@MainActor @Observable
final class TranscriberDragMark {
    var isHeld = false
    var light: TranscriberDropLight?
}

// MARK: - 2. PLATE
/// The held thing under the pointer: its glyph and name, and what a drop would do where the row
/// under it has no room to say so.
struct TranscriberDragPlate: View {
    let title: String
    let glyph: TranscriberPhosphorName
    var detail: String? = nil

    static var maxWidth: CGFloat { rem(320) }

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            TranscriberIcon(glyph, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textSecondary)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(title)
                    .font(TranscriberTheme.calloutSemibold())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                if let detail {
                    Text(detail)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.horizontal, TranscriberTheme.spacing12)
        .padding(.vertical, TranscriberTheme.spacing6)
        .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .strokeBorder(TranscriberTheme.borderStrong, lineWidth: TranscriberTheme.hairline)
        }
        .frame(maxWidth: Self.maxWidth, alignment: .leading)
        .fixedSize()
    }
}

// MARK: - 3. TARGET
/// The faint fill and accent outline of the row that takes the drop.
struct TranscriberDropOutline: View {
    let mark: TranscriberDragMark
    var radius: CGFloat = TranscriberTheme.cornerSelection

    var body: some View {
        if mark.light?.takesDrop == true {
            RoundedRectangle(cornerRadius: radius)
                .fill(TranscriberTheme.accentSubtle)
                .overlay {
                    RoundedRectangle(cornerRadius: radius)
                        .strokeBorder(TranscriberTheme.accentText, lineWidth: TranscriberTheme.focusRingWidth)
                }
                .allowsHitTesting(false)
        }
    }
}

extension View {
    /// The dashed edge of a slot that takes a dragged thing and carries words of its own.
    /// The slot draws its tint fill and its words, so only the edge stands here.
    func transcriberDashedDropOutline(radius: CGFloat) -> some View {
        overlay {
            RoundedRectangle(cornerRadius: radius)
                .strokeBorder(TranscriberTheme.accentText,
                              style: StrokeStyle(lineWidth: TranscriberTheme.hairline, dash: [4]))
        }
    }
}
