# Skeleton row

Loading rows that hold the place of list rows until their content arrives, so nothing jumps when it does. Tier 1, a single component.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `count` | `-` | `4` | The count shown beside the part, when one stands. | stored property |
| `height` | `TranscriberSkeletonRows.Height` | `.single` | The height in points the caller passes. | stored property |
| `label` | `String` | `"Loading"` | What VoiceOver reads for the whole block. | stored property |
| `controls` | `TranscriberSkeletonRows.Controls?` | `nil` | The control parts of a row that carries its own controls, when one stands. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Each row holds a glyph block, a title bar and a trailing bar on the edges and heights of the row it stands in for. All blocks appear together and sweep together. A row that carries its own controls passes `controls`: a plate, a rule and two lines, then one bar for each thing at the far end, which go under the lines where the row itself would wrap. Rows after the first take a `listHairline` rule above them.

**Variants and sizes.** One axis, `height`, with `single` at 36 points for a plain list row and `double` at 44 points for a row with faces or a second line. `count` sets how many rows stand, four by default. Title bars mix their widths so the bars do not read as a table.

**States.** Rest only, sweeping while the content loads. Reduce Motion stills the sweep through the shared shimmer blocks.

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

**Keyboard and accessibility.** VoiceOver hears the whole block once, under its `label`, and never the bars. The blocks themselves are hidden from accessibility.

**Usage.**

- Use it as the loading stand-in for list rows of a known layout.
- Pass `controls` for a row that carries its own controls, with a `caption` in place of the first row's title bar for a wait that says what it waits for.
- Use `TranscriberProgressBar` when a known fraction of work is done.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/calendar-integration-views.swift`: Calendar integration views file, 2 mentions.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Skeleton row gallery](../../../../../assets/screenshots/components/dark/skeleton-row.png)

Swift: `TranscriberSkeletonRows(count:height:label:controls:)` in `skeleton-row.swift`.

## Source

- [`skeleton-row.swift`](skeleton-row.swift)
