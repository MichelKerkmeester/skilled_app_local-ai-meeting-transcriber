# Choice chip

One choice out of a row of filters or values, such as the category of a dictionary word. Tier 1, a single component. Follows [Untitled UI's Tags](https://www.untitledui.com/react/components/tags) for a small rounded choice with its own chosen state.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | stored property |
| `symbol` | `TranscriberPhosphorName?` | `nil` | The glyph the part draws. | stored property |
| `isChosen` | `Bool` | `false` | Whether the chip stands chosen. | stored property |
| `spokenTitle` | `String?` | `nil` | The spoken title, when it differs from the drawn label. | stored property |
| `action` | `() -> Void` | - | Called when the action runs. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** A one-line `title` and an optional `symbol` after it, in a capsule with a hairline edge. A chip with an empty title draws its glyph alone and takes its name from `spokenTitle`. The chosen chip fills with `surfaceSelected` behind a `borderStrong` edge and the others stay clear behind `surfaceBorder`.

**Variants and sizes.** No variant axis. The height is the compact control size, 22 points, and the chip is as wide as its words.

**States.** Rest, hover, chosen and keyboard focus. One chip of a row is chosen, which fills it with `surfaceSelected`, and hover fills an unchosen chip with `backgroundHover`. Keyboard focus draws the shared focus ring around the capsule.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The chip is a button that Tab reaches and Space runs. VoiceOver reads `spokenTitle`, or the title when none is given, and says which chip is selected.

**Usage.**

- Use a row of chips for a short set of filters or values that are all worth seeing.
- Use `TranscriberSegmentedControl` for a mode switch that changes the whole page.
- Use `TranscriberScopeChipLabel` for a value that opens a menu.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 2 mentions.
- `app/native/sources/native-app/dictionary-review-view.swift`: Dictionary review screen, 1 mention.
- `app/native/sources/native-app/dictionary-view.swift`: Dictionary screen, 2 mentions.
- `app/native/sources/native-app/dictionary-word-detail-view.swift`: Dictionary word detail screen, 4 mentions.
- `app/native/sources/native-app/shortcuts-view.swift`: Shortcuts screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Choice chip gallery](../../../../../assets/screenshots/components/dark/choice-chip.png)

Swift: `TranscriberChoiceChip(title:symbol:isChosen:spokenTitle:action:)` in `choice-chip.swift`.

## Source

- [`choice-chip.swift`](choice-chip.swift)
