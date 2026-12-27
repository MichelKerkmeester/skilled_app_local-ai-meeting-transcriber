<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/molecules/model-uses.md -->
# Model uses

One list of every feature that shares a downloaded model file, with each state in words.

![Model uses gallery](model-uses.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberModelUseList` |
| Code | [`model-use-list.swift`](model-use-list.swift) |
| Follows | Models inspector shared download card |

## When to use it

### Use it for

- The Models inspector's shared download card, for every feature that reads the selected file.
- One row per feature in feature order.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Feature glyph | `glyphSmall`, 14 points, in `textSecondary`, in a 16 point column | No |
| Feature name | One line in `body`, 14 points regular, in `textPrimary` | No |
| Use state | The trailing state word in `caption`, 12 points regular | No |

- Each row fills the list width with `spacing8` vertical padding.
- A `listHairline`, 1 point, separates rows.
- A `spacing8` gap follows the glyph. A spacer precedes the state.
- The list takes the inspector's width and has no size variant.

## Variants

### Use state

| Value | Looks like | Use it for |
|---|---|---|
| `active` | `Active` in `successText` behind a 6 point `success` dot, `spacing4` before the word | A feature that uses the model now |
| `downloaded` | `Downloaded` in `textSecondary` | A downloaded model |
| `notDownloaded` | `Not downloaded` in `textTertiary` | A feature without the model |

- No state has a filled plate.

## States

- Rest only per row.
- A row with a selection action takes the shared quiet button's pressed and focus behaviour.
- The state word beside the glyph always carries the state, never hue alone.

## Keyboard and VoiceOver

### Keyboard

- Tab reaches an actionable row in list order. Return runs it.

### VoiceOver

- Each row reads the feature name and state word together, such as "Transcription, Active".
- An actionable row carries the hint "Switches the active feature".
- The glyph and dot are hidden from VoiceOver.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `uses` | `[Use]` | - | The model uses the list lays out. |
| `onSelect` | `((Use) -> Void)?` | `nil` | Runs when a row is activated, so a use can switch the active feature from its own row. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 14 tokens</b></summary>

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

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Models screen: `models-view.swift`

### Other files

- Models list layout file: `models-list-layout.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Never copy a feature-use row into a screen-private list.
