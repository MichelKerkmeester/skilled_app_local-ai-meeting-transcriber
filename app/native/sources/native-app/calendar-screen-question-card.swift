// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Question Card
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The question before a write, on the app's dialog anatomy. It stands inside the Calendar page, so
// the ways on can be chosen beside the grid they change.
import SwiftUI

struct CalendarScreenQuestionCard: View {
    let question: CalendarQuestion
    /// The drawn width of the card.
    let width: CGFloat
    let onSpan: (CalendarWriteSpan) -> Void
    let onAnswer: (CalendarQuestion.Answer) -> Void

    static let widthPoints = TranscriberDialogMetrics.width

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing24) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                TranscriberDialogHeader(title: question.title)
                if !question.message.isEmpty { TranscriberDialogMessage(text: question.message) }
                if !question.scopes.isEmpty {
                    VStack(spacing: TranscriberTheme.spacing2) { ForEach(question.scopes) { scopeRow($0) } }
                        .padding(.top, TranscriberTheme.spacing8)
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
            // The choices stand in the question's own row order; a stack takes them reversed and
            // full width, so every button reads at every width.
            TranscriberDialogButtonRow(items: question.choices, stacksFullWidth: true) { button($0) }
        }
        .padding(TranscriberTheme.spacing24)
        .modifier(TranscriberDialogSurface(width: width))
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityLabel(question.title)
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
            TranscriberDialogButtonLabel(title: choice.title, cap: choice.isEnabled ? key : nil)
        }
        .buttonStyle(.transcriber(kind, size: .regular))
        .keyboardShortcut(choice.role == .destructive ? KeyboardShortcut(.delete, modifiers: .command) : nil)
        .disabled(!choice.isEnabled)
    }
}
