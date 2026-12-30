// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Size Ladder
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
//
// Section Index:
// 1. ROW HEIGHTS       2. AVATAR SIZES
// ───────────────────────────────────────────────────────────────

// The closed ladder of the sizes that have a role, so one kind of element has one size on every
// page. Values are in unzoomed points. A caller scales them once, through `rem(_:)` or its
// `TranscriberMetrics`. Control heights are `TranscriberControlSize`, glyph sizes the `glyph`
// roles of the theme, type the text roles, and gaps and corners the `spacing` and `corner` roles.
import SwiftUI

// ═══════════════════════════════════════════════════════════════
// MARK: - 1. ROW HEIGHTS - Row height for the rows a list draws
// ═══════════════════════════════════════════════════════════════
/// The height of one row of a list, by what the row holds. The rows of settings, notes, the
/// Places column and onboarding keep heights of their own, which their surfaces name.
enum TranscriberRowHeight: CaseIterable {
    /// A row of the sidebar.
    case sidebar
    /// A one line row of a menu or a picker.
    case menu
    /// A one line row of a list or a table.
    case list
    /// A row with a second line or a stack of faces.
    case twoLine

    var height: CGFloat {
        switch self {
        case .sidebar: return TranscriberControlSize.regular.height
        case .menu: return TranscriberControlSize.regular.height + TranscriberStep.space4
        case .list: return TranscriberControlSize.large.height
        case .twoLine: return TranscriberControlSize.large.height + TranscriberStep.space8
        }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 2. AVATAR SIZES - Avatar sizes for chips, rows, faces and cards
// ═══════════════════════════════════════════════════════════════
/// The side of a person's face, by where it stands.
enum TranscriberAvatarSize: CaseIterable {
    /// Inside a chip.
    case chip
    /// Beside a name in a row.
    case row
    /// In a stack with its ring, a page header, a rail or a transcript.
    case face
    /// On the card of one person.
    case card

    var side: CGFloat {
        switch self {
        case .chip: return 18
        case .row: return 22
        case .face: return 24
        case .card: return 36
        }
    }

    var initialsSize: CGFloat {
        switch self {
        case .chip: return 8
        case .row, .face: return 11
        case .card: return 12
        }
    }
}

/// Sizes several parts share because they mean the same thing. A size one part alone has stays
/// under a name in that part.
enum TranscriberSharedSize {
    /// A sheet that asks one question or shows one code.
    static var smallSheetWidth: CGFloat { rem(430) }
    /// The side inset of the facts pane beside a list.
    static var paneInset: CGFloat { rem(18) }
    /// The room over and under one fact of such a pane.
    static var factRowInset: CGFloat { rem(1.75) }
    /// The label column of such a pane.
    static var factLabelWidth: CGFloat { rem(80) }
    /// The room over an empty state that stands at the head of a settings page.
    static var emptyStateTopInset: CGFloat { rem(48) }
    /// The dot that shows the state of a connection, an app or a row.
    static var statusDotSide: CGFloat { rem(6) }
    /// The corner of a selection plate behind a short row.
    static var plateCorner: CGFloat { rem(7) }
}
