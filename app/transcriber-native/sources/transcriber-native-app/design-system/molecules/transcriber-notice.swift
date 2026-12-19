// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Notice
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// The geometry of the titled info notice card at actual size.
enum TranscriberNoticeMetrics {
    static var titleSize: CGFloat { rem(15) }
    static var messageSize: CGFloat { rem(12) }
    static var actionSize: CGFloat { rem(13) }
    static var rowGap: CGFloat { rem(12) }
    static var textGap: CGFloat { TranscriberTheme.spacing4 }
    static var actionGap: CGFloat { TranscriberTheme.spacing6 }
    static var actionHeight: CGFloat { rem(28) }
    static var rowPadding: CGFloat { TranscriberTheme.spacing20 }
    static var cardRadius: CGFloat { TranscriberTheme.cornerMedium }
    static var glyphSize: CGFloat { TranscriberTheme.glyphLarge }
}

/// One notice model for an inline update, error, success or progress state, for an action-bar
/// invitation and for an action-bar toast. Each style keeps its existing chrome, so the move from
/// the four notice views leaves every screen looking the same.
struct TranscriberNotice: View {
    enum Style: Equatable {
        case info, success, failure, warning, progress
    }

    enum Presentation: Equatable {
        /// A tinted panel inside a pane or form.
        case panel
        /// One line inside the action bar with an optional dismiss.
        case bar
        /// The raised preparation card over a page.
        case banner
        /// One plain toast line inside the action bar.
        case toast
    }

    var style: Style = .info
    var presentation: Presentation = .panel
    var title: String? = nil
    let message: String
    var symbol: String? = nil
    var actionTitle: String? = nil
    var actionIsEnabled = true
    var action: (() -> Void)? = nil
    var dismissHelp: String? = nil
    var onDismiss: (() -> Void)? = nil
    var help: String? = nil

    var body: some View {
        switch presentation {
        case .banner:
            banner
        case .bar:
            barNotice
        case .toast:
            toast
        case .panel:
            panel
        }
    }

    // MARK: - Shared parts

    /// The compact secondary button every notice layout offers for Retry or its action.
    @ViewBuilder
    private var actionButton: some View {
        if let actionTitle, let action {
            Button(action: action) {
                Text(actionTitle)
                    .font(TranscriberTheme.font(size: 11, weight: .medium))
                    .padding(.horizontal, rem(9))
                    .frame(minHeight: rem(22))
            }
            .buttonStyle(.transcriber(.secondary))
            .fixedSize()
            .disabled(!actionIsEnabled)
        }
    }

    // MARK: - Panel styles

    @ViewBuilder
    private var panel: some View {
        switch style {
        case .failure:
            actionPanel(ink: TranscriberTheme.destructiveText,
                        background: TranscriberTheme.recording.opacity(TranscriberTheme.destructiveTintRest),
                        stroke: TranscriberTheme.recording.opacity(TranscriberTheme.opacityLight))
        case .warning:
            actionPanel(ink: TranscriberTheme.warningText,
                        background: TranscriberTheme.warningText.opacity(TranscriberTheme.warningTintRest),
                        stroke: TranscriberTheme.warningBorder)
        case .info:
            if title != nil {
                infoCard
            } else {
                Text(message)
                    .font(TranscriberTheme.font(size: 12))
                    .foregroundStyle(TranscriberTheme.info)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, rem(9))
                    .padding(.vertical, rem(6))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(TranscriberTheme.info.opacity(0.08), in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                    .overlay {
                        RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                            .strokeBorder(TranscriberTheme.info.opacity(0.25), lineWidth: 1)
                    }
            }
        case .success:
            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
                TranscriberIcon(.checkCircle, size: TranscriberTheme.glyphSmall, weight: .state)
                    .accessibilityHidden(true)
                Text(message)
                    .font(TranscriberTheme.font(size: 12))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(TranscriberTheme.successText)
            .padding(.horizontal, rem(9))
            .padding(.vertical, rem(6))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(TranscriberTheme.success.opacity(0.08), in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
            .overlay {
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                    .strokeBorder(TranscriberTheme.success.opacity(0.25), lineWidth: 1)
            }
        case .progress:
            HStack(alignment: .center, spacing: TranscriberTheme.spacing12) {
                ProgressView()
                    .controlSize(TranscriberTheme.controlSize(.small))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: rem(2)) {
                    if let title {
                        Text(title)
                            .font(TranscriberTheme.font(size: 13, weight: .semibold))
                            .foregroundStyle(TranscriberTheme.textPrimary)
                    }
                    Text(message)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .lineLimit(2)
                }
                Spacer(minLength: TranscriberTheme.spacing8)
                actionButton
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(TranscriberTheme.spacing12)
            .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            .overlay {
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                    .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)
            }
        }
    }

