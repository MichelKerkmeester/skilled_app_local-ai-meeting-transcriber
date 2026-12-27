# Editable table

The inline editable table of the Dictionary and People pages: a sortable header, sort chips, rows with inline fields, a value meter, group headers and disclosure rows. Tier 2, a behaviour model plus data-driven Root parts. Follows Untitled UI's Tables and the WAI-ARIA grid pattern.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `columns` | `[TranscriberTableColumn<Key>]` | - | The table columns in order. | stored property |
| `layout` | `TranscriberTableColumnLayout<Key>` | - | The column layout of the table. | stored property |
| `rows` | `[Row]` | - | The table rows in order. | stored property |
| `leadingInset` | `CGFloat` | `0` | Room before the first column, such as for the check boxes of marked rows. | stored property |
| `activeKey` | `Key?` | - | The column key of the active sort. | stored property |
| `ascending` | `Bool` | `true` | Whether the sort runs in ascending order. | stored property |
| `onSort` | `(Key) -> Void` | `{ _ in }` | Called with the column key the reader sorts by. | stored property |
| `row` | `(Row) -> RowContent` | - | The content for a table row. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Parts: header, sort chip, row, text cell, meter, group header, disclosure triangle and child row. `TranscriberTableHeader` lays out the columns and active sort arrow, `TranscriberTableSortChip` picks the sort key and direction, and cells switch between resting text, hover and an inline field. A cell draws plain text at rest, a 1 point `listBorder` hairline on a hovered row, and the raised field well with the focus ring while focused, with no edge of its own there. The 8 point inner inset is the same in every cell state, so text never moves.

**Variants and sizes.** Two axes. The cell state (`TranscriberInlineCellState`) has `rest`, `hover`, `focus` and `open`. The child row style (`TranscriberTableChildRow.Style`, passed as `style:`) has `item` and `showMore`, the visible Show N more button. Rows are 36 points high with 8 point insets and 8 point column gaps, on the selection plate at corner 8. `TranscriberInlineTableLayout` computes column widths and insets from the table width. Widths are content-aware: each column measures its header and widest cell at the current zoom, number and date columns take their measured width, the rest share the remaining room in proportion to their measured need, and only when total need exceeds the room does width come first from the column furthest over its fair share, so only then does text truncate. The check gutter is reserved in every row and header whether or not checks are drawn, so bulk selection never shifts columns. A child row can take `detailLeading` and the `value` detail style so a folded date starts at its column's edge in that column's type, or `detailWidth` and `detailTrailingInset` for a trailing value. `guideOffset` draws an indent guide down a folded group. A column with `alignsTrailing` right-aligns its header and cells, and `headerInset` moves a name over values that start after a disclosure arrow, or stands it flush with the column edge when negative. The header takes a `spacing` for its columns and a `hairlineInset` that stops its hairline short of both ends, for a table whose rows gap wider and whose row lines stop short. `TranscriberInlineTableLayout.rowWidth` ends rows before an always-visible scroll bar, also while a short list shows none. One row height per table. A column with a `wholeWidth` and a `dropOrder` leaves before it is cut under that width. People keeps its header above the scroll view and Dictionary pins it, so the headings never leave. In Dictionary the Match meter leaves first, then the band word, Added and Tags, and `DictionaryTable.layout` checks that no value is cut. A Match value carries a caret and opens its panel on the shared floating surface. A reason a value was refused stands inside the row's own plate. A group header has no rule, and one after the first takes 12 points above it. The `plain` style (`TranscriberTableGroupHeader.Style.plain`) is a sentence case heading in the primary ink with its count in the tertiary ink and a hairline under it, with no room above a later group, for a table whose rows carry their own hairlines. The meter takes an optional `width` in place of its threshold width, a `tint` for its fill and `minimumFill: false` to draw an empty track at zero. The disclosure triangle has a 24 point hit area with hover and the focus ring.

