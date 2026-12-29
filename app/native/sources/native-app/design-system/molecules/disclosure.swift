// ───────────────────────────────────────────────────────────────
// MODULE: Disclosure
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// Progressive disclosure for tool activity, provider summaries, or sources.
/// This component does not invent reasoning or infer execution state.
public struct TranscriberDisclosure<Content: View>: View {
    private let title: String
    private let icon: TranscriberPhosphorName?
    private let content: Content
    /// A page passes its own scale, such as `{ rem($0) }`, and gets the 28 point page row. Nil
    /// keeps the chat theme's lengths and the row of a chat disclosure.
    private let metric: ((CGFloat) -> CGFloat)?
    @State private var isExpanded: Bool
    @Environment(\.chatTheme) private var theme

    public init(
        title: String,
        icon: TranscriberPhosphorName? = nil,
        initiallyExpanded: Bool = false,
        metric: ((CGFloat) -> CGFloat)? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.icon = icon
        self.content = content()
        self.metric = metric
        _isExpanded = State(initialValue: initiallyExpanded)
    }

    public var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            // The theme font reaches the content, so the expanded text scales with the zoom
            // instead of keeping the system's default size.
            content.padding(.top, theme.spacing8).font(theme.callout())
        } label: {
            HStack(spacing: theme.spacing6) {
                if let icon { TranscriberPhosphorIcon(icon, size: theme.glyphSmall).accessibilityHidden(true) }
                Text(title).font(theme.caption(.medium))
            }
            // The style's row inks the label, so the pointer can brighten it on hover.
        }
        .disclosureGroupStyle(TranscriberDisclosureStyle(metric: metric, labelInk: theme.muted))
    }
}

/// Shared disclosure trigger matching the upstream trailing-chevron disclosures.
struct TranscriberDisclosureStyle: DisclosureGroupStyle {
    /// A page passes its own scale, such as `{ rem($0) }`, and gets a 28 point row. Nil keeps the
    /// chat theme's lengths and the row of a chat disclosure.
    var metric: ((CGFloat) -> CGFloat)? = nil
    /// The resting ink of the label, for a component whose label draws no ink of its own. Nil
    /// leaves the label's own and inherited ink alone.
    var labelInk: Color? = nil
    /// True lays the shared hover plate over the whole trigger row. Only a surface that draws
    /// its own plate under the row turns it off.
    var showsHoverPlate = true
    /// How far the trigger row stands in from the container edge on each side, in unzoomed
    /// points. A form passes its row inset, so the label and caret stand on the text line
    /// the rows around them keep. Zero keeps the whole width.
    var rowInset: CGFloat = 0

    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            TranscriberDisclosureRow(isExpanded: configuration.isExpanded,
                                     metric: metric, labelInk: labelInk, showsHoverPlate: showsHoverPlate,
                                     rowInset: rowInset,
                                     toggle: { configuration.isExpanded.toggle() },
                                     label: { configuration.label })
            if configuration.isExpanded { configuration.content }
        }
    }
}

/// Where the caret of a trigger row stands. It is a sign of the state and never a button.
enum TranscriberDisclosureCaret: Equatable, Sendable {
    /// Right after the label, pointing down and turning up when open.
    case afterLabel
    /// At the far edge of the row, pointing down and turning up when open.
    case atEnd
    /// Before the label, as a tree draws one: pointing right and turning down when open.
    case beforeLabel
    /// The label places the `mark` of its own, for a row whose value stands
    /// after it.
    case inLabel

    func symbol() -> TranscriberPhosphorName { self == .beforeLabel ? .caretRight : .caretDown }

    func degrees(isExpanded: Bool) -> Double {
        guard isExpanded else { return 0 }
        return self == .beforeLabel ? 90 : 180
    }

    /// The sign a row with `inLabel` places itself.
    @MainActor
    static func mark(isExpanded: Bool) -> some View {
        TranscriberIcon(.caretDown, size: TranscriberTheme.glyphSmall)
            .rotationEffect(.degrees(TranscriberDisclosureCaret.inLabel.degrees(isExpanded: isExpanded)))
            .foregroundStyle(TranscriberTheme.textTertiary)
            .accessibilityHidden(true)
    }
}

