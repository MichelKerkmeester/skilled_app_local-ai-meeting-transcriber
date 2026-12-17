// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Underline Tabs
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// Tabs over a document, in Raycast's ghost link treatment: 14 point labels in Ash that turn
/// white under the pointer, the selected tab white with a 2 point Mist rule under it,
/// all over one list hairline. Each tab may carry its key cap, and its tooltip names the key too.
struct TranscriberUnderlineTabs<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    let accessibilityLabel: String
    let title: (Option) -> String
    var shortcut: (Option) -> TranscriberShortcut? = { _ in nil }

    var body: some View {
        HStack(alignment: .bottom, spacing: rem(TranscriberUnderlineTabMetrics.spacing)) {
            ForEach(options, id: \.self) { option in
                TranscriberUnderlineTab(
                    name: title(option),
                    shortcut: shortcut(option),
                    isSelected: selection == option
                ) {
                    selection = option
                }
            }
            Spacer(minLength: 0)
        }
        .frame(minHeight: rem(TranscriberUnderlineTabMetrics.height), alignment: .bottom)
        .overlay(alignment: .bottom) {
            Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1).allowsHitTesting(false)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityLabel)
    }
}

/// The numbers of the tabs, kept apart so the tests read them.
enum TranscriberUnderlineTabMetrics {
    static let labelSize: CGFloat = 14
    static let height: CGFloat = 36
    static let underline: CGFloat = 2
    static let spacing: CGFloat = 20
}

private struct TranscriberUnderlineTab: View {
    let name: String
    let shortcut: TranscriberShortcut?
    let isSelected: Bool
    let action: () -> Void
    @State private var isHovering = false
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            HStack(spacing: rem(8)) {
                Text(name)
                    // One weight in both states, so selecting a tab never shifts its neighbours.
                    .font(TranscriberTheme.font(size: TranscriberUnderlineTabMetrics.labelSize, weight: .medium))
                    .foregroundStyle(isSelected || (isHovering && isEnabled) ? TranscriberTheme.textPrimary : TranscriberTheme.listAsh)
                if let shortcut {
                    TranscriberShortcutHint(shortcut: shortcut)
                        .opacity(isSelected ? 1 : 0.7)
                }
            }
            .padding(.bottom, rem(9))
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(isSelected ? TranscriberTheme.accent : Color.clear)
                    .frame(height: rem(TranscriberUnderlineTabMetrics.underline))
                    .allowsHitTesting(false)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(TranscriberUnderlineTabButtonStyle())
        .opacity(isEnabled ? 1 : 0.5)
        .onHover { isHovering = $0 }
        .help(shortcut.map { "\(name) (\($0.label))" } ?? name)
        .accessibilityLabel(name)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

/// A plain tab with the app's 2 point Mist focus ring when the keyboard reaches it.
private struct TranscriberUnderlineTabButtonStyle: ButtonStyle {
    @Environment(\.isFocused) private var isFocused

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, rem(4))
            .overlay {
                if isFocused {
                    RoundedRectangle(cornerRadius: rem(6))
                        .strokeBorder(TranscriberTheme.accentText, lineWidth: rem(2))
                        .padding(.bottom, rem(4))
                        .allowsHitTesting(false)
                }
            }
            .padding(.horizontal, rem(-4))
    }
}
