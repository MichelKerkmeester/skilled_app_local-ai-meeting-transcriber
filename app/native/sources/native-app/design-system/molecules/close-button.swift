// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Close Button
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - 1. CLOSE BUTTON
/// The cross that closes a panel. At rest it is the glyph alone, with no plate and no edge.
/// Under the pointer or the keyboard it takes the quiet plate of the shared chrome, so the
/// control reads as a button only while it is reached.
struct TranscriberCloseButton: View {
    let action: () -> Void
    var help: String = "Close"

    var body: some View {
        Button(action: action) {
            TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
        }
        .buttonStyle(.transcriberIcon(size: .regular, tone: .quiet))
        .help(help)
        .accessibilityLabel(help)
    }
}
