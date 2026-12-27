// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Event Card
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - 1. TONES
/// What state an event card stands for. Colour marks the state only: a recorded event is quiet,
/// an upcoming one is tinted toward what is next, and the live one carries the recording hue.
enum TranscriberEventCardTone: Equatable {
    case recorded, upcoming, live
}

/// The ink of one part of an event card's second line. The host composes the line from parts so
/// the part that carries meaning, such as a countdown or a live state, takes its own tone.
enum TranscriberEventCardMetaTone: Equatable {
    case primary, secondary, tertiary, upcoming, live, warning

    var color: Color {
        switch self {
        case .primary: return TranscriberTheme.textPrimary
        case .secondary: return TranscriberTheme.textSecondary
        case .tertiary: return TranscriberTheme.textTertiary
        case .upcoming: return TranscriberTheme.upcoming
        case .live: return TranscriberTheme.recording
        case .warning: return TranscriberTheme.warningText
        }
    }
}

/// One part of the second line of an event card, such as the start time or its length.
struct TranscriberEventCardMetaPart: Equatable {
    let text: String
    var tone: TranscriberEventCardMetaTone = .tertiary
}

/// The colour of the bar along the foot of an event card, which has the event's true length.
enum TranscriberEventCardBarTone: Equatable {
    case neutral, upcoming, live, warning

    var color: Color {
        switch self {
        case .neutral: return TranscriberTheme.textTertiary
        case .upcoming: return TranscriberTheme.upcoming
        case .live: return TranscriberTheme.recording
        case .warning: return TranscriberTheme.transcribing
        }
    }
}

/// The one action an event card draws at its trailing edge, such as Join on the next event or
/// Stop on the live one. Its spoken form stands in the card's VoiceOver actions beside it.
struct TranscriberEventCardAction: Equatable {
    let label: String
    var symbol: TranscriberPhosphorName? = nil
    /// The tooltip, which names the shortcut the action also answers to.
    var help: String? = nil
    let run: () -> Void

    static func == (lhs: TranscriberEventCardAction, rhs: TranscriberEventCardAction) -> Bool {
        lhs.label == rhs.label && lhs.symbol == rhs.symbol && lhs.help == rhs.help
    }
}

/// One VoiceOver action of an event card beside its default action.
struct TranscriberEventCardAccessibilityAction: Identifiable, Equatable {
    let title: String
    let run: () -> Void

    var id: String { title }

    static func == (lhs: TranscriberEventCardAccessibilityAction, rhs: TranscriberEventCardAccessibilityAction) -> Bool {
        lhs.title == rhs.title
    }
}

/// The numbers of the event card in unzoomed points.
enum TranscriberEventCardMetrics {
    /// The height of the length bar along the foot.
    static let barHeight: CGFloat = 3
}

// MARK: - 2. EVENT CARD
/// One meeting or event on a timeline: its title over a second line of time and state, its true
/// length as a bar along its foot, and optionally the one action it offers at its trailing edge.
/// A click selects the card, a double click or Return activates it, and the trailing action runs
/// its own command without selecting. The chosen card is a raised plate with a strong edge.
struct TranscriberEventCard: View {
    let title: String
    /// The second line, composed by the host from time, length and state parts.
    var meta: [TranscriberEventCardMetaPart] = []
    /// The length bar's width as drawn, or nil for an event with no length to draw.
    var barWidth: CGFloat? = nil
    var barTone: TranscriberEventCardBarTone = .neutral
    var tone: TranscriberEventCardTone = .recorded
    var isSelected = false
    /// The trailing action, such as Join or Stop. Nil leaves the card to selection alone.
    var action: TranscriberEventCardAction? = nil
    /// What VoiceOver reads for the card as one element.
    var accessibilityLabel: String? = nil
    /// The card's actions beside its default, such as its primary action read in words and a
    /// capture mode switch the card face has no room for.
    var accessibilityActions: [TranscriberEventCardAccessibilityAction] = []
    var onSelect: () -> Void = {}
    var onActivate: () -> Void = {}
    @State private var isHovering = false
    @State private var actionFrame: CGRect = .zero
    @FocusState private var cardFocused: Bool

