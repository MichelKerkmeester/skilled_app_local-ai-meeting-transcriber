# Editable tables

A keyboard table whose fields show and change where they sit.

## In short

- An editable table replaces a list with a separate edit row.
- Header clicks sort, and a second click reverses.
- Cells are plain text at rest, a hairline on the hovered row and a well with a focus ring.
- Every cell is a native field, so typing, dictation, paste, input methods and undo work.
- Tab walks the editable cells, then the next row.

## Shared parts

- Use an editable table when every field of an item should show and change where it sits.
- It replaces a list with a separate edit row, as Finder's list view and the Mac's Text Replacements table do.
- The Dictionary was the first and People the second.
- The shared parts live in [editable-table.swift](../../../native/sources/native-app/design-system/organisms/editable-table.swift) and the rules in [inline-table-layout.swift](../../../native/sources/native-app/inline-table-layout.swift).
- The visual reference is the Editable Table entry in [design-system.html](../../design-system.html).

## Header

- The header is 32 points tall on `backgroundBase` with a `listHairline` rule under it.
- Labels are 11 point semibold `textTertiary`.
- The sorted column and the label under the pointer read `textPrimary`.
- The sorted column has a small arrow, which stands before the word in a column aligned to the right.

### Sorting

- The hover plate and the focus ring stand round the word, not the whole column.
- A click sorts, and a second click reverses.
- Text columns start A to Z. Numbers and dates start from the top.
- The entire header cell is the sort target.
- VoiceOver hears the column context on individual values and announces the active column and order after a sort.
- Reference: [Untitled UI Table](https://github.com/untitleduico/react/tree/main/components/application/table) and [React Aria Table](https://react-aria.adobe.com/Table).

## Rows

- The shared row metric is 36 points (`TranscriberInlineTableMetrics.rowHeight`).
- The People and Dictionary tables draw their rows at `TranscriberRowHeight.twoLine`, 44 points.
- A row sits at the 8 point `horizontalInset` with 8 point `columnGap`, on `TranscriberSelectionPlate` at `corner8`, 8 points.
- The first cell keeps the 8 point `cellInset`, so its text lines up with the header label above it.
- An unselected row draws a `listHairline` under it in People and Dictionary.
- A column keeps `minWidth`, 64 points by default, as a floor for readability.
- A column with `dropOrder` gives way first in a narrow window, at the same unzoomed width at every zoom.
- Number and date columns keep their measured width. The other room is shared among text columns in proportion to their measured need.

## Cell states

- A cell is plain text at rest.
- On a hovered row each editable cell draws a 1 point `listBorder` hairline.
- The cell holding the keyboard draws a `backgroundRaised` well at `cornerMedium` with the shared 2 point `accentText` inside focus ring.
- A cell whose panel is open draws the pressed fill with a `borderStrong` edge.
- The 8 point `cellInset` is the same in every state, so text never moves.
- Every cell is a native field, so dictation, paste, input methods and undo work in it.

## Keys

- Tab and Shift-Tab walk the editable cells, then the next row.
- Return or leaving a cell saves it. Escape reverts typed text and a second Escape leaves the cell.
- With no cell focused, the arrows move rows and Return focuses the selected row's first cell.
- A table may take Space and the side arrows while its search is empty. People uses them to play a voice and to fold a row.
- `transcriberKeyMonitor(fieldTakesSpace:takesSideArrows:)` hands those keys over only then, so a query keeps its caret keys.
- While an input method has marked text, its keys stay with the editor.

## Sort chip

- The sort chip shows the active column name and an up or down arrow.
- Its tooltip and VoiceOver label state the full sort, such as "Sort: Heard as, A to Z".
- Its menu sections list the sortable columns and the two directions, in accord with the header.
- The sort menu and Command-K read the same sections through `isChosen`.

### Panel button

- Use `TranscriberPanelButton` for the sort and filter chips.
- It opens the anchored `TranscriberActionPanel` by click or keyboard.
- A chip label takes `transcriberPanelChip()`, which matches the inset of the borderless Menu chips beside it.
- A bar action passes `kind: .quiet` and its plain bar label, so it reads and hovers like its neighbours.
- On narrow pages the filter can use its symbol and the sort chip keeps its column and arrow.

## Columns and width

- Each column is measured from its header label and the widest visible cell at the current zoom.
- A column with no measurement falls back to its minimum.
- Truncation happens only when the total need exceeds the room.
- Then width is taken first from the column with the most excess over its fair share.
- Below the Match column minimum, the Dictionary omits the meter to protect the exact percent and band.
- Reference: [MDN's CSS table layout](https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_table/Table_layout) and Apple's [NSTableView](https://developer.apple.com/documentation/appkit/nstableview).

## Group header

- `TranscriberTableGroupHeader` draws a 28 point line. It holds the title in 11 point semibold capitals, the count and an optional note, on a `listHairline` rule.
- A group that waits on the reader stays above the sort and takes `warningText` with a 6 point dot. The state never rests on hue alone.
- People names such a group "Needs a name".
- Any other group reads `textTertiary`.
- Reference: React Aria `TreeSection`, `TreeHeader` and `ListBoxSection`, a titled section inside one collection.
- VoiceOver reads the titled section as a header.

## Disclosure and child rows

- `TranscriberTableDisclosure` draws a 14 point Phosphor `caretRight` in `textTertiary` in a 16 point slot, turned down while open.
- `TranscriberTableChildRow` draws a 36 point row indented past the parent's triangle and leading mark.
- Its title is `textSecondary` and its trailing value is in the metadata ink, on the hover plate.
- `detailLeading` starts the value at a column's leading edge.
- `detailStyle` `value` gives it the column's own value ink, so a folded date reads as part of that column.
- `guideOffset` draws a 1 point `listBorder` indent guide down the folded group.
- The `showMore` style turns the row into a visible button. It has a 14 point `caretDown`, a 13 point medium `textPrimary` label and a `surfacePrimary` pill at `cornerSmall`.
- Reference: React Aria Table expandable rows, React Aria `Disclosure` with Radix `Collapsible`, and Untitled UI Table for the row and cell.

## Read-only and voice cells

- A value that shows and never edits stays plain `textSecondary` text with the cell inset and draws no hover hairline.
- A value another app owns, such as a Contacts name, adds a 14 point `lockSimple` glyph in `textTertiary`.
- It explains where to change the value instead of editing in place.
- A source label reads as plain text: Contacts, Calendar, Local or Manual.
- A voice cell keeps the play or stop button and the sample count together.
- The voice label reads "No voice yet" at zero samples and "N samples" otherwise.

## Sort memory

- `TranscriberTableSortMemory(page:)` keeps a page's column and direction in user defaults, as the zoom level is kept.
- A stored column that the page no longer has falls back to the page's default.
- Reference: the controlled `sortDescriptor` of React Aria Table and the `sortDirection` state of Untitled UI's `Table.Head`.
- Storing the sort per page is the app's own addition.

## Notes for engineers

- A new table builds on `TranscriberTableColumn` and `TranscriberInlineTableLayout.layout(_:tableWidth:scale:)`.
- It also uses `TranscriberTableHeader`, `TranscriberInlineTextCell`, `transcriberInlineCell(_:)` and `TranscriberTableGroupHeader`.
- `TranscriberTableDisclosure`, `TranscriberTableChildRow` and `TranscriberTableSortMemory` complete the shared set.
- Each page keeps its own save rules in its view.
- The shared child row part has no page use today.

## Related

- [Controls](../controls.md)
- [Editable table page](../../components/organisms/editable-table/README.md)
- [Sort chip page](../../components/organisms/sort-chip/README.md)
- [Selection plate page](../../components/molecules/selection-plate/README.md)
