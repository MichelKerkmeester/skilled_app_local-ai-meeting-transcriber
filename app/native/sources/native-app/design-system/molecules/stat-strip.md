# Stat strip

One raised card of totals: four equal cells, or a span name above its figures in the same columns. Tier 1, a single component. Follows [Untitled UI's metric cards](https://www.untitledui.com/react/components/metric-card) for the label, value, caption and trend rhythm.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `items` | `[TranscriberStatStripItem]` | - | The figures the strip lays out. | stored property |
| `size` | `TranscriberStatStrip.Size` | `.regular` | The size step the part takes. | stored property |
| `layout` | `TranscriberStatStrip.Layout` | `.cells` | The layout form the part takes. | stored property |
| `title` | `String?` | `nil` | The span name of the inline layout, such as All time, with its optional leading glyph. | stored property |
| `titleSymbol` | `TranscriberPhosphorName?` | `nil` | The glyph beside the strip title, when one stands. | stored property |
| `accessibilityLabel` | `String` | `"Totals"` | The spoken name for the part. | stored property |
| `restingTrend` | `(id: String, index: Int)?` | `nil` | The trend sample a reference render shows as hovered: the item and its sample index. | stored property |
| `showsIcons` | `Bool` | `true` | False on a strip whose labels stand alone in every cell, with or without trend lines. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: the items with an optional leading glyph, label, value, caption and trend, plus a title and glyph for the inline layout. A trend draws a `TranscriberSparkline` at the trailing edge in its item's `trendColor` and takes the place of the glyph. The strip shows glyphs in every cell or in none, so a cell without a trend stands bare beside cells that draw one. `showsIcons` false leaves the glyph out of every cell, for a strip whose labels stand alone. The card uses `backgroundRaised` with a `surfaceBorder` hairline at `cornerLarge` and a `listBorder` divider between cells.

**Variants and sizes.** Axes: `size` (`regular`, `compact`, `dense`) and `layout` (`cells`, `inline`). A non-stacked single-row cells strip is 116 points high with a 12 point inset, `title1` values, `calloutMedium` labels and `captionMedium` captions. The `dense` size is 85 points high with the label, figure and caption close together, for a page that packs its first screen. Other sizes keep their height. Its trends draw straight from zero with no fill, so a steady figure stands level. Stacked cells grow to fit their rows and padding. Inline values use `bodyMedium` and the inline card takes its content height plus its vertical padding. `compact` arranges them for a narrow page. Compact cells with trends take two rows of two, so a narrow window keeps every line. All trends in a strip share one width, `sparklineWidth` or `sparklineWidthNarrow`, the widest the tightest cell has room for, where neither fits beside a whole figure, the label takes a line of its own across the cell, the `sparklineWidthNarrow` trend stands beside the value only and the caption runs under both, in a card of the same height. A strip too narrow even for that drops the trends together before a label is cut, then takes fewer columns, down to one. Every cell keeps the card inset on both sides. The inline layout puts its title on a line of its own and the figures in equal columns, four at `regular` and two at `compact`, so they share the text lines of a cells strip above. Where a figure and its words do not fit a column side by side, the two columns stay and the figure stands over its words. The strip reports the columns it chose through `TranscriberStatStripColumnsKey`, so a loading state can draw its shapes in the same columns over a hidden strip.

**States.** Rest, and a trend's hover with its tooltip, which opens below the line so the cell's label stays readable and stays inside the card. Values roll with `contentTransition(.numericText())` when the period changes.

## Tokens

<!-- component-pages:tokens:start -->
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
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Static content. Each cell reads its label, value and caption in order and the inline card combines.

**Usage.**

- Use it for the period totals and the lifetime All time card on Insights.
- Use `TranscriberCard` for a free-form panel and `TranscriberListRow` for a ranked breakdown.
- Pass formatted values, captions and trend points from the page's logic rather than formatting inside the strip.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 2 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Stat strip gallery](../../../../../assets/screenshots/components/dark/stat-strip.png)

Swift: `TranscriberStatStrip(items:size:layout:title:titleSymbol:accessibilityLabel:restingTrend:showsIcons:)` in `stat-strip.swift`.

## Source

- [`stat-strip.swift`](stat-strip.swift)
