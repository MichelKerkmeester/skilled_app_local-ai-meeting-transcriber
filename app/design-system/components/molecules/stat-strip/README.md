<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/molecules/stat-strip.md -->
# Stat strip

One raised card of totals: equal cells, or a span name above its figures.

![Stat strip gallery](stat-strip.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberStatStrip` |
| Code | [`stat-strip.swift`](stat-strip.swift) |
| Follows | Untitled UI's metric cards for label, value, caption and trend rhythm |

## When to use it

### Use it for

- Period totals and the lifetime All time card on Insights.
- A card of equal cells or an inline titled row.

### Use something else

- A free-form panel: `TranscriberCard`.
- A ranked breakdown: `TranscriberListRow`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Items | Label, value, caption and an optional trend | No |
| Glyph | A leading item glyph at `glyphSmall` | Yes |
| Trend | A `TranscriberSparkline` at the trailing edge in `trendColor` | Yes |
| Title | The inline span name, such as All time | Yes |
| Title glyph | A leading glyph beside the inline title | Yes |

- A trend takes the glyph's place. Glyphs show in every cell or in none.
- A cell without a trend stands bare beside cells that draw one. `showsIcons` false removes every glyph.
- The card is `backgroundRaised` with a `surfaceBorder` hairline at `cornerLarge` and `listBorder` dividers.
- Leading glyphs show at `regular` size only.
- A trend draws straight from zero with no fill, so a steady figure stands level.
- Every cell keeps the 12 point card inset.

## Variants

### Size

| Value | Looks like | Use it for |
|---|---|---|
| `regular` | 116 point cells with `title1` values, `calloutMedium` labels, `captionMedium` captions and glyphs | A totals card |
| `compact` | Regular metrics without glyphs. Four cells with trends take two rows of two | A narrow page |
| `dense` | 85 point cells with label, figure and caption close together | A page that packs its first screen |

### Layout

| Value | Looks like | Use it for |
|---|---|---|
| `cells` | One raised card of equal columns with `listBorder` dividers. Stacked cells grow to fit | Period totals |
| `inline` | Span title on its own line, then equal columns of `bodyMedium` values, four at `regular`, two otherwise. Content height plus padding | A titled span such as All time |

## States

| State | What changes |
|---|---|
| Rest | Cells show labels, values, captions and trends |
| Trend hover | The dot and tooltip open below the line, inside the card and clear of the label |
| Value change | The value rolls with a numeric text transition |

## Behaviour

### Narrow strips

- All trends share one width, `sparklineWidth` or `sparklineWidthNarrow`, the widest the tightest cell has room for.
- Where neither fits beside a whole figure, the label takes its own line across the cell.
- The narrow trend then stands beside the value only, with the caption under both.
- A strip too narrow even for that drops the trends together before a label is cut. It then takes fewer columns down to one.
- At one column it tries the narrow trend again before dropping trends for good.

### Inline layout

- Where a figure and its words do not fit side by side, the columns stay and the figure stands over its words.

## Keyboard and VoiceOver

### Keyboard

- None. The strip is static content.

### VoiceOver

- Each cell reads its label, value and caption in order. The inline card combines.
- A trend reads as its own element with its label and last sample.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `items` | `[TranscriberStatStripItem]` | - | The figures the strip lays out. |
| `size` | `TranscriberStatStrip.Size` | `.regular` | The size step the part takes. |
| `layout` | `TranscriberStatStrip.Layout` | `.cells` | The layout form the part takes. |
| `title` | `String?` | `nil` | The span name of the inline layout, such as All time, with its optional leading glyph. |
| `titleSymbol` | `TranscriberPhosphorName?` | `nil` | The glyph beside the strip title, when one stands. |
| `accessibilityLabel` | `String` | `"Totals"` | The spoken name for the part. |
| `restingTrend` | `(id: String, index: Int)?` | `nil` | The trend sample a reference render shows as hovered: the item and its sample index. |
| `showsIcons` | `Bool` | `true` | False on a strip whose labels stand alone in every cell, with or without trend lines. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 34 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `chartSeries` | `#E6E6E6` | The neutral series colour of a chart. |
| `cornerLarge` | `16 px` | The corner of a card. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `TranscriberChartMetrics.sparklineWidth` | `Double(TranscriberChartMetrics.sparklineWidth)` | The sparkline width of a chart. |
| `TranscriberChartMetrics.sparklineWidthNarrow` | `Double(TranscriberChartMetrics.sparklineWidthNarrow)` | The sparkline width narrow of a chart. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `TranscriberStatStripMetrics.dividerWidth` | `rem(1)` | The width of a stat strip cell divider. |
| `TranscriberStatStripMetrics.cardPadding` | `TranscriberTheme.spacing12` | The one card inset, on every side of a cell and of the inline card. |
| `TranscriberStatStripMetrics.compactGap` | `TranscriberTheme.spacing6` | The gap between compact stat strip cells. |
| `TranscriberStatStripMetrics.denseGap` | `TranscriberTheme.spacing2` | The gap between dense stat strip cells. |
| `TranscriberStatStripMetrics.regularGap` | `TranscriberTheme.spacing8` | The gap between regular stat strip cells. |
| `TranscriberStatStripMetrics.compactCellsHeight` | `cellsHeight` | The height of the compact stat strip cell rows. |
| `TranscriberStatStripMetrics.denseCellsHeight` | `rem(85)` | The drawn dense card: label, figure and caption close together. |
| `TranscriberStatStripMetrics.cellsHeight` | `rem(116)` | Label, figure and caption between two card insets. |
| `TranscriberStatStripMetrics.inlineItemGap` | `TranscriberTheme.spacing8` | The gap between inline stat strip items. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `TranscriberChartMetrics.sparklineHeight` | `Double(TranscriberChartMetrics.sparklineHeight)` | The sparkline height of a chart. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `title1` | `fontSize 24 px, fontWeight 500` | The title1 type role at 24 points with medium weight. |
| `TranscriberStatStripMetrics.valueTracking` | `-0.8` | The tracking of a stat strip value. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `paneTitle` | `fontSize 15 px, fontWeight 600` | The paneTitle type role at 15 points with semibold weight. |
| `bodyMedium` | `fontSize 14 px, fontWeight 500` | The bodyMedium type role at 14 points with medium weight. |
| `TranscriberStatStripMetrics.radius` | `TranscriberTheme.cornerLarge` | The corner radius of the stat strip card. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Insights screen: `insights-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Pass formatted values, captions and trend points from the page's logic rather than formatting inside the strip.
- The strip reports its columns through `TranscriberStatStripColumnsKey`, so a loading state can draw matching shapes over a hidden strip.
