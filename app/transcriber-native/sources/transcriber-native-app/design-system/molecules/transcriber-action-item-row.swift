// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Action Item Row
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// One action item in the notes reading surface: a checkbox, the task text and fixed owner and
// due columns so readers can scan for their own work. A completed item reads secondary and
// struck through, with Done in the success ink.
import SwiftUI

// MARK: - 1. ACTION ITEM RULES

enum TranscriberActionItemRowLogic {
    static let doneLabel = "Done"

    /// The due column shows Done for a completed item, otherwise the stored due label when one exists.
    static func dueText(isDone: Bool, due: String?) -> String? {
        if isDone { return doneLabel }
        let trimmed = due?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? nil : trimmed
    }

    static func dueInk(isDone: Bool) -> Color {
        isDone ? TranscriberTheme.successText : TranscriberTheme.textTertiary
    }
}

// MARK: - 2. ACTION ITEM ROW

struct TranscriberActionItemRow: View {
    let text: String
    var isDone = false
    var owner: String? = nil
    var due: String? = nil
    var highlightTerms: [String] = []
    var onToggle: (() -> Void)? = nil

    init(text: String, isDone: Bool = false, owner: String? = nil, due: String? = nil,
         highlightTerms: [String] = [], onToggle: (() -> Void)? = nil) {
        self.text = text
        self.isDone = isDone
        self.owner = owner
        self.due = due
        self.highlightTerms = highlightTerms
        self.onToggle = onToggle
    }

    var body: some View {
        HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
            checkbox
            itemText
                .frame(maxWidth: .infinity, alignment: .leading)
            ownerColumn
            dueColumn
        }
        .padding(.vertical, TranscriberTheme.spacing4)
        .frame(minHeight: rem(MeetingPageMetrics.actionItemRowMinHeight))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(TranscriberTheme.listHairline)
                .frame(height: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private var checkbox: some View {
        let glyph: TranscriberIcon = TranscriberIcon(isDone ? .checkSquare : .square,
                                           size: rem(MeetingPageMetrics.checkboxSize),
                                           weight: isDone ? .state : .line)
        let ink = isDone ? TranscriberTheme.successText : TranscriberTheme.textTertiary
        if let onToggle {
            Button(action: onToggle) {
                glyph
                    .foregroundStyle(ink)
                    .frame(minWidth: rem(MeetingPageMetrics.checkboxTapSize),
                           minHeight: rem(MeetingPageMetrics.checkboxTapSize))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.transcriber(.quiet))
            .help(isDone ? "Mark as not done" : "Mark as done")
            .accessibilityLabel(isDone ? "Mark as not done" : "Mark as done")
        } else {
            glyph
                .foregroundStyle(ink)
                .frame(width: rem(MeetingPageMetrics.checkboxTapSize),
                       height: rem(MeetingPageMetrics.checkboxTapSize))
        }
    }

    private var itemText: some View {
        let highlighted = TranscriberSearchHighlightLogic.highlighted(AttributedString(text), terms: highlightTerms)
        return Text(highlighted)
            .font(TranscriberTheme.font(size: MeetingPageMetrics.actionTextSize))
            .foregroundStyle(isDone ? TranscriberTheme.textSecondary : TranscriberTheme.textPrimary)
            .strikethrough(isDone, color: TranscriberTheme.textSecondary)
            .lineLimit(nil)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var ownerColumn: some View {
        Group {
            if let owner, !owner.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                HStack(spacing: TranscriberTheme.spacing4) {
                    TranscriberAvatar(name: owner, size: MeetingPageMetrics.ownerAvatarSize,
                                 fontSize: MeetingPageMetrics.ownerAvatarFontSize)
                    Text(owner)
                        .font(TranscriberTheme.font(size: MeetingPageMetrics.ownerNameSize, weight: .semibold))
                        .foregroundStyle(isDone ? TranscriberTheme.textSecondary : TranscriberTheme.textPrimary)
                        .lineLimit(1)
                }
                .padding(.horizontal, rem(MeetingPageMetrics.ownerChipPaddingX))
                .frame(height: rem(MeetingPageMetrics.ownerChipHeight))
                .background(TranscriberTheme.surfacePrimary, in: Capsule())
            } else {
                Color.clear.frame(height: rem(MeetingPageMetrics.ownerChipHeight))
            }
        }
        .frame(width: rem(MeetingPageMetrics.actionOwnerColumnWidth), alignment: .leading)
    }

    @ViewBuilder
    private var dueColumn: some View {
        let label = TranscriberActionItemRowLogic.dueText(isDone: isDone, due: due)
        Text(label ?? "")
            .font(TranscriberTheme.captionMedium())
            .monospacedDigit()
            .foregroundStyle(TranscriberActionItemRowLogic.dueInk(isDone: isDone))
            .lineLimit(1)
            .frame(width: rem(MeetingPageMetrics.actionDueColumnWidth), alignment: .leading)
            .accessibilityHidden(label == nil)
    }
}
