// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Button Style
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - 1. TRANSCRIBER BUTTON STYLE
/// Color feedback and restrained resting depth for the custom buttons. Callers keep
/// geometry (padding, height, width) and typography in the label; the style owns fill, border,
/// foreground, hover, pressed, keyboard-focus and disabled colors, and makes the whole shape
/// clickable. Enabled compressing controls rest slightly raised (see `TranscriberControlDepth`);
/// pressing removes that depth at once and compresses the drawn control slightly; its layout
/// and hit region do not change. Native focus rings, keyboard activation and shortcuts are
/// unchanged.
struct TranscriberButtonStyle: ButtonStyle {
    enum Kind {
        /// The one solid button: the mark gray with white content, a neutral edge and a light top
        /// line. It is for the main action of a place.
        case primary
        /// `recordingFill` with dark ink, for labelled stop/record actions, because it is the
        /// live state.
        case recording
        /// Green words on a soft green tint with a green edge, for the one answer that keeps what
        /// was made, such as Save & Process. No other button is green.
        case positive
        /// The raised page tone with a neutral edge, one tone up under the pointer.
        case secondary
        /// Red text with a red edge and a red tint on hover. Drawn without its edge it is the
        /// quiet form of a destructive action.
        case destructive
        /// The tertiary button: no resting fill or edge, hover and press add a neutral fill. The
        /// label keeps its foreground.
        case quiet
    }

    /// The size sets the minimum height the style keeps. The label owns its side padding and its
    /// type, which `TranscriberButtonLabel` takes from this size.
    typealias Size = TranscriberControlSize

    var kind: Kind
    var size: Size? = nil
    /// Nil takes the 6 point button corner, at actual size on a zoom exempt surface.
    var shape: TranscriberControlShape? = nil
    /// Defaults to bordered for primary, positive, secondary, raised and destructive kinds.
    var bordered: Bool?
    /// Full-width list rows stay flat, without resting depth, and rely on the pressed fill alone.
    var compresses = true
    /// False draws a disabled control with no fill and no edge, faded, for a history chevron or
    /// another icon beside its working twin. A text button keeps its face, unless it sits inside a
    /// boxed control that is the face.
    var disabledPlate = true
    /// True for a compact recovery action in the main window: the hit area becomes as high as a
    /// regular control while the drawn size stays. Without it a compact one still takes the hit
    /// floor.
    var extendsHitArea = false
    /// False lets a caller own the height of a filled or bordered button, such as a segment
    /// framed inside its track, instead of keeping the regular 28 point minimum.
    var usesDefaultHeight = true
    /// Extra click room over and under the drawn control, in plain points, for a control whose
    /// neighbours stand too close to grow sideways.
    var verticalHitOutset: CGFloat = 0
    /// True leaves the focus ring to a group that draws one ring for the whole control, so
    /// neighbouring segments never draw rings that cross at their divider.
    var suppressesFocusRing = false
    /// The sides where a button without fill or edge stands on a line with its content. Its
    /// padding, hover fill and click area hang over that edge by the side padding of its size.
    var hangs: Edge.Set = []
    /// True draws a spinner in place of the label and keeps the width, so nothing moves while
    /// the action runs. The button takes no click meanwhile.
    var isLoading = false
    /// Extra click room on every side in plain points, half the gap to a neighbour choice.
    var clickOutset: CGFloat = 0

    /// How far the hit area reaches past the drawn control on each side, in plain points. A named
    /// size drawn under the hit floor reaches it without being asked.
    static func hitOutset(size: Size?, extendsHitArea: Bool) -> CGFloat {
        if extendsHitArea { return max(0, Size.regular.height - (size ?? .compact).height) / 2 }
        guard let size else { return 0 }
        return TranscriberHitFloor.verticalOutset(height: size.height)
    }

    func makeBody(configuration: Configuration) -> some View {
        TranscriberButtonChrome(
            configuration: configuration,
            kind: Self.resolvedKind(kind, role: configuration.role),
            size: size,
            shape: shape,
            bordered: bordered ?? (kind == .primary || kind == .positive || kind == .secondary || kind == .destructive),
            compresses: compresses,
            disabledPlate: disabledPlate,
            hitOutset: Self.hitOutset(size: size, extendsHitArea: extendsHitArea) + clickOutset,
            usesDefaultHeight: usesDefaultHeight,
            verticalHitOutset: verticalHitOutset,
            suppressesFocusRing: suppressesFocusRing,
            isLoading: isLoading
        )
            .preference(key: TranscriberTriggerSurfaceKey.self, value: kind != .quiet || bordered == true)
                .allowsHitTesting(!isLoading)
            .transcriberClickable()
        .padding(hangs, -TranscriberMetrics.live.rem((size ?? .regular).sidePadding))
    }

