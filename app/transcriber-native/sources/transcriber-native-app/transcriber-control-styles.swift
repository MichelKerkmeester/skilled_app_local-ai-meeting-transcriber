// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Control Styles
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import AppKit
import SwiftUI

// MARK: - 2. TRANSCRIBER MOTION
/// Shared motion policy: short color feedback that is removed entirely under Reduce Motion.
enum TranscriberMotion {
    static let feedback = Animation.easeOut(duration: 0.12)
    static let navigation = Animation.easeInOut(duration: 0.15)
    /// Press compression settles almost at once and releases quickly. The action never waits for it.
    static let pressIn = Animation.easeOut(duration: 0.06)
    static let pressRelease = Animation.easeOut(duration: 0.14)
    /// Visual scale of a pressed control. Layout and hit regions keep their full size.
    static let pressedScale: CGFloat = 0.98

    static func animation(_ base: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : base
    }

    /// Pressed colors appear immediately; leaving the pressed state fades back.
    static func stateColorAnimation(pressed: Bool, reduceMotion: Bool) -> Animation? {
        reduceMotion || pressed ? nil : feedback
    }

    /// For actions outside a view body, where the environment value is not at hand.
    static var prefersReducedMotion: Bool {
        NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    }

    /// `withAnimation` that applies the change immediately under Reduce Motion.
    @discardableResult
    static func perform<Result>(_ base: Animation = navigation, _ body: () throws -> Result) rethrows -> Result {
        try withAnimation(prefersReducedMotion ? nil : base, body)
    }
}

// MARK: - 3. TRANSCRIBER CONTROL SHAPE
/// The one shape a control uses for its fill, border and hit area.
struct TranscriberControlShape: InsettableShape {
    enum Form {
        case rounded(CGFloat)
        case capsule
        case circle
    }

    var form: Form
    var insetAmount: CGFloat = 0

    static func rounded(_ radius: CGFloat = TranscriberTheme.cornerMedium) -> TranscriberControlShape {
        TranscriberControlShape(form: .rounded(radius))
    }
    static let capsule = TranscriberControlShape(form: .capsule)
    static let circle = TranscriberControlShape(form: .circle)

    func path(in rect: CGRect) -> Path {
        let rect = rect.insetBy(dx: insetAmount, dy: insetAmount)
        switch form {
        case .rounded(let radius):
            return RoundedRectangle(cornerRadius: max(0, radius - insetAmount)).path(in: rect)
        case .capsule:
            return Capsule().path(in: rect)
        case .circle:
            return Circle().path(in: rect)
        }
    }

    func inset(by amount: CGFloat) -> TranscriberControlShape {
        var shape = self
        shape.insetAmount += amount
        return shape
    }
}

// MARK: - 4. TRANSCRIBER BUTTON STYLE
/// Color feedback and restrained resting depth for transcriber's custom buttons. Callers keep
/// geometry (padding, height, width) and typography in the label; the style owns fill, border,
/// foreground, hover, pressed, keyboard-focus and disabled colors, and makes the whole shape
/// clickable. Enabled compressing controls rest slightly raised (see `TranscriberControlDepth`);
/// pressing removes that depth at once and compresses the drawn control slightly; its layout
/// and hit region do not change. Native focus rings, keyboard activation and shortcuts are
/// unchanged.
struct TranscriberButtonStyle: ButtonStyle {
    enum Kind {
        /// Accent fill with `onAccent` content.
        case primary
        /// `recordingFill` with dark ink, for labelled stop/record actions: the one control that
        /// carries a hue, because it is the live state. Success is a status, never a button fill.
        case recording
        /// Neutral `surfacePrimary` fill with a border.
        case secondary
        /// `backgroundRaised` fill with a border, for field-like launchers.
        case raised
        /// Accent tint with `accentText` content.
        case tinted
        /// Neutral border and red text; red tint on hover.
        case destructive
        /// Red tint at rest with red text.
        case destructiveTinted
        /// No resting chrome; hover and press add a neutral fill. The label keeps its foreground.
        case quiet
    }

