// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Update Badge
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - 1. UPDATE BADGE
/// The app's one update badge: a Mist capsule with a down-arrow glyph and a short word in the
/// Iron ink of an accent fill. The sidebar Settings row draws the label size while the icon and
/// whole label fit and drops to the indicator size before the row could truncate its label.
struct TranscriberUpdateBadge: View {
    enum Size: Equatable {
        case label
        case indicator
    }

    let label: String
    var symbol: String = "arrow.down"
    var size: Size = .label
    let accessibilityLabel: String
    var accessibilityValue: String = ""

    private var horizontalPadding: CGFloat {
        size == .label ? TranscriberTheme.spacing8 : TranscriberTheme.spacing6
    }

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing4) {
            TranscriberStoredIcon(symbol: symbol, size: TranscriberTheme.glyphSmall)
            if size == .label {
                Text(label)
                    .font(TranscriberTheme.metadata().weight(.bold))
                    .lineLimit(1)
            }
        }
        .foregroundStyle(TranscriberTheme.onAccent)
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, TranscriberTheme.spacing4)
        .background(TranscriberTheme.accent)
        .clipShape(Capsule())
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(accessibilityValue)
    }
}
