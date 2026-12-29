# Tag group

A titled group of tags in insert, removable or count-trigger style.

![Tag group gallery](tag-group.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberTagGroup` |
| Code | [`form-parts.swift`](../../../../native/sources/native-app/design-system/molecules/form-parts.swift) |
| Based on | [Untitled UI tags](https://www.untitledui.com/react/components/tags), with React Aria TagGroup |
| Made for this app | Tags wrap and none is hidden. A tag takes the keyboard only from a person, so Delete never removes by surprise. |

## When to use it

### Use it for

- The removable style for the Dictionary tags cell or a set with an add button.
- The count trigger when `DictionaryListLogic.tagCell` returns `countButton`.
- Insert tags that place a template placeholder at the caret.

### Use something else

- A static tag: `TranscriberBadge`.
- A toggled filter: a filter chip.
- A long multi-select list: `TranscriberActionPanel` with checkbox groups.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Title | `metadata` title before insert tags | Yes |
| Tags | Insert tags, removable chips or a count trigger | No |
| Overflow | A `+N` label after visible chips | Yes |
| Add | A trailing plus | Yes |
| Count trigger | One `N tags` button with chevron | Yes |

- Every tag and set filter has one face, `TranscriberTagFace`: `captionMedium` in white, a `cornerTag` corner at the compact height.
- A removable tag draws its cross inside. Tags wrap, and `TranscriberAddTagButton` stands after them in the same shape.
- An insert tag is an 11 point medium monospaced `textPrimary` label on `surfacePrimary` with `surfaceBorder` hairline and `glyphSmall` glyph.
- The focus ring of a removable tag draws inside it.
- The count trigger is `captionMedium` `textPrimary` on `surfacePrimary` at `cornerSmall` with a `surfaceBorder` hairline and `chevron.down`.

## Variants

### Style

| Value | Looks like | Use it for |
|---|---|---|
| `insert` | Title plus fixed-pitch insert caps | A token at the caret in a template |
| `removable` | Focusable tags that wrap, each with its cross, and the add button | The Dictionary tags cell |
| `countTrigger` | One quiet count button with chevron | A narrow Dictionary column |

## States

| State | What changes |
|---|---|
| Rest | Tags and chips stand on `surfacePrimary` |
| Hover | An insert tag fills `backgroundHover`. The count trigger is quiet |
| Focused | The focus ring draws inside the removable chip |
| Open | The count trigger takes `stateOverlayPressed` and the `borderStrong` edge |

- Insert tags are plain Buttons. A removable tag is not a button, its cross is.

## Behaviour

### Insert at caret

- Choosing an insert tag puts its token at the caret and leaves the caret in the editor.

### Overflow

- `visibleLimit` folds tags beyond the limit into a `+N` label.

### Dictionary tags cell

- `DictionaryListLogic.tagCell` keeps empty tags as chips.
- Without `columnWidth`, three or more tags use `countButton`.
- With a measured `columnWidth`, non-empty tags use chips when `chipsWidth(tags) <= columnWidth`, three or more included.
- `countButton` applies only when that width is insufficient.
- The count trigger opens full tag names in the shared Action panel instead of clipping chips.

## Keyboard and VoiceOver

### Keyboard

- Left and Right move focus between removable tags, clamped at the ends.
- Delete or forward Delete removes the focused tag.
- An insert tag is a native button.
- A tag takes the keyboard only from a person, by Tab or by pressing it. Delete never removes a tag nobody chose.

### VoiceOver

- An insert tag is a button labelled `Insert <tag>` with its help as hint.
- A removable tag reads its label and hint and offers `Remove <tag>`.
- The count trigger reads `1 tag` or `N tags` with the hint `Opens the full tag names`.
- An insert or removable group reads its title, then each tag.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `tags` | `[Tag]` | - | The tags in reading order. |
| `onInsert` | `(Tag) -> Void` | - | Called when the reader inserts at the caret. |
| `style` | `TranscriberTagGroup.Style` | - | The style step the part takes. |
| `onRemove` | `((Tag) -> Void)?` | `nil` | Called when the reader removes the item. |
| `onAdd` | `(() -> Void)?` | `nil` | Called when the reader adds a tag. |
| `showsAdd` | `Bool` | `true` | Whether the trailing add button shows, used to hide it until the pointer or selection reaches the row. The button stays reachable by keyboard either way. |
| `visibleLimit` | `Int?` | `nil` | How many tags show before the overflow count, or nil to show them all. |
| `isOpen` | `Bool` | `false` | The count trigger style's open state: true while its panel shows. |
| `onOpen` | `() -> Void` | - | The count trigger style's action: opens the full tag names in the tags panel. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 29 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `headline` | `fontSize 13 px, fontWeight 600` | The headline type role at 13 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `compactControlHeight` | `22 px` | The height of a compact control. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `cornerTag` | `6 px` | The corner of a tag and a filter chip. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `TranscriberFormPartsMetrics.tagContentSpacing` | `TranscriberTheme.spacing3` | The spacing inside a tag between its glyph and label. |
| `TranscriberFormPartsMetrics.insertTagFontSize` | `TranscriberStep.text11` | The font size of an insert tag label. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Dictionary screen: `dictionary-view.swift`
- Dictionary word detail screen: `dictionary-word-detail-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The insert style has no caller in current screens. Templates use `TranscriberMenuTrigger` and `TemplateLayoutText.placeholderSection`.
- `TranscriberTagGroupLogic` holds the focus, limit and label rules.
