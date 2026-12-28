# Choice chip

One choice out of a row of filters or values, such as a dictionary word category.

![Choice chip gallery](choice-chip.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberChoiceChip` |
| Code | [`choice-chip.swift`](../../../../native/sources/native-app/design-system/molecules/choice-chip.swift) |
| Follows | Untitled UI's Tags for a small rounded choice with its own chosen state |

## When to use it

### Use it for

- A short set of filters or values that are all worth seeing.
- One choice in a row of choices, with its chosen state shown.

### Use something else

- A mode switch that changes the whole page: [Segmented control](../segmented-control/README.md).
- A value that opens a menu: [Scope chip](../scope-chip/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Leading symbol | A glyph before the title at `glyphSmall`, 14 points | Yes |
| Title | One line of text at 12 points medium | Yes, when `symbol` is set |
| Symbol | A glyph after the title at `glyphSmall`, 14 points | Yes |

- The chip is a capsule with a `hairline` edge.
- Padding is `spacing10`, 10 points, at the sides and the height is the compact control size, 22 points.
- The chip is as wide as its words.
- The leading symbol sits before the title and the symbol after it, both hidden from VoiceOver. A month trigger takes both, as the Timeline chips row does.
- A chip with an empty title draws its glyph alone and takes its name from `spokenTitle`.

## States

| State | What changes |
|---|---|
| Rest | A clear capsule behind `surfaceBorder` with `textSecondary` text |
| Hover | An unchosen chip fills `backgroundHover` |
| Chosen | The chip fills `surfaceSelected` behind `borderStrong` with `textPrimary` text |
| Focused | The shared focus ring around the capsule |

- One chip of a row is chosen.

## Keyboard and VoiceOver

### Keyboard

- The chip is a button that Tab reaches and Space runs.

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
| `action` | `() -> Void` | - | Called when the action runs. |
<!-- component-pages:properties:end -->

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
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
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
<!-- component-pages:where-used:end -->
