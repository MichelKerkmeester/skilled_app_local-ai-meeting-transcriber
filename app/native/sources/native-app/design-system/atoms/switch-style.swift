// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Switch Style
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// The one switch style of the app. A switch that is on fills its track with
/// `TranscriberTheme.toggleAccent`, the success green the theme gives the role, so an enabled setting
/// reads as a state; a switch that is off keeps a gray Iron track, lighter than a disabled edge so off never
/// reads as disabled.
///
/// The switch is drawn here rather than by the system: the native switch ignores the tint while
/// its window is not key and draws every switch gray, so an enabled setting looked off. It draws
/// no visible label, as every switch in the app sits beside its own row label; the toggle's
/// label still names it for VoiceOver through a native toggle representation.
///
/// A switch is 36 by 20 in every form and follows the zoom once. It does not read `controlSize`,
/// because a caller's stepped control size would scale it a second time. The compact size is the
/// small Privacy switch of a statline, whose off knob is Ash so the gray line has no bright spot.
struct TranscriberSwitchStyle: ToggleStyle {
    enum Size: Equatable {
        /// The form switch.
        case automatic
        case compact
    }

    struct Metrics: Equatable {
        let width: CGFloat
        let height: CGFloat
        let knob: CGFloat
        var inset: CGFloat { (height - knob) / 2 }
    }

    static let trackOnHex = TranscriberTheme.toggleAccentHex
    static let trackOffHex = TranscriberTheme.surfaceMarkHex
    static let knobHex = TranscriberTheme.textPrimaryHex
    static let compactKnobOffHex = TranscriberTheme.textLabelHex
    /// The least hit height of the switch, so its 20 point face never leaves a 24 point target.
    // token-exempt(stepValue): the least hit height keeps its measured accessibility floor
    static let minimumHitExtent: CGFloat = 24
    /// Opacity of a disabled switch, track and knob together.
    static let disabledOpacity: Double = TranscriberTheme.disabledGraphic
    /// The strength of the shade that keeps the white knob apart from the track.
    static let knobShadeStrength: Double = 0.3
    /// The blur of the shade that keeps the white knob apart from the track.
    static let knobShadeBlur: CGFloat = 1
    /// How far the knob shade drops from the knob.
    static let knobShadeOffset: CGFloat = 0.5

    var size: Size = .automatic

    static func metrics(size: Size) -> Metrics {
        switch size {
        case .compact: return Metrics(width: 26, height: 15, knob: 11)
        case .automatic: return Metrics(width: 36, height: 20, knob: 16)
        }
    }

    static func knobHex(isOn: Bool, size: Size) -> Int {
        size == .compact && !isOn ? compactKnobOffHex : knobHex
    }

    func makeBody(configuration: Configuration) -> some View {
        SwitchBody(configuration: configuration, size: size)
    }

    private struct SwitchBody: View {
        let configuration: Configuration
        let size: Size

        var body: some View {
            Button {
                configuration.isOn.toggle()
            } label: {
                EmptyView()
            }
            .buttonStyle(SwitchButtonStyle(
                isOn: configuration.isOn,
                size: size,
                metrics: TranscriberSwitchStyle.metrics(size: size)
            ))
            .focusEffectDisabled()
            .accessibilityRepresentation {
                // The system style here, so the representation never re-enters this style.
                Toggle(isOn: configuration.$isOn) { configuration.label }
                    .toggleStyle(.switch)
            }
        }
    }

    private struct SwitchButtonStyle: ButtonStyle {
        let isOn: Bool
        let size: Size
        let metrics: Metrics

        func makeBody(configuration: ButtonStyleConfiguration) -> some View {
            SwitchShape(isOn: isOn, size: size, metrics: metrics, isPressed: configuration.isPressed)
                .transcriberClickable()
        }
    }

    private struct SwitchShape: View {
        let isOn: Bool
        let size: Size
        let metrics: Metrics
        let isPressed: Bool
        @State private var isHovered = false
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        @Environment(\.transcriberLooksEnabled) private var isEnabled
        @Environment(\.isFocused) private var isFocused
        @Environment(\.transcriberForcedInteractionState) private var forced

        private var interaction: TranscriberInteraction {
            TranscriberInteraction(isHovered: isHovered, isPressed: isPressed,
                                   isFocused: isFocused, isEnabled: isEnabled, forced: forced)
        }

        var body: some View {
            Capsule()
                .fill(isOn ? TranscriberTheme.toggleAccent : TranscriberTheme.surfaceMark)
                .frame(width: rem(metrics.width), height: rem(metrics.height))
                .overlay {
                    Capsule().fill(TranscriberTheme.textPrimary.opacity(interaction.overlayOpacity))
                        .allowsHitTesting(false)
                        .animation(TranscriberMotion.stateColorAnimation(pressed: interaction.showsPressed, reduceMotion: reduceMotion),
                                   value: interaction.overlayOpacity)
                }
                .overlay(alignment: isOn ? .trailing : .leading) {
                    Circle()
                        .fill(size == .compact && !isOn ? TranscriberTheme.textLabel : TranscriberTheme.textPrimary)
                        .frame(width: rem(metrics.knob), height: rem(metrics.knob))
                        // A hairline of shade keeps the white knob apart from the green track,
                        // as the system knob's own shadow does.
                        .shadow(color: TranscriberTheme.shadow.opacity(size == .compact ? 0 : TranscriberSwitchStyle.knobShadeStrength),
                                radius: rem(TranscriberSwitchStyle.knobShadeBlur), y: rem(TranscriberSwitchStyle.knobShadeOffset))
                        .padding(rem(metrics.inset))
                }
                .opacity(interaction.looksEnabled ? 1 : TranscriberTheme.disabledGraphic)
                .transcriberFocusRing(TranscriberControlShape.capsule, isFocused: isFocused)
                .frame(minWidth: rem(TranscriberSwitchStyle.minimumHitExtent),
                       minHeight: rem(TranscriberSwitchStyle.minimumHitExtent))
                .contentShape(Rectangle())
                .onHover { isHovered = $0 }
                .animation(TranscriberMotion.animation(TranscriberMotion.feedback, reduceMotion: reduceMotion), value: isOn)
        }
    }
}

extension ToggleStyle where Self == TranscriberSwitchStyle {
    /// The app's switch, 36 by 20.
    static var transcriberSwitch: TranscriberSwitchStyle { TranscriberSwitchStyle() }

    /// The small switch of a statline.
    static var transcriberCompactSwitch: TranscriberSwitchStyle { TranscriberSwitchStyle(size: .compact) }
}
