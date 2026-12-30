# Page actions

The always-visible page action row with an optional title and trailing labelled buttons.

![Page actions gallery](page-actions.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberPageActions` |
| Code | [`page-actions.swift`](../../../../native/sources/native-app/design-system/molecules/page-actions.swift) |
| Based on | [Untitled UI button groups](https://www.untitledui.com/react/components/button-groups), with the Actions board |
| Made for this app | Words without plates that stay lit while what they opened is open. |

## When to use it

### Use it for

- The meeting page tab action rows and the finished meeting header controls in `meeting-detail-view.swift`.
- The actions that must stay clickable without a shortcut menu.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Title | A 15 point semibold title at the leading edge, in `textPrimary` | Yes |
| Actions | Labelled action buttons at the trailing edge | No |

### Layout

- The title has a `spacing8` gap after it.
- Actions stand 28 points high at a 6 point corner, `pageActionsGap` 2 points apart.
- Each has a 14 point glyph, a `pageActionGap` of 4 points and a 12 point medium label.
- The row is 48 points high with a title and 28 without one.
- Sizes come from `NotesEditorMetrics` and roles from `TranscriberTheme`, scaled through `rem()`.

### Inset

- A button keeps `pageActionPaddingX`, 6 points, inside its plate.

### Action model

- `TranscriberPageAction` supplies each action's data, state and handler.
- `emphasis` is `standard` or `tinted`.
- `showsChevron` adds a 10 point down caret after the label.

## States

| State | What changes |
|---|---|
| Rest | A standard action draws no plate, only `textPrimary` words |
| Hover | The shared quiet button style answers the pointer |
| Pressed | The shared quiet button style draws its pressed state |
| Focused | The shared focus ring shows |
| Disabled | The words turn `textTertiary` |
| Tinted | `surfacePrimary` fills the plate, with `textPrimary` ink |
| Active | `surfaceSelected` fills the plate, with `textPrimary` ink |

- An active action keeps its fill while what it opened is open. A second click closes it.
- Reduce Motion snaps every reveal.

## Keyboard and VoiceOver

### Keyboard

- Every control is a `Button` and takes the standard button keys.

### VoiceOver

- Every control is spoken by the word on it.
- `help` is its tooltip and accessibility hint, falling back to `title`.
- An active action carries the selected trait.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String?` | `nil` | The title shown. |
| `actions` | `[TranscriberPageAction]` | - | The actions the part offers. |
| `rowHeight` | `CGFloat?` | `nil` | A caller that places the row inside its own tab line passes that line's height. |
| `wordInset` | `CGFloat?` | `nil` | How far the first and the last word stand from the ends of the row, in unzoomed points. At 0 the words end on the edge of the column under them and the hover plate hangs outside it. Nil keeps the row's own inset around the plates. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 16 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `NotesEditorMetrics.pageActionPaddingX` | `TranscriberStep.space6` | The horizontal padding inside a page action button. |
| `NotesEditorMetrics.pageActionsPaddingX` | `TranscriberStep.space4` | The row padding of the page actions row. |
| `NotesEditorMetrics.pageActionsGap` | `TranscriberStep.space2` | The gap between page actions in the row. |
| `NotesEditorMetrics.headingSize` | `TranscriberStep.text16` | The font size of a notes heading. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `NotesEditorMetrics.pageActionHeight` | `28` | The height of a page action button. |
| `NotesEditorMetrics.pageActionsRowHeight` | `48` | The height of the page actions row with a title. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `NotesEditorMetrics.pageActionGap` | `TranscriberStep.space4` | The gap between a page action glyph and its label. |
| `NotesEditorMetrics.pageActionGlyphSize` | `TranscriberStep.text13` | The size of a page action glyph. |
| `NotesEditorMetrics.pageActionFontSize` | `TranscriberStep.text13` | The font size of a page action label. |
| `NotesEditorMetrics.dueChipGlyphSize` | `10` | The size of a due chip glyph. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `NotesEditorMetrics.pageActionCorner` | `TranscriberStep.corner6` | The corner radius of a page action button. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting detail screen: `meeting-detail-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Action identifiers are `page-action-<id>`.
- A page with this row leaves the same actions out of its bottom bar.
- Never add a page-local copy of the row.
- Update `components.json`, this page, the README entry and the gallery together with the code.
