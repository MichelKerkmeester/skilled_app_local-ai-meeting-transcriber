# Page actions

The always-visible page action row with an optional 15 point title and trailing labelled action buttons.

Tier 1, a single molecule in `design-system/molecules/page-actions.swift`. Follows Untitled UI's button groups and the approved Actions board.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String?` | `nil` | The title shown. | stored property |
| `actions` | `[TranscriberPageAction]` | - | The actions the part offers. | stored property |
| `rowHeight` | `CGFloat?` | `nil` | A caller that places the row inside its own tab line passes that line's height. | stored property |
| `wordInset` | `CGFloat?` | `nil` | How far the first and the last word stand from the ends of the row, in unzoomed points. At 0 the words end on the edge of the column under them and the hover plate hangs outside it. Nil keeps the row's own inset around the plates. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** The always-visible page action row with an optional 15 point semibold title at the leading edge and trailing labelled buttons. Each button stands 28 points high at a 6 point corner, with a 4 point gap to its 14 point glyph and 12 point medium ink. The row stands 48 points high with a title and 28 without one, or at the `rowHeight` a tab line passes. The component reads its sizes from `NotesEditorMetrics` and the semantic roles from `TranscriberTheme`.

**Variants and sizes.** `TranscriberPageAction` supplies `id`, `title`, `symbol`, `showsChevron`, `emphasis`, `isEnabled`, `isActive`, `help` and `action`. The row supplies `title`, `actions`, `rowHeight` and `wordInset`. Its sizes follow the notes editor metrics and scale through `rem()`. `wordInset` says how far the first and the last word stand from the ends of the row. At 0 the words end on the edge of the column under them and the hover plate hangs outside it, as the meeting page needs. A resting action draws no plate.

**States.** Rest, hover, pressed, focused, disabled, selected and active as the shared Button and surface roles provide. An action with `isActive` stays filled in `surfaceSelected` with `textPrimary` ink while what it opened is open, reads as selected, and closes it on a second click. Reduce Motion snaps every reveal.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `NotesEditorMetrics.pageActionPaddingX` | `6` | The horizontal padding inside a page action button. |
| `NotesEditorMetrics.pageActionsPaddingX` | `4` | The row padding of the page actions row. |
| `NotesEditorMetrics.pageActionsGap` | `2` | The gap between page actions in the row. |
| `NotesEditorMetrics.headingSize` | `15` | The font size of a notes heading. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `NotesEditorMetrics.pageActionHeight` | `28` | The height of a page action button. |
| `NotesEditorMetrics.pageActionsRowHeight` | `48` | The height of the page actions row with a title. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `NotesEditorMetrics.pageActionGap` | `4` | The gap between a page action glyph and its label. |
| `NotesEditorMetrics.pageActionGlyphSize` | `14` | The size of a page action glyph. |
| `NotesEditorMetrics.pageActionFontSize` | `12` | The font size of a page action label. |
| `NotesEditorMetrics.dueChipGlyphSize` | `10` | The size of a due chip glyph. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `NotesEditorMetrics.pageActionCorner` | `6` | The corner radius of a page action button. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Every control is a Button spoken by the word on it, with its help as tooltip and hint. The component is operable by click and keyboard and never hides a common action only behind a shortcut menu.

**Usage.**

- Use `TranscriberPageActions` for the meeting page tab action rows and the finished meeting header controls in `meeting-detail-view.swift`, and keep page-local copies out of screens.
- Show an action once. A page with this row leaves the same actions out of its bottom bar.
- Read the sizes from `NotesEditorMetrics` and the tokens from `TranscriberTheme`.
- Update `components.json`, this page, the README entry and the gallery together with the code.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 4 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Page actions gallery](../../../../../assets/screenshots/components/dark/page-actions.png)

Swift: `TranscriberPageActions(title:actions:rowHeight:wordInset:)` in `design-system/molecules/page-actions.swift`.

## Source

- [`page-actions.swift`](page-actions.swift)
