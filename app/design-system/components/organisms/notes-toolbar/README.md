# Notes toolbar

The one-row formatting bar that floats over selected text in the notes document.

![Notes toolbar gallery](notes-toolbar.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberNotesToolbar` |
| Code | [`notes-toolbar.swift`](../../../../native/sources/native-app/design-system/organisms/notes-toolbar.swift) |
| Based on | [Untitled UI button groups](https://www.untitledui.com/react/components/button-groups), with Radix Toolbar |
| Made for this app | Formatting over a selection with a key on every mark. |

## When to use it

### Use it for

- Its notes editor surface. Keep page-local copies out of screens.
- A notes column narrower than the Selection bubble.
- A template layout at any width.

### Use something else

- A wider notes column: [Selection bubble](../selection-bubble/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Block type | The current block type button with a caret | No |
| Inline marks | Bold, Italic, Underline, Strikethrough, Inline code and Link, in that order | No |
| Text color | The color button, right after Link | Yes in a template layout |
| Lists | The Bulleted list and Numbered list commands | Yes |
| More formatting | Its button and the tools and blocks that do not fit in the row | No |
| Ask | The Ask button with its word | Yes in a template layout |

### Layout

- One row is 32 points high.
- The bar is a raised bar sized to content. It has 6 points of horizontal padding, an 8 point corner, a hairline border and the floating shadow.
- Groups split by 14 point hairlines with 8 point gaps.
- Controls stand 24 points high, at least 24 points wide, with 4 points of horizontal padding and a 6 point corner.
- Undo and redo stay on the keyboard and the Edit menu.
- Its sizes follow `NotesEditorMetrics` and scale through `rem()`. Its semantic roles come from `TranscriberTheme`.

### Placement

- It shows only while text is selected.
- It sits just above the selection, or just below it when the editor's top edge leaves no room.
- It is never wider than the prose column.

### More formatting

- It holds the tools that left the row, then the blocks.
- Each row has a tooltip with its name and its key or typing sign.

## States

- Hidden with no selection or with a caret alone.
- Shown over a selection.
- Each button takes rest, hover, pressed, focused, disabled and active from the shared Button and surface roles.
- The floating bar always applies `.transition(.opacity)`.

## Behaviour

### Overflow

- In a narrower column the list commands and the marks move into More formatting, one at a time in `overflowOrder`.
- The order is Numbered, Bulleted, Link, Inline code, Strikethrough, Text color, Underline, Italic and Bold.
- No control loses its word and Ask never leaves.
- `NotesToolbarModel.fittingSteps` lists the rows. The view draws the widest one that fits.

### More formatting

- To-do, Quote, Callout and Divider sit in More formatting at every width.

### Template layout

- In a template layout, Insert timestamp, the color button and the Ask button stay out.
- A template layout clips nothing, so its bar may reach past the last line.

### Panels

- Its own panels open directly under it.

## Keyboard and VoiceOver

### Keyboard

- `Command-B`: Bold.
- `Command-I`: Italic.
- `Command-U`: Underline.
- `Shift-Command-S`: Strikethrough.
- `Command-E`: Inline code.
- `Command-K`: Link, on selected text. Elsewhere Command-K opens Actions, so other rows name no key.
- The help text of a mark names its key.
- Every control is a Button with a tooltip.

### VoiceOver

- The bar reads as `Notes formatting`.
- Every control has a spoken label.
- An active button adds the selected trait.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `model` | `NotesToolbarModel` | - | The model that holds the part's state and rules. |
| `onMore` | `(NotesToolbarModel) -> Void` | `{ _ in }` | Runs before More opens, with the model of the row on screen, whose hidden commands the panel lists. |
| `onCommand` | `(NotesToolbarCommand) -> Void` | - | Called with the toolbar command the reader runs. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 21 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `NotesEditorMetrics.toolbarCorner` | `TranscriberStep.corner8` | The corner radius of the notes toolbar bar. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `NotesEditorMetrics.toolbarSeparatorHeight` | `14` | The height of a notes toolbar group separator. |
| `NotesEditorMetrics.toolbarSeparatorGap` | `TranscriberStep.space6` | The gap around a notes toolbar group separator. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `NotesEditorMetrics.toolbarPaddingX` | `TranscriberStep.space6` | The horizontal padding inside the notes toolbar bar. |
| `NotesEditorMetrics.toolbarHeight` | `32` | The height of the notes toolbar bar. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `NotesEditorMetrics.toolbarFontSize` | `TranscriberStep.text13` | The font size of notes toolbar labels. |
| `NotesEditorMetrics.dueChipGlyphSize` | `10` | The size of a due chip glyph. |
| `NotesEditorMetrics.toolbarButtonPaddingX` | `TranscriberStep.space4` | The horizontal padding of a labelled notes toolbar button. |
| `NotesEditorMetrics.toolbarButtonMinimumWidth` | `24` | The least width of a button that shows a glyph alone. |
| `NotesEditorMetrics.toolbarButtonHeight` | `24` | The height of a notes toolbar button. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `NotesEditorMetrics.toolbarButtonCorner` | `TranscriberStep.corner6` | The corner radius of a notes toolbar button. |
| `NotesEditorMetrics.toolbarIconSize` | `TranscriberStep.text13` | The size of a notes toolbar glyph. |
| `NotesEditorMetrics.dueChipFontSize` | `TranscriberStep.text11` | The font size of a due chip label. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Other files

- Notes block editor file: `notes-block-editor.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The component is a data-driven Root over `NotesToolbarModel` in `notes-toolbar.swift`.
- Update `components.json`, this page, the README entry and the gallery together with the code.
- The component is operable by click and keyboard and never hides a common action only behind a shortcut menu.
