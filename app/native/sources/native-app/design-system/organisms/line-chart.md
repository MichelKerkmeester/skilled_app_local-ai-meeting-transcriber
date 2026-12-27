# Line chart

The shared line chart for a measure over time, one dot per point. Tier 2, a behaviour model and a Root with named slots. Follows bklit's chart chrome and motion: a dashed grid, a crosshair and tooltip, a left to right reveal and a morph when the figures change.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `points` | `[TranscriberLineChartPoint]` | - | The points the chart draws. | stored property |
| `plotHeight` | `CGFloat` | `TranscriberChartMetrics.plotHeightNarrow` | The height of the plot area in points. | stored property |
| `color` | `Color` | `TranscriberTheme.chartCategory1` | The colour the caller passes for the drawing. | stored property |
| `intervals` | `Int` | `2` | The axis intervals the chart draws. | stored property |
| `accessibilityLabel` | `String` | `"Line chart"` | The spoken name for the part. | stored property |
| `restingIndex` | `Int?` | `nil` | A point a reference render shows hovered, since a screenshot cannot move the pointer. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: the points, the dashed horizontal grid with whole hour or minute labels at the left, the line and its dots, a value over each dot that has room, the active crosshair and tooltip, and the point labels under the axis. A value that would touch its neighbour's label waits for the pointer or the arrow keys. The first and last points stand inside the plot by `pointInset`, so their labels stay whole.

**Variants and sizes.** The plot height is `TranscriberChartMetrics.plotHeightNarrow` by default. A chart over two lines of text takes `plotHeightStory` at 80. The dashed grid lines draw in the axis label ink at the medium opacity, quiet but visible over a raised card. The colour is a series role, `chartCategory1` for meetings and `chartCategory2` for dictation on Insights. The axis counts in whole hours, or in minutes while every value stays under an hour, with `intervals` grid lines. Points are spaced evenly between the insets, and one point stands in the middle.

**States.** Rest, hover or keyboard focus on one point, first-load reveal from the left over the reveal role, a morph over the morph role when the points change, and Reduce Motion, which draws the end state at once. The resampled old values tween into the new points, so a range change moves the line on screen instead of starting again from zero.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `TranscriberChartMetrics.plotLeadingMargin` | `Double(TranscriberChartMetrics.plotLeadingMargin)` | The plot leading margin of a chart. |
| `TranscriberChartMetrics.plotHeightNarrow` | `Double(TranscriberChartMetrics.plotHeightNarrow)` | The plot height narrow of a chart. |
| `chartCategory1` | `#56C2FF` | The first categorical series of a chart breakdown, in blue. |
| `spacing20` | `20 px` | A gap or inset of 20 points on the shared spacing scale. |
| `TranscriberBarChartMetrics.xLabelArea` | `rem(24)` | The height of the bar chart x-axis label area. |
| `TranscriberLineChartMetrics.axisWidth` | `TranscriberChartMetrics.plotLeadingMargin` | The room for the tick labels at the left of the plot. |
| `TranscriberLineChartMetrics.pointInset` | `rem(40)` | How far the first and last points stand inside the plot, so their labels stay whole. |
| `chartAxisLabel` | `#9C9C9D` | Axis labels of a chart. |
| `opacityMedium` | `0.4` | A medium plain opacity step. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `TranscriberBarChartMetrics.dashOn` | `TranscriberChartMetrics.gridDashOn` | The on length of a dashed grid line. |
| `TranscriberBarChartMetrics.dashOff` | `TranscriberChartMetrics.gridDashOff` | The off length of a dashed grid line. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `TranscriberLineChartMetrics.valueSize` | `CGSize(width: 0, height: rem(14))` | The size of a line chart value label box. |
| `TranscriberLineChartMetrics.valueLift` | `rem(12)` | How far a value label rises above its line chart dot. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberLineChartMetrics.lineWidth` | `rem(1.8)` | The width of the line chart line. |
| `TranscriberLineChartMetrics.activeDotSize` | `rem(10)` | The size of the active line chart dot. |
| `TranscriberLineChartMetrics.dotSize` | `rem(8)` | The size of a line chart dot. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `TranscriberLineChartMetrics.dotRing` | `rem(2)` | The ring width of a line chart dot. |
| `sectionHeading` | `fontSize 11 px, fontWeight 600` | The sectionHeading type role at 11 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberChartMetrics.axisLabelGap` | `Double(TranscriberChartMetrics.axisLabelGap)` | The axis label gap of a chart. |
| `TranscriberBarChartMetrics.axisLabelOffset` | `rem(TranscriberStep.space5)` | How far axis labels stand from the plot. |
| `chartCrosshair` | `#B4B4B5` | The crosshair that follows the pointer in a chart. |
| `TranscriberBarChartMetrics.crosshairWidth` | `rem(1)` | The width of the bar chart crosshair. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `captionSemibold` | `fontSize 12 px, fontWeight 600` | The captionSemibold type role at 12 points with semibold weight. |
| `TranscriberBarChartMetrics.tooltipPaddingHorizontal` | `TranscriberTheme.spacing8` | The horizontal padding of the bar chart tooltip. |
| `TranscriberBarChartMetrics.tooltipPaddingVertical` | `TranscriberTheme.spacing6` | The vertical padding of the bar chart tooltip. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `TranscriberBarChartMetrics.tooltipCornerRadius` | `Double(TranscriberChartMetrics.tooltipCornerRadius)` | The tooltip corner radius of a chart. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `TranscriberBarChartMetrics.tooltipVerticalInset` | `rem(18)` | The vertical inset of the bar chart tooltip. |
| `TranscriberBarChartMetrics.tooltipOffset` | `rem(TranscriberStep.space10)` | How far the bar chart tooltip stands from its bar. |
| `TranscriberChartMetrics.axisLabelSize` | `Double(TranscriberChartMetrics.axisLabelSize)` | The axis label size of a chart. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The plot is one focusable adjustable element: the left and right arrows move the active point, and VoiceOver reads the active point or every point in order. Meaning never rests on the line alone, because every point has its value label or its tooltip.

**Usage.**

- Use it for the Insights story and the ranking page's hours per week.
- Use `TranscriberBarChart` for one bar per day and `TranscriberSparkline` for a trend inside a figure cell.
- Keep bucket, axis and label rules in `TranscriberLineChartLogic` and the active position in `TranscriberChartCursor`.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 1 mention.
- `app/native/sources/native-app/insights-ranking-view.swift`: Insights ranking screen, 1 mention.
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Line chart gallery](../../../../../assets/screenshots/components/dark/line-chart.png)

Swift: `TranscriberLineChart(points:plotHeight:color:intervals:accessibilityLabel:restingIndex:)` in `line-chart.swift`.

## Source

- [`line-chart.swift`](line-chart.swift)