    /// A `Button(role: .destructive)` takes the destructive treatment unless the caller already
    /// picked a destructive kind of its own.
    static func resolvedKind(_ kind: Kind, role: ButtonRole?) -> Kind {
        role == .destructive ? .destructive : kind
    }
}

/// The Transcriber button style for a control that shows on hover or keyboard focus only. It hides
/// what the control draws while the control itself stays whole. SwiftUI takes a button of no opacity
/// away from the keyboard and from VoiceOver. A nearly clear button stays with them, but it is still
/// drawn for nobody, and on a page of many cards that held back the charts' entrance by seconds.
struct TranscriberRevealedButtonStyle: ButtonStyle {
    let base: TranscriberButtonStyle
    let isVisible: Bool

    func makeBody(configuration: Configuration) -> some View {
        base.makeBody(configuration: configuration)
            .opacity(isVisible ? 1 : 0)
    }
}

// MARK: - 2. TRANSCRIBER BUTTON STYLE SHORTHAND
extension ButtonStyle where Self == TranscriberButtonStyle {
    static func transcriber(
        _ kind: TranscriberButtonStyle.Kind,
        size: TranscriberButtonStyle.Size? = nil,
        shape: TranscriberControlShape? = nil,
        bordered: Bool? = nil,
        compresses: Bool = true,
        disabledPlate: Bool = true,
        extendsHitArea: Bool = false,
        usesDefaultHeight: Bool = true,
        verticalHitOutset: CGFloat = 0,
        suppressesFocusRing: Bool = false,
        hangs: Edge.Set = [],
        isLoading: Bool = false,
        clickOutset: CGFloat = 0
    ) -> TranscriberButtonStyle {
        TranscriberButtonStyle(kind: kind, size: size, shape: shape, bordered: bordered, compresses: compresses,
                               disabledPlate: disabledPlate, extendsHitArea: extendsHitArea,
                               usesDefaultHeight: usesDefaultHeight,
                               verticalHitOutset: verticalHitOutset,
                               suppressesFocusRing: suppressesFocusRing, hangs: hangs,
                               isLoading: isLoading, clickOutset: clickOutset)
    }
}
/// The size of the button style, handed to the label so a compact button takes compact type and
/// sides without the caller naming the size twice.
private struct TranscriberButtonSizeKey: EnvironmentKey {
    static let defaultValue: TranscriberControlSize? = nil
}

extension EnvironmentValues {
    var transcriberButtonSize: TranscriberControlSize? {
        get { self[TranscriberButtonSizeKey.self] }
        set { self[TranscriberButtonSizeKey.self] = newValue }
    }
}

/// A text label with the side padding every filled or bordered button needs. The style draws its
/// fill and border at the label's own bounds, so a bare string would touch the edge. The label
/// takes the size of its button style, the regular one when the style names none, and stays at
/// actual size on a zoom exempt surface. A font set on a surrounding container does not reach it,
/// so a label that needs another type names it in `font`.
struct TranscriberButtonLabel: View {
    let title: String
    /// Nil takes the size of the button style.
    let size: TranscriberControlSize?
    /// A glyph before the title, such as the plus of a button that makes something.
    let leading: TranscriberPhosphorName?
    /// A glyph after the title, such as the caret of an action that opens choices.
    let trailing: TranscriberPhosphorName?
    /// Nil takes the type of the size.
    let font: Font?
    /// Nil takes the side padding of the size.
    let sidePadding: CGFloat?
    @Environment(\.transcriberButtonSize) private var buttonSize
    @Environment(\.transcriberZoomExempt) private var exempt
    private var m: TranscriberMetrics { exempt ? .fixed : .live }

