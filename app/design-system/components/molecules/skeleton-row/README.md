<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/molecules/skeleton-row.md -->
# Skeleton row

Loading rows that hold the place of list rows until their content arrives, so nothing jumps.

![Skeleton row gallery](skeleton-row.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberSkeletonRows` |
| Code | [`skeleton-row.swift`](skeleton-row.swift) |
| Follows | Own design |

## When to use it

### Use it for

- The loading stand-in for list rows of a known layout.
- A row with its own controls passes `controls`: a plate, a rule and title bars, then one bar per trailing control.
- A wait that says what it waits for: pass `controls.caption` in place of the first row's title bar.

### Use something else

- A known fraction of work done: `TranscriberProgressBar`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Glyph block | A 16 point square at the leading edge | No |
| Title bar | A 10 point bar with a mixed width | No |
| Trailing bar | A 44 by 10 point bar at the trailing edge | No |

- `count` sets how many rows stand, four by default.
- All blocks appear together and sweep together.
- Title bar widths mix so the bars do not read as a table.
- A `double` row adds a 120 by 8 point second line under the title bar.
- With `controls`, the trailing bars wrap under the plate, rule and title bars where the row would wrap.
- Rows after the first take a `listHairline` above them only in the `controls` form.

## Variants

### Height

| Value | Looks like | Use it for |
|---|---|---|
| `single` | A 36 point row | A plain list row |
| `double` | A 44 point row | A row with faces or a second line |

## States

- Rest only, sweeping while the content loads.
- Reduce Motion stills the sweep through the shared shimmer blocks.

## Keyboard and VoiceOver

### Keyboard

- None. A skeleton row is not a control.

### VoiceOver

- VoiceOver hears the whole block once, under `label`, and never the bars.
- The blocks themselves are hidden from accessibility.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `count` | `-` | `4` | How many rows stand. |
| `height` | `TranscriberSkeletonRows.Height` | `.single` | The height in points the caller passes. |
| `label` | `String` | `"Loading"` | What VoiceOver reads for the whole block. |
| `controls` | `TranscriberSkeletonRows.Controls?` | `nil` | The control parts of a row that carries its own controls, when one stands. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`

### Other files

- Calendar integration views file: `calendar-integration-views.swift`
<!-- component-pages:where-used:end -->
