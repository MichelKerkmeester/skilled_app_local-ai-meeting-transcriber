// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Decision Row
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// A numbered decision in the notes reading surface: a tertiary index, the decision text and an
// optional source-time link that seeks the turn where it was made. A hairline closes the row.
import SwiftUI

// MARK: - 1. DECISION ROW

struct TranscriberDecisionRow: View {
    let index: String
    let text: String
    var time: String? = nil
    var highlightTerms: [String] = []
    var onSeek: (() -> Void)? = nil
    /// False for a plain list, whose rows stand without a hairline between them.
    var showsRule = true
    /// True for a small preview, whose other words stand at the callout step.
    var isCompact = false

    init(index: String, text: String, time: String? = nil, highlightTerms: [String] = [],
         onSeek: (() -> Void)? = nil, showsRule: Bool = true, isCompact: Bool = false) {
        self.index = index
        self.text = text
        self.time = time
        self.highlightTerms = highlightTerms
        self.onSeek = onSeek
        self.showsRule = showsRule
        self.isCompact = isCompact
    }

    /// A plain list and a row in a small preview read at the callout step, as the words beside them do.
    private var readsSmall: Bool { !showsRule || isCompact }

    var body: some View {
        HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
            // The number and its gap fill one task column, so these words start where task words do.
            // The mark stands on the first line of the words, as a task's box does.
            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing6) {
                Text(index)
                    .font(TranscriberTheme.font(size: readsSmall ? TranscriberStep.text13 : MeetingPageMetrics.decisionIndexSize,
                                                weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .frame(width: showsRule ? rem(MeetingPageMetrics.decisionIndexWidth) : nil, alignment: .leading)
                Text(TranscriberSearchHighlightLogic.highlighted(AttributedString(text), terms: highlightTerms))
                    .font(readsSmall ? TranscriberTheme.callout()
                            : TranscriberTheme.font(size: MeetingPageMetrics.decisionTextSize))
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if let time {
                if let onSeek {
                    TranscriberTimeLink(time: time, verb: .seek, action: onSeek)
                } else {
                    TranscriberTimeLink(time: time, verb: .seek)
                }
            }
        }
        .padding(.vertical, showsRule ? TranscriberTheme.spacing6 : 0)
        .frame(minHeight: showsRule ? rem(MeetingPageMetrics.decisionRowMinHeight) : nil)
        .overlay(alignment: .bottom) {
            if showsRule {
                Rectangle()
                    .fill(TranscriberTheme.listHairline)
                    .frame(height: TranscriberTheme.hairline)
                    .allowsHitTesting(false)
            }
        }
    }
}
