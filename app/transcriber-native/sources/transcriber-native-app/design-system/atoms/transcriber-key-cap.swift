// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Key Cap
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - 1. KEY CAP
/// The Raycast key cap: one cap per shortcut, its glyphs set together ("⌘⇧M"), a Graphite fill,
/// a hairline edge, a 4 point radius and the inset top highlight the secondary buttons carry.
struct TranscriberKeyCap: View {
    let glyph: String

    var body: some View {
        Text(glyph)
            .font(TranscriberTheme.font(size: 11, weight: .medium))
            .foregroundStyle(TranscriberTheme.textPrimary)
            .lineLimit(1)
            .padding(.horizontal, rem(5))
            .frame(minWidth: rem(18), minHeight: rem(17))
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: rem(4))
                        .fill(Color.white.opacity(TranscriberControlDepth.highlightOpacity(.edge, increasedContrast: false)))
                    RoundedRectangle(cornerRadius: rem(4))
                        .fill(TranscriberTheme.surfacePrimary)
                        .padding(.top, TranscriberControlDepth.lipHeight)
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: rem(4))
                    .strokeBorder(TranscriberTheme.listBorder, lineWidth: 1)
            }
            .fixedSize()
    }
}

/// One key cap for one shortcut, read to VoiceOver as the shortcut's text.
struct TranscriberShortcutHint: View {
    let shortcut: TranscriberShortcut

    var body: some View {
        TranscriberKeyCap(glyph: shortcut.label)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(shortcut.label)
    }
}

