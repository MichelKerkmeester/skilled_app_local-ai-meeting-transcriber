# Tag group

A titled group of tags in insert, removable or count-trigger style. `DictionaryTagsCell` is the current app-screen caller of `TranscriberTagGroup` and uses its removable and count-trigger forms. Tier 1, a single component. Follows Untitled UI's Tags and the React Aria TagGroup contract.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | init |
| `tags` | `[Tag]` | - | The tags in reading order. | init |
| `onInsert` | `(Tag) -> Void` | - | Called when the reader inserts at the caret. | init |
| `style` | `TranscriberTagGroup.Style` | - | The style step the part takes. | init |
| `onRemove` | `((Tag) -> Void)?` | `nil` | Called when the reader removes the item. | init |
| `onAdd` | `(() -> Void)?` | `nil` | Called when the reader adds a tag. | init |
| `showsAdd` | `Bool` | `true` | Whether the trailing add button shows, used to hide it until the pointer or selection reaches the row. The button stays reachable by keyboard either way. | init |
| `visibleLimit` | `Int?` | `nil` | How many tags show before the overflow count, or nil to show them all. | init |
| `isOpen` | `Bool` | `false` | The count trigger style's open state: true while its panel shows. | init |
| `onOpen` | `() -> Void` | - | The count trigger style's action: opens the full tag names in the tags panel. | init |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: optional title, row of `TranscriberInsertTag` caps, optional trailing insert control, removable chips with an optional trailing add button, or one count trigger. Each tag is a small rounded chip with a glyph and label, at least the 22 point compact control height. An insert tag is a fixed pitch chip on `surfacePrimary` with a `surfaceBorder` hairline, its label in 11 point medium monospaced `textPrimary`, and an optional leading glyph. A removable tag is a neutral chip with its label in `metadata` `textSecondary`, and takes the focus ring inside its own chip while focused. The count trigger is one button labelled `3 tags` in `captionMedium` with a trailing chevron, on `surfacePrimary` at `cornerSmall` with a `surfaceBorder` hairline.

**Variants and sizes.** One axis, `style`, with `insert`, `removable` and `countTrigger`. In the insert style `tags` carries the ids, labels and optional symbols, and `onInsert` receives the chosen tag. In the removable style tags walk with the arrow keys, Delete removes them and `visibleLimit` folds the rest into the overflow count. `DictionaryListLogic.tagCell` keeps empty tags as chips. With `columnWidth` nil, three or more tags use `countButton`. With a measured `columnWidth`, nonempty tags use chips whenever `DictionaryTable.chipsWidth(tags) <= columnWidth`, including three or more tags. They use `countButton` only when that width is insufficient. The count trigger opens the full tag names in the shared Action panel through `onOpen`, so truncated chips never replace names.

**States.** Insert tags are plain Buttons with rest and custom hover feedback. Removable tags are focusable chips, not buttons. They have rest and focus-ring feedback. Delete removes them and VoiceOver offers a Remove action. The count trigger uses the shared quiet button style and its states.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `headline` | `fontSize 14 px, fontWeight 600` | The headline type role at 14 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `compactControlHeight` | `22 px` | The height of a compact control. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `TranscriberFormPartsMetrics.addTagSide` | `18` | The square of the button that adds a tag. |
| `TranscriberFormPartsMetrics.tagContentSpacing` | `TranscriberTheme.spacing3` | The spacing inside a tag between its glyph and label. |
| `TranscriberFormPartsMetrics.insertTagFontSize` | `TranscriberStep.text11` | The font size of an insert tag label. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Each insert tag is a native button labelled "Insert <tag>", with the tag's help as its hint. Removable tags move focus with Left and Right, remove with Delete and offer a VoiceOver remove action. The count trigger is one button labelled "3 tags" with the hint "Opens the full tag names", so Tab and VoiceOver reach the panel from the Tags cell. VoiceOver reads the group title then each tag. The insertion caret stays in the editor after insert.

**Usage.**

- Use the removable style for the Dictionary tags cell and any later tag set with an add button.
- Templates inserts placeholders through `TranscriberMenuTrigger` and `TemplateLayoutText.placeholderSection`. The insert form is unused by current app screens.
- Use the count trigger style when `DictionaryListLogic.tagCell` returns `countButton`.
- Use `TranscriberBadge` for a static tag and a filter chip for a toggled filter.
- Use `TranscriberActionPanel` with checkbox groups for a long multi-select list.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/dictionary-view.swift`: Dictionary screen, 4 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Tag group gallery](../../../../../assets/screenshots/components/dark/tag-group.png)

Swift: `TranscriberTagGroup(title:tags:onInsert:)`, `TranscriberTagGroup(title:tags:style:onRemove:onAdd:showsAdd:visibleLimit:)` or `TranscriberTagGroup(tags:onOpen:)` in `form-parts.swift`.

## Source

- [`form-parts.swift`](form-parts.swift)