    var kind: Kind
    var shape: TranscriberControlShape = .rounded()
    /// Defaults to bordered for secondary, raised and destructive kinds.
    var bordered: Bool?
    /// Full-width list rows stay flat, without resting depth, and rely on the pressed fill alone.
    var compresses = true

    func makeBody(configuration: Configuration) -> some View {
        TranscriberButtonChrome(
            configuration: configuration,
            kind: kind,
            shape: shape,
            bordered: bordered ?? (kind == .secondary || kind == .raised || kind == .destructive || kind == .destructiveTinted),
            compresses: compresses
        )
    }
}

// MARK: - 5. TRANSCRIBER BUTTON STYLE SHORTHAND
extension ButtonStyle where Self == TranscriberButtonStyle {
    static func transcriber(
        _ kind: TranscriberButtonStyle.Kind,
        shape: TranscriberControlShape = .rounded(),
        bordered: Bool? = nil,
        compresses: Bool = true
    ) -> TranscriberButtonStyle {
        TranscriberButtonStyle(kind: kind, shape: shape, bordered: bordered, compresses: compresses)
    }
}

// MARK: - 6. TRANSCRIBER FLOATING GLASS BUTTON STYLE
/// Native glass is reserved for a small number of floating navigation affordances.
/// The label owns geometry, exactly as it does in the solid control styles.
struct TranscriberFloatingGlassButtonStyle: ButtonStyle {
    var shape: TranscriberControlShape = .capsule

    func makeBody(configuration: Configuration) -> some View {
        TranscriberFloatingGlassChrome(configuration: configuration, shape: shape)
    }
}

// MARK: - 7. TRANSCRIBER FLOATING GLASS CHROME
private struct TranscriberFloatingGlassChrome: View {
    let configuration: ButtonStyleConfiguration
    let shape: TranscriberControlShape
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.isFocused) private var isFocused
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.transcriberZoomExempt) private var exempt
    private var m: TranscriberMetrics { exempt ? .fixed : .live }

    var body: some View {
        if #available(macOS 26.0, *),
           !reduceTransparency, contrast != .increased,
           isEnabled {
            configuration.label
                // Keep state feedback even when Reduce Motion disables glass interactivity.
                .background {
                    shape.fill(TranscriberTheme.textPrimary.opacity(configuration.isPressed ? 0.11 : 0))
                        .allowsHitTesting(false)
                }
                .glassEffect(.regular.interactive(!reduceMotion), in: shape)
                .overlay {
                    if isFocused {
                        shape.strokeBorder(TranscriberTheme.accentText, lineWidth: m.rem(2))
                            .allowsHitTesting(false)
                    }
                }
                .contentShape(shape)
        } else {
            TranscriberButtonStyle(kind: .raised, shape: shape)
                .makeBody(configuration: configuration)
        }
    }
}

// MARK: - 8. TRANSCRIBER PRESS COMPRESSION
/// Visual-only press compression for custom controls. Apply after fills and borders and before
/// `contentShape`, so the hit region keeps its full unscaled frame. Reduce Motion removes it;
/// color feedback remains.
struct TranscriberPressCompression: ViewModifier {
    var isPressed: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.animation(reduceMotion ? nil : (isPressed ? TranscriberMotion.pressIn : TranscriberMotion.pressRelease)) {
            $0.scaleEffect(isPressed && !reduceMotion ? TranscriberMotion.pressedScale : 1)
        }
    }
}