    private static let hitSpace = "transcriber-event-card"

    /// The drawn card without its gestures and spoken actions.
    private var plate: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(title)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .help(title)
                metaLine
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let action {
                actionButton(action)
            }
        }
        .padding(.leading, TranscriberTheme.spacing8)
        .padding(.trailing, TranscriberTheme.spacing4)
        .padding(.vertical, TranscriberTheme.spacing4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(faceWithTint)
        .overlay(alignment: .bottomLeading) { lengthBar }
        // The bar is clipped with the face, so its square leading corner follows the
        // card's round corner instead of standing out at the lower left.
        .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .strokeBorder(borderColor, lineWidth: TranscriberTheme.hairline)
        }
    }

    var body: some View {
        plate
        .contentShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .transcriberRowActivation(isSelected: isSelected, action: onActivate)
        .focused($cardFocused)
        .transcriberFocusRing(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium),
                              isFocused: cardFocused, placement: .outside)
        .onChange(of: cardFocused) { _, focused in
            if focused { onSelect() }
        }
        .coordinateSpace(.named(Self.hitSpace))
        .onTapGesture(count: 2, perform: onActivate)
        // The gesture runs beside the button inside the card, so the place of the click decides.
        // A click on the trailing action never counts as a click on the card.
        .simultaneousGesture(SpatialTapGesture().onEnded { value in
            if action == nil || !actionFrame.contains(value.location) { onSelect() }
        })
        .onHover { isHovering = $0 }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel ?? title)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction(.default, onActivate)
        .accessibilityActions {
            ForEach(accessibilityActions) { spoken in
                Button(spoken.title) { spoken.run() }
            }
        }
    }

    /// The second line: the host's parts in order, each in its tone.
    private var metaLine: some View {
        HStack(spacing: TranscriberTheme.spacing2) {
            ForEach(Array(meta.enumerated()), id: \.offset) { _, part in
                Text(part.text)
                    .font(TranscriberTheme.metadata())
                    .monospacedDigit()
                    .foregroundStyle(part.tone.color)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The bar along the foot with the event's true length. It starts at the card's leading edge
    /// and is clipped by the card's corners. No bar stands for an event without a length.
    @ViewBuilder
    private var lengthBar: some View {
        if let barWidth, barWidth > 0 {
            Rectangle()
                .fill(barTone.color)
                .frame(width: barWidth, height: rem(TranscriberEventCardMetrics.barHeight))
                .offset(x: -TranscriberTheme.hairline)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    private func actionButton(_ action: TranscriberEventCardAction) -> some View {
        Button(action: action.run) {
            TranscriberButtonLabel(action.label, leading: action.symbol)
        }
        .buttonStyle(.transcriber(.primary, size: .regular))
        // The button keeps its whole label while the title gives up its end.
        .fixedSize(horizontal: true, vertical: false)
        .help(action.help ?? action.label)
        // Hidden from VoiceOver: the card reads its action once, in words, among its actions.
        .accessibilityHidden(true)
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.hitSpace)) } action: { frame in
            let outset = TranscriberButtonStyle.hitOutset(size: .regular, extendsHitArea: true)
            actionFrame = frame.insetBy(dx: -rem(outset), dy: -rem(outset))
        }
    }

    private var face: Color {
        if isSelected { return TranscriberTheme.surfaceSelected }
        if isHovering { return TranscriberTheme.backgroundHover }
        return TranscriberTheme.surfacePrimary
    }

    private var borderColor: Color {
        if tone == .live { return TranscriberTheme.recording.opacity(TranscriberTheme.liveBorderAlpha) }
        if isSelected { return TranscriberTheme.borderStrong }
        return TranscriberTheme.listBorder
    }

    private var faceTint: Color {
        switch tone {
        case .upcoming:
            return TranscriberTheme.upcoming.opacity(TranscriberTheme.upcomingWash)
        case .live:
            return TranscriberTheme.recording.opacity(TranscriberTheme.liveWash)
        case .recorded:
            return Color.clear
        }
    }

    /// The face with its state tint under the words.
    private var faceWithTint: some View {
        ZStack {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium).fill(face)
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium).fill(faceTint)
        }
    }
}