/// The one trigger row of everything that folds: the whole width is one button with the hover
/// plate, the focus ring and the hand, and Return and Space work it. The row owns its hover and
/// focus state, because a style value cannot hold state of its own.
struct TranscriberDisclosureRow<Label: View>: View {
    /// Between the label and its caret, and the caret, in unzoomed points. A generic type holds
    /// no stored statics, so these are computed.
    private static var gap: CGFloat { TranscriberStep.space8 }
    private static var caretGlyph: CGFloat { TranscriberStep.glyph14 }
    /// The least height of a chat disclosure's row, such as Reasoning or Tool use.
    private static var chatRowHeight: CGFloat { 24 }

    let isExpanded: Bool
    var metric: ((CGFloat) -> CGFloat)? = nil
    var labelInk: Color? = nil
    var showsHoverPlate = true
    var rowInset: CGFloat = 0
    var caret: TranscriberDisclosureCaret = .afterLabel
    /// How far the plate reaches past the label on each side, in unzoomed points, while the
    /// label keeps the line of the text around it.
    var plateOutset: CGFloat = 0
    /// Over the least row height of the kind, in unzoomed points, for a row that names its own.
    var rowHeight: CGFloat? = nil
    let toggle: () -> Void
    let label: () -> Label
    @State private var isHovered = false
    @FocusState private var focused: Bool
    @Environment(\.chatTheme) private var theme
    @Environment(\.transcriberForcedInteractionState) private var forced
    @Environment(\.transcriberLooksEnabled) private var looksEnabled

    init(isExpanded: Bool, metric: ((CGFloat) -> CGFloat)? = nil, labelInk: Color? = nil,
         showsHoverPlate: Bool = true, rowInset: CGFloat = 0, caret: TranscriberDisclosureCaret = .afterLabel,
         plateOutset: CGFloat = 0, rowHeight: CGFloat? = nil, toggle: @escaping () -> Void,
         @ViewBuilder label: @escaping () -> Label) {
        self.isExpanded = isExpanded
        self.metric = metric
        self.labelInk = labelInk
        self.showsHoverPlate = showsHoverPlate
        self.rowInset = rowInset
        self.caret = caret
        self.plateOutset = plateOutset
        self.rowHeight = rowHeight
        self.toggle = toggle
        self.label = label
    }

    private func length(_ points: CGFloat) -> CGFloat { (metric ?? theme.metric)(points) }

    private var hovering: Bool { looksEnabled && (isHovered || forced == .hover) }

    var body: some View {
        Button(action: toggle) {
            HStack(spacing: length(Self.gap)) {
                if caret == .beforeLabel { caretGlyphView }
                if caret == .atEnd {
                    labelContent.frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    labelContent
                }
                if caret == .afterLabel || caret == .atEnd { caretGlyphView }
            }
            .padding(.horizontal, length(plateOutset))
            .frame(minHeight: length(rowHeight ?? (metric == nil ? Self.chatRowHeight : TranscriberControlSize.regular.height)))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(TranscriberSelectionPlate(isSelected: false,
                                                  isHovering: showsHoverPlate && hovering,
                                                  radius: TranscriberTheme.cornerSmall))
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriberPlain)
        // The inset stands outside the button, so the plate spans only the width inside it.
        .padding(.horizontal, length(rowInset) - length(plateOutset))
        .focusable()
        .focused($focused)
        .focusEffectDisabled()
        .transcriberFocusRing(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall),
                              isFocused: focused, placement: .inside)
        .onKeyPress(keys: [.return, .space]) { _ in
            toggle()
            return .handled
        }
        // Right opens and Left closes, as in a Mac outline. A row already there leaves the
        // arrow to whoever holds it.
        .onKeyPress(.rightArrow) { turn(expanding: true) }
        .onKeyPress(.leftArrow) { turn(expanding: false) }
        .onHover { isHovered = $0 }
        .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
    }

    private func turn(expanding: Bool) -> KeyPress.Result {
        guard isExpanded != expanding else { return .ignored }
        toggle()
        return .handled
    }

    private var caretGlyphView: some View {
        TranscriberPhosphorIcon(caret.symbol(), size: length(Self.caretGlyph))
            .rotationEffect(.degrees(caret.degrees(isExpanded: isExpanded)))
            .foregroundStyle(hovering ? TranscriberTheme.textPrimary : theme.muted)
            .accessibilityHidden(true)
    }

    /// The label with the row's ink. Hover brightens it to the primary ink. At rest the row
    /// applies the ink it was given; a label that keeps its own ink keeps it either way, because
    /// the innermost ink wins.
    @ViewBuilder
    private var labelContent: some View {
        if hovering {
            label().foregroundStyle(TranscriberTheme.textPrimary)
        } else if let labelInk {
            label().foregroundStyle(labelInk)
        } else {
            label()
        }
    }
}
