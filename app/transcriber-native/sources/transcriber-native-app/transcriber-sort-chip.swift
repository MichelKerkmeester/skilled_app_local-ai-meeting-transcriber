// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Sort Chip
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: MIT
// The toolbar sort chip: the current sort key and its direction beside the view switch, opening
// the Menu panel anchored under itself through the shared presenter. It names the active key as
// Finder's View Options and a Notion sort do, so the sort reads without opening anything.
// MARK: - 1. IMPORTS
import SwiftUI

// MARK: - 2. SORT CHIP
struct TranscriberSortChip: View {
    /// The registry id the anchored Menu panel opens by. Unique in the window.
    let itemID: String
    /// The current key's name, such as "Last meeting".
    let title: String
    /// Which direction the key is sorted in: up for ascending, down for descending.
    let ascending: Bool
    /// The Menu panel's sections: the sortable keys and the two directions.
    let sections: [TranscriberActionSection]
    /// The anchored panel's width in unzoomed points.
    var width: CGFloat? = 280
    /// True in a narrow toolbar: the chip keeps its icon, direction arrow and chevron and drops
    /// the key words, while VoiceOver still reads the full name.
    var compact = false

    var body: some View {
        TranscriberMenuTrigger(
            itemID: itemID,
            title: "Sort: \(title), \(ascending ? "ascending" : "descending")",
            sections: sections,
            keepsSectionTitles: true,
            width: width,
            help: "Sort by \(title.lowercased())",
            label: { label }
        )
    }

    private var label: some View {
        HStack(spacing: rem(5)) {
            Image(systemName: "arrow.up.arrow.down")
                .font(.system(size: rem(11), weight: .medium))
                .foregroundStyle(TranscriberTheme.textSecondary)
                .accessibilityHidden(true)
            if !compact {
                Text(title)
                    .font(TranscriberTheme.font(size: 12, weight: .medium))
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .lineLimit(1)
            }
            Image(systemName: ascending ? "arrow.up" : "arrow.down")
                .font(.system(size: rem(8), weight: .bold))
                .foregroundStyle(TranscriberTheme.textTertiary)
                .accessibilityHidden(true)
            Image(systemName: "chevron.down")
                .font(.system(size: rem(9), weight: .semibold))
                .foregroundStyle(TranscriberTheme.textTertiary)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, rem(10))
        .frame(height: rem(24))
        .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)
                .allowsHitTesting(false)
        }
        .fixedSize()
    }
}