// MARK: - 9. TRANSCRIBER CONTROL DEPTH
/// Resting depth for enabled, compressing buttons: solid 1pt edges, no shadows or gradients.
/// - `lifted` (primary, success, recording): keeps its darker lower lip plus inset rim.
/// - `edge` (secondary, raised): now carries a 1 pt white highlight along its top edge, the
///   inset key-cap stroke of the Raycast style, instead of a lip, because a black lip does
///   not read on near-black surfaces.
/// - `rim` (tinted): a quieter same-hue inset rim and no lip.
/// Quiet and destructive kinds, `compresses: false` rows, pressed and disabled controls are flat.
/// Edges sit at the shape's border, inside the label's own padding, never behind text.
enum TranscriberControlDepth {
    case none, rim, edge, lifted

    static let lipHeight: CGFloat = 1

    /// Black lip opacity under an opaque face, by Increase Contrast.
    static func lipOpacity(_ depth: TranscriberControlDepth, increasedContrast: Bool) -> Double {
        switch depth {
        case .lifted:
            return increasedContrast ? 0.40 : 0.26
        case .edge, .rim, .none:
            return 0
        }
    }

    /// White top-edge highlight opacity, the inset key-cap stroke, by Increase Contrast.
    static func highlightOpacity(_ depth: TranscriberControlDepth, increasedContrast: Bool) -> Double {
        switch depth {
        case .edge: return increasedContrast ? 0.16 : 0.10
        case .rim, .lifted, .none: return 0
        }
    }

    static func rimOpacity(_ depth: TranscriberControlDepth, increasedContrast: Bool) -> Double {
        switch depth {
        case .lifted: return increasedContrast ? 0.20 : 0.10
        case .rim: return increasedContrast ? 0.26 : 0.14
        case .edge, .none: return 0
        }
    }
}

// MARK: - 10. TRANSCRIBER CONTROL STATE
enum TranscriberControlState: Equatable {
    case rest, highlighted, pressed, disabled

    init(isEnabled: Bool, isPressed: Bool, isHighlighted: Bool) {
        if !isEnabled {
            self = .disabled
        } else if isPressed {
            self = .pressed
        } else if isHighlighted {
            self = .highlighted
        } else {
            self = .rest
        }
    }
}

private struct TranscriberForcedControlStateKey: EnvironmentKey {
    static let defaultValue: TranscriberControlState? = nil
}

extension EnvironmentValues {
    /// A fixed control state for the screenshot reference, which cannot hover or press a view.
    /// Nil follows the pointer and keyboard; render pages set it for rest, hover and pressed proof.
    var transcriberForcedControlState: TranscriberControlState? {
        get { self[TranscriberForcedControlStateKey.self] }
        set { self[TranscriberForcedControlStateKey.self] = newValue }
    }
}

