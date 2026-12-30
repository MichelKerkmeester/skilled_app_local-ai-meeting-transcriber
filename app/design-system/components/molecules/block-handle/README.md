# Block handle

The hover and keyboard-focus strip at the left of a notes block.

![Block handle gallery](block-handle.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberBlockHandle` |
| Code | [`block-handle.swift`](../../../../native/sources/native-app/design-system/molecules/block-handle.swift) |
| Based on | No Untitled UI part, React Aria drag and drop |
| Made for this app | Plus and grip beside a note block. |

## When to use it

### Use it for

- The Insert block control and the grip of a notes block.
- A grip that opens block actions or starts a drag.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Insert control | A plus glyph | Yes |
| Grip | Six dots in two columns and three rows | No |

- The strip pads above and below its controls and puts no gap between them.
- The strip is 46 points wide and sits 49 points left of the 720 point prose column.
- The editor needs `handleFullMargin`, 44 points.
- The strip sits at the middle of the block's first line.
- Sizes scale with zoom.

## Variants

### Insert control

| Value | Looks like | Use it for |
|---|---|---|
| `showsInsert: true` | The plus and the grip | A margin that holds the whole strip |
| `showsInsert: false` | The grip alone | A margin too small for both, where the block menu starts with Insert below |

## States

| State | What changes |
|---|---|
| Rest | The controls take `textRow` ink, or `textTertiary` on a quiet handle |
| Quiet | `isQuiet` draws the grip and plus in `textTertiary` |
| Hover | The controls take the shared quiet hover treatment |
| Pressed | The controls take the shared pressed treatment |
| Focused | The controls draw the shared focus ring |
| Active | The grip dots take `textPrimary` over the `surfaceSelected` plate |

## Behaviour

### Visibility

- The strip shows on a drag, open menu, pointer or caret. A drag or open menu shows the grip active.

### Pointer

- Under the pointer the grip shows an open hand. Through its own drag it shows a closed hand.
- Release, cancellation, a hidden handle, a vanished view or a window without the keyboard restores the arrow.
- The plus keeps the arrow.

### Reveal

- Reduce Motion snaps every reveal.

## Keyboard and VoiceOver

### Keyboard

- The plus opens the slash inserter and the grip opens the block actions panel.
- With the notes focused, Command-D duplicates the block with the caret and Option-Command-L copies its link.
- A template layout leaves both keys to its page.
- Every control is a Button.

### VoiceOver

- The insert button reads `Insert block` followed by the block name when one is named.
- The grip button reads `Block actions` followed by the block name when one is named.
- Each control shows its action as a tooltip. The six dots are hidden.
- The part works by click and keyboard and hides no common action behind a shortcut menu.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `blockName` | `String` | `""` | The name of the template block. |
| `isVisible` | `Bool` | `true` | Whether the block handle stands visible. |
| `isActive` | `Bool` | `false` | Whether the part stands active. |
| `showsInsert` | `Bool` | `true` | Off where the margin holds the grip alone. |
| `isQuiet` | `Bool` | `false` | True beside the block with the caret, where the handle stands all the time and stays in the background. Under the pointer it is one step brighter. |
| `onInsert` | `() -> Void` | - | Called when the reader inserts at the caret. |
| `onActions` | `() -> Void` | - | Called when the Actions menu runs. |
| `onGripDragChanged` | `((CGSize) -> Void)?` | `nil` | Called while the grip drag moves, with the drag size. |
| `onGripDragEnded` | `((CGSize) -> Void)?` | `nil` | Called when the grip drag ends, with the drag size. |
| `reduceMotion` | `Bool` | `false` | Whether the system asks for reduced motion. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `NotesEditorMetrics.handlePaddingY` | `TranscriberStep.space3` | The vertical padding of the block handle strip. |
| `NotesEditorMetrics.handleStripWidth` | `46` | The width of the full block handle strip. |
| `NotesEditorMetrics.handleGripWidth` | `24` | The width of the grip alone in a narrow margin. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `NotesEditorMetrics.handleIconSize` | `14` | The size of the insert glyph in the block handle. |
| `NotesEditorMetrics.handleControlSize` | `28` | The height of a block handle control. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `NotesEditorMetrics.handleCorner` | `TranscriberStep.corner6` | The corner radius of the active block handle grip plate. |
| `NotesEditorMetrics.handleGripDotSize` | `3` | The size of a grip dot in the block handle. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Other files

- Notes block editor file: `notes-block-editor.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberBlockHandle` and `TranscriberGripDots` live in `block-handle.swift`.
- Other drag grips, such as a sidebar row or an editable Insights card, use `TranscriberGripDots`.
- `TranscriberDragHandCursorModifier` and `DragHandCursorOwner` in `drag-hand-cursor.swift` own the drag hand. A dedicated drag grip or heading uses `.dragHandCursor(isDragging:)`.
- A click-first row does not take the drag hand cursor.
- Use `TranscriberBlockHandle` for its notes editor surface and keep page-local copies out of screens.
- Read the tokens from `TranscriberTheme`.
- Update `components.json`, this page, the README entry and the gallery together with the code.