    /// A titled info notice on the raised card: a leading info glyph, the title over the message
    /// and an optional trailing quiet action, for a standing first-run or next-step invitation.
    private var infoCard: some View {
        HStack(spacing: TranscriberNoticeMetrics.rowGap) {
            TranscriberIcon(.info, size: TranscriberNoticeMetrics.glyphSize)
                .foregroundStyle(TranscriberTheme.textSecondary)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: TranscriberNoticeMetrics.textGap) {
                if let title {
                    Text(title)
                        .font(TranscriberTheme.font(size: TranscriberNoticeMetrics.titleSize, weight: .semibold))
                        .foregroundStyle(TranscriberTheme.textPrimary)
                }
                if !message.isEmpty {
                    Text(message)
                        .font(TranscriberTheme.font(size: TranscriberNoticeMetrics.messageSize, weight: .medium))
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: TranscriberNoticeMetrics.rowGap)
            if let actionTitle, let action {
                Button(action: action) {
                    HStack(spacing: TranscriberNoticeMetrics.actionGap) {
                        Text(actionTitle)
                            .font(TranscriberTheme.font(size: TranscriberNoticeMetrics.actionSize, weight: .semibold))
                            .foregroundStyle(TranscriberTheme.textPrimary)
                        TranscriberIcon(.caretRight, size: TranscriberTheme.glyphSmall)
                            .foregroundStyle(TranscriberTheme.textSecondary)
                    }
                    .frame(minHeight: TranscriberNoticeMetrics.actionHeight)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.transcriber(.quiet))
                .fixedSize()
                .disabled(!actionIsEnabled)
            }
        }
        .padding(TranscriberNoticeMetrics.rowPadding)
        .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberNoticeMetrics.cardRadius))
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberNoticeMetrics.cardRadius)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
    }

    /// A failure or warning notice with an optional title, message, Retry action and the
    /// warning tint and border roles. Retry repeats the failed operation without dismissing any
    /// standing context.
    private func actionPanel(ink: Color, background: Color, stroke: Color) -> some View {
        HStack(alignment: .top, spacing: TranscriberTheme.spacing8) {
            TranscriberIcon(.warning, size: TranscriberTheme.glyphSmall, weight: .state)
                .foregroundStyle(ink)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                if let title {
                    Text(title)
                        .font(TranscriberTheme.captionMedium())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(message)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: TranscriberTheme.spacing8)
            actionButton
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, TranscriberTheme.spacing16)
        .padding(.vertical, TranscriberTheme.spacing12)
        .background {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .fill(TranscriberTheme.backgroundBase)
                .overlay {
                    RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                        .fill(background)
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .strokeBorder(stroke, lineWidth: 1)
                .allowsHitTesting(false)
        }
    }

    // MARK: - Bar styles

    private var barNotice: some View {
        HStack(spacing: rem(8)) {
            if let symbol {
                TranscriberStoredIcon(symbol: symbol, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(style == .failure || style == .warning ? TranscriberTheme.warningText : TranscriberTheme.textSecondary)
                    .accessibilityHidden(true)
            }
            titleText
                .font(TranscriberTheme.font(size: 12))
                .lineLimit(1)
                .truncationMode(.tail)
                .help(help ?? "")
            actionButton
            if let onDismiss {
                ActivityNoticeCloseButton(help: dismissHelp ?? "Dismiss", action: onDismiss)
            }
        }
        .modifier(NoticeCombineAccessibility(combine: symbol != nil && onDismiss == nil && actionTitle == nil))
    }

    private var titleText: Text {
        if let title {
            return Text(title + " ").foregroundStyle(TranscriberTheme.textPrimary).fontWeight(.medium)
                + Text(message).foregroundStyle(TranscriberTheme.textSecondary)
        }
        return Text(message).foregroundStyle(TranscriberTheme.textSecondary)
    }

    private var toast: some View {
        HStack(spacing: rem(8)) {
            Text(message)
                .font(TranscriberTheme.font(size: 12))
                .foregroundStyle(TranscriberTheme.textSecondary)
                .lineLimit(1)
                .truncationMode(.tail)
                .accessibilityAddTraits(.updatesFrequently)
            if let actionTitle, let action {
                TranscriberTextButton(actionTitle, font: TranscriberTheme.captionMedium(), color: TranscriberTheme.accentText, action: action)
            }
        }
    }

    // MARK: - Banner style

    private var banner: some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            ProgressView()
                .controlSize(TranscriberTheme.controlSize(.small))
                .frame(width: rem(18), height: rem(18))
                .accessibilityLabel(title ?? "In progress")

            VStack(alignment: .leading, spacing: rem(2)) {
                if let title {
                    Text(title)
                        .font(TranscriberTheme.font(size: 13, weight: .semibold))
                        .foregroundStyle(TranscriberTheme.textPrimary)
                }
                Text(message)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .lineLimit(2)
            }

            Spacer(minLength: TranscriberTheme.spacing12)

            if let actionTitle, let action {
                Button(action: action) {
                    Label { Text(actionTitle) } icon: { TranscriberIcon(.xCircle, size: TranscriberTheme.glyphMedium) }
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .padding(.horizontal, rem(8))
                        .frame(minHeight: rem(28))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.transcriber(.quiet))
                .disabled(!actionIsEnabled)
                .help(dismissHelp ?? actionTitle)
            }
        }
        .padding(TranscriberTheme.spacing12)
        .background(TranscriberTheme.backgroundRaised)
        .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerLarge))
        .overlay(
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerLarge)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)
        )
    }
}

private struct NoticeCombineAccessibility: ViewModifier {
    let combine: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if combine {
            content.accessibilityElement(children: .combine)
        } else {
            content
        }
    }
}
