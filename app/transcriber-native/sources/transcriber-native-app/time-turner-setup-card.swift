// ───────────────────────────────────────────────────────────────
// MODULE: Time Turner Setup Card
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import AIElementsSwift
import TranscriberCore

// MARK: - 1. SETUP CARD
/// The pristine Time Turner page explains focused-window screenshots, local retention and app
/// exclusions before asking for confirmation. The card is centered in the page and built from
/// the shared card, glyph, text and button roles, so it follows the window zoom and theme.
struct TimeTurnerSetupCard: View {
    let onSetUp: () -> Void
    var setupFocus: FocusState<Bool>.Binding? = nil

    private var cardWidth: CGFloat { rem(TimeTurnerPageLogic.setupCardWidth) }

    var body: some View {
        TranscriberCard(style: .inset, inset: 0, border: TranscriberTheme.surfaceBorder) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    Text(TimeTurnerPageLogic.setupTitle)
                        .font(TranscriberTheme.title2())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(TimeTurnerPageLogic.setupDetail)
                        .font(TranscriberTheme.body())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, TranscriberTheme.spacing24)
                .padding(.vertical, TranscriberTheme.spacing24)
                .frame(maxWidth: .infinity, alignment: .leading)

                ForEach(Array(TimeTurnerPageLogic.setupRows.enumerated()), id: \.offset) { _, row in
                    explanationRow(row)
                }

                footer
            }
        }
        .frame(width: cardWidth)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(TimeTurnerPageLogic.setupTitle)
    }

    private func explanationRow(_ row: TimeTurnerPageLogic.SetupRow) -> some View {
        HStack(alignment: .center, spacing: TranscriberTheme.spacing16) {
            TranscriberIcon(row.icon, size: TranscriberTheme.glyphLarge)
                .foregroundStyle(TranscriberTheme.textSecondary)
                .frame(width: rem(20), height: rem(20))
            VStack(alignment: .leading, spacing: rem(5)) {
                Text(row.title)
                    .font(TranscriberTheme.headline())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                Text(row.detail)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, TranscriberTheme.spacing24)
        .padding(.vertical, TranscriberTheme.spacing16)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(TranscriberTheme.listBorder)
                .frame(height: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .combine)
    }

    private var footer: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            Text(TimeTurnerPageLogic.setupFooter)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: TranscriberTheme.spacing8)
            setupButton
        }
        .padding(.horizontal, TranscriberTheme.spacing24)
        .padding(.vertical, TranscriberTheme.spacing20)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(TranscriberTheme.listBorder)
                .frame(height: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private var setupButton: some View {
        if let setupFocus {
            button.focused(setupFocus)
        } else {
            button
        }
    }

    private var button: some View {
        Button(action: onSetUp) {
            HStack(spacing: rem(7)) {
                Text(TimeTurnerPageLogic.setupAction)
                    .font(TranscriberTheme.caption().weight(.semibold))
                TranscriberIcon(.arrowRight, size: TranscriberTheme.glyphSmall)
            }
            .padding(.horizontal, TranscriberTheme.spacing12)
            .frame(minHeight: TranscriberTheme.controlHeight)
        }
        .buttonStyle(.transcriber(.primary))
        .fixedSize()
        .accessibilityHint("Opens the Time Turner setup steps")
    }
}
