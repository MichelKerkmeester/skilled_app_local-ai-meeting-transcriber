// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Choice Chip
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// A chip that names one choice or one value: a filter with its count, a category to pick or a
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
    /// How many things the choice holds, drawn in its own small box.
    var count: Int? = nil
    /// The room between this chip and its neighbours in plain points. Its click area takes half
    /// of it on every side, so the areas of a row or a wrapped block touch.
    var gap: CGFloat = 0
    /// Regular beside a field or a button of that height.
    var size: TranscriberControlSize = .compact
    let action: () -> Void
    @State private var isHovered = false
    @FocusState private var isFocused: Bool

    /// A choice that is not chosen is gray. A chip that adds or opens something is not a choice.
    private var ink: Color {
        if isChosen { return TranscriberTheme.textPrimary }
        return title.isEmpty || symbol != nil ? TranscriberTheme.textRow : TranscriberTheme.textTertiary
    }

    private var spoken: String { count.map { "\(title) \($0)" } ?? title }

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
                if let count {
                    Text("\(count)")
                        .font(TranscriberTheme.metadata())
                        .monospacedDigit()
                        .padding(.horizontal, TranscriberTheme.spacing4)
                        .background(TranscriberTheme.surfaceSelected,
                                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerTagCount))
                        .fixedSize()
                }
                if symbol == .caretDown {
                    TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
                } else if let symbol {
                    TranscriberIcon(symbol, size: TranscriberTheme.glyphSmall)
                        .accessibilityHidden(true)
                }
            }
            .font(TranscriberTheme.captionMedium())
            .foregroundStyle(ink)
            .padding(.horizontal, TranscriberTheme.spacing10)
            .frame(height: rem(size.height))
            .background(isChosen ? TranscriberTheme.surfaceSelected
                         : (isHovered ? TranscriberTheme.backgroundHover : .clear),
                        in: TranscriberControlShape.rounded(TranscriberTheme.cornerTag))
            .overlay {
                TranscriberControlShape.rounded(TranscriberTheme.cornerTag).strokeBorder(
                    isChosen ? TranscriberTheme.borderStrong : TranscriberTheme.surfaceBorder,
                    lineWidth: TranscriberTheme.hairline)
                    .allowsHitTesting(false)
            }
            .contentShape(TranscriberControlShape.rounded(TranscriberTheme.cornerTag).inset(by: -rem(gap / 2)))
            // VoiceOver outlines the chip as it is drawn, not the click room around it.
            .contentShape(.accessibility, TranscriberControlShape.rounded(TranscriberTheme.cornerTag))
        }
        .buttonStyle(.transcriberPlain)
        .focused($isFocused)
        .focusEffectDisabled()
        .transcriberFocusRing(TranscriberControlShape.rounded(TranscriberTheme.cornerTag), isFocused: isFocused)
        .onHover { isHovered = $0 }
        .preference(key: TranscriberTriggerSurfaceKey.self, value: true)
        .transcriberHelp(spokenTitle ?? spoken)
        .accessibilityLabel(spokenTitle ?? spoken)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}