// MARK: - 11. TRANSCRIBER BUTTON CHROME
private struct TranscriberButtonChrome: View {
    let configuration: ButtonStyleConfiguration
    let kind: TranscriberButtonStyle.Kind
    let shape: TranscriberControlShape
    let bordered: Bool
    let compresses: Bool
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.isFocused) private var isFocused
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @Environment(\.transcriberZoomExempt) private var exempt
    @Environment(\.transcriberForcedControlState) private var forcedState
    /// Actual size under the notch, floating panels and guides; the main window zoom elsewhere.
    private var m: TranscriberMetrics { exempt ? .fixed : .live }
    @State private var isHovered = false

    private var state: TranscriberControlState {
        if let forcedState { return forcedState }
        return TranscriberControlState(
            isEnabled: isEnabled,
            isPressed: configuration.isPressed,
            isHighlighted: isHovered || isFocused
        )
    }

    private var isStyleEnabled: Bool {
        isEnabled && forcedState != .disabled
    }

    /// Fixed per button, so the layer structure never changes with state or appearance.
    private var depth: TranscriberControlDepth {
        guard compresses else { return .none }
        switch kind {
        case .primary, .recording: return .lifted
        case .secondary, .raised: return .edge
        case .tinted: return .rim
        case .destructive, .destructiveTinted, .quiet: return .none
        }
    }

    var body: some View {
        styledLabel
            .background {
                ZStack {
                    shape.fill(baseFill)
                    switch depth {
                    case .lifted:
                        // The lip is the lower edge of an opaque face lifted by a second copy of
                        // the same fill, so the face under the label keeps its exact color.
                        shape.fill(Color.black.opacity(lipOpacity))
                            .allowsHitTesting(false)
                        shape.fill(baseFill)
                            .padding(.bottom, TranscriberControlDepth.lipHeight)
                            .allowsHitTesting(false)
                    case .edge:
                        // The highlight is the inset key-cap stroke of the Raycast style; a black
                        // lip disappears on a near-black surface, so a white top edge carries it.
                        shape.fill(Color.white.opacity(highlightOpacity))
                            .allowsHitTesting(false)
                        shape.fill(baseFill)
                            .padding(.top, TranscriberControlDepth.lipHeight)
                            .allowsHitTesting(false)
                    case .rim, .none:
                        EmptyView()
                    }
                    shape.fill(stateOverlay)
                    if depth == .lifted || depth == .rim {
                        shape.strokeBorder(rimColor, lineWidth: 1)
                            .allowsHitTesting(false)
                    }
                }
                .animation(TranscriberMotion.stateColorAnimation(pressed: state == .pressed, reduceMotion: reduceMotion), value: state)
            }
            .overlay {
                // Quiet controls use fills for hover/press; only keyboard focus draws a ring.
                if isFocused && isStyleEnabled {
                    shape.strokeBorder(TranscriberTheme.accentText, lineWidth: m.rem(2))
                        .allowsHitTesting(false)
                } else if bordered {
                    shape.strokeBorder(
                        kind == .destructiveTinted ? TranscriberTheme.recording.opacity(0.2) : TranscriberTheme.surfaceBorder,
                        lineWidth: 1
                    )
                    .allowsHitTesting(false)
                }
            }
            .modifier(TranscriberPressCompression(isPressed: compresses && state == .pressed))
            // Outside the scale effect: the full unscaled shape stays clickable while pressed.
            .contentShape(shape)
            .onHover { isHovered = $0 }
    }

    @ViewBuilder
    private var styledLabel: some View {
        if kind == .quiet {
            configuration.label
                .opacity(isStyleEnabled ? 1 : 0.45)
        } else {
            configuration.label
                .foregroundStyle(foreground)
        }
    }

    private var foreground: Color {
        guard isEnabled else { return TranscriberTheme.textTertiary }
        switch kind {
        case .primary: return TranscriberTheme.onAccent
        case .recording: return TranscriberTheme.onRecordingFill
        case .secondary, .raised, .quiet: return TranscriberTheme.textPrimary
        case .tinted: return TranscriberTheme.accentText
        case .destructive, .destructiveTinted: return TranscriberTheme.destructiveText
        }
    }

    /// Depth shows at rest and on hover/focus only; pressed and disabled controls are flat.
    private var isRaised: Bool {
        state == .rest || state == .highlighted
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

    /// The same shades the hover/pressed overlays use, so the rim also moves away from the label.
    private var rimColor: Color {
        let opacity = isRaised ? TranscriberControlDepth.rimOpacity(depth, increasedContrast: colorSchemeContrast == .increased) : 0
        switch kind {
        case .primary: return TranscriberTheme.accentStateShade.opacity(opacity)
        case .recording: return Color.black.opacity(opacity)
        default: return TranscriberTheme.accent.opacity(opacity)
        }
    }

    private var baseFill: Color {
        switch (kind, state) {
        case (.primary, .disabled), (.recording, .disabled), (.tinted, .disabled):
            return TranscriberTheme.surfacePrimary
        case (.primary, _):
            return TranscriberTheme.accent
        case (.recording, _):
            return TranscriberTheme.recordingFill
        case (.secondary, _):
            return TranscriberTheme.surfacePrimary
        case (.raised, _):
            return TranscriberTheme.backgroundRaised
        case (.tinted, .pressed):
            return TranscriberTheme.accent.opacity(TranscriberTheme.accentTintPressed)
        case (.tinted, .highlighted):
            return TranscriberTheme.accent.opacity(TranscriberTheme.accentTintHover)
        case (.tinted, _):
            return TranscriberTheme.accent.opacity(TranscriberTheme.accentTintRest)
        case (.destructive, .pressed), (.destructiveTinted, .pressed):
            return TranscriberTheme.recording.opacity(TranscriberTheme.destructiveTintPressed)
        case (.destructive, .highlighted), (.destructiveTinted, .highlighted):
            return TranscriberTheme.recording.opacity(TranscriberTheme.destructiveTintHover)
        case (.destructiveTinted, .rest):
            return TranscriberTheme.recording.opacity(TranscriberTheme.destructiveTintRest)
        case (.destructive, _), (.destructiveTinted, _), (.quiet, _):
            return .clear
        }
    }

    /// Neutral feedback steps; accent fills shade away from their label instead.
    private var stateOverlay: Color {
        switch (kind, state) {
        case (.primary, .pressed):
            return TranscriberTheme.accentStateShade.opacity(TranscriberTheme.accentShadePressed)
        case (.primary, .highlighted):
            return TranscriberTheme.accentStateShade.opacity(TranscriberTheme.accentShadeHover)
        // The recording fill darkens when pressed; its dark label still reads 5.2:1 there.
        case (.recording, .pressed):
            return Color.black.opacity(TranscriberTheme.accentShadePressed)
        case (.recording, .highlighted):
            return Color.black.opacity(TranscriberTheme.accentShadeHover)
        case (.secondary, .pressed), (.raised, .pressed), (.quiet, .pressed):
            return TranscriberTheme.textPrimary.opacity(0.11)
        case (.secondary, .highlighted), (.raised, .highlighted), (.quiet, .highlighted):
            return TranscriberTheme.textPrimary.opacity(0.06)
        default:
            return .clear
        }
    }
}

