# Sparkline

A small trend curve beside a figure, with a tooltip for its samples.

![Sparkline gallery](sparkline.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberSparkline` |
| Code | [`sparkline.swift`](../../../../native/sources/native-app/design-system/molecules/sparkline.swift) |
| Based on | [Untitled UI line and bar charts](https://www.untitledui.com/react/components/line-bar-charts), with bklit sparkline |
| Made for this app | A trend inside a table cell with a tooltip. |

## When to use it

### Use it for

- A period trend under a total in `TranscriberStatStrip` cells.

### Use something else

- Axes and a tooltip per bar: `TranscriberBarChart`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Points | Time-series samples with a value and label | No |
| Line | The smoothed trend or straight segments | No |
| Area fill | A gradient fade under the line | Yes |
| Crosshair | A vertical rule in `chartCrosshair` at the hovered sample | Yes |
| Hover dot | A dot pinned to the hovered sample | Yes |
| Tooltip | The sample's date, value and optional trend line | Yes |

- The smoothed line averages each sample with its neighbours, wider for a longer period. A curve joins them without rising above or dipping below a sample.
- A week draws its own days.
- The line keeps `sparklineFloor` free under its lowest point, so the area always shows.
- One categorical chart colour draws the line, such as `chartCategory2`.
- The area fades from that colour at `sparklineFillOpacity` to clear.
- The tooltip sits on `backgroundBase` with a `surfaceBorder` edge.
- The plot is `sparklineHeight` high and `sparklineWidth` wide unless the caller passes one.

## States

| State | What changes |
|---|---|
| Reveal | First show draws the line in from the left over `sparklineDraw` |
| Hover | The dot pins to the nearest sample and the tooltip fades in |
| Leaving | The tooltip fades out |
| Reduce Motion | The line shows at once and skips the spring |

## Behaviour

### Tooltip side

| Value | Tooltip opens | Use it for |
|---|---|---|
| `above` | Above the line, clear of the plot | The default |
| `below` | Below the line in the free room under it, so it covers no sample | A figure whose label stands right over the line, such as a stat strip cell |

- Hovering shows that day's own date and value on the nearest sample.
- On a smoothed line a second tooltip line names the window and value, such as `7-day trend 1,540`.
- The tooltip slides inside the card that names itself `TranscriberChartTooltip.bounds`.
- Below, it starts no further left than the line, so near the start it grows right, not over the figure words.
- Where it is wider than the room to the card edge, the edge wins.

### Shape and fill

| Setting | What it does |
|---|---|
| `straight` | Straight segments through the samples |
| `fromZero` | Keeps each sample's share of the peak, so a steady series stands level |
| `showsArea` | False leaves the area under the line clear |

- A stat strip passes `straight: true`, `showsArea: false` and `fromZero: true` for its trends.

### Empty periods

- A period with no activity passes no points, and the cell draws no line.

## Keyboard and VoiceOver

### Keyboard

- None. Static content inside its cell.

### VoiceOver

- VoiceOver reads the trend label and the last sample's date and value.
- The figure beside it carries the number, so meaning never rests on the line alone.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `points` | `[TranscriberSparklinePoint]` | - | The points the chart draws. |
| `color` | `Color` | - | The colour the caller passes for the drawing. |
| `accessibilityLabel` | `String` | `"Trend"` | The spoken name for the part. |
| `restingIndex` | `Int?` | `nil` | A sample shown as hovered without a pointer, for a reference render of the tooltip. |
| `width` | `CGFloat` | `TranscriberChartMetrics.sparklineWidth` | The drawn width, the regular token unless a tight cell asks for the narrow one. |
| `height` | `CGFloat` | `TranscriberChartMetrics.sparklineHeight` | The drawn height, the regular token unless a tight cell asks for a shorter plot. |
| `tooltipSide` | `TranscriberSparklineTooltipSide` | `.above` | Below, for a figure whose label stands right over the line. |
| `straight` | `Bool` | `false` | Straight segments through the samples as they are, with no smoothing. |
| `showsArea` | `Bool` | `true` | False leaves the area under the line clear. |
| `fromZero` | `Bool` | `false` | From zero, so the line keeps the share of the peak each sample holds. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 21 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing20` | `20 px` | A gap or inset of 20 points on the shared spacing scale. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberChartMetrics.sparklineWidth` | `Double(TranscriberChartMetrics.sparklineWidth)` | The sparkline width of a chart. |
| `TranscriberChartMetrics.sparklineHeight` | `Double(TranscriberChartMetrics.sparklineHeight)` | The sparkline height of a chart. |
| `TranscriberChartMetrics.sparklineFloor` | `0.4` | The share of the height kept free under the lowest point of a sparkline. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `TranscriberChartMetrics.sparklineFillOpacity` | `0.28` | The sparkline fill opacity of a chart. |
| `TranscriberChartMetrics.sparklineLineWidth` | `Double(TranscriberChartMetrics.sparklineLineWidth)` | The sparkline line width of a chart. |
| `chartCrosshair` | `#9C9C9D` | The crosshair that follows the pointer in a chart. |
| `opacityMedium` | `0.4` | A medium plain opacity step. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `TranscriberChartMetrics.sparklineDotSize` | `Double(TranscriberChartMetrics.sparklineDotSize)` | The sparkline dot size of a chart. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `sectionHeading` | `fontSize 13 px, fontWeight 600` | The sectionHeading type role at 13 points with semibold weight. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `TranscriberChartMetrics.tooltipCornerRadius` | `Double(TranscriberChartMetrics.tooltipCornerRadius)` | The tooltip corner radius of a chart. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Insights screen: `insights-view.swift`

### Parts

- [Stat strip](../stat-strip/README.md)
<!-- component-pages:where-used:end -->
