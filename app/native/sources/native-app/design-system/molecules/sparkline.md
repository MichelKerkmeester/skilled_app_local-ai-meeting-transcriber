# Sparkline

A small trend curve beside a figure. Tier 2, a behaviour model and a Root with named slots. Follows [Untitled UI's Line and bar charts](https://www.untitledui.com/react/components/charts) for the metric card sparkline and bklit's sparkline for the draw-on reveal, rounded line, area fade and hover dot.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `points` | `[TranscriberSparklinePoint]` | - | The points the chart draws. | stored property |
| `color` | `Color` | - | The colour the caller passes for the drawing. | stored property |
| `accessibilityLabel` | `String` | `"Trend"` | The spoken name for the part. | stored property |
| `restingIndex` | `Int?` | `nil` | A sample shown as hovered without a pointer, for a reference render of the tooltip. | stored property |
| `width` | `CGFloat` | `TranscriberChartMetrics.sparklineWidth` | The drawn width, the regular token unless a tight cell asks for the narrow one. | stored property |
| `tooltipSide` | `TranscriberSparklineTooltipSide` | `.above` | Below, for a figure whose label stands right over the line. | stored property |
| `straight` | `Bool` | `false` | Straight segments through the samples as they are, with no smoothing. | stored property |
| `showsArea` | `Bool` | `true` | False leaves the area under the line clear. | stored property |
| `fromZero` | `Bool` | `false` | From zero, so the line keeps the share of the peak each sample holds. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: the points, the line, the area fill, the hover crosshair, the hover dot and the tooltip. The line is the smoothed trend: each sample averaged with its neighbours, wider for a longer period, and joined by a curve that never rises above or dips below its samples. A week draws its own days. The line keeps `sparklineFloor` of the height free under its lowest point, so the area always shows. It draws in one categorical chart colour such as `chartCategory2`, the area fades from that colour at `sparklineFillOpacity` to clear, the crosshair uses `chartCrosshair` and the tooltip sits on `backgroundBase` with a `surfaceBorder` edge.

**Variants and sizes.** Axes: `tooltipSide` (`above`, `below`), with `above` as the default, and the straight form. A stat strip takes `below`, so the tooltip leaves its cell's label readable. The height is `sparklineHeight` and the width is `sparklineWidth` unless the caller passes one, as a stat strip does to give all its cells the same width. The colour is the caller's categorical chart role. The straight form draws each sample from zero with no fill and no smoothing, so a steady pace stands level instead of stretched between its lowest and highest samples.

**States.** Rest, the draw-on reveal over `sparklineDraw`, hover on a sample and Reduce Motion. Hovering pins the dot on the nearest sample and shows that day's own date and value in the tooltip. Where the line is smoothed, a second line names the window and its value, such as "7-day trend 1,540". Above, the tooltip stands clear of the plot. Below, it starts in the free room under the line, so it covers no sample. The tooltip slides inside the card that names itself `TranscriberChartTooltip.bounds`. Below, it also starts no further left than the line does, so near the start it grows to the right of its point instead of over the figure's words. Where the tooltip is wider than the room from the line to the card's edge, the edge wins. Leaving fades the tooltip. Reduce Motion shows the line at once and skips the spring.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing20` | `20 px` | A gap or inset of 20 points on the shared spacing scale. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberChartMetrics.sparklineWidth` | `Double(TranscriberChartMetrics.sparklineWidth)` | The sparkline width of a chart. |
| `TranscriberChartMetrics.sparklineFloor` | `Double(TranscriberChartMetrics.sparklineFloor)` | The sparkline floor of a chart. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `TranscriberChartMetrics.sparklineFillOpacity` | `Double(TranscriberChartMetrics.sparklineFillOpacity)` | The sparkline fill opacity of a chart. |
| `TranscriberChartMetrics.sparklineLineWidth` | `Double(TranscriberChartMetrics.sparklineLineWidth)` | The sparkline line width of a chart. |
| `chartCrosshair` | `#B4B4B5` | The crosshair that follows the pointer in a chart. |
| `opacityMedium` | `0.4` | A medium plain opacity step. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `TranscriberChartMetrics.sparklineDotSize` | `Double(TranscriberChartMetrics.sparklineDotSize)` | The sparkline dot size of a chart. |
| `TranscriberChartMetrics.sparklineHeight` | `Double(TranscriberChartMetrics.sparklineHeight)` | The sparkline height of a chart. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `sectionHeading` | `fontSize 11 px, fontWeight 600` | The sectionHeading type role at 11 points with semibold weight. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `TranscriberChartMetrics.tooltipCornerRadius` | `Double(TranscriberChartMetrics.tooltipCornerRadius)` | The tooltip corner radius of a chart. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** None, static content inside its stat cell. VoiceOver reads the trend label and the last sample's date and value. The figure beside it carries the number, so meaning never rests on the line alone.

**Usage.**

- Use it inside `TranscriberStatStrip` cells for a period trend under a total.
- Use `TranscriberBarChart` when the values themselves need axes and a tooltip per bar.
- A period with no activity passes no points, and the cell draws no line.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/molecules/stat-strip.swift`: Stat strip (design-system/molecules/stat-strip.md), 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Sparkline gallery](../../../../../assets/screenshots/components/dark/sparkline.png)

Swift: `TranscriberSparkline(points:color:accessibilityLabel:restingIndex:width:tooltipSide:straight:showsArea:fromZero:)` in `sparkline.swift`.

## Source

- [`sparkline.swift`](sparkline.swift)
