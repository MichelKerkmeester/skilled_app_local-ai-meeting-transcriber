// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Empty State
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// The one empty state of the main window: a glyph, a primary title, one secondary line and an optional action.
struct TranscriberEmptyState<Action: View>: View {
    let symbol: String
    let title: String
    let detail: String?
    let action: Action

    init(symbol: String, title: String, detail: String? = nil, @ViewBuilder action: () -> Action) {
        self.symbol = symbol
        self.title = title
        self.detail = detail
        self.action = action()
    }

    var body: some View {
        VStack(spacing: TranscriberTheme.spacing12) {
            TranscriberStoredIcon(symbol: symbol, size: TranscriberTheme.glyphDisplay, weight: .display)
                .foregroundStyle(TranscriberTheme.textTertiary)

            Text(title)
                .font(TranscriberTheme.title3())
                .foregroundStyle(TranscriberTheme.textPrimary)

            if let detail {
                Text(detail)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: rem(320))
                    .fixedSize(horizontal: false, vertical: true)
            }

            action
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
    }
}

extension TranscriberEmptyState where Action == EmptyView {
    init(symbol: String, title: String, detail: String? = nil) {
        self.init(symbol: symbol, title: title, detail: detail) { EmptyView() }
    }
}
