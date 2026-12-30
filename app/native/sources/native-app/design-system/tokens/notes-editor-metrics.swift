// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Notes Editor Metrics
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
//
// Section Index:
// 1. DOCUMENT          2. PROSE RHYTHM      3. ACTION ITEMS
// 4. HANDLES           5. PANELS            6. SELECTION
// 7. PAGE ACTIONS      8. TRANSCRIPT CARDS
// ───────────────────────────────────────────────────────────────

// Every board size and rhythm of the always-editable notes block editor, in unzoomed points.
// Callers pass lengths through `rem()` and read the semantic roles from `TranscriberTheme`.
import SwiftUI

struct NotesEditorMetrics {
    // ═══════════════════════════════════════════════════════════
    // MARK: - 1. DOCUMENT - Toolbar sizes
    // ═══════════════════════════════════════════════════════════

    static let toolbarHeight: CGFloat = 32
    static let toolbarWidth: CGFloat = 760
    static let narrowToolbarWidth: CGFloat = 624
    static let toolbarCorner: CGFloat = TranscriberStep.corner8
    static let toolbarButtonHeight: CGFloat = 24
    /// The least width of a button that shows a glyph alone.
    static let toolbarButtonMinimumWidth: CGFloat = 24
    static let toolbarButtonPaddingX: CGFloat = TranscriberStep.space4
    static let toolbarButtonCorner: CGFloat = TranscriberStep.corner6
    static let toolbarPaddingX: CGFloat = TranscriberStep.space6
    static let toolbarSeparatorGap: CGFloat = TranscriberStep.space6
    static let toolbarSeparatorHeight: CGFloat = 14
    /// The space between a selection and the floating bar above or below it.
    static let toolbarSelectionGap: CGFloat = TranscriberStep.space6
    /// More than the room a row keeps under its words, and less than one more line of them.
    static let barLineSlack: CGFloat = 16
    /// How far under a selection a block may end and still be the line right under it.
    static let barClearReach: CGFloat = 60
    static let toolbarIconSize: CGFloat = TranscriberStep.text13
    static let toolbarFontSize: CGFloat = TranscriberStep.text13
    /// The whole column of the note. Rows, rules and chips take it, from the left edge of the title to
    /// the right edge of the player.
    static let contentWidth: CGFloat = 760
    /// The longest line of a paragraph inside that column.
    static let proseWidth: CGFloat = 720
    static let narrowContentWidth: CGFloat = 624
    static let documentTopGap: CGFloat = TranscriberStep.space16
    /// The free room under the last row once the page is scrolled to its end.
    static let documentBottomGap: CGFloat = TranscriberStep.space24
    static let blockMenuWidth: CGFloat = 268
    static let turnIntoPanelWidth: CGFloat = 224
    static let ownerMenuWidth: CGFloat = 220
    static let formattingMenuWidth: CGFloat = 220
    /// The width of the shared month grid, which the due menu holds.
    static let dueMenuWidth: CGFloat = TranscriberMonthGridMetrics.plateWidthPoints(showsWeekNumbers: false)
    /// The due menu with its three short choices, a month of six weeks and Remove date.
    static let dueMenuHeight: CGFloat = 535

    // ═══════════════════════════════════════════════════════════
    // MARK: - 2. PROSE RHYTHM - Prose rhythm in the notes
    // ═══════════════════════════════════════════════════════════

    static let bodySize: CGFloat = TranscriberStep.text16
    static let bodyLineHeight: CGFloat = 25
    /// How much smaller inline code reads than the text it stands in.
    static let codeSizeStep: CGFloat = 1
    static let bodyLineSpacing: CGFloat = TranscriberStep.space6
    static let headingSize: CGFloat = TranscriberStep.text16
    /// Headings of the third level and deeper, never larger than the heading above them.
    static let minorHeadingSize: CGFloat = TranscriberStep.text16
    /// Inline code is a step under the words around it and never smaller than this.
    static let inlineCodeSmallestSize: CGFloat = TranscriberStep.text11
    static let drawnTableCorner: CGFloat = TranscriberStep.corner8
    /// The gap above a heading, with the room the block above it leaves counted in.
    static let headingGapBefore: CGFloat = TranscriberStep.space20
    static let headingGapAfter: CGFloat = TranscriberStep.space10
    /// The room between two blocks of running text. With the line spacing over a first line and the
    /// line itself it makes the step from one paragraph to the next as wide as a list row.
    static let blockGap: CGFloat = TranscriberStep.space4
    static let listGap: CGFloat = TranscriberStep.space4
    static let sourceGap: CGFloat = TranscriberStep.space8
    static let decisionRowHeight: CGFloat = 40
    static let decisionIndexWidth: CGFloat = 22
    /// A numbered line reads in the size of every other line of the note.
    static let decisionIndexSize: CGFloat = TranscriberStep.text16
    static let decisionTextSize: CGFloat = TranscriberStep.text16
    /// With the number column it puts the words of a decision on the text line of the tasks.
    static let decisionTimeGap: CGFloat = TranscriberStep.space6

