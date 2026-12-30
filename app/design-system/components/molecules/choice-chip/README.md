# Choice chip

One choice out of a row of filters or values, such as a dictionary word category.

![Choice chip gallery](choice-chip.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberChoiceChip` |
| Code | [`choice-chip.swift`](../../../../native/sources/native-app/design-system/molecules/choice-chip.swift) |
| Based on | [Untitled UI tags](https://www.untitledui.com/react/components/tags) |
| Made for this app | Filter chips with their count in one box. A row of one choice is one stop that arrows walk. |

## When to use it

### Use it for

- A short set of filters or values that are all worth seeing.
- One choice in a row of choices, with its chosen state shown.

### Use something else

- A mode switch that changes the whole page: [Segmented control](../segmented-control/README.md).
- A value that opens a menu: [Scope chip](../scope-chip/README.md).
- A chip that stands beside a field or a button takes `size: .regular`, so the row has one height.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Leading symbol | A glyph before the title at `glyphSmall`, 14 points | Yes |
| Title | One line of text at 13 points medium | Yes, when `symbol` is set |
| Symbol | A glyph after the title at `glyphSmall`, 14 points | Yes |

- The chip has a `cornerTag` corner and a `hairline` edge.
- Padding is `spacing10`, 10 points, at the sides and the height is the compact control size, 22 points.
- The chip is as wide as its words.
- The leading symbol sits before the title and the symbol after it, both hidden from VoiceOver. A month trigger takes both, as the Timeline chips row does.
- A chip with an empty title draws its glyph alone and takes its name from `spokenTitle`.

## States

| State | What changes |
|---|---|
| Rest | A clear face behind `surfaceBorder` with `textRow` text |
| Hover | An unchosen chip fills `backgroundHover` |
| Chosen | The chip fills `surfaceSelected` behind `borderStrong` with `textPrimary` text |
| Focused | The shared focus ring around the chip |

- One chip of a row is chosen. A chip that is not chosen is gray, and a count stands in its own small box.
- `gap` takes the room between two chips of a row. Each chip clicks over half of it, so no click falls between them.

## Keyboard and VoiceOver

### Keyboard

- The chip is a button that Tab reaches and Space runs.
- A row of one choice takes `transcriberChoiceRow` and is one stop. Arrows, Home and End move the choice.
- A chip in that row that is not a choice takes `transcriberOwnStop`.

### VoiceOver

- VoiceOver reads `spokenTitle`, or the title when none is given.
- VoiceOver says which chip is selected.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `leadingSymbol` | `TranscriberPhosphorName?` | `nil` | The glyph before the title, when the value belongs to a kind. |
| `symbol` | `TranscriberPhosphorName?` | `nil` | The glyph the part draws. |
| `isChosen` | `Bool` | `false` | Whether the chip stands chosen. |
| `spokenTitle` | `String?` | `nil` | The spoken title, when it differs from the drawn label. |
| `count` | `Int?` | `nil` | How many things the choice holds, drawn in its own small box. |
| `gap` | `CGFloat` | `0` | The room between this chip and its neighbours in plain points. Its click area takes half of it on every side, so the areas of a row or a wrapped block touch. |
| `size` | `TranscriberControlSize` | `.compact` | Regular beside a field or a button of that height. |
| `action` | `() -> Void` | - | Called when the action runs. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 15 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `cornerTagCount` | `3 px` | The corner of the count inside a chip. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `cornerTag` | `6 px` | The corner of a tag and a filter chip. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`
- Dictionary review screen: `dictionary-review-view.swift`
- Dictionary screen: `dictionary-view.swift`
- Dictionary word detail screen: `dictionary-word-detail-view.swift`
- Person card screen: `person-card-view.swift`
- Shortcuts screen: `shortcuts-view.swift`

### Other files

- Global search panel file: `global-search-panel.swift`
<!-- component-pages:where-used:end -->
