# Donut chart

A donut of shares with its legend. Tier 2, a behaviour model and a Root with named slots. Follows [Untitled UI's Pie charts](https://www.untitledui.com/react/components/charts) for the ring, centre figure and legend rows and bklit's pie chart for the clockwise sweep, tick ring and hover growth.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `slices` | `[TranscriberDonutSlice]` | - | The slices the donut draws. | init |
| `caption` | `String` | - | The centre caption at rest, such as "Meetings". | init |
| `narrow` | `Bool` | `false` | Whether the part takes its narrow form. | init |
| `stacked` | `Bool` | `false` | The legend under the donut, for a card too tight to hold them side by side. | init |
| `restingHighlight` | `String?` | `nil` | A slice shown as hovered without a pointer, for a reference render of the highlight. | init |
| `footer` | `Footer?` | - | An action that belongs to the chart. Beside the legend it stands under the ring and ends on the line of the legend's last row, so it adds no row to a card. Stacked, it follows the legend. | init |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: the tick ring, the slices, the centre figure and caption, the legend rows with dot, label, count and share, and an optional footer for an action that belongs to the chart. Side by side, the footer stands under the ring and ends on the bottom of the legend's last row, so it adds no row to a card. A legend at its own pitch spreads its rows where the ring's column is the taller one. Stacked, the footer follows the legend. The legend is at most 300 points wide, so a figure stays near its name in a wide card. Slices draw the categorical roles `chartCategory1` to `chartCategory6` in breakdown order, with `chartCategoryRest` for the folded remainder. The tick ring uses `chartGrid`.

**Variants and sizes.** No variant axis. The `narrow` flag swaps the `donutSize` ring for the `donutSizeNarrow` ring in a narrow window, and the `stacked` flag sets the legend under the ring in a card too tight to hold them side by side. The ring is `donutThickness` wide with a `donutSliceGap` between slices.

**States.** Rest, the sweep reveal over `pieTick`, hover on a slice or its legend row and Reduce Motion. Hovering grows that slice by `donutHoverGrowth`, dims every other slice and every other legend row to `dimmedOpacity` and names the slice and its count in the centre. Reduce Motion shows the slices at once and skips the growth.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `TranscriberChartMetrics.donutSliceGap` | `Double(TranscriberChartMetrics.donutSliceGap)` | The donut slice gap of a chart. |
| `TranscriberChartMetrics.dimmedOpacity` | `Double(TranscriberChartMetrics.dimmedOpacity)` | The dimmed opacity of a chart. |
| `TranscriberChartMetrics.donutSizeNarrow` | `Double(TranscriberChartMetrics.donutSizeNarrow)` | The donut size narrow of a chart. |
| `TranscriberChartMetrics.donutSize` | `Double(TranscriberChartMetrics.donutSize)` | The donut size of a chart. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `TranscriberChartMetrics.donutThickness` | `Double(TranscriberChartMetrics.donutThickness)` | The donut thickness of a chart. |
| `TranscriberChartMetrics.donutHoverGrowth` | `Double(TranscriberChartMetrics.donutHoverGrowth)` | The donut hover growth of a chart. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `chartGrid` | `#24201E` | Grid lines inside a chart frame. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `TranscriberChartMetrics.gridDashOn` | `Double(TranscriberChartMetrics.gridDashOn)` | The grid dash on of a chart. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `title1` | `fontSize 24 px, fontWeight 500` | The title1 type role at 24 points with medium weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberChartMetrics.legendDotSize` | `Double(TranscriberChartMetrics.legendDotSize)` | The legend dot size of a chart. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing32` | `32 px` | A gap or inset of 32 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `TranscriberDonutLegendMetrics.maxWidth` | `rem(300)` | The most width a donut legend takes. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The ring is one element that reads its caption and every slice with its count. Each legend row reads its label, count and share in words, so no slice relies on its hue.

**Usage.**

- Use it for Meetings by type on Insights and any later breakdown of five or six shares.
- Use the list row meters for a ranked breakdown with many rows, such as Dictations by app.
- Keep angles, hit testing, shares and dimming in `TranscriberDonutLogic`.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Donut chart gallery](../../../../../assets/screenshots/components/dark/donut-chart.png)

Swift: `TranscriberDonutChart(slices:caption:narrow:stacked:restingHighlight:footer:)` in `design-system/organisms/donut-chart.swift`.

## Source

- [`donut-chart.swift`](donut-chart.swift)
