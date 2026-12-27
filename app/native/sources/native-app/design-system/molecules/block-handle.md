# Block handle

The hover and keyboard-focus strip at the left of a notes block with a 28 point Insert block control and a grip that opens block actions or starts a drag.

Tier 1, a single molecule in `design-system/molecules/block-handle.swift`. Follows React Aria drag and drop.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `blockName` | `String` | `""` | The name of the template block. | init |
| `isVisible` | `Bool` | `true` | Whether the block handle stands visible. | init |
| `isActive` | `Bool` | `false` | Whether the part stands active. | init |
| `showsInsert` | `Bool` | `true` | Off where the margin holds the grip alone. | init |
| `isQuiet` | `Bool` | `false` | True beside the block with the caret, where the handle stands all the time and stays in the background. Under the pointer it is one step brighter. | init |
| `onInsert` | `() -> Void` | - | Called when the reader inserts at the caret. | init |
| `onActions` | `() -> Void` | - | Called when the Actions menu runs. | init |
| `onGripDragChanged` | `((CGSize) -> Void)?` | `nil` | Called while the grip drag moves, with the drag size. | init |
| `onGripDragEnded` | `((CGSize) -> Void)?` | `nil` | Called when the grip drag ends, with the drag size. | init |
| `reduceMotion` | `Bool` | `false` | Whether the system asks for reduced motion. | init |
<!-- component-pages:properties:end -->

**Anatomy.** The hover and keyboard-focus strip at the left of a notes block with a 28 point Insert block control and a grip that opens block actions or starts a drag. The notes editor places it 49 points left of the 720 point prose column. The component reads its sizes from `NotesEditorMetrics` and the semantic roles from `TranscriberTheme`.

**Variants and sizes.** The full strip is 46 points wide and needs a margin of 44. Both controls stand 28 points high, with 3 points of vertical padding around the strip, and the active grip plate takes a 6 point corner. With `showsInsert: false` only the 24 point grip is drawn, for a margin that is too small for both, and the block menu then starts with Insert below. The strip stands on the middle of the block's first text line. Its sizes follow the notes editor metrics and scale through `rem()`.

**States.** Hidden for a block that has neither the pointer nor the caret. With `isQuiet` the grip and the plus are drawn one step quieter, for the block with the caret while the pointer is elsewhere. A block whose menu is open or that is dragged shows it active. The grip shows an open hand under the pointer and a closed hand throughout its own drag. Release, cancellation, a hidden handle, a vanished view and a window without the keyboard restore the arrow. The plus keeps the arrow. Rest, hover, pressed, focused, disabled, selected and active as the shared Button and surface roles provide. Reduce Motion snaps every reveal.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `NotesEditorMetrics.handlePaddingY` | `3` | The vertical padding of the block handle strip. |
| `NotesEditorMetrics.handleStripWidth` | `46` | The width of the full block handle strip. |
| `NotesEditorMetrics.handleGripWidth` | `24` | The width of the grip alone in a narrow margin. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `NotesEditorMetrics.handleIconSize` | `14` | The size of the insert glyph in the block handle. |
| `NotesEditorMetrics.handleControlSize` | `28` | The height of a block handle control. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `NotesEditorMetrics.handleCorner` | `6` | The corner radius of the active block handle grip plate. |
| `NotesEditorMetrics.handleGripDotSize` | `3` | The size of a grip dot in the block handle. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The grip opens the block menu. While the notes have the keyboard, Command-D duplicates the block with the caret and Option-Command-L copies its link. A template layout leaves both keys to its page. Every control is a Button with a spoken label and tooltip. The component is operable by click and keyboard and never hides a common action only behind a shortcut menu.

**Usage.**

- Use `TranscriberGripDots` for the six dots of any other drag grip, such as the ones on a sidebar row and an editable Insights card.
- Use `.dragHandCursor(isDragging:)` for the pointer of a dedicated drag grip or heading. `TranscriberDragHandCursorModifier` and `DragHandCursorOwner` in `design-system/atoms/drag-hand-cursor.swift` own that behavior, and a click-first row does not take it.
- Use `TranscriberBlockHandle` for its notes editor surface and keep page-local copies out of screens.
- Read the sizes from `NotesEditorMetrics` and the tokens from `TranscriberTheme`.
- Update `components.json`, this page, the README entry and the gallery together with the code.
- In the notes editor, `+` opens the slash inserter and the grip opens the block actions panel.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/notes-block-editor.swift`: Notes block editor file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Block handle gallery](../../../../../assets/screenshots/components/dark/block-handle.png)

Swift: `TranscriberBlockHandle` and `TranscriberGripDots` in `design-system/molecules/block-handle.swift`, with `TranscriberDragHandCursorModifier` and `DragHandCursorOwner` in `design-system/atoms/drag-hand-cursor.swift`.

## Source

- [`block-handle.swift`](block-handle.swift)
- [`drag-hand-cursor.swift`](../atoms/drag-hand-cursor.swift)
