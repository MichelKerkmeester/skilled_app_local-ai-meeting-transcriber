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
    /// Nil outside a choice row. Inside one, whether the row holds the keyboard.
    @Environment(\.transcriberChoiceRowFocus) private var rowFocus
    @Environment(\.transcriberForcedInteractionState) private var forced
    @Environment(\.transcriberLooksEnabled) private var looksEnabled

    /// A choice that is not chosen is gray. A chip that adds or opens something is not a choice.
    private var ink: Color {
        if isChosen { return TranscriberTheme.textPrimary }
        return title.isEmpty || symbol != nil ? TranscriberTheme.textRow : TranscriberTheme.textTertiary
    }

    private var showsHover: Bool { looksEnabled && (forced.map { $0 == .hover } ?? isHovered) }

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
                         : (showsHover ? TranscriberTheme.backgroundHover : .clear),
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
        .modifier(TranscriberChipStop(isOwnStop: rowFocus == nil))
        .transcriberFocusRing(TranscriberControlShape.rounded(TranscriberTheme.cornerTag),
                              isFocused: (rowFocus.map { $0 && isChosen } ?? isFocused) || forced == .focused)
        .onHover { isHovered = $0 }
        .preference(key: TranscriberTriggerSurfaceKey.self, value: true)
        .transcriberHelp(spokenTitle ?? spoken)
        .accessibilityLabel(spokenTitle ?? spoken)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}

// MARK: - CHOICE ROW
/// A chip in a row of one choice takes no stop of its own.
private struct TranscriberChipStop: ViewModifier {
    let isOwnStop: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if isOwnStop { content } else { content.focusable(false) }
    }
}

private struct TranscriberChoiceRowFocusKey: EnvironmentKey {
    static let defaultValue: Bool? = nil
}

extension EnvironmentValues {
    var transcriberChoiceRowFocus: Bool? {
        get { self[TranscriberChoiceRowFocusKey.self] }
        set { self[TranscriberChoiceRowFocusKey.self] = newValue }
    }
}

/// A row of chips that holds one choice is one stop of the keyboard, as a radio group: the arrows
/// move the choice and go round at the ends, Home and End jump.
private struct TranscriberChoiceRow<Option: Equatable>: ViewModifier {
    let options: [Option]
    let chosen: Option?
    var isEnabled = true
    var clear: (() -> Void)? = nil
    let choose: (Option) -> Void
    @FocusState private var isFocused: Bool
    @State private var codeGaveFocus = false

    private func pick(_ index: Int) -> KeyPress.Result {
        guard isEnabled, !options.isEmpty else { return .ignored }
        choose(options[(index + options.count) % options.count])
        return .handled
    }

    /// Nil while nothing is chosen: the row then shows the ring itself, as no chip can.
    private var index: Int? { chosen.flatMap { options.firstIndex(of: $0) } }

    func body(content: Content) -> some View {
        content
            .environment(\.transcriberChoiceRowFocus, isFocused)
            .transcriberPersonGivenFocus(isFocused: isFocused, clearFocus: { isFocused = false },
                                         codeGaveFocus: $codeGaveFocus, isEnabled: isEnabled)
            .focused($isFocused)
            .focusEffectDisabled()
            .onKeyPress(.leftArrow) { pick((index ?? options.count) - 1) }
            .onKeyPress(.upArrow) { pick((index ?? options.count) - 1) }
            .onKeyPress(.rightArrow) { pick((index ?? -1) + 1) }
            .onKeyPress(.downArrow) { pick((index ?? -1) + 1) }
            .onKeyPress(.home) { pick(0) }
            .onKeyPress(.end) { pick(options.count - 1) }
            .onKeyPress(keys: [.delete, .deleteForward]) { _ in
                guard isEnabled, let clear, index != nil else { return .ignored }
                clear()
                return .handled
            }
            .transcriberFocusRing(TranscriberControlShape.rounded(TranscriberTheme.cornerTag),
                                  isFocused: isFocused && index == nil)
    }
}

extension View {
    /// Makes the chips of this row one keyboard stop. `chosen` is the one that is chosen now.
    /// A row whose choice may be taken back passes `clear`, which Delete runs.
    func transcriberChoiceRow<Option: Equatable>(_ options: [Option], chosen: Option?, isEnabled: Bool = true,
                                                 clear: (() -> Void)? = nil,
                                                 choose: @escaping (Option) -> Void) -> some View {
        modifier(TranscriberChoiceRow(options: options, chosen: chosen, isEnabled: isEnabled, clear: clear,
                                      choose: choose))
    }

    /// A chip inside a choice row that is not one of its choices, such as the one that clears
    /// filters, keeps its own stop.
    func transcriberOwnStop() -> some View {
        environment(\.transcriberChoiceRowFocus, nil)
    }
}