    init(_ title: String, size: TranscriberControlSize? = nil, leading: TranscriberPhosphorName? = nil,
         trailing: TranscriberPhosphorName? = nil, font: Font? = nil, sidePadding: CGFloat? = nil) {
        self.title = title
        self.size = size
        self.leading = leading
        self.trailing = trailing
        self.font = font
        self.sidePadding = sidePadding
    }

    static func resolvedSize(_ own: TranscriberControlSize?, buttonSize: TranscriberControlSize?) -> TranscriberControlSize {
        own ?? buttonSize ?? .regular
    }

    var body: some View {
        let size = Self.resolvedSize(self.size, buttonSize: buttonSize)
        let glyph = size == .large ? m.glyphMedium : m.glyphSmall
        return HStack(spacing: m.spacing6) {
            if leading == .caretDown {
                TranscriberTriggerCaret(size: glyph)
            } else if let leading {
                TranscriberIcon(leading, size: glyph)
                    .accessibilityHidden(true)
            }
            Text(title)
                .transcriberCut(title)
            if trailing == .caretDown {
                TranscriberTriggerCaret(size: glyph)
            } else if let trailing {
                TranscriberIcon(trailing, size: glyph)
                    .accessibilityHidden(true)
            }
        }
        .font(font ?? size.font(m))
        .padding(.horizontal, m.rem(sidePadding ?? size.sidePadding))
        .interfaceFact("buttonLabel", element: title, text: title,
                       font: TranscriberTheme.nativeFont(size: TranscriberStep.text13, weight: .semibold,
                                                         scale: m.factor),
                       textStep: .text13, semantic: "buttonLabel")
    }
}

// MARK: - 3. TRANSCRIBER BUTTON CHROME
/// The area of a button that takes a click: its drawn shape, wider on every side or only taller.
struct TranscriberButtonHitShape: Shape {
    let face: TranscriberControlShape
    var outset: CGFloat = 0
    var verticalOutset: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        guard verticalOutset > 0 else { return face.inset(by: -outset).path(in: rect) }
        return Path(rect.insetBy(dx: -outset, dy: -(outset + verticalOutset)))
    }
}

struct TranscriberButtonChrome: View {
    let configuration: ButtonStyleConfiguration
    let kind: TranscriberButtonStyle.Kind
    let size: TranscriberButtonStyle.Size?
    var minimumSide: CGFloat? = nil
    var shape: TranscriberControlShape? = nil
    let bordered: Bool
    let compresses: Bool
    var disabledPlate = true
    var hitOutset: CGFloat = 0
    var usesDefaultHeight = true
    var verticalHitOutset: CGFloat = 0
    /// True draws no ring of its own because a surrounding group draws the one ring.
    var suppressesFocusRing = false
    var isLoading = false
    @Environment(\.transcriberLooksEnabled) private var isEnabled
    @TranscriberKeyboardFocus private var showsFocus
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @Environment(\.transcriberZoomExempt) private var exempt
    @Environment(\.transcriberForcedInteractionState) private var forcedInteraction
    @Environment(\.transcriberTriggerIsOpen) private var isTriggerOpen
    @Environment(\.controlSize) private var controlSize
    @Environment(\.font) private var inheritedFont
    /// Actual size under the notch, floating panels and guides; the main window zoom elsewhere.
    private var m: TranscriberMetrics { exempt ? .fixed : .live }
    @State private var isHovered = false

    private var face: TranscriberControlShape { shape ?? .rounded(m.cornerButton) }

    private var interaction: TranscriberInteraction {
        TranscriberInteraction(isHovered: isHovered, isPressed: configuration.isPressed,
                               isFocused: showsFocus, isEnabled: isEnabled, forced: forcedInteraction)
    }

    private var state: TranscriberControlState { interaction.state }

    private var showsOpen: Bool { isTriggerOpen && interaction.looksEnabled }

    /// The state the face is painted in. An open trigger reads as pressed. It does not compress,
    /// because that answers the pointer alone.
    private var paintState: TranscriberControlState { showsOpen ? .pressed : state }

    /// The minimum the style keeps, so a filled or bordered button without an explicit size
    /// stands at the regular 28 point height its regular label is set for.
    private var resolvedMinimumHeight: CGFloat? {
        if let minimumSide { return m.rem(minimumSide) }
        if let size { return m.rem(size.height) }
        guard usesDefaultHeight else { return nil }
        switch kind {
        case .quiet: return nil
        default: return m.rem(TranscriberControlSize.regular.height)
        }
    }