// MARK: - 12. TRANSCRIBER TEXT BUTTON
/// A text-only action (Check again, Sign Out, Manage key…) with a 28pt target. The padding is
/// inside the label, so the clickable area exceeds the glyphs without changing their style.
struct TranscriberTextButton: View {
    let title: String
    let font: Font
    let color: Color
    let action: () -> Void
    @Environment(\.transcriberZoomExempt) private var exempt
    private var m: TranscriberMetrics { exempt ? .fixed : .live }

    init(_ title: String, font: Font = TranscriberTheme.caption(), color: Color = TranscriberTheme.textSecondary, action: @escaping () -> Void) {
        self.title = title
        self.font = font
        self.color = color
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(font)
                .foregroundStyle(color)
                .lineLimit(1)
                .padding(.horizontal, m.rem(6))
                .frame(minHeight: m.rem(28))
        }
        .buttonStyle(.transcriber(.quiet))
        .fixedSize()
    }
}

// MARK: - 13. VIEW ROW ACTIVATION
extension View {
    /// Keyboard and VoiceOver activation for a gesture-driven row that cannot become a Button
    /// because it hosts nested controls, a drag source or a context menu. Pointer behavior is
    /// unchanged; the row is focusable only when full keyboard navigation is on.
    func transcriberRowActivation(isSelected: Bool = false, action: @escaping () -> Void) -> some View {
        self
            .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction(.default, action)
            .focusable(interactions: .activate)
            .onKeyPress(keys: [.space, .return]) { _ in
                action()
                return .handled
            }
    }
}


// MARK: - 14. VIEW SELECTION OUTLINE
extension View {
    /// A structural selected cue for states whose fill alone is too quiet to read.
    func transcriberSelectionOutline(_ selected: Bool, radius: CGFloat = TranscriberTheme.cornerSmall) -> some View {
        overlay {
            if selected {
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(TranscriberTheme.textSecondary, lineWidth: 1)
                    .allowsHitTesting(false)
            }
        }
    }
}

