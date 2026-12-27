# Action item row

One action item in the meeting notes reading surface, with a checkbox, fixed owner and due columns and completed styling. Tier 1, a single molecule. Follows Untitled UI's checkbox and tag patterns.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `text` | `String` | - | The words the part shows or edits. | init |
| `isDone` | `Bool` | `false` | Whether the action item is done. | init |
| `owner` | `String?` | `nil` | The owner name shown on the item, when one stands. | init |
| `due` | `String?` | `nil` | The due words shown on the action item. | init |
| `highlightTerms` | `[String]` | `[]` | The words to highlight in the text. | init |
| `onToggle` | `(() -> Void)?` | `nil` | Called when the reader toggles the part. | init |
| `showsEditableChips` | `Bool` | `false` | The editable block variant draws the 120 point owner chip, 90 point due chip and a timestamp chip that opens its choice through the action panel. | init |
| `timestampLabel` | `String?` | `nil` | The timestamp words shown on the item, when one stands. | init |
| `onOwner` | `(() -> Void)?` | `nil` | Called when the owner is tapped. | init |
| `onDue` | `(() -> Void)?` | `nil` | Called when the due date is tapped. | init |
| `onTimestamp` | `(() -> Void)?` | `nil` | Called when a timestamp is tapped. | init |
| `layout` | `TranscriberActionItemLayout` | `.columns` | The read-only row's layout. The editable block keeps its chips in one line. | init |
| `keepsEmptyColumns` | `Bool` | `true` | False for a list whose tasks carry no owner or date at all, so no empty column stands beside the words. A mixed list keeps its columns so its rows stay aligned. | init |
<!-- component-pages:properties:end -->

**Anatomy.** A checkbox button on the row's left edge, drawn by the notes editor's tick (`NotesTickFace`), the task text starting 28 points in, a fixed 120 point owner column holding an 18 point avatar chip and an 11 point medium name, and a fixed 90 point due column. A list hairline closes the row. `TranscriberActionItemRowLogic` resolves the due label and ink, so a completed reading row drops its due label and only its tick is green. The editable block keeps its due label in the `textTertiary` grey ink.

**Variants and sizes.** Three layouts. `.columns` and `.stacked` keep a 40 point minimum height. `.faces` serves a reading area beside a list at the sidebar row height of 28 points and at the callout step, with `spacing4` gaps and a tick column of the box alone, so the words keep room for the date and the face: the words, then the date as plain tertiary metadata text and the owner as an 18 point face alone, with the owner's name as help and in the VoiceOver label. A finished row in `.faces` shows no date. `.columns` is the default. `.stacked` serves a narrow column: the text takes the full width beside the checkbox, which stands between the lines when the text takes exactly two and on the first line otherwise, and owner and date sit on a second line at 4 points, drawn only when they have a value. A finished stacked row shows no `Done` word and keeps it in the accessibility label. The editable block ignores the layout. `isDone` picks the checked success glyph, secondary struck text and the `Done` label. `owner` and `due` are optional, so an item without metadata keeps its text aligned in the same columns. When no task in the list carries an owner or a date, the reading row passes `keepsEmptyColumns: false` and the text takes the full row width instead. `highlightTerms` draws shared search highlight runs in the task text.

**Task chips.** The editable block draws `TranscriberTaskChips`: owner, due date and time in fixed columns. A task without a time keeps the column, and an empty owner or date has no plate. `ownerHugsName` drops the owner chip's least width, for a row that keeps no date column, as the sample result draws an owner without a date. `TranscriberActionItemRowLogic.chipsGoBelow(wordsRoom:)` answers true under 200 points of words.

**States.** Rest, hover and pressed on the checkbox, focused on the checkbox and completed. A completed row keeps its chips grey and only its tick is green, with secondary struck text. Without an `onToggle` action the checkbox is static.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `MeetingPageMetrics.checkboxTapSize` | `28` | The tap target of a task check box. |
| `NotesEditorMetrics.taskCheckboxSize` | `16` | The size of a task check box. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `NotesEditorMetrics.taskRowHeight` | `40` | The height of a task row in the notes editor. |
| `MeetingPageMetrics.actionItemRowMinHeight` | `40` | The least height of an action item row. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `NotesEditorMetrics.ownerAvatarSize` | `18` | The size of a task owner avatar. |
| `NotesEditorMetrics.ownerAvatarFontSize` | `8` | The font size of the initials in a task owner avatar. |
| `NotesEditorMetrics.taskTextSize` | `14` | The font size of task text. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `MeetingPageMetrics.actionTextSize` | `14` | The font size of action item text. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `NotesEditorMetrics.taskRowGap` | `8` | The gap between task row parts. |
| `NotesEditorMetrics.taskOwnerChipWidth` | `120` | The width of a task owner chip column. |
| `NotesEditorMetrics.taskDueChipWidth` | `90` | The width of a task due chip column. |
| `NotesEditorMetrics.ownerNameSize` | `11` | The font size of a task owner name. |
| `NotesEditorMetrics.dueChipGlyphSize` | `10` | The size of a due chip glyph. |
| `NotesEditorMetrics.ownerChipPaddingX` | `6` | The horizontal padding of a task owner chip. |
| `NotesEditorMetrics.ownerChipPaddingRight` | `2` | The right padding of a task owner chip. |
| `NotesEditorMetrics.chipHeight` | `22` | The height of a task owner or due chip in the notes editor. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `NotesEditorMetrics.ownerChipCorner` | `12` | The corner radius of a task owner chip. |
| `NotesEditorMetrics.dueChipFontSize` | `11` | The font size of a due chip label. |
| `NotesEditorMetrics.dueChipCorner` | `6` | The corner radius of a due chip. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The checkbox is a Button labelled `Mark as done` or `Mark as not done`, activated by Return and Space. VoiceOver reads the label, then the task text and its owner and due values. The avatar is hidden from VoiceOver. The strikethrough is never the only mark because the label names the state.

**Usage.**

- Use `TranscriberActionItemRow` for every checkbox item under the Action items heading of the meeting notes reading surface.
- Route `onToggle` to the existing notes checkbox path so toggling persists in stored notes.
- Do not build a private task row or place owner and due values in free text.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/meeting-notes-view.swift`: Meeting notes screen, 1 mention.
- `app/native/sources/native-app/meetings-reading-view.swift`: Meetings reading screen, 1 mention.
- `app/native/sources/native-app/meetings-timeline-view.swift`: Meetings timeline screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Action item row gallery](../../../../../assets/screenshots/components/dark/action-item-row.png)

Swift: `TranscriberActionItemRow` and `TranscriberActionItemRowLogic` in `design-system/molecules/action-item-row.swift`.

## Source

- [`action-item-row.swift`](action-item-row.swift)
