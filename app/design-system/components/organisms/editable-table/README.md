# Editable table

The inline editable table of the Dictionary and People pages: sortable header, inline fields, meter, group headers and disclosure rows.

![Editable table gallery](inline-table-parts.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberEditableTable` |
| Code | [`editable-table.swift`](../../../../native/sources/native-app/design-system/organisms/editable-table.swift) |
| Based on | [Untitled UI tables](https://www.untitledui.com/react/components/tables), with WAI-ARIA grid |
| Made for this app | Cells edit in place, Tab moves and commits, columns fit their words. 36 point rows. |

## When to use it

### Use it for

- The Dictionary table and the People table.

### Use something else

- A one-line keyboard list: [List row](../../molecules/list-row/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Header | `TranscriberTableHeader`, which lays out columns and the active sort arrow | No |
| Sort chip | `TranscriberTableSortChip`, which picks the sort key and direction | Yes |
| Row | One row of cells on the table | No |
| Text cell | `TranscriberInlineTextCell`, switching between resting text, hover and an inline field | No |
| Meter | `TranscriberInlineMeter`, a value bar | Yes |
| Group header | `TranscriberTableGroupHeader`, a group title and count | Yes |
| Disclosure | `TranscriberTableDisclosure`, the triangle of a foldable row | Yes |
| Child row | `TranscriberTableChildRow`, a nested item or a Show more action | Yes |

### Dimensions

- Rows are 36 points high with 8 point insets and 8 point column gaps, on the selection plate at corner 8.
- One row height per table.

### Header

- The header is 32 points high with semibold names. A sortable name turns white under the pointer, on a small box round the word.
- The focus ring stands round the word. A right-aligned column draws its arrow before the word.
- The header takes a `spacing` for its columns.
- `hairlineInset` stops its hairline short of both ends, for a table whose rows gap wider and whose row lines stop short.
- A sortable heading takes the shared focus ring inside its header, so Tab shows where the keyboard stands.

### Column widths

- With `onResize` the edge between two column names can be pulled. Its target is 8 points, and the hairline shows under the pointer and during the pull.
- The pull trades room between the two neighbours. Each keeps its value in `leastWidths`, so no column leaves the page.
- A double click on the edge brings back the standard width.
- `TranscriberColumnWidths` stores the widths in unzoomed points, so they hold at every zoom.
- VoiceOver changes a width with the adjust action.

### Cells

- The 8 point inner inset is the same in every cell state, so text never moves.
- A column with `alignsTrailing` right-aligns its header and its cells.
- `headerInset` moves a name over values that start after a disclosure arrow, or stands it flush with the column edge when negative.

### Child rows

- A child row takes `detailLeading` and the `value` detail style. A folded date then starts at its column's edge in that column's type.
- It takes `detailWidth` and `detailTrailingInset` for a trailing value.
- `guideOffset` draws an indent guide down a folded group.

## Variants

### Cell state

| Value | What the cell draws | Use it for |
|---|---|---|
| `rest` | Plain text with no fill or edge | A cell not under the pointer or keyboard |
| `hover` | A 1 point `listBorder` hairline | The pointer on the row |
| `focus` | The raised field well with the shared focus ring inside and no edge of its own | The cell holding the keyboard |
| `open` | The pressed fill with the `borderStrong` edge | A cell whose panel is open, such as the Dictionary Match value |

### Child row style

| Value | Looks like | Use it for |
|---|---|---|
| `item` | A nested item in secondary ink, with a trailing detail and a hint of what a click does | A nested item under its parent |
| `showMore` | A caret, the label in the primary ink and the remaining count in the value column | The action that folds out more lines |

## States

| State | What changes |
|---|---|
| Editing | The field draws in its focused well |
| Selected | The row uses the selection plate |
| Disabled | Follows the shared field state |
| Invalid | The destructive edge, inside the ring while focused |

- A read-only value stays plain text with no hover hairline.
- A value another app owns carries a lock glyph.
- The sorted header reads `textPrimary` with its arrow.
- A caps group header that needs action takes `warningText` with a dot, so the state never rests on a hue alone.

## Behaviour

### Column widths

- `TranscriberInlineTableLayout` computes column widths and insets from the table width.
- Each column measures its header and widest cell at the current zoom.
- Number and date columns take their measured width.
- The other columns share the remaining room in proportion to their measured need.
- Only when the total need exceeds the room does width come first from the column furthest over its fair share.
- Only then does text truncate.

### Narrow tables

- A column with a `wholeWidth` and a `dropOrder` leaves before it is cut under that width.
- `TranscriberInlineTableLayout.rowWidth` ends rows before an always-visible scroll bar, also while a short list shows none.

### Headers stay put

- Both pages keep their header above the scroll view, so the headings never leave.

### Dictionary fit

- In Dictionary the Match meter leaves first, then the band word, then Added and Tags.
- `DictionaryTable.layout` checks that no value is cut.

### Match value

- A Match value carries a caret and opens its panel on the shared floating surface.

### Refused value

- A reason a value was refused stands inside the row's own plate.
- A sortable head says on hover what a press sorts by.

## Keyboard and VoiceOver

### Keyboard

- Up and Down move the selected row when no cell holds the keyboard. Left and Right fold rows where a page does, though People folds nothing.
- Arrows stay with the caret in an open cell.
- Return edits a row where supported and commits an open cell.
- On People it opens a person's panel or an unnamed voice's meeting. Marked Dictionary words open Set match.
- Tab and Shift-Tab commit and move through editable cells. Escape reverts changed text first and leaves on the next press.
- On People, Space plays or stops the selected voice only when the query is empty and no cell is editing.
- Command-A marks shown words only in Dictionary, when not editing and either no text field has focus or the field is empty.
- A row with a drag or context menu keeps the shared keyboard path.

### VoiceOver

- VoiceOver reads the column, value and sort state.
- Group headers carry the heading trait with their count.
- The disclosure arrow reads its label with `Expanded` or `Collapsed`.
- A child row reads its title with its detail and hint.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `columns` | `[TranscriberTableColumn<Key>]` | - | The table columns in order. |
| `layout` | `TranscriberTableColumnLayout<Key>` | - | The column layout of the table. |
| `rows` | `[Row]` | - | The table rows in order. |
| `leadingInset` | `CGFloat` | `0` | Room before the first column, such as for the check boxes of marked rows. |
| `activeKey` | `Key?` | - | The column key of the active sort. |
| `ascending` | `Bool` | `true` | Whether the sort runs in ascending order. |
| `onSort` | `(Key) -> Void` | `{ _ in }` | Called with the column key the reader sorts by. |
| `row` | `(Row) -> RowContent` | - | The content for a table row. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 43 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `TranscriberInlineTableMetrics.cellHeight` | `28` | The height of an editable cell. |
| `cornerTable` | `12 px` | The corner of a table or list container. |
| `TranscriberInlineTableMetrics.cellInset` | `TranscriberStep.space8` | The inset inside an editable table cell. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `focusRingWidth` | `2 px` | The width of the shared keyboard focus ring. |
| `TranscriberListMetrics.titleSize` | `TranscriberStep.text13` | The font size of a list row title. |
| `TranscriberInlineTableMetrics.columnGap` | `.fluid(TranscriberFluidLength.columnGap)` | The gap between two columns of a page: 16 up to a page of 533, 24 from 800. |
| `TranscriberInlineTableMetrics.horizontalInset` | `TranscriberStep.space8` | The row's text inset from the page edge: the list's 6 point margin and the row's 10, less the cell's own inset, so a cell's text lines up with the header label above it. |
| `TranscriberInlineTableMetrics.headerHeight` | `32` | The height of the editable table header. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `cornerButton` | `8 px` | The corner of a button and a button with an icon. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberInlineTableMetrics.headerLabelSize` | `TranscriberStep.text11` | The font size of an editable table header label. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `compactControlHeight` | `22 px` | The height of a compact control. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `TranscriberTableMarkMetrics.meterMinimumFill` | `rem(3)` | A value above zero still shows as a fill. |
| `TranscriberTableMarkMetrics.meterWidth` | `rem(36)` | The width of a table value meter. |
| `TranscriberTableMarkMetrics.meterHeight` | `rem(4)` | The height of a table value meter. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `captionSemibold` | `fontSize 13 px, fontWeight 600` | The captionSemibold type role at 13 points with semibold weight. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `TranscriberTableMarkMetrics.dotSide` | `rem(6)` | The side of a table group needs-action dot. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `stateOverlayHover` | `0.06` | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |
| `TranscriberInlineTableMetrics.rowHeight` | `TranscriberListMetrics.rowHeight` | The height of an editable table row. |
| `TranscriberInlineTableMetrics.rowRadius` | `TranscriberStep.corner8` | The corner radius of an editable table row plate. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `cornerTag` | `6 px` | The corner of a tag and a filter chip. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
- Manifest note: The Root view renders the shared header over a page's rows while each page still composes the cell and group parts.
<!-- component-pages:where-used:end -->

## Notes for engineers

- The inline edit, focus order, layout, sort memory and measurement models live in `inline-table-layout.swift`.