// MARK: - 15. TRANSCRIBER FIELD
/// The two inks of a field. They are named so a test can hold them apart: a plain native field
/// draws its own title in the value's color and weight, so an empty field would read as filled.
enum TranscriberFieldStyle {
    /// How much chrome a field draws. A list screen's search bar and the action panel's filter
    /// are bare, as Raycast draws them: no fill and no edge, the bar's hairline is the boundary.
    /// A search field that sits in a page rather than a bar, such as the transcript's find field,
    /// is `search`: the boxed well and resting edge, with no focus ring, because a search field
    /// shows focus with its caret alone.
    enum Chrome { case boxed, bare, search }

    /// The edge a field draws, or nil when it draws none. Only a boxed form field strokes the
    /// 2 point focus ring.
    static func edge(chrome: Chrome, isFocused: Bool, isInvalid: Bool) -> (color: Color, width: CGFloat)? {
        switch chrome {
        case .bare:
            return nil
        case .search:
            return (isInvalid ? TranscriberTheme.destructiveText : TranscriberTheme.borderStrong, 1)
        case .boxed:
            if isFocused { return (TranscriberTheme.accentText, rem(2)) }
            return (isInvalid ? TranscriberTheme.destructiveText : TranscriberTheme.borderStrong, 1)
        }
    }

    /// Typed text.
    static var valueColor: Color { TranscriberTheme.textPrimary }
    /// The prompt an empty field shows: dimmer than typed text, and still legible as a label.
    static var placeholderColor: Color { TranscriberTheme.textPlaceholder }
}

