// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Choice Chip
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// A pill that names one choice or one value: a filter with its count, a category to pick or a
/// heard spelling. One chip of a row is chosen, which fills it and tells VoiceOver so. A chip
/// with no title draws its glyph alone and takes its name from `spokenTitle`. A leading glyph
/// stands before the title where the value belongs to a kind, such as a month, and `symbol`
/// stands after it as the mark of the choice to come.
struct TranscriberChoiceChip: View {
    let title: String
    var leadingSymbol: TranscriberPhosphorName? = nil
    var symbol: TranscriberPhosphorName? = nil
    var isChosen = false
    var spokenTitle: String? = nil
    let action: () -> Void
    @State private var isHovered = false
    @FocusState private var isFocused: Bool

    var body: some View {
        Button(action: action) {
            HStack(spacing: TranscriberTheme.spacing4) {
                if let leadingSymbol {
                    TranscriberIcon(leadingSymbol, size: TranscriberTheme.glyphSmall)
                        .accessibilityHidden(true)
                }
                if !title.isEmpty {
                    Text(title)
                        .transcriberCut(title)
                }
                if symbol == .caretDown {
                    TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
                } else if let symbol {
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
        .buttonStyle(.transcriberPlain)
        .focused($isFocused)
        .focusEffectDisabled()
        .transcriberFocusRing(TranscriberControlShape.capsule, isFocused: isFocused)
        .onHover { isHovered = $0 }
        .preference(key: TranscriberTriggerSurfaceKey.self, value: true)
        .transcriberHelp(spokenTitle ?? title)
        .accessibilityLabel(spokenTitle ?? title)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}
