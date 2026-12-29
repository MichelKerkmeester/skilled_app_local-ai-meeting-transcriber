# Notes editor metrics

The board sizes and rhythm of the always-editable notes block editor.

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `NotesEditorMetrics` |
| Code | [`notes-editor-metrics.swift`](../../../../native/sources/native-app/design-system/tokens/notes-editor-metrics.swift) |

## When to use it

- For the notes block editor: its toolbar, prose rhythm, task rows and chips, drag handles and menus.
- For its selection bubble, suggestion card, page actions and transcript and meetings cards.
- A part's own inner sizes stay in its local metrics. These are the editor's sizes.

## What it holds

### Document and toolbar

| Name | Use it for |
|---|---|
| `toolbarHeight`, `toolbarWidth`, `narrowToolbarWidth` | The notes toolbar height and its width on a wide or narrow page. |
| `toolbarCorner`, `toolbarPaddingX` | The toolbar corner and horizontal padding. |
| `toolbarButtonHeight`, `toolbarButtonMinimumWidth`, `toolbarButtonPaddingX`, `toolbarButtonCorner` | A notes toolbar button. |
| `toolbarSeparatorGap`, `toolbarSeparatorHeight` | The group separator in the toolbar. |
| `toolbarSelectionGap`, `barLineSlack`, `barClearReach` | How near a selection the floating bar may stand. |
| `toolbarIconSize`, `toolbarFontSize` | The toolbar glyph and label. |
| `contentWidth`, `proseWidth`, `narrowContentWidth` | The whole note column, its longest paragraph line and its narrow width. |
| `documentTopGap`, `documentBottomGap` | The gap above the document and the free room under its last row. |
| `blockMenuWidth`, `turnIntoPanelWidth`, `ownerMenuWidth`, `formattingMenuWidth` | The menu widths of a block row. |
| `dueMenuWidth`, `dueMenuHeight` | The due menu with its month grid. |

### Prose rhythm

| Name | Use it for |
|---|---|
| `bodySize`, `bodyLineHeight`, `bodyLineSpacing` | The body type size and line rhythm. |
| `headingSize` | The heading type size. |
| `inlineCodeSmallestSize` | The smallest inline code size. |
| `drawnTableCorner` | The corner of a drawn notes table. |
| `headingGapBefore`, `headingGapAfter` | The space around a heading. |
| `blockGap`, `listGap`, `sourceGap` | The space between blocks, list items and source lines. |
| `decisionRowHeight`, `decisionIndexWidth`, `decisionIndexSize`, `decisionTextSize`, `decisionTimeGap` | The decision row and its number column. |

### Action items and chips

| Name | Use it for |
|---|---|
| `taskRowHeight`, `taskRowGap`, `taskTextSize`, `taskTextInset` | The task row height, gap, type size and text inset. |
| `taskCheckboxSize`, `taskCheckGlyphSize`, `taskCheckboxTapSize` | The task check box, its tick and its tap target. |
| `tickGlyphInset` | How far the add task plus hangs outside its drawn box. |
| `taskTextMinimumWidth` | With less room left the task chips move to a line below the words. |
| `taskOwnerChipWidth`, `taskDueChipWidth` | The owner and due chip columns. |
| `chipHeight`, `ownerChipCorner`, `ownerChipPaddingX`, `ownerChipPaddingRight` | The owner chip frame. |
| `ownerAvatarSize`, `ownerAvatarFontSize`, `ownerNameSize` | The owner avatar and name. |
| `dueChipCorner`, `dueChipFontSize`, `dueChipGlyphSize` | The due chip. |
| `timestampChipPaddingX`, `timestampChipCorner`, `timestampChipFontSize`, `timestampChipGlyphSize` | The timestamp chip. |
| `completionMeterWidth`, `completionMeterHeight`, `completionCountSize` | The completion meter and count. |
| `groupHeaderHeight`, `groupHeaderAvatarSize`, `groupHeaderAvatarFontSize` | The task group header and its avatar. |
| `groupHeaderChevronSize`, `groupHeaderNameSize`, `groupHeaderCountSize` | The group header chevron, name and count. |
| `groupAddRowHeight`, `groupAddRowFontSize` | The add row inside a group. |

### Handles and drag

| Name | Use it for |
|---|---|
| `handleStripWidth`, `handleOffset`, `handleFullMargin` | The block handle strip, its offset and the margin it needs. |
| `handleGripWidth`, `handleRowOffset`, `handleControlSize`, `handlePaddingY` | The handle grip and its control box. |
| `handleCorner`, `handleIconSize`, `handleGripDotSize` | The handle corner, icon and grip dots. |
| `dragPreviewInset`, `dragPreviewDrop`, `dragPreviewPaddingY` | The lifted drag card around the text column. |
| `dragPreviewCorner`, `dragPreviewTiltDegrees`, `dragSourceOpacity` | The lifted card corner, tilt and source opacity. |
| `dropIndicatorHeight`, `dropDotSize` | The drop line and its dot. |
| `assignPillHeight`, `assignPillCorner`, `assignPillPaddingX`, `assignPillFontSize` | The assign pill. |

### Panels

| Name | Use it for |
|---|---|
| `panelPadding` | The padding of the block menu panel. |
| `slashPanelWidth`, `slashTwoColumnWidth` | The slash inserter panel widths. |

### Selection bubble and suggestion card

| Name | Use it for |
|---|---|
| `selectionBubbleCorner`, `selectionBubblePaddingX`, `selectionBubblePaddingY` | The selection bubble frame. |
| `selectionBubbleRowHeight`, `bubbleColorBarWidth`, `bubbleColorBarHeight` | The selection bubble row and the bar of its color button. |
| `bubbleGlyphButtonWidth`, `bubbleGlyphGap`, `bubbleButtonHeight`, `bubbleButtonPaddingX` | The selection bubble buttons and their gap. |
| `bubbleButtonCorner`, `bubbleGap` | The bubble button corner and gap. |
| `suggestionCardWidth`, `suggestionCardCorner`, `suggestionCardInset` | The suggestion card frame. |
| `suggestionPaddingX`, `suggestionPaddingY`, `suggestionHeaderHeight`, `suggestionGap` | The suggestion card padding, header and gap. |
| `suggestionBodySize`, `suggestionTitleSize` | The suggestion body and title type sizes. |

### Page actions and action bars

| Name | Use it for |
|---|---|
| `pageActionsRowHeight`, `pageActionsPaddingX`, `pageActionsGap` | The page actions row. |
| `pageActionHeight`, `pageActionPaddingX`, `pageActionGap`, `pageActionCorner` | A page action button frame. |
| `pageActionFontSize`, `pageActionGlyphSize` | A page action label and glyph. |
| `actionFooterHeight`, `savedStatusSize`, `savedStatusGlyphSize` | The action footer and saved status. |

### Transcript and meetings cards

| Name | Use it for |
|---|---|
| `transcriptRowHeight` | The height of a transcript row. |
| `transcriptSpeakerColumnWidth` | The transcript speaker column. |
| `transcriptMessageSize` | The transcript message type size. |
| `narrowInset` | The inset of the narrow card layout. |

## Rules

- Values are unzoomed points. Callers pass lengths through `rem(_:)` and read semantic roles from the [theme](../theme/README.md).

## Change it safely

1. Change the size in `notes-editor-metrics.swift`.
2. Run `bash scripts/app.sh look <page>` on the meeting notes page and read the sheet.
3. Run `bash scripts/app.sh check-design`.
