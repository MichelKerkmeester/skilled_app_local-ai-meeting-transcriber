# Line chart

The shared line chart for a measure over time, one dot per point.

![Line chart gallery](line-chart.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberLineChart` |
| Code | [`line-chart.swift`](../../../../native/sources/native-app/design-system/organisms/line-chart.swift) |
| Based on | [Untitled UI line and bar charts](https://www.untitledui.com/react/components/line-bar-charts), with bklit chart motion |
| Made for this app | Arrows walk the points. |

## When to use it

### Use it for

- The Insights story and the ranking page's hours per week.

### Use something else

- One bar per day: [Bar chart](../bar-chart/README.md).
- A trend inside a figure cell: [Sparkline](../../molecules/sparkline/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Points | The plotted points | No |
| Grid | Dashed horizontal lines with labels at the left | No |
| Line and dots | The line and one dot per point | No |
| Value labels | A value over each dot that has room | Yes |
| Crosshair and tooltip | The active point's crosshair and tooltip | Yes |
| Axis labels | The point labels under the axis | Yes |

### Marks and labels

- A value that would touch its neighbour's label waits for pointer or arrow keys.
- The first and last points stand inside the plot by `pointInset`, so their labels stay whole.
- The dashed grid lines draw in the axis label ink at medium opacity over a raised card.

### Axis

- The axis counts in whole hours, or in minutes while the peak is above zero and under an hour.
- Points are spaced evenly between the insets. One point stands in the middle.

### Colour

- The colour is a series role and defaults to `chartCategory1`.

## Sizes

- `plotHeightNarrow`: 132 points high, the default.
- `plotHeightStory`: 80 points high, for a chart over two lines of text.

## States

- Rest, or hover or keyboard focus on one point.
- The first load reveals the line from the left over the reveal role.
- A morph over the morph role runs when the points change.
- Reduce Motion draws the end state at once.
- The resampled old values tween into the new points. A range change moves the line on screen instead of starting again from zero.

## Keyboard and VoiceOver

### Keyboard

- The plot is one focusable element.
- Left and Right arrows move the active point.
- It takes the keyboard only from a person, by Tab or by pressing the plot. A window that opens or a view that leaves never gives it the keyboard.

### VoiceOver

- It reads the active point, or every point in order when none is active.
- The control is adjustable and moves the active point.
- Meaning never rests on the line alone, because every point has its value label or its tooltip.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `points` | `[TranscriberLineChartPoint]` | - | The points the chart draws. |
| `plotHeight` | `CGFloat` | `TranscriberChartMetrics.plotHeightNarrow` | The height of the plot area in points. |
| `color` | `Color` | `TranscriberTheme.chartCategory1` | The colour the caller passes for the drawing. |
| `intervals` | `Int` | `2` | The axis intervals the chart draws. |
| `accessibilityLabel` | `String` | `"Line chart"` | The spoken name for the part. |
| `restingIndex` | `Int?` | `nil` | A point a reference render shows hovered, since a screenshot cannot move the pointer. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 40 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `TranscriberChartMetrics.plotLeadingMargin` | `Double(TranscriberChartMetrics.plotLeadingMargin)` | The plot leading margin of a chart. |
| `TranscriberChartMetrics.plotHeightNarrow` | `Double(TranscriberChartMetrics.plotHeightNarrow)` | The plot height narrow of a chart. |
| `chartCategory1` | `#56C2FF` | The first categorical series of a chart breakdown, in blue. In the Meetings week strip and the older Calendar page it is the line of a meeting in the first top folder in side navigation order. |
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
| `sectionHeading` | `fontSize 13 px, fontWeight 600` | The sectionHeading type role at 13 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberChartMetrics.axisLabelGap` | `Double(TranscriberChartMetrics.axisLabelGap)` | The axis label gap of a chart. |
| `TranscriberBarChartMetrics.axisLabelOffset` | `rem(TranscriberStep.space5)` | How far axis labels stand from the plot. |
| `chartCrosshair` | `#9C9C9D` | The crosshair that follows the pointer in a chart. |
| `TranscriberBarChartMetrics.crosshairWidth` | `rem(1)` | The width of the bar chart crosshair. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `captionSemibold` | `fontSize 13 px, fontWeight 600` | The captionSemibold type role at 13 points with semibold weight. |
| `TranscriberBarChartMetrics.tooltipPaddingHorizontal` | `TranscriberTheme.spacing8` | The horizontal padding of the bar chart tooltip. |
| `TranscriberBarChartMetrics.tooltipPaddingVertical` | `TranscriberTheme.spacing6` | The vertical padding of the bar chart tooltip. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `TranscriberBarChartMetrics.tooltipCornerRadius` | `Double(TranscriberChartMetrics.tooltipCornerRadius)` | The tooltip corner radius of a chart. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `TranscriberBarChartMetrics.tooltipVerticalInset` | `rem(18)` | The vertical inset of the bar chart tooltip. |
| `TranscriberBarChartMetrics.tooltipOffset` | `rem(TranscriberStep.space10)` | How far the bar chart tooltip stands from its bar. |
| `TranscriberChartMetrics.axisLabelSize` | `11` | The point size of the axis labels' `metadata` role, unscaled: a font applies the zoom itself. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`
- Insights ranking screen: `insights-ranking-view.swift`
- Insights screen: `insights-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Bucket, axis and label rules live in `TranscriberLineChartLogic`.
- The active position lives in `TranscriberChartCursor`.
