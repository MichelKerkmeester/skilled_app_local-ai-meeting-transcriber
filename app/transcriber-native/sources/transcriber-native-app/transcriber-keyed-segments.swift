// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Keyed Segments
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// Raycast's segmented control as a page header draws it: a raised well with a Slate edge and a
/// 7 point radius, 12 point labels, the selected segment a Mist plate with a dark label, and an
/// optional key cap in each segment.
struct TranscriberKeyedSegments<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    let accessibilityLabel: String
    let title: (Option) -> String
    var shortcut: (Option) -> TranscriberShortcut? = { _ in nil }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                segment(option)
            }
        }
        .padding(rem(2))
        .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: rem(7)))
        .overlay {
            RoundedRectangle(cornerRadius: rem(7))
                .strokeBorder(TranscriberTheme.listBorder, lineWidth: 1)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityLabel)
    }

    private func segment(_ option: Option) -> some View {
        let isOn = selection == option
        let name = title(option)
        let key = shortcut(option)
        return Button {
            selection = option
        } label: {
            HStack(spacing: rem(6)) {
                Text(name)
                    .font(TranscriberTheme.font(size: 12))
                    .foregroundStyle(isOn ? TranscriberTheme.onAccent : TranscriberTheme.textTertiary)
                if let key {
                    TranscriberShortcutHint(shortcut: key)
                }
            }
            .padding(.horizontal, rem(10))
            .frame(minHeight: rem(22))
            .background(isOn ? TranscriberTheme.accent : Color.clear, in: RoundedRectangle(cornerRadius: rem(5)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(key.map { "\(name) (\($0.label))" } ?? name)
        .accessibilityLabel(name)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }
}