    private var isStyleEnabled: Bool { interaction.looksEnabled }

    /// A disabled control that draws no plate: its label in `textTertiary` is the whole look.
    private var isBare: Bool { !isStyleEnabled && !disabledPlate }

    /// Fixed per button, so the layer structure never changes with state or appearance.
    private var depth: TranscriberControlDepth {
        guard compresses else { return .none }
        switch kind {
        case .recording: return .lifted
        case .primary: return .edge
        case .positive, .secondary, .destructive, .quiet: return .none
        }
    }

    /// A label with no font from itself or its surroundings takes the system face of its control
    /// size, which does not follow the zoom. Away from actual size it gets that face resized, so a
    /// caller passes the plain control size: a stepped one would be scaled a second time.
    private var labelFont: Font? {
        guard inheritedFont == nil, m.factor != 1 else { return inheritedFont }
        switch controlSize {
        case .mini: return m.textStyle(.caption2)
        case .small: return m.textStyle(.subheadline)
        default: return m.textStyle(.body)
        }
    }

    var body: some View {
        styledLabel
            .environment(\.transcriberButtonSize, size)
            .font(labelFont)
            .frame(minWidth: minimumSide.map { m.rem($0) }, minHeight: resolvedMinimumHeight)
            .background {
                ZStack {
                    face.fill(baseFill)
                    switch depth {
                    case .lifted:
                        // The lip is the lower edge of an opaque face lifted by a second copy of
                        // the same fill, so the face under the label keeps its exact color. The
                        // copy is moved and clipped, never resized, so it cannot change the ends
                        // of a capsule and draw past its outline.
                        face.fill(TranscriberTheme.shadow.opacity(lipOpacity))
                            .allowsHitTesting(false)
                        face.fill(baseFill)
                            .offset(y: -TranscriberControlDepth.lipHeight)
                            .clipShape(face)
                            .allowsHitTesting(false)
                    case .edge:
                        // The highlight is the inset key-cap stroke of the Raycast style; a black
                        // lip disappears on a near-black surface, so a white top edge carries it.
                        face.fill(TranscriberTheme.textPrimary.opacity(highlightOpacity))
                            .allowsHitTesting(false)
                        face.fill(baseFill)
                            .offset(y: TranscriberControlDepth.lipHeight)
                            .clipShape(face)
                            .allowsHitTesting(false)
                    case .none:
                        EmptyView()
                    }
                    face.fill(stateOverlay)
                    // A disabled button keeps its edge under the label, so an outline that the
                    // label draws stays whole.
                    if !isStyleEnabled && bordered && !isBare && !showsOpen {
                        face.strokeBorder(edgeColor, lineWidth: TranscriberTheme.hairline)
                            .allowsHitTesting(false)
                    }
                    if depth == .lifted {
                        face.strokeBorder(rimColor, lineWidth: TranscriberTheme.hairline)
                            .allowsHitTesting(false)
                    }
                }
                .animation(TranscriberMotion.stateColorAnimation(pressed: paintState == .pressed, reduceMotion: reduceMotion), value: paintState)
            }
            .overlay {
                // The focus ring takes the place of the border, so the two never draw at once.
                if showsFocus {
                    EmptyView()
                } else if showsOpen {
                    // Also for a kind with no resting edge, so open never looks like a press.
                    face.strokeBorder(TranscriberTheme.borderStrong, lineWidth: TranscriberTheme.hairline)
                        .allowsHitTesting(false)
                } else if bordered && isStyleEnabled {
                    face.strokeBorder(edgeColor, lineWidth: TranscriberTheme.hairline)
                        .allowsHitTesting(false)
                }
            }
            // A disabled control keeps the face of its kind and fades as a whole, so it still
            // says which button it is.
            // Grouped first, so the label fades with its face and nothing under it shows through.
            .compositingGroup()
            .opacity(isStyleEnabled ? 1 : TranscriberTheme.disabledGraphic)
            // A suppressed ring stays off in every state, so a group ring never crosses a segment ring.
            .transcriberFocusRing(face, isFocused: showsFocus, isSuppressed: suppressesFocusRing)
            .modifier(TranscriberPressCompression(isPressed: compresses && state == .pressed))
            // Outside the scale effect: the full unscaled shape stays clickable while pressed.
            .contentShape(TranscriberButtonHitShape(face: face, outset: m.rem(hitOutset),
                                                    verticalOutset: m.rem(verticalHitOutset)))
            .onHover { isHovered = $0 }
            .interfaceFact("button", element: "button",
                           semantic: "buttonLabel",
                           focused: showsFocus, enabled: isStyleEnabled,
                           detail: String(describing: kind))
    }

