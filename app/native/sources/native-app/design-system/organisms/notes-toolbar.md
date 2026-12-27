# Notes toolbar

The one-row formatting bar that floats over a text selection in the always-editable notes document when the column is narrower than 460 points. A wider column shows the Selection bubble. It shows only while text is selected, just above the selection or just below it when the editor's top edge leaves no room, and it is never wider than the prose column. One 32 point row holds the block type, the six inline marks, the two list commands, More formatting and Ask with its word. More formatting starts with Improve writing, Proofread, Shorten and Make action item, then holds the blocks that do not fit. Undo and redo stay on the keyboard and the Edit menu.

Tier 2, a data-driven Root over `NotesToolbarModel` in `design-system/organisms/notes-toolbar.swift`. Follows Untitled UI's Button Group and Radix Toolbar.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `model` | `NotesToolbarModel` | - | The model that holds the part's state and rules. | stored property |
| `onMore` | `(NotesToolbarModel) -> Void` | `{ _ in }` | Runs before More opens, with the model of the row on screen, whose hidden commands the panel lists. | stored property |
| `onCommand` | `(NotesToolbarCommand) -> Void` | - | Called with the toolbar command the reader runs. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** The one-row formatting bar that floats over a text selection in the always-editable notes document when the column is narrower than 460 points. A wider column shows the Selection bubble. It shows only while text is selected, just above the selection or just below it when the editor's top edge leaves no room, and it is never wider than the prose column. One 32 point row holds the block type, the six inline marks, the two list commands, More formatting and Ask with its word. More formatting starts with Improve writing, Proofread, Shorten and Make action item, then holds the blocks that do not fit. Undo and redo stay on the keyboard and the Edit menu. In a narrower column the list commands and the marks move into More formatting, one at a time. No control loses its word and Ask never leaves. The marks stand in the order Bold, Italic, Underline, Strikethrough, Inline code and Link. The bar is a raised 32 point bar sized to its content, with 6 points of horizontal padding, an 8 point corner, a hairline border and the floating shadow. Groups split by 14 point hairlines with 8 point gaps. Controls stand 24 points high with 4 points of horizontal padding at a 6 point corner. The component reads its sizes from `NotesEditorMetrics` and the semantic roles from `TranscriberTheme`.

**Variants and sizes.** To-do, Quote, Callout and Divider sit in More formatting at every width. In a template layout, where `showsMeetingActions` is false, Insert timestamp, the Ask button and the four writing skills of More formatting all stay out. A template layout clips nothing, so its bar may reach past the last line. Numbered, Bulleted and the six marks move there one at a time in `overflowOrder` as the row stops fitting. `NotesToolbarModel.fittingSteps` lists the rows and the view draws the widest one that fits. In a meeting the toolbar shows only below the 460 points of `NotesEditorMetrics.selectionBubbleWidth`. A wider column shows the Selection bubble. Only a template layout draws the toolbar at any width. Sizes follow the notes editor metrics and scale through `rem()`.

**States.** Hidden with no selection or with a caret alone. Shown over a selection, where each button takes rest, hover, pressed, focused, disabled and active from the shared Button and surface roles. Its own panels open directly under it. The floating bar always applies `.transition(.opacity)`.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `NotesEditorMetrics.toolbarCorner` | `8` | The corner radius of the notes toolbar bar. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `NotesEditorMetrics.toolbarSeparatorHeight` | `14` | The height of a notes toolbar group separator. |
| `NotesEditorMetrics.toolbarSeparatorGap` | `8` | The gap around a notes toolbar group separator. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `NotesEditorMetrics.toolbarPaddingX` | `6` | The horizontal padding inside the notes toolbar bar. |
| `NotesEditorMetrics.toolbarHeight` | `32` | The height of the notes toolbar bar. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `NotesEditorMetrics.toolbarFontSize` | `13` | The font size of notes toolbar labels. |
| `NotesEditorMetrics.dueChipGlyphSize` | `10` | The size of a due chip glyph. |
| `NotesEditorMetrics.toolbarButtonPaddingX` | `4` | The horizontal padding of a labelled notes toolbar button. |
| `NotesEditorMetrics.toolbarButtonMinimumWidth` | `24` | The least width of a button that shows a glyph alone. |
| `NotesEditorMetrics.toolbarButtonHeight` | `24` | The height of a notes toolbar button. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `NotesEditorMetrics.toolbarButtonCorner` | `6` | The corner radius of a notes toolbar button. |
| `NotesEditorMetrics.toolbarIconSize` | `14` | The size of a notes toolbar glyph. |
| `NotesEditorMetrics.dueChipFontSize` | `11` | The font size of a due chip label. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The help text of a mark names its key. Link's help names no key because Command-K opens Actions elsewhere on the page, but Command-K still applies Link to selected text. Every button is at least 24 points wide. Every control is a Button with a spoken label and tooltip. The component is operable by click and keyboard and never hides a common action only behind a shortcut menu.

**Usage.**

- Use `TranscriberNotesToolbar` for its notes editor surface and keep page-local copies out of screens.
- Read the sizes from `NotesEditorMetrics` and the tokens from `TranscriberTheme`.
- Update `components.json`, this page, the README entry and the gallery together with the code.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/notes-block-editor.swift`: Notes block editor file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Notes toolbar gallery](../../../../../assets/screenshots/components/dark/notes-toolbar.png)

Swift: `TranscriberNotesToolbar(model:onMore:onCommand:)` in `design-system/organisms/notes-toolbar.swift`. `onMore` runs before More opens with the model of the row on screen, so the panel lists its hidden commands. `onCommand` receives the chosen command.

## Source

- [`notes-toolbar.swift`](notes-toolbar.swift)
