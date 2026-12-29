// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Question Card
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The card of a question before a write, drawn as the app's confirmation cards are: the title,
// what happens, then Cancel at the left and the ways on at the right.
import SwiftUI

struct CalendarScreenQuestionCard: View {
    let question: CalendarQuestion
    /// The drawn width of the card.
    let width: CGFloat
    let onSpan: (CalendarWriteSpan) -> Void
    let onAnswer: (CalendarQuestion.Answer) -> Void

    static let widthPoints: CGFloat = 540

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                Text(question.title)
                    .font(TranscriberTheme.title3Semibold())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if !question.message.isEmpty { words(question.message) }
                if !question.scopes.isEmpty {
                    VStack(spacing: TranscriberTheme.spacing2) { ForEach(question.scopes) { scopeRow($0) } }
                }
                ForEach(question.warnings, id: \.self) { warning in
                    HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing6) {
                        TranscriberIcon(.warning, size: TranscriberTheme.glyphSmall)
                            .accessibilityHidden(true)
                        Text(warning)
                            .font(TranscriberTheme.caption())
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundStyle(TranscriberTheme.warningText)
                }
            }
            .padding(TranscriberTheme.spacing20)
            TranscriberDivider(tone: .list)
            footer
                .padding(.horizontal, TranscriberTheme.spacing20)
                .padding(.vertical, TranscriberTheme.spacing12)
        }
        .frame(width: width, alignment: .leading)
        .background(TranscriberTheme.backgroundRaised,
                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerDialog))
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerDialog)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityLabel(question.title)
    }

    private func words(_ text: String) -> some View {
        Text(text)
            .font(TranscriberTheme.callout())
            .foregroundStyle(TranscriberTheme.textRow)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func scopeRow(_ scope: CalendarQuestion.Scope) -> some View {
        let isChosen = question.span == scope.span
        return Button { onSpan(scope.span) } label: {
            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
                TranscriberRadioMark(isSelected: isChosen, isDisabled: !scope.isEnabled)
                    .alignmentGuide(.firstTextBaseline) { $0[.bottom] - TranscriberTheme.spacing3 }
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                    Text(scope.title)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(scope.isEnabled ? TranscriberTheme.textPrimary : TranscriberTheme.textTertiary)
                    if let reason = scope.reason {
                        Text(reason)
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, TranscriberTheme.spacing8)
            .padding(.vertical, TranscriberTheme.spacing6)
            .background(isChosen ? TranscriberTheme.surfacePrimary : Color.clear,
                        in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, compresses: false))
        .disabled(!scope.isEnabled)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }

    private var footer: some View {
        let cancel = question.choices.filter { $0.role == .cancel }
        let others = question.choices.filter { $0.role != .cancel }
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: TranscriberTheme.spacing12) {
                ForEach(cancel) { button($0).fixedSize() }
                Spacer(minLength: 0)
                ForEach(others) { button($0).fixedSize() }
            }
            VStack(alignment: .trailing, spacing: TranscriberTheme.spacing8) {
                ForEach(others.reversed()) { button($0) }
                ForEach(cancel) { button($0) }
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private func button(_ choice: CalendarQuestion.Choice) -> some View {
        let kind: TranscriberButtonStyle.Kind = switch choice.role {
        case .cancel, .secondary: .secondary
        case .primary: .primary
        case .destructive: .destructive
        }
        // The keys the card takes: Escape cancels, Return takes the named choice and a delete
        // keeps its own.
        let key: String? = if choice.role == .cancel {
            TranscriberShortcut.escape.label
        } else if choice.isDefault {
            TranscriberShortcut.returnKey.label
        } else if choice.role == .destructive {
            TranscriberShortcut(key: .delete, .command).label
        } else {
            nil
        }
        return Button { onAnswer(choice.answer) } label: {
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberButtonLabel(choice.title)
                if let key, choice.isEnabled {
                    TranscriberKeyCap(glyph: key).accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.transcriber(kind, size: .regular))
        .keyboardShortcut(choice.role == .destructive ? KeyboardShortcut(.delete, modifiers: .command) : nil)
        .disabled(!choice.isEnabled)
    }
}
