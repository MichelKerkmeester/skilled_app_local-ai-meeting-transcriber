// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Choice Chip
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// A pill that names one choice or one value: a filter with its count, a category to pick or a
/// heard spelling. One chip of a row is chosen, which fills it and tells VoiceOver so. A chip
/// with no title draws its glyph alone and takes its name from `spokenTitle`.
struct TranscriberChoiceChip: View {
    let title: String
    var symbol: TranscriberPhosphorName? = nil
    var isChosen = false
    var spokenTitle: String? = nil
    let action: () -> Void
    @State private var isHovered = false
    @FocusState private var isFocused: Bool

    var body: some View {
        Button(action: action) {
            HStack(spacing: TranscriberTheme.spacing4) {
                if !title.isEmpty {
                    Text(title)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                if let symbol {
                    TranscriberIcon(symbol, size: TranscriberTheme.glyphSmall)
                        .accessibilityHidden(true)
                }
            }
            .font(TranscriberTheme.captionMedium())
            .foregroundStyle(isChosen ? TranscriberTheme.textPrimary : TranscriberTheme.textSecondary)
            .padding(.horizontal, TranscriberTheme.spacing10)
            .frame(height: rem(TranscriberControlSize.compact.height))
            .background(isChosen ? TranscriberTheme.surfaceSelected
                         : (isHovered ? TranscriberTheme.backgroundHover : .clear),
                        in: TranscriberControlShape.capsule)
            .overlay {
                TranscriberControlShape.capsule.strokeBorder(
                    isChosen ? TranscriberTheme.borderStrong : TranscriberTheme.surfaceBorder,
                    lineWidth: TranscriberTheme.hairline)
                    .allowsHitTesting(false)
            }
            .contentShape(TranscriberControlShape.capsule)
        }
        .buttonStyle(.plain)
        .focused($isFocused)
        .focusEffectDisabled()
        .transcriberFocusRing(TranscriberControlShape.capsule, isFocused: isFocused)
        .onHover { isHovered = $0 }
        .help(spokenTitle ?? title)
        .accessibilityLabel(spokenTitle ?? title)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}
