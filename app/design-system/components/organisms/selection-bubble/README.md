<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/organisms/selection-bubble.md -->
# Selection bubble

The bar over selected notes text in a column of 460 points or more.

![Selection bubble gallery](selection-bubble.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberSelectionBubble` |
| Code | [`selection-bubble.swift`](selection-bubble.swift) |
| Follows | Untitled UI Button Group and Radix Popover |

## When to use it

### Use it for

- The notes editor surface over selected text in a column of 460 points or more.
- Keep page-local copies out of screens.

### Use something else

- A shorter column takes the [Notes toolbar](../notes-toolbar/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| First row | The block type, six inline marks, lists, More formatting and Ask at the right | No |
| Skills row | Improve writing, Proofread, Shorten and Make action item spread over the width | Yes |
| Marks | Bold, Italic, Underline, Strikethrough, Inline code and Link | No |
| Lists | Bulleted and numbered list buttons | No |
| More | The More formatting glyph button | No |
| Ask | A chat glyph and the word Ask | No |

- The bar sits on `backgroundRaised` at `selectionBubbleCorner` (12 points) with a 1 point `listBorder` hairline and the floating shadow.
- The padding is `selectionBubblePaddingX` (6 points) by `selectionBubblePaddingY` (4 points).
- The first row is `selectionBubbleRowHeight` (32 points) high. A hairline separates the `selectionBubbleSkillsRowHeight` (36 points) skills row.
- Controls stand `bubbleButtonHeight` (28 points) high at `bubbleButtonCorner` (6 points). Labelled controls have `bubbleButtonPaddingX` (8 points) at the sides.
- The width is `selectionBubbleWidth` (460 points). Sizes follow `NotesEditorMetrics` and scale through `rem()`, with roles from `TranscriberTheme`.

## States

| State | What changes |
|---|---|
| Active mark or list | A mark or list that holds for all selected text stands on a `surfaceSelected` plate with `textPrimary` ink |
| Rest, hover, pressed and focused | These come from the shared quiet button style |
| Disabled | Skill buttons are disabled while `isPending` |

- The bar is hidden while `isVisible` is false and takes no hits.
- The skills row hides when `skills` is empty.

## Behaviour

### Placement

- Above the selection where the page has room, else below it.
- Below, it also clears the line of words right under the selection, so it hides none.

### Actions

- The block type control opens its menu in the shared action panel.
- A mark toggles through the notes controller, so each toggle is one undo step.

## Keyboard and VoiceOver

### Keyboard

- Every control is a Button with a spoken label and tooltip.
- The component is operable by click and keyboard and never hides a common action only behind a shortcut menu.

### VoiceOver

- The bar reads as "Selection formatting" and contains its buttons.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `model` | `SelectionBubbleModel` | - | The model that holds the part's state and rules. |
| `onBlockType` | `() -> Void` | - | Called when a block type is chosen. |
| `onMark` | `(SelectionBubbleMark) -> Void` | - | Called with the mark the reader chooses. |
| `onAsk` | `() -> Void` | - | Called when the reader asks. |
| `onSkill` | `(SelectionBubbleSkill) -> Void` | - | Called with the skill the reader picks. |
| `onList` | `(NotesToolbarBlockType) -> Void` | `{ _ in }` | Turns the selected lines into a bulleted or a numbered list. |
| `onMore` | `() -> Void` | `{}` | Called when the reader asks for more. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 26 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `NotesEditorMetrics.selectionBubbleWidth` | `460` | The width of the selection bubble. |
| `NotesEditorMetrics.bubbleGlyphGap` | `2` | The gap between controls in the first selection bubble row. |
| `NotesEditorMetrics.selectionBubblePaddingX` | `6` | The horizontal padding inside the selection bubble rows. |
| `NotesEditorMetrics.selectionBubbleRowHeight` | `32` | The height of the first selection bubble row. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `NotesEditorMetrics.selectionBubbleSkillsRowHeight` | `36` | The height of the selection bubble skills row. |
| `NotesEditorMetrics.selectionBubblePaddingY` | `4` | The vertical padding inside the selection bubble. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `NotesEditorMetrics.selectionBubbleCorner` | `12` | The corner radius of the selection bubble. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `NotesEditorMetrics.toolbarFontSize` | `13` | The font size of notes toolbar labels. |
| `NotesEditorMetrics.dueChipGlyphSize` | `10` | The size of a due chip glyph. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `NotesEditorMetrics.toolbarPaddingX` | `6` | The horizontal padding inside the notes toolbar bar. |
| `NotesEditorMetrics.bubbleButtonHeight` | `28` | The height of a selection bubble button. |
| `NotesEditorMetrics.toolbarIconSize` | `14` | The size of a notes toolbar glyph. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `NotesEditorMetrics.bubbleGlyphButtonWidth` | `28` | The width of a glyph-only selection bubble button. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `NotesEditorMetrics.bubbleButtonCorner` | `6` | The corner radius of a selection bubble button. |
| `NotesEditorMetrics.dueChipFontSize` | `11` | The font size of a due chip label. |
| `NotesEditorMetrics.bubbleButtonPaddingX` | `8` | The horizontal padding of a labelled selection bubble button. |
| `NotesEditorMetrics.suggestionTitleSize` | `12` | The font size of a suggestion title in the notes editor. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Other files

- Notes block editor file: `notes-block-editor.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Models are `SelectionBubbleModel`, `SelectionBubbleMark` and `SelectionBubbleSkill`.
- Update `components.json`, this page, the README entry and the gallery together with the code.
