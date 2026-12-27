# Model uses

The one list of every feature sharing a downloaded model file: one row per use with its glyph, its name and its state in words. Tier 1, a single component over a pure use list. Follows the Models inspector's shared download card, where a file that serves several tasks names all of them before anyone switches or removes it.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `uses` | `[Use]` | - | The model uses the list lays out. | stored property |
| `onSelect` | `((Use) -> Void)?` | `nil` | Runs when a row is activated, so a use can switch the active feature from its own row. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Rows of three slots in drawing order: the `feature glyph` in `textSecondary` at `glyphSmall`, the `feature name` in `body` `textPrimary`, and the `use state` trailing. An active use reads `Active` in plain `caption` `successText` behind a 6 point `success` dot, as a Models row does, a downloaded use reads `Downloaded` in `caption` `textSecondary`, and an absent use reads `Not downloaded` in `caption` `textTertiary`. Hairline rules in `listHairline` separate the rows.

**Variants and sizes.** One axis, `use state`, with `active`, `downloaded` and `notDownloaded`. The list takes the inspector's width and draws one row per use in feature order. It has no size variant.

**States.** Rest only per row. A row with a selection action takes the shared plain button pressed and focus behaviour. The state is always written in words beside the glyph, so a reader never tells the states apart by hue alone.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `body` | `fontSize 14 px, fontWeight 400` | The body type role at 14 points with regular weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `success` | `#59D499` | A finished, connected or installed state and a switch that is on. |
| `ModelUseListMetrics.statusDot` | `6` | The side of the status dot beside a model use. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `successText` | `#59D499` | Success status labels, legible on cards and success tints. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Each row is one accessibility element reading the feature name and its state word together, with the row's own switch hint when it can be activated. The decorative glyph is hidden. Tab reaches an actionable row in list order and Return runs it.

**Usage.**

- Use `TranscriberModelUseList` in the Models inspector's shared download card for every feature that reads the selected file.
- Write every state as plain text, with the dot on `Active` only and no filled plate.
- Never copy a feature-use row into a screen-private list.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/models-list-layout.swift`: Models list layout file, 10 mentions.
- `app/native/sources/native-app/models-view.swift`: Models screen, 2 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Model uses gallery](../../../../../assets/screenshots/components/dark/model-uses.png)

Swift: `TranscriberModelUseList` in `design-system/molecules/model-use-list.swift`.

## Source

- [`model-use-list.swift`](model-use-list.swift)
