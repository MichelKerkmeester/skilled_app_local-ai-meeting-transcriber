// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Section Header
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// A section header in the quiet list form or the prominent form Models and Shortcuts use.
/// A list that counts its sections passes `count`. A list whose sections fold passes
/// `isCollapsed` and `onToggle`, and the header becomes the disclosure button. A long title
/// keeps one line and gives up its middle, so a nested path still ends on its leaf folder, and
/// the full title shows on hover. Every header keeps the chevron's slot, which hangs into the
/// leading margin, so the titles of plain and folding headers start on one line.
struct TranscriberListSectionHeader: View {
    enum Style: Equatable {
        case quiet, prominent
    }

    /// The space above a quiet section heading's label. A pane beside a list reads it to start
    /// on the same line as the list's first heading.
    static var topInset: CGFloat { TranscriberTheme.spacing10 }
    /// The prominent form gives the title more room above than below.
    static var prominentTopInset: CGFloat { TranscriberTheme.spacing16 }
    static var prominentBottomInset: CGFloat { TranscriberTheme.spacing8 }
    /// The slot of a folding heading's chevron, in unzoomed points.
    private static let chevronSlotWidth: CGFloat = 8

    let title: String
    var style: Style = .quiet
    /// The prominent form draws its hairline above every section but the first.
    var showsDivider: Bool = false
    var count: Int? = nil
    /// How far the title and the facts stand in from the edges of the row. A list keeps the text
    /// line of its rows; a page whose cards fill the width sets it to zero, so the heading shares
    /// the edges of those cards.
    var horizontalInset: CGFloat = TranscriberTheme.spacing10
    /// What VoiceOver reads for the count, such as "3 meetings"; the bare number otherwise.
    var countLabel: String? = nil
    /// What the group adds up to, such as "3 h 20 min", at the trailing end. A long title gives
    /// up its middle before the facts lose a letter.
    var facts: String? = nil
    var isCollapsed: Bool? = nil
    var onToggle: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if style == .prominent && showsDivider {
                Rectangle()
                    .fill(TranscriberTheme.listHairline)
                    .frame(height: TranscriberTheme.hairline)
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)
            }
            if let isCollapsed, let onToggle {
                Button(action: onToggle) {
                    content(chevron: isCollapsed ? "chevron.right" : "chevron.down")
                }
                .buttonStyle(.transcriberPlain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(accessibilityTitle)
                .accessibilityValue(isCollapsed ? "Collapsed" : "Expanded")
                .accessibilityHint(isCollapsed ? "Shows the section" : "Hides the section")
                .accessibilityAddTraits(.isHeader)
            } else {
                content(chevron: nil)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(accessibilityTitle)
                    .accessibilityAddTraits(.isHeader)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var accessibilityTitle: String {
        [title, count.map { countLabel ?? "\($0)" }, facts].compactMap { $0 }.joined(separator: ", ")
    }

    private func content(chevron: String?) -> some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            if let chevron {
                TranscriberStoredIcon(symbol: chevron, size: TranscriberTheme.glyphSmall)
                    .frame(width: rem(Self.chevronSlotWidth))
            } else {
                Color.clear
                    .frame(width: rem(Self.chevronSlotWidth), height: 0)
            }
            Text(title)
                .transcriberCut(title, truncation: .middle)
                .transcriberHelp(title)
            if let count {
                Text("\(count)")
                    .monospacedDigit()
                    .transcriberCut("\(count)")
                    .fixedSize()
            }
            if let facts, !facts.isEmpty {
                Spacer(minLength: TranscriberTheme.spacing6)
                Text(facts)
                    .monospacedDigit()
                    .transcriberCut(facts)
                    .fixedSize()
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textLabel)
            }
        }
        .font(style == .prominent ? TranscriberTheme.headline() : TranscriberTheme.sectionHeading())
        .textCase(style == .prominent ? nil : .uppercase)
        .foregroundStyle(style == .prominent ? TranscriberTheme.textPrimary : TranscriberTheme.textLabel)
        // Less the slot and its gap, so the title itself stands `horizontalInset` in, on the text line
        // of the rows under it.
        .padding(.leading, horizontalInset - rem(Self.chevronSlotWidth) - TranscriberTheme.spacing6)
        .padding(.trailing, horizontalInset)
        .padding(.top, style == .prominent ? Self.prominentTopInset : Self.topInset)
        .padding(.bottom, style == .prominent ? Self.prominentBottomInset : TranscriberTheme.spacing3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
}