    @ViewBuilder
    private var styledLabel: some View {
        let label = Group {
            if kind == .quiet {
                configuration.label
            } else {
                configuration.label.foregroundStyle(foreground)
            }
        }
        if isLoading {
            // Masked and not hidden, so VoiceOver keeps the name of the button.
            label.mask { Color.clear }.accessibilityValue("Busy").overlay {
                ProgressView().transcriberSpinner().accessibilityHidden(true)
            }
        } else {
            label
        }
    }

    private var foreground: Color {
        switch kind {
        case .recording: return TranscriberTheme.onRecordingFill
        case .positive: return TranscriberTheme.successText
        case .primary, .secondary, .quiet: return TranscriberTheme.textPrimary
        case .destructive: return TranscriberTheme.destructiveText
        }
    }

    private var edgeColor: Color {
        switch kind {
        case .destructive: return TranscriberTheme.recording.opacity(TranscriberTheme.statusBorder)
        case .positive: return TranscriberTheme.success.opacity(TranscriberTheme.statusBorder)
        case .primary, .recording, .secondary, .quiet: return TranscriberTheme.surfaceBorder
        }
    }

    /// Depth shows at rest and on hover/focus only; pressed, open and disabled controls are flat.
    private var isRaised: Bool {
        paintState == .rest || paintState == .highlighted
    }

    private var lipOpacity: Double {
        guard isRaised else { return 0 }
        return TranscriberControlDepth.lipOpacity(
            depth,
            increasedContrast: colorSchemeContrast == .increased
        )
    }

    private var highlightOpacity: Double {
        guard isRaised else { return 0 }
        return TranscriberControlDepth.highlightOpacity(
            depth,
            increasedContrast: colorSchemeContrast == .increased
        )
    }

    /// The recording face's rim moves away from its dark label, as its overlays do.
    private var rimColor: Color {
        let opacity = isRaised ? TranscriberControlDepth.rimOpacity(depth, increasedContrast: colorSchemeContrast == .increased) : 0
        return TranscriberTheme.shadow.opacity(opacity)
    }

    private var baseFill: Color {
        if isBare { return .clear }
        switch (kind, paintState) {
        case (.primary, _):
            return TranscriberTheme.surfaceMark
        case (.recording, _):
            return TranscriberTheme.recordingFill
        case (.positive, _):
            return TranscriberTheme.success.opacity(TranscriberTheme.statusFill)
        case (.secondary, .pressed), (.secondary, .highlighted):
            return TranscriberTheme.surfacePrimary
        case (.secondary, _):
            return TranscriberTheme.backgroundRaised
        case (.destructive, .pressed):
            return TranscriberTheme.recording.opacity(TranscriberTheme.destructiveTintPressed)
        case (.destructive, .highlighted):
            return TranscriberTheme.recording.opacity(TranscriberTheme.destructiveTintHover)
        case (.destructive, _), (.quiet, _):
            return .clear
        }
    }

    /// Neutral feedback steps. A dark face lightens under the pointer and while pressed. The
    /// recording face shades away from its dark label instead.
    private var stateOverlay: Color {
        switch (kind, paintState) {
        case (.recording, .pressed):
            return TranscriberTheme.shadow.opacity(TranscriberTheme.stateOverlayPressed)
        case (.recording, .highlighted):
            return TranscriberTheme.shadow.opacity(TranscriberTheme.stateOverlayHover)
        case (.primary, .pressed), (.positive, .pressed), (.secondary, .pressed), (.quiet, .pressed):
            return TranscriberTheme.textPrimary.opacity(TranscriberTheme.stateOverlayPressed)
        case (.primary, .highlighted), (.positive, .highlighted), (.quiet, .highlighted):
            return TranscriberTheme.textPrimary.opacity(TranscriberTheme.stateOverlayHover)
        default:
            return .clear
        }
    }
}