extension View {
    /// A native text field in Transcriber chrome: a raised fill, a 3:1 edge, the medium radius, a 28 pt
    /// height and an accent focus ring, or no ring for a `search` or `bare` field. The system focus
    /// ring is always off. The native field stays inside, so input methods, undo and
    /// dictation keep working. Pass the field untitled, `TextField("", ...)`, with its text as
    /// `value`: the style draws the placeholder in the placeholder role while `value` is empty,
    /// and names the field for VoiceOver. A field with no placeholder, such as a number, passes
    /// nil and an `accessibilityLabel`. An invalid field draws its edge in the destructive role.
    /// `restingText` replaces the resting value's look, for a table cell that tints a search match.
    func transcriberField(
        _ placeholder: String?,
        value: String,
        isFocused: Bool,
        isInvalid: Bool = false,
        leadingSymbol: String? = nil,
        trailingAligned: Bool = false,
        font: Font = TranscriberTheme.body(),
        accessibilityLabel: String? = nil,
        chrome: TranscriberFieldStyle.Chrome = .boxed,
        restingText: AttributedString? = nil
    ) -> some View {
        HStack(spacing: chrome == .bare ? rem(10) : TranscriberTheme.spacing4) {
            if let leadingSymbol {
                Image(systemName: leadingSymbol)
                    .font(.system(size: rem(chrome == .bare ? 14 : 12), weight: chrome == .bare ? .medium : .regular))
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .accessibilityHidden(true)
            }
            ZStack(alignment: trailingAligned ? .trailing : .leading) {
                // AppKit draws a resting field's text in its cell, which sets the bundled font
                // heavier than SwiftUI text does. The style draws the resting text and the
                // placeholder itself and shows the native text only while the field edits.
                // A table cell may pass its resting value styled, with a search match tinted
                // or its own ink, which shows only while the field does not edit.
                if !isFocused, !value.isEmpty, let restingText {
                    Text(restingText)
                        .foregroundStyle(TranscriberFieldStyle.valueColor)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                } else if !isFocused || value.isEmpty {
                    Text(value.isEmpty ? (placeholder ?? "") : value)
                        .foregroundStyle(value.isEmpty ? TranscriberFieldStyle.placeholderColor : TranscriberFieldStyle.valueColor)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                // The system focus ring never draws: a boxed field strokes its own ring and a
                // search field shows focus with its caret alone.
                self
                    .focusEffectDisabled()
                    .foregroundStyle(isFocused ? TranscriberFieldStyle.valueColor : Color.clear)
                    .accessibilityLabel(accessibilityLabel ?? placeholder ?? "")
            }
        }
        .font(font)
        .padding(.horizontal, chrome == .bare ? 0 : TranscriberTheme.spacing8)
        .frame(minHeight: rem(28))
        .background(chrome == .bare ? Color.clear : TranscriberTheme.backgroundRaised,
                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .overlay {
            if let edge = TranscriberFieldStyle.edge(chrome: chrome, isFocused: isFocused, isInvalid: isInvalid) {
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                    .strokeBorder(edge.color, lineWidth: edge.width)
                    .allowsHitTesting(false)
            }
        }
    }
}

// MARK: - 16. TRANSCRIBER BADGE

/// The hue a badge carries. A status badge takes the hue of the state it reports; a badge that
/// only names something takes `neutral`, because a hue there would read as a state.
enum TranscriberBadgeTone {
    case accent, success, warning, destructive, neutral
}

/// The one small badge look: metadata text on a tint of its own hue, in a 6 point rounded tag. Use it
/// for a status, a source or a tag, so every badge in the app shares one size, one shape and one
/// fill rule. Text stays at the metadata size so a badge never competes with the content beside it.
struct TranscriberBadge: View {
    let text: String
    var tone: TranscriberBadgeTone = .neutral
    /// Fixed pitch for a short identifier that is read as a token, such as a device name.
    var monospaced = false
    /// A leading glyph, for a badge whose source is read at a glance rather than word by word.
    var symbol: String? = nil
    /// The ink of a neutral badge. A list row's tags take the secondary ink, as Raycast's do.
    var neutralInk: Color = TranscriberTheme.textPrimary

    var body: some View {
        HStack(spacing: rem(3)) {
            if let symbol {
                Image(systemName: symbol)
                    .font(TranscriberTheme.font(size: 11, weight: .semibold))
                    .accessibilityHidden(true)
            }
            Text(text)
                .font(TranscriberTheme.font(size: 11, weight: .medium, design: monospaced ? .monospaced : .default))
                .lineLimit(1)
                .truncationMode(.tail)
        }
        .foregroundStyle(toneColor)
        .padding(.horizontal, rem(6))
        .padding(.vertical, rem(2))
        .background(toneFill, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        // A badge keeps its natural width until its column runs out, then truncates its text
        // rather than spilling past the column.
        .fixedSize(horizontal: false, vertical: true)
        .layoutPriority(1)
    }

    /// Text roles rather than raw hues, so the label keeps its contrast on the tint.
    private var toneColor: Color {
        switch tone {
        case .accent: return TranscriberTheme.accentText
        case .success: return TranscriberTheme.successText
        case .warning: return TranscriberTheme.warningText
        case .destructive: return TranscriberTheme.destructiveText
        case .neutral: return neutralInk
        }
    }

    /// One tint strength for every hue, so two badges side by side weigh the same.
    private var toneFill: Color {
        switch tone {
        case .accent: return TranscriberTheme.accent.opacity(0.12)
        case .success: return TranscriberTheme.success.opacity(0.12)
        case .warning: return TranscriberTheme.transcribing.opacity(0.12)
        case .destructive: return TranscriberTheme.recording.opacity(0.12)
        case .neutral: return TranscriberTheme.surfacePrimary
        }
    }
}

// MARK: - 17. TRANSCRIBER CARD

extension View {
    /// The one card chrome: a raised fill, a hairline edge and the large radius. A card groups a
    /// block of content, so it leaves the inset to the page that knows its density. It never
    /// carries a state hue; a state belongs to a badge or a glyph inside it.
    func transcriberCard(inset: CGFloat = TranscriberTheme.spacing16) -> some View {
        self
            .padding(inset)
            .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerLarge))
            .overlay {
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerLarge)
                    .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)
                    .allowsHitTesting(false)
            }
    }
}