**States.** Rest, hover, focused, open, editing, selected and disabled. A cell whose panel is open, such as the Dictionary's Match value, wears the pressed fill with a `borderStrong` edge. A focused cell shows the edit field with the shared focus ring inside it, hover shows the cell hairline and a selected row uses the selection plate. An invalid cell shows the destructive edge, inside the ring while it is focused. Text never moves between these states. A read-only value stays plain text with no hover hairline, and a value another app owns carries a lock glyph. The sorted header reads `textSecondary` with its arrow. A caps group header that needs action takes `warningText` with a dot, so the state never rests on a hue alone.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `TranscriberInlineTableMetrics.cellHeight` | `Double(TranscriberChartMetrics.cellHeight)` | The cell height of a chart. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `TranscriberInlineTableMetrics.cellInset` | `TranscriberStep.space8` | The inset inside an editable table cell. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `focusRingWidth` | `2 px` | The width of the shared keyboard focus ring. |
| `TranscriberListMetrics.titleSize` | `TranscriberStep.text13` | The font size of a list row title. |
| `TranscriberInlineTableMetrics.columnGap` | `.fluid(TranscriberFluidLength.columnGap)` | The gap between two columns of a page: 16 up to a page of 533, 24 from 800. |
| `TranscriberInlineTableMetrics.horizontalInset` | `TranscriberStep.space8` | The row's text inset from the page edge: the list's 6 point margin and the row's 10, less the cell's own inset, so a cell's text lines up with the header label above it. |
| `TranscriberInlineTableMetrics.headerHeight` | `28` | The height of the editable table header. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `TranscriberInlineTableMetrics.headerLabelSize` | `TranscriberStep.text11` | The font size of an editable table header label. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `TranscriberTableMarkMetrics.meterMinimumFill` | `rem(3)` | A value above zero still shows as a fill. |
| `TranscriberTableMarkMetrics.meterWidth` | `rem(36)` | The width of a table value meter. |
| `TranscriberTableMarkMetrics.meterHeight` | `rem(4)` | The height of a table value meter. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `captionSemibold` | `fontSize 12 px, fontWeight 600` | The captionSemibold type role at 12 points with semibold weight. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `TranscriberTableMarkMetrics.dotSide` | `rem(6)` | The side of a table group needs-action dot. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `stateOverlayHover` | `0.06` | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |
| `TranscriberInlineTableMetrics.rowHeight` | `TranscriberListMetrics.rowHeight` | The height of an editable table row. |
| `TranscriberInlineTableMetrics.rowRadius` | `TranscriberStep.corner8` | The corner radius of an editable table row plate. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Up and Down move the selected row when no cell holds the keyboard. Arrows stay with the caret in an open cell. Return edits a row where supported and commits an open cell. On People it opens the panel of a person and an unnamed voice's meeting. Marked Dictionary words open Set match instead. Tab and Shift-Tab commit and move through editable cells. Escape reverts changed text first and leaves on the next press. On People, Space plays or stops the selected voice only when the query is empty and no cell is editing. Left and Right fold rows under the same condition where a page folds them. The People table folds nothing. Command-A marks shown words only in Dictionary, when not editing and either no text field has focus or the field is empty. VoiceOver reads the column, value and sort state. Group headers carry the heading trait with their count. A row with a drag or context menu keeps the shared keyboard path.

**Usage.**

- Use it for the Dictionary table and the People table.
- Use `TranscriberListRow` for a one-line keyboard list and `TranscriberTableChildRow` for nested items.

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
- Manifest note: The Root view renders the shared header over a page's rows while each page still composes the cell and group parts.
<!-- component-pages:where-used:end -->

## Gallery

![Editable table gallery](../../../../../assets/screenshots/components/dark/inline-table-parts.png)

Swift: `TranscriberEditableTable` with `TranscriberTableHeader`, `TranscriberTableSortChip`, `TranscriberTableGroupHeader` and `TranscriberTableChildRow` in `design-system/organisms/editable-table.swift`, and `TranscriberInlineEdit` and `TranscriberInlineTableLayout` in `inline-table-layout.swift`.

## Source

- [`editable-table.swift`](editable-table.swift)
- [`inline-table-layout.swift`](../../inline-table-layout.swift)
