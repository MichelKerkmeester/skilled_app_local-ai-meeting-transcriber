# Bar chart

The shared vertical bar chart for one measure over time.

![Bar chart gallery](bar-chart.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberBarChart` |
| Code | [`bar-chart.swift`](../../../../native/sources/native-app/design-system/organisms/bar-chart.swift) |
| Based on | [Untitled UI line and bar charts](https://www.untitledui.com/react/components/line-bar-charts), with bklit chart motion |
| Made for this app | Arrows walk the bars and Return pins one. |

## When to use it

### Use it for

- Daily activity on Insights and later time series of one measure.

### Use something else

- A calendar of daily counts: [Calendar heatmap](../calendar-heatmap/README.md).
- Rows of totals: [Stat strip](../../molecules/stat-strip/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Points | Bar dates, values and labels | No |
| Plot | The plot height and the bars | No |
| Grid | Dashed grid and y-axis labels | Yes |
| Bars | The bars with their gradient | No |
| Active overlay | Crosshair, dot, date pill and tooltip | Yes |
| X-axis ticks | Tick labels under the plot | Yes |
| Empty message | The sentence when no data | Yes |

- Each bar fades from colour to `barGradientFloor` at the base.
- A zero day draws a 2 point bar through `zeroHeight`.

### One bar

- One bar on its own, without height or motion, is `TranscriberChartBar`.
- It is rounded at the top only and flat at the foot. The colour is given, with a wash over it when asked.
- A host that draws its own bars takes this form. It scales its bars by `TranscriberBarChartLogic`.

### Plot details

- Dashed grid lines use `chartAxisLabel` at `opacityMedium` over a solid baseline.
- The empty chart draws a `chartGrid` line and its message.
- The date pill sits on the axis row. It and the tooltip slide inside the plot by their width, so neither covers the footer or is cut at an edge.
- A tick label the pill touches fades out whole, so no half date shows beside it.

## Variants

### Ramp

| Value | Looks like | Use it for |
|---|---|---|
| `heat` | `chartSequential2` to `chartSequential5`, from deep teal to lime | Daily activity |
| `cool` | `chartCategory1` blue below half the peak, then `chartCategory5` violet | A measure of its own, such as meetings per day |
| `solid` | One series colour. The peak takes `peakWash` and a zero bar stands on `chartTrack`. | Words in one series |

- On `heat`, a `level` draws that step, so Daily activity uses calendar word bands. A point without one uses its share of the peak.
- `showsAxis` false leaves out the grid and its labels and starts the plot at the leading edge. Use it for a card whose footer and tooltip name the figures.

## Sizes

- The regular plot height is `TranscriberChartMetrics.plotHeight`.
- A compact chart passes `TranscriberChartMetrics.plotHeightNarrow`.

## States

| State | What changes |
|---|---|
| Rest | No bar is active. |
| Hover or keyboard focus | The bar the pointer or arrow keys reached last is active. |
| Pinned | The pinned bar is active without hover or focus. Its tooltip adds Pinned until a second press, Escape or a new period. |
| Active bar | Every other bar dims to `dimmedOpacity`. The crosshair, dot, pill and tooltip draw. |
| Tooltip fade | Fades in over `tooltipFadeIn` and out over `tooltipFadeOut`. |
| First load | Bars draw in. |
| Data or range change | The domain and bars morph. |
| Empty range | The empty sentence shows. |
| Reduce Motion | Bars snap, springs and morphs skip and the reveal turns off. |

## Keyboard and VoiceOver

### Keyboard

- The plot is one focusable adjustable element.
- Left and Right arrows move the active bar on from the last one reached.
- When `pinned` is bound, Return or Space pins the active bar and Escape clears the pin.
- It takes the keyboard only from a person, by Tab or by pressing the plot. A window that opens or a view that leaves never gives it the keyboard.

### VoiceOver

- The value names the active bar's date, value and unit, or the total.
- Meaning never rests on hue alone. Every value has its tooltip, its height and the axis labels.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `points` | `[TranscriberBarChartPoint]` | - | The points the chart draws. |
| `plotHeight` | `CGFloat` | `TranscriberChartMetrics.plotHeight` | The height of the plot area in points. |
| `intervals` | `Int` | `3` | The axis intervals the chart draws. |
| `accessibilityLabel` | `String` | `"Bar chart"` | The spoken name for the part. |
| `emptyMessage` | `String` | `"No activity in this period yet."` | The words shown when there is nothing to show. |
| `unitName` | `String` | `"words"` | The unit name the chart speaks for its values. |
| `ramp` | `TranscriberBarChartRamp` | `.heat` | The colour ramp the bars climb. |
| `showsAxis` | `Bool` | `true` | False leaves out the grid and its value labels, for a card whose footer and tooltip name the figures. |
| `pinned` | `Binding<Date?>?` | `nil` | The day a press keeps open after the pointer leaves. Nil leaves the bars unpressable. |
| `restingIndex` | `Int?` | `nil` | A bar the render harness shows hovered, since a screenshot cannot move the pointer. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 62 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `chartTrack` | `#454647` | The empty length of a meter or a bar. Neutral, so it never reads as a heat step. |
| `chartCategory1` | `#56C2FF` | The first categorical series of a chart breakdown, in blue. In the Meetings week strip and the older Calendar page it is the line of a meeting in the first top folder in side navigation order. |
| `chartCategory5` | `#A48BFF` | Categorical series 5 of a chart breakdown, in violet. In the Meetings week strip and the older Calendar page it is the line of a meeting in the fourth top folder in side navigation order. |
| `chartSequential2` | `#1E5A55` | Step 2 of the chart heat ramp, low to high. |
| `chartSequential3` | `#268A80` | Step 3 of the chart heat ramp, low to high. |
| `chartSequential4` | `#4CB987` | Step 4 of the chart heat ramp, low to high. |
| `chartSequential5` | `#C1E45A` | Step 5 of the chart heat ramp, low to high. |
| `TranscriberChartMetrics.dimmedOpacity` | `0.3` | The dimmed opacity of a chart. |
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
| `TranscriberChartMetrics.peakWash` | `0.6` | The white laid over a series colour for the peak bar and for today in a streak, so the one that matters reads lighter without a second hue. |
| `TranscriberChartMetrics.barSlotInset` | `0.16` | The bar slot inset of a chart. |
| `TranscriberBarChartMetrics.tooltipPaddingHorizontal` | `TranscriberTheme.spacing8` | The horizontal padding of the bar chart tooltip. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberBarChartMetrics.axisLabelGap` | `Double(TranscriberChartMetrics.axisLabelGap)` | The axis label gap of a chart. |
| `TranscriberBarChartMetrics.axisLabelOffset` | `rem(TranscriberStep.space5)` | How far axis labels stand from the plot. |
| `TranscriberChartMetrics.axisLabelSize` | `11` | The point size of the axis labels' `metadata` role, unscaled: a font applies the zoom itself. |
| `chartCrosshair` | `#9C9C9D` | The crosshair that follows the pointer in a chart. |
| `TranscriberBarChartMetrics.crosshairWidth` | `rem(1)` | The width of the bar chart crosshair. |
| `TranscriberBarChartMetrics.dotSize` | `rem(8)` | The size of the busiest-bar dot. |
| `sectionHeading` | `fontSize 13 px, fontWeight 600` | The sectionHeading type role at 13 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `TranscriberBarChartMetrics.datePillPaddingVertical` | `TranscriberTheme.spacing3` | The vertical padding of the bar chart date pill. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `TranscriberBarChartMetrics.tooltipCornerRadius` | `Double(TranscriberChartMetrics.tooltipCornerRadius)` | The tooltip corner radius of a chart. |
| `TranscriberBarChartMetrics.tooltipVerticalInset` | `rem(18)` | The vertical inset of the bar chart tooltip. |
| `TranscriberBarChartMetrics.tooltipOffset` | `rem(TranscriberStep.space10)` | How far the bar chart tooltip stands from its bar. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `captionSemibold` | `fontSize 13 px, fontWeight 600` | The captionSemibold type role at 13 points with semibold weight. |
| `TranscriberBarChartMetrics.tooltipPaddingVertical` | `TranscriberTheme.spacing6` | The vertical padding of the bar chart tooltip. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `chartGrid` | `#24201E` | Grid lines inside a chart frame. |
| `TranscriberBarChartMetrics.emptyLineWidth` | `rem(1)` | The width of the empty line in an empty bar chart. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `TranscriberBarChartMetrics.cornerRadius` | `TranscriberChartMetrics.barCornerRadius` | The corner radius of a bar. |
| `TranscriberChartMetrics.barGradientFloor` | `0.45` | The opacity a bar's gradient fades to at its base, after bklit's filled bars. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Insights screen: `insights-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- All motion values come from `TranscriberChartMotion`.
- Keep aggregation, domain, tick and colour rules in `TranscriberBarChartLogic`, and the active position in `TranscriberChartCursor`.
