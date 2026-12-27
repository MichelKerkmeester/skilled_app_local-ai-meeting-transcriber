# Bar chart

The shared vertical bar chart for a measure over time. Tier 2, a behaviour model and a Root with named slots. Follows [Untitled UI's Bar charts](https://www.untitledui.com/react/components/charts) for the plot, axis labels and value rhythm and bklit's chart chrome and motion for the dashed grid, crosshair, reveal stagger and range morph.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `points` | `[TranscriberBarChartPoint]` | - | The points the chart draws. | stored property |
| `plotHeight` | `CGFloat` | `TranscriberChartMetrics.plotHeight` | The height of the plot area in points. | stored property |
| `intervals` | `Int` | `3` | The axis intervals the chart draws. | stored property |
| `accessibilityLabel` | `String` | `"Bar chart"` | The spoken name for the part. | stored property |
| `emptyMessage` | `String` | `"No activity in this period yet."` | The words shown when there is nothing to show. | stored property |
| `unitName` | `String` | `"words"` | The unit name the chart speaks for its values. | stored property |
| `ramp` | `TranscriberBarChartRamp` | `.heat` | The colour ramp the bars climb. | stored property |
| `showsAxis` | `Bool` | `true` | False leaves out the grid and its value labels, for a card whose footer and tooltip name the figures. | stored property |
| `pinned` | `Binding<Date?>?` | `nil` | The day a press keeps open after the pointer leaves. Nil leaves the bars unpressable. | stored property |
| `restingIndex` | `Int?` | `nil` | A bar the render harness shows hovered, since a screenshot cannot move the pointer. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: the points, the plot height, the dashed horizontal grid with y-axis labels, the bars, the active crosshair, series dot, date pill and tooltip, the x-axis ticks and the empty sentence. Each bar fills with a gradient from its colour to `barGradientFloor` at the base. Zero days draw a 2 point baseline and the grid uses `chartGrid`. The date pill sits on the axis row, and the pill and the tooltip slide inside the plot by their own width, so neither covers the footer or is cut at an edge. A tick label the pill touches fades out whole, so no half date shows beside it.

**Variants and sizes.** Axis `ramp`: `heat`, `cool` and `solid`. Heat climbs `chartSequential2` deep teal, `chartSequential3` teal, `chartSequential4` green and `chartSequential5` lime. A point that carries a `level` draws that step, so Daily activity uses the calendar's own word bands, and a point without one takes the step from its share of the peak. Cool climbs `chartCategory1` blue to `chartCategory5` violet by share of the peak and marks a measure of its own, such as meetings per day. Solid draws every bar with words in one series colour, the peak bar washed lighter with `peakWash` and a bar without activity as a grey stub on `chartTrack`. `showsAxis` false leaves out the grid and its value labels and starts the plot at the leading edge, for a card whose footer and tooltip name the figures. The Root takes points, a plot height (`TranscriberChartMetrics.plotHeight` regular, `plotHeightNarrow` compact), interval count, unit name and empty message. All motion values come from `TranscriberChartMotion`.

**States.** Rest, hover or keyboard focus on one bar, a pinned bar, first-load reveal, data or range morph, empty range and Reduce Motion. The bar the pointer or the arrow keys reached last is active, then the pinned one. An active bar dims the others to 0.3 and draws the crosshair, dot, date pill and tooltip, which fades in over `tooltipFadeIn` and out over `tooltipFadeOut`. A pinned bar's tooltip says Pinned and stays until a second press, Escape or a new period. Reduce Motion snaps bars, skips springs and morphs and turns the reveal off.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `chartTrack` | `#454647` | The empty length of a meter or a bar. Neutral, so it never reads as a heat step. |
| `chartCategory1` | `#56C2FF` | The first categorical series of a chart breakdown, in blue. |
| `chartCategory5` | `#A48BFF` | Categorical series 5 of a chart breakdown. |
| `chartSequential2` | `#1E5A55` | Step 2 of the chart heat ramp, low to high. |
| `chartSequential3` | `#268A80` | Step 3 of the chart heat ramp, low to high. |
| `chartSequential4` | `#4CB987` | Step 4 of the chart heat ramp, low to high. |
| `chartSequential5` | `#C1E45A` | Step 5 of the chart heat ramp, low to high. |
| `TranscriberChartMetrics.dimmedOpacity` | `Double(TranscriberChartMetrics.dimmedOpacity)` | The dimmed opacity of a chart. |
| `TranscriberChartMetrics.plotTopMargin` | `Double(TranscriberChartMetrics.plotTopMargin)` | The plot top margin of a chart. |
| `TranscriberChartMetrics.plotLeadingMargin` | `Double(TranscriberChartMetrics.plotLeadingMargin)` | The plot leading margin of a chart. |
| `TranscriberChartMetrics.plotTrailingMargin` | `Double(TranscriberChartMetrics.plotTrailingMargin)` | The plot trailing margin of a chart. |
| `TranscriberChartMetrics.axisLabelGap` | `Double(TranscriberChartMetrics.axisLabelGap)` | The axis label gap of a chart. |
| `TranscriberChartMetrics.barCornerRadius` | `Double(TranscriberChartMetrics.barCornerRadius)` | The bar corner radius of a chart. |
| `TranscriberChartMetrics.zeroBarHeight` | `Double(TranscriberChartMetrics.zeroBarHeight)` | The zero bar height of a chart. |
| `TranscriberChartMetrics.gridDashOn` | `Double(TranscriberChartMetrics.gridDashOn)` | The grid dash on of a chart. |
| `TranscriberChartMetrics.gridDashOff` | `Double(TranscriberChartMetrics.gridDashOff)` | The grid dash off of a chart. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `TranscriberChartMetrics.tooltipCornerRadius` | `Double(TranscriberChartMetrics.tooltipCornerRadius)` | The tooltip corner radius of a chart. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `TranscriberChartMetrics.plotHeight` | `Double(TranscriberChartMetrics.plotHeight)` | The plot height of a chart. |
| `TranscriberBarChartMetrics.plotTop` | `TranscriberChartMetrics.plotTopMargin` | The top margin of the bar chart plot. |
| `TranscriberBarChartMetrics.xLabelArea` | `rem(24)` | The height of the bar chart x-axis label area. |
| `TranscriberBarChartMetrics.plotLeading` | `TranscriberChartMetrics.plotLeadingMargin` | The leading margin of the bar chart plot. |
| `TranscriberBarChartMetrics.plotTrailing` | `TranscriberChartMetrics.plotTrailingMargin` | The trailing margin of the bar chart plot. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `chartAxisLabel` | `#9C9C9D` | Axis labels of a chart. |
| `opacityMedium` | `0.4` | A medium plain opacity step. |
| `TranscriberBarChartMetrics.dashOn` | `TranscriberChartMetrics.gridDashOn` | The on length of a dashed grid line. |
| `TranscriberBarChartMetrics.dashOff` | `TranscriberChartMetrics.gridDashOff` | The off length of a dashed grid line. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `TranscriberBarChartMetrics.axisLabelWidth` | `rem(34)` | The width of an axis label column. |
| `TranscriberBarChartMetrics.zeroHeight` | `TranscriberChartMetrics.zeroBarHeight` | The height of a zero bar in the bar chart. |
| `TranscriberChartMetrics.peakWash` | `Double(TranscriberChartMetrics.peakWash)` | The peak wash of a chart. |
| `TranscriberChartMetrics.barSlotInset` | `Double(TranscriberChartMetrics.barSlotInset)` | The bar slot inset of a chart. |
| `TranscriberBarChartMetrics.tooltipPaddingHorizontal` | `TranscriberTheme.spacing8` | The horizontal padding of the bar chart tooltip. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberBarChartMetrics.axisLabelGap` | `Double(TranscriberChartMetrics.axisLabelGap)` | The axis label gap of a chart. |
| `TranscriberBarChartMetrics.axisLabelOffset` | `rem(TranscriberStep.space5)` | How far axis labels stand from the plot. |
| `TranscriberChartMetrics.axisLabelSize` | `Double(TranscriberChartMetrics.axisLabelSize)` | The axis label size of a chart. |
| `chartCrosshair` | `#B4B4B5` | The crosshair that follows the pointer in a chart. |
| `TranscriberBarChartMetrics.crosshairWidth` | `rem(1)` | The width of the bar chart crosshair. |
| `TranscriberBarChartMetrics.dotSize` | `rem(8)` | The size of the busiest-bar dot. |
| `sectionHeading` | `fontSize 11 px, fontWeight 600` | The sectionHeading type role at 11 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `TranscriberBarChartMetrics.datePillPaddingVertical` | `TranscriberTheme.spacing3` | The vertical padding of the bar chart date pill. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `TranscriberBarChartMetrics.tooltipCornerRadius` | `Double(TranscriberChartMetrics.tooltipCornerRadius)` | The tooltip corner radius of a chart. |
| `TranscriberBarChartMetrics.tooltipVerticalInset` | `rem(18)` | The vertical inset of the bar chart tooltip. |
| `TranscriberBarChartMetrics.tooltipOffset` | `rem(TranscriberStep.space10)` | How far the bar chart tooltip stands from its bar. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `captionSemibold` | `fontSize 12 px, fontWeight 600` | The captionSemibold type role at 12 points with semibold weight. |
| `TranscriberBarChartMetrics.tooltipPaddingVertical` | `TranscriberTheme.spacing6` | The vertical padding of the bar chart tooltip. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `chartGrid` | `#24201E` | Grid lines inside a chart frame. |
| `TranscriberBarChartMetrics.emptyLineWidth` | `rem(1)` | The width of the empty line in an empty bar chart. |
| `TranscriberBarChartMetrics.cornerRadius` | `TranscriberChartMetrics.barCornerRadius` | The corner radius of a bar. |
| `TranscriberChartMetrics.barGradientFloor` | `Double(TranscriberChartMetrics.barGradientFloor)` | The bar gradient floor of a chart. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The plot is one focusable adjustable element: the left and right arrows move the active bar on from the last one reached, Return or Space pins it, and Escape clears the pin. The value names the active bar's date, value and unit or the total. Meaning never rests on hue alone, because every value has its tooltip, its height and the axis labels.

**Usage.**

- Use it for Daily activity on Insights and any later time series of one measure.
- Use `TranscriberCalendarHeatmap` for a calendar of daily counts and `TranscriberStatStrip` for rows of totals.
- Keep aggregation, domain, tick and colour rules in `TranscriberBarChartLogic` and the active position in `TranscriberChartCursor`.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Bar chart gallery](../../../../../assets/screenshots/components/dark/bar-chart.png)

Swift: `TranscriberBarChart(points:plotHeight:intervals:accessibilityLabel:emptyMessage:unitName:ramp:showsAxis:pinned:restingIndex:)` in `bar-chart.swift`.

## Source

- [`bar-chart.swift`](bar-chart.swift)