    // ═══════════════════════════════════════════════════════════
    // MARK: - 3. ACTION ITEMS - Action items and chips
    // ═══════════════════════════════════════════════════════════

    static let taskRowHeight: CGFloat = 40
    static let taskRowGap: CGFloat = TranscriberStep.space8
    static let taskTextSize: CGFloat = TranscriberStep.text13
    static let taskCheckboxSize: CGFloat = TranscriberStep.text16
    static let taskCheckGlyphSize: CGFloat = TranscriberStep.text13
    static let taskCheckboxTapSize: CGFloat = 28
    static let taskTextInset: CGFloat = 28
    /// The empty edge inside the drawing of the plus that adds a task. It hangs this far out, so
    /// what is drawn stands on the edge of the headings.
    static let tickGlyphInset: CGFloat = TranscriberStep.space2
    /// With less room than this left for the words, the chips of a task go on a line below them.
    static let taskTextMinimumWidth: CGFloat = 200
    static let taskOwnerChipWidth: CGFloat = 136
    static let taskDueChipWidth: CGFloat = TranscriberStep.roomFor(90, gaps: 2)
    static let chipHeight: CGFloat = 22
    static let ownerChipCorner: CGFloat = TranscriberStep.corner12
    static let ownerChipPaddingX: CGFloat = TranscriberStep.space6
    static let ownerChipPaddingRight: CGFloat = TranscriberStep.space2
    static let ownerAvatarSize: CGFloat = TranscriberStep.text20
    static let ownerAvatarFontSize: CGFloat = 8
    /// The words of the owner and due chips, one size with the task they belong to.
    static let ownerNameSize: CGFloat = TranscriberStep.text13
    static let dueChipCorner: CGFloat = TranscriberStep.corner6
    static let dueChipFontSize: CGFloat = TranscriberStep.text11
    static let dueChipGlyphSize: CGFloat = 10
    static let timestampChipPaddingX: CGFloat = TranscriberStep.space6
    static let timestampChipCorner: CGFloat = TranscriberStep.corner6
    static let timestampChipFontSize: CGFloat = TranscriberStep.text13
    static let timestampChipGlyphSize: CGFloat = 10
    static let completionMeterWidth: CGFloat = 52
    static let completionMeterHeight: CGFloat = 4
    static let completionCountSize: CGFloat = TranscriberStep.text13
    static let groupHeaderHeight: CGFloat = 32
    static let groupHeaderAvatarSize: CGFloat = 22
    static let groupHeaderAvatarFontSize: CGFloat = 8
    static let groupHeaderNameSize: CGFloat = TranscriberStep.text13
    static let groupHeaderCountSize: CGFloat = TranscriberStep.text13
    static let groupAddRowHeight: CGFloat = 30
    static let groupAddRowFontSize: CGFloat = TranscriberStep.text13

    // ═══════════════════════════════════════════════════════════
    // MARK: - 4. HANDLES - Handles and drag
    // ═══════════════════════════════════════════════════════════

