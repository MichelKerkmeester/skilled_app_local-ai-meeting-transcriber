# Action item row

One action item in the meeting notes reading surface, with a checkbox, owner and due columns and completed styling.

![Action item row gallery](action-item-row.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberActionItemRow` |
| Code | [`action-item-row.swift`](../../../../native/sources/native-app/design-system/molecules/action-item-row.swift) |
| Based on | [Untitled UI checkboxes](https://www.untitledui.com/react/components/checkboxes), with [Untitled UI tags](https://www.untitledui.com/react/components/tags) |
| Made for this app | Task, owner and due date in one row that moves chips to their own line when narrow. |

## When to use it

### Use it for

- Every checkbox item under the Action items heading of the meeting notes.
- A task with an owner or due date in columns, or an editable task block in notes.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Checkbox | `NotesTickFace` tick in its tap target | No |
| Text | One or more lines at 14 points | No |
| Owner | An avatar chip and name in the fixed owner column | Yes |
| Due | A calendar glyph and label in the fixed due column | Yes |
| Timestamp | A `TranscriberTimeLink` chip in the editable block | Yes |

- The 20 point tick frame puts text 28 points in.
- A `listHairline` runs at its foot.
- Parts sit `spacing8` apart, or `spacing4` in `faces` with no vertical padding.

## Variants

### Layout

| Value | Looks like | Use it for |
|---|---|---|
| `columns` (default) | Text beside the owner and due columns | A wide reading surface |
| `stacked` | Full width text, with owner and date on a line below at `spacing4` when set | A narrow column |
| `faces` | `callout` text, tick box alone, plain `textTertiary` date and an 18 point owner face | A reading area beside a list |

### Chips

| Value | Looks like | Use it for |
|---|---|---|
| `showsEditableChips: false` | Read-only task text | Reading a task |
| `showsEditableChips: true` | Task text plus owner, due date and time chips | Editing a task in notes |

## Sizes

- `columns` and `stacked`: 40 points minimum, `actionItemRowMinHeight`.
- `faces`: 28 points, `TranscriberRowHeight.sidebar.height`.
- Editable block: 40 points, `NotesEditorMetrics.taskRowHeight`.

## States

| State | What changes |
|---|---|
| Rest | The tick, text and chips take their resting ink |
| Hover | The checkbox takes the shared quiet hover treatment |
| Pressed | The checkbox takes the shared quiet pressed treatment |
| Focused | The checkbox draws the shared focus ring |
| Completed | The tick is green with a white check, the text struck in `textTertiary`, chips grey and no due label shows |
| Static | Without `onToggle` the tick draws with no button hit area |

- The editable block keeps its due label in `textTertiary` grey ink.

## Behaviour

### Stacked rows

- In `stacked`, the checkbox stands between exactly two lines, else on the first.

### Task chips

- A task without a time keeps its column. Empty owner or date has no plate.
- The chips never exceed their column. They give way by date width beyond its date, gap, then the end of the owner's name and the time stays whole.
- `ownerHugsName` drops the owner chip's least width for a row with no date column, as the sample draws.
- The chips go below the words under 200 points.

## Keyboard and VoiceOver

### Keyboard

- With `onToggle`, the checkbox is a Button labelled `Mark as done` or `Mark as not done`.
- Return and Space activate the checkbox.

### VoiceOver

- VoiceOver reads the checkbox label, then task, owner and due values.
- The label names the state, so the strikethrough is never the only mark.
- In `faces`, the date reads Due <date> and the owner face shows Owner <name> with name as help.
- The avatar is hidden.
- In a finished row, the task text reads with Done appended.
- Owner chip reads `Owner, <name or none>` and the due chip `Due date, <date or none>`.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 13 properties</b></summary>

| Property | Type | Default | Meaning |
|---|---|---|---|
| `text` | `String` | - | The words the part shows or edits. |
| `isDone` | `Bool` | `false` | Whether the action item is done. |
| `owner` | `String?` | `nil` | The owner name shown on the item, when one stands. |
| `due` | `String?` | `nil` | The due words shown on the action item. |
| `highlightTerms` | `[String]` | `[]` | The words to highlight in the text. |
| `onToggle` | `(() -> Void)?` | `nil` | Called when the reader toggles the part. |
| `showsEditableChips` | `Bool` | `false` | The editable block variant draws the 136 point owner chip, 90 point due chip and a timestamp chip that opens its choice through the action panel. |
| `timestampLabel` | `String?` | `nil` | The timestamp words shown on the item, when one stands. |
| `onOwner` | `(() -> Void)?` | `nil` | Called when the owner is tapped. |
| `onDue` | `(() -> Void)?` | `nil` | Called when the due date is tapped. |
| `onTimestamp` | `(() -> Void)?` | `nil` | Called when a timestamp is tapped. |
| `layout` | `TranscriberActionItemLayout` | `.columns` | The read-only row's layout. The editable block keeps its chips in one line. |
| `keepsEmptyColumns` | `Bool` | `true` | False for a list whose tasks carry no owner or date at all, so no empty column stands beside the words. A mixed list keeps its columns so its rows stay aligned. |

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 26 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `MeetingPageMetrics.checkboxTapSize` | `28` | The tap target of a task check box. |
| `NotesEditorMetrics.taskCheckboxSize` | `TranscriberStep.text16` | The size of a task check box. |
| `NotesEditorMetrics.taskRowHeight` | `40` | The height of a task row in the notes editor. |
| `MeetingPageMetrics.actionItemRowMinHeight` | `40` | The least height of an action item row. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `NotesEditorMetrics.ownerAvatarSize` | `TranscriberStep.text20` | The size of a task owner avatar. |
| `NotesEditorMetrics.ownerAvatarFontSize` | `8` | The font size of the initials in a task owner avatar. |
| `NotesEditorMetrics.taskTextSize` | `TranscriberStep.text13` | The font size of task text. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `MeetingPageMetrics.actionTextSize` | `TranscriberStep.text13` | The font size of action item text. |
| `NotesEditorMetrics.taskRowGap` | `TranscriberStep.space8` | The gap between task row parts. |
| `NotesEditorMetrics.taskOwnerChipWidth` | `136` | The width of a task owner chip column. |
| `NotesEditorMetrics.taskDueChipWidth` | `TranscriberStep.roomFor(90, gaps: 2)` | The width of a task due chip column. |
| `NotesEditorMetrics.ownerNameSize` | `TranscriberStep.text13` | The words of the owner and due chips, one size with the task they belong to. |
| `NotesEditorMetrics.dueChipGlyphSize` | `10` | The size of a due chip glyph. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `NotesEditorMetrics.ownerChipPaddingX` | `TranscriberStep.space6` | The horizontal padding of a task owner chip. |
| `NotesEditorMetrics.ownerChipPaddingRight` | `TranscriberStep.space2` | The right padding of a task owner chip. |
| `NotesEditorMetrics.chipHeight` | `22` | The height of a task owner or due chip in the notes editor. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `NotesEditorMetrics.ownerChipCorner` | `TranscriberStep.corner12` | The corner radius of a task owner chip. |
| `NotesEditorMetrics.dueChipCorner` | `TranscriberStep.corner6` | The corner radius of a due chip. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Calendar screen panel screen: `calendar-screen-panel-view.swift`
- Meeting notes screen: `meeting-notes-view.swift`
- Meetings reading screen: `meetings-reading-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Route `onToggle` to the notes checkbox path so toggling persists.
- The owner chip shows a 10 point caret when `onOwner` is set.
- With `playsTimes: false` a time draws no play glyph and says Seek.
