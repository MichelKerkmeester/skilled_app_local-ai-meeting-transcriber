# Selection bubble

The bar over selected notes text in a column that holds it whole.

![Selection bubble gallery](selection-bubble.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberSelectionBubble` |
| Code | [`selection-bubble.swift`](../../../../native/sources/native-app/design-system/organisms/selection-bubble.swift) |
| Based on | [Untitled UI button groups](https://www.untitledui.com/react/components/button-groups), with Radix Popover |
| Made for this app | One row over selected words with colour and link. |

## When to use it

### Use it for

- The notes editor surface over selected text in a column as wide as the bubble or wider.
- Keep page-local copies out of screens.

### Use something else

- A shorter column takes the [Notes toolbar](../notes-toolbar/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Block type | The current block type with a caret | No |
| Marks | Bold, Italic, Underline, Strikethrough, Inline code and Link | No |
| Text color | A letter A over a small bar in the color of the selection | No |
| Lists | Bulleted and numbered list buttons | No |
| More | The More formatting glyph button | No |
| Ask | A chat glyph and the word Ask | No |

- The bubble is one row and exactly as wide as its parts. It has no fixed width.
- The bar sits on `backgroundRaised` at `selectionBubbleCorner` (12 points) with a 1 point `listBorder` hairline and the floating shadow.
- The padding is `selectionBubblePaddingX` (6 points) by `selectionBubblePaddingY` (4 points).
- The row is `selectionBubbleRowHeight` (32 points) high.
- Controls stand `bubbleButtonHeight` (28 points) high at `bubbleButtonCorner` (6 points). Labelled controls have `bubbleButtonPaddingX` (8 points) at the sides.
- The color bar is `bubbleColorBarWidth` by `bubbleColorBarHeight` (12 by 3 points). Words of two colors leave it quiet.
- Sizes follow `NotesEditorMetrics` and scale through `rem()`, with roles from `TranscriberTheme`.

## States

| State | What changes |
|---|---|
| Active mark or list | A mark or list that holds for all selected text stands on a `surfaceSelected` plate with `textPrimary` ink |
| Rest, hover, pressed and focused | These come from the shared quiet button style |

- The bar is hidden while `isVisible` is false and takes no hits.

## Behaviour

### Placement

- Above the selection where the page has room, else below it.
- Below, it also clears the line of words right under the selection, so it hides none.

### Actions

- The block type control opens its menu in the shared action panel.
- A mark toggles through the notes controller, so each toggle is one undo step.
- The color button opens the shared color list: Default, Gray and five colors, with a check mark at the present one.

## Keyboard and VoiceOver

### Keyboard

- Every control is a Button with a spoken label, the hand pointer and a tooltip that names it and its key.
- The color button reads its color aloud, such as "Text color, Blue".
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
| `onTextColor` | `() -> Void` | `{}` | Called when the reader opens the text colors. |
| `onAsk` | `() -> Void` | - | Called when the reader asks. |
| `onList` | `(NotesToolbarBlockType) -> Void` | `{ _ in }` | Turns the selected lines into a bulleted or a numbered list. |
| `onMore` | `() -> Void` | `{}` | Called when the reader asks for more. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 32 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `NotesEditorMetrics.toolbarFontSize` | `TranscriberStep.text13` | The font size of notes toolbar labels. |
| `NotesEditorMetrics.bubbleColorBarWidth` | `12` | The small bar under the letter of the color button, in the color of the selection. |
| `NotesEditorMetrics.bubbleColorBarHeight` | `3` | The height of the bar under the letter of the color button. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `NotesEditorMetrics.bubbleGlyphGap` | `TranscriberStep.space2` | The gap between controls in the selection bubble row. |
| `NotesEditorMetrics.selectionBubblePaddingX` | `TranscriberStep.space6` | The horizontal padding inside the selection bubble rows. |
| `NotesEditorMetrics.selectionBubbleRowHeight` | `32` | The height of the selection bubble row. |
| `NotesEditorMetrics.selectionBubblePaddingY` | `TranscriberStep.space4` | The vertical padding inside the selection bubble. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `NotesEditorMetrics.selectionBubbleCorner` | `TranscriberStep.corner12` | The corner radius of the selection bubble. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `NotesEditorMetrics.dueChipGlyphSize` | `10` | The size of a due chip glyph. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `NotesEditorMetrics.toolbarPaddingX` | `TranscriberStep.space6` | The horizontal padding inside the notes toolbar bar. |
| `NotesEditorMetrics.bubbleButtonHeight` | `28` | The height of a selection bubble button. |
| `NotesEditorMetrics.toolbarIconSize` | `TranscriberStep.text13` | The size of a notes toolbar glyph. |
| `NotesEditorMetrics.bubbleGlyphButtonWidth` | `28` | The width of a glyph-only selection bubble button. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `NotesEditorMetrics.bubbleButtonCorner` | `TranscriberStep.corner6` | The corner radius of a selection bubble button. |
| `NotesEditorMetrics.dueChipFontSize` | `TranscriberStep.text11` | The font size of a due chip label. |
| `NotesEditorMetrics.bubbleButtonPaddingX` | `TranscriberStep.space8` | The horizontal padding of a labelled selection bubble button. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `successText` | `#59D499` | Success status labels, legible on cards and success tints. |
| `infoText` | `#56C2FF` | Blue words, such as a text color in a note. |
| `violetText` | `#A48BFF` | Violet words, such as a text color in a note. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Other files

- Notes block editor file: `notes-block-editor.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Models are `SelectionBubbleModel` and `SelectionBubbleMark`. `TranscriberTextColorGlyph` draws the color button here and in the Notes toolbar.
- Update `components.json`, this page, the README entry and the gallery together with the code.