    static let handleStripWidth: CGFloat = 46
    static let handleOffset: CGFloat = 49
    /// The margin the whole handle needs. The strip is a little wider, but its outer points are the
    /// empty side of the insert button.
    static let handleFullMargin: CGFloat = 44
    static let handleGripWidth: CGFloat = 24
    static let handleRowOffset: CGFloat = 6
    static let handleControlSize: CGFloat = 28
    static let handlePaddingY: CGFloat = TranscriberStep.space3
    static let handleCorner: CGFloat = TranscriberStep.corner6
    static let handleIconSize: CGFloat = 14
    static let handleGripDotSize: CGFloat = 3
    /// The room the lifted card keeps to both sides of the text column.
    static let dragPreviewInset: CGFloat = TranscriberStep.space24
    /// How far under the drop line the lifted card starts. The tilt lifts one end of the widest
    /// card by a little over 6, and that end still has to clear the line.
    static let dragPreviewDrop: CGFloat = 10
    static let dragPreviewPaddingY: CGFloat = TranscriberStep.space10
    static let dragPreviewCorner: CGFloat = TranscriberStep.corner12
    static let dragPreviewTiltDegrees: Double = 1
    static let dragSourceOpacity: Double = 0.46
    static let dropIndicatorHeight: CGFloat = 2
    static let dropDotSize: CGFloat = 8
    static let assignPillHeight: CGFloat = 26
    static let assignPillCorner: CGFloat = TranscriberStep.corner6
    static let assignPillPaddingX: CGFloat = TranscriberStep.space8
    static let assignPillFontSize: CGFloat = TranscriberStep.text13

    // ═══════════════════════════════════════════════════════════
    // MARK: - 5. PANELS - Panels beside the notes
    // ═══════════════════════════════════════════════════════════

    static let panelPadding: CGFloat = TranscriberStep.space6
    static let slashPanelWidth: CGFloat = 486
    /// The narrowest panel whose two columns still hold their longest labels whole.
    static let slashTwoColumnWidth: CGFloat = 480

    // ═══════════════════════════════════════════════════════════
    // MARK: - 6. SELECTION - Selection bubble and suggestion card
    // ═══════════════════════════════════════════════════════════

    static let selectionBubbleCorner: CGFloat = TranscriberStep.corner12
    static let selectionBubblePaddingX: CGFloat = TranscriberStep.space6
    static let selectionBubblePaddingY: CGFloat = TranscriberStep.space4
    static let selectionBubbleRowHeight: CGFloat = 32
    /// The small bar under the letter of the color button, in the color of the selection.
    static let bubbleColorBarWidth: CGFloat = 12
    static let bubbleColorBarHeight: CGFloat = 3
    static let bubbleGlyphButtonWidth: CGFloat = 28
    static let bubbleGlyphGap: CGFloat = TranscriberStep.space2
    static let bubbleButtonHeight: CGFloat = 28
    static let bubbleButtonPaddingX: CGFloat = TranscriberStep.space8
    static let bubbleButtonCorner: CGFloat = TranscriberStep.corner6
    static let bubbleGap: CGFloat = TranscriberStep.space4
    static let suggestionCardWidth: CGFloat = 696
    static let suggestionCardCorner: CGFloat = TranscriberStep.corner12
    static let suggestionCardInset: CGFloat = TranscriberStep.space24
    static let suggestionPaddingX: CGFloat = TranscriberStep.space12
    static let suggestionPaddingY: CGFloat = TranscriberStep.space10
    static let suggestionHeaderHeight: CGFloat = 24
    static let suggestionGap: CGFloat = TranscriberStep.space8
    static let suggestionBodySize: CGFloat = TranscriberStep.text16
    static let suggestionTitleSize: CGFloat = TranscriberStep.text13

    // ═══════════════════════════════════════════════════════════
    // MARK: - 7. PAGE ACTIONS - Page actions and action bars
    // ═══════════════════════════════════════════════════════════

    static let pageActionsRowHeight: CGFloat = 48
    static let pageActionsPaddingX: CGFloat = TranscriberStep.space4
    static let pageActionsGap: CGFloat = TranscriberStep.space2
    static let pageActionHeight: CGFloat = 28
    static let pageActionPaddingX: CGFloat = TranscriberStep.space6
    static let pageActionGap: CGFloat = TranscriberStep.space4
    static let pageActionCorner: CGFloat = TranscriberStep.corner6
    static let pageActionFontSize: CGFloat = TranscriberStep.text13
    static let pageActionGlyphSize: CGFloat = TranscriberStep.text13
    static let actionFooterHeight: CGFloat = 38
    static let savedStatusSize: CGFloat = TranscriberStep.text11
    static let savedStatusGlyphSize: CGFloat = 10

    // ═══════════════════════════════════════════════════════════
    // MARK: - 8. TRANSCRIPT CARDS - Transcript and meetings cards
    // ═══════════════════════════════════════════════════════════

    static let transcriptRowHeight: CGFloat = 42
    static let transcriptSpeakerColumnWidth: CGFloat = 92
    static let transcriptMessageSize: CGFloat = TranscriberStep.text13
    static let narrowInset: CGFloat = TranscriberStep.space24
}
