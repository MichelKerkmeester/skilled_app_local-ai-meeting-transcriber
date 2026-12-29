// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Floating Glass Button Style
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - 1. TRANSCRIBER FLOATING GLASS BUTTON STYLE
/// Native glass is reserved for a small number of floating navigation affordances.
/// The label owns geometry, exactly as it does in the solid control styles.
struct TranscriberFloatingGlassButtonStyle: ButtonStyle {
    var shape: TranscriberControlShape = .capsule

    func makeBody(configuration: Configuration) -> some View {
        TranscriberFloatingGlassChrome(configuration: configuration, shape: shape)
            .transcriberClickable()
    }

    /// The wash strength behind the glass for one moment. A press takes the pressed step,
    /// a hover or a forced selection takes the hover step, and anything else draws none.
    static func washOpacity(isPressed: Bool, isHovered: Bool = false, forced: TranscriberForcedInteractionState?) -> Double {
        let interaction = TranscriberInteraction(isHovered: isHovered, isPressed: isPressed, forced: forced)
        if interaction.showsPressed { return TranscriberTheme.stateOverlayPressed }
        return interaction.showsHover || forced == .selected ? TranscriberTheme.stateOverlayHover : 0
    }
}

// MARK: - 2. TRANSCRIBER FLOATING GLASS CHROME
private struct TranscriberFloatingGlassChrome: View {
    let configuration: ButtonStyleConfiguration
    let shape: TranscriberControlShape
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.isFocused) private var isFocused
    @Environment(\.transcriberLooksEnabled) private var isEnabled
    @Environment(\.transcriberForcedInteractionState) private var forcedInteraction
    @State private var isHovered = false

    var body: some View {
        if #available(macOS 26.0, *),
           !reduceTransparency, contrast != .increased,
           isEnabled {
            configuration.label
                // Keep state feedback even when Reduce Motion disables glass interactivity.
                .background {
                    // The same wash as the solid styles, behind the glass, so a hover or a
                    // selection reads on this chrome as it does on every other button.
                    shape.fill(TranscriberTheme.textPrimary.opacity(
                        TranscriberFloatingGlassButtonStyle.washOpacity(
                            isPressed: configuration.isPressed, isHovered: isHovered, forced: forcedInteraction)))
                        .allowsHitTesting(false)
                }
                .glassEffect(.regular.interactive(!reduceMotion), in: shape)
                .transcriberFocusRing(shape, isFocused: isFocused)
                .contentShape(shape)
                .onHover { isHovered = $0 }
        } else {
            TranscriberButtonStyle(kind: .secondary, shape: shape)
                .makeBody(configuration: configuration)
        }
    }
}

