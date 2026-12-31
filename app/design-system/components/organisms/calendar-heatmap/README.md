# Calendar heatmap

A numbered calendar of daily counts with five steps, a tooltip and month paging.

![Calendar heatmap gallery](calendar-heatmap.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberCalendarHeatmap` |
| Code | [`calendar-heatmap.swift`](../../../../native/sources/native-app/design-system/organisms/calendar-heatmap.swift) |
| Based on | Bklit heatmap, [Untitled UI date pickers](https://www.untitledui.com/react/components/date-pickers) |
| Made for this app | A year of words per day, walked with arrows. |

## When to use it

### Use it for

- Dictation streaks on Insights and later daily-count calendars.

### Use something else

- A bar series over time: [Bar chart](../bar-chart/README.md).
- The streak figures above it: [Stat strip](../../molecules/stat-strip/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Day cells | A numbered cell for each day | No |
| Weekday labels | Monday to Sunday labels | No |
| Month pager | Previous and next month arrows with month name | Yes |
| Tooltip | Date and count of active day | Yes |
| Legend | The words key or the streak key | Yes |

- Cells use 4 point corners and 4 point gaps.
- A cell takes one seventh of the grid less six gaps, so a custom width uses the same rule.
- Cells draw `chartSequential1` to `chartSequential5`. Today takes a `textPrimary` outline.
- Day numbers use `metadata` with tabular digits.
- On the words scale a day number is `textTertiary` on the empty step, `textPrimary` on the first step and `backgroundBase` above.
- A card with a footer gives the key that height through `legendHeight`.

## Variants

### Size

| Value | Looks like | Use it for |
|---|---|---|
| `regular` | A 298 point grid with 24 point cells, about 39.14 points wide | A wide card |
| `compact` | A 266 point grid with 20 point cells, about 34.57 points wide | The narrow layout |

### Coloring

| Value | Looks like | Use it for |
|---|---|---|
| `words` | Five sequential steps by count | Daily counts |
| `streak` | `chartCategory2` for the run, `pastStreakOpacity` for earlier days and `peakWash` on today | Dictation streaks |

- `words` colours a day by count on the five steps. Its key is `TranscriberCalendarHeatmapLegend`, from Fewer words to More.
- `streak` colours a day by its place in the run ending today. Run days take full `chartCategory2`, earlier dictated days `pastStreakOpacity`, today `peakWash` and empty days the empty step.
- Days after today draw as dashed upcoming cells with day numbers.
- The streak key `TranscriberCalendarStreakLegend` names the span, No dictation and Upcoming.

## States

| State | What changes |
|---|---|
| Rest | No day is active. |
| Hover or keyboard focus | The day under pointer or focus becomes active. The tooltip names its count and date. |
| Today | A `textPrimary` outline marks today. A streak calendar uses `peakWash` instead. |
| Dimmed neighbour | While a day is active, every other fill dims to `dimmedOpacity`. |
| Reveal sweep | Cells sweep left to right over the sweep window with a 450 ms settle and grow from sixty percent of their size (`cellEntranceScale`). |
| Reduce Motion | Cells appear at once. |

- A dimmed day number takes `textTertiary`, and `textPrimary` on the peak step, whose faded ground stays brightest. Empty stays `textTertiary` and past streak days stay `textPrimary`.

## Behaviour

### Word levels

- The word scale has four bands: 1 to 399, 400 to 699, 700 to 949 and 950 or more.

## Keyboard and VoiceOver

### Keyboard

- The grid is one focusable element. Left and Right move a day and Up and Down a week.
- Its accessibility value reads the focused day's date and count.
- It takes the keyboard only from a person, by Tab or by pressing the grid. A window that opens or a view that leaves never gives it the keyboard.

### VoiceOver

- Every day cell is its own accessibility element with its date and count in words. The number never depends on colour alone.
- An upcoming cell reads its date and upcoming.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 13 properties</b></summary>

| Property | Type | Default | Meaning |
|---|---|---|---|
| `days` | `[TranscriberCalendarHeatmapDay]` | - | The days the heatmap draws. |
| `now` | `Date` | - | The current date the part reads. |
| `calendar` | `Calendar` | `.current` | The calendar the heatmap reads. |
| `size` | `TranscriberCalendarHeatmap.Size` | `.regular` | The size step the part takes. |
| `showsLegend` | `Bool` | `true` | Whether the heatmap shows its legend. |
| `width` | `CGFloat?` | `nil` | The width in points, when the caller names one. |
| `legendHeight` | `CGFloat?` | `nil` | The line the key stands on, for a card that lines it up with a footer beside it. |
| `restingDate` | `Date?` | `nil` | Resting day for the gallery and screenshot harness, since a render cannot hover. |
| `accessibilityLabel` | `String` | `"Dictation calendar"` | VoiceOver label for the calendar grid. |
| `unitName` | `String` | `"words"` | Plural count unit named in tooltips, accessibility values and the legend. |
| `singularUnitName` | `String` | `"word"` | Singular count unit used when a day holds exactly one. |
| `pageIndex` | `Binding<Int>?` | `nil` | The month page shown, when the card draws its pager beside its own title. |
| `coloring` | `TranscriberCalendarHeatmapColoring` | `.words` | How the heatmap colours its days. |

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 50 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `chartSequential1` | `#201C19` | The first step of the chart heat ramp, an empty graphite step. |
| `chartSequential2` | `#1E5A55` | Step 2 of the chart heat ramp, low to high. |
| `chartSequential3` | `#268A80` | Step 3 of the chart heat ramp, low to high. |
| `chartSequential4` | `#4CB987` | Step 4 of the chart heat ramp, low to high. |
| `chartSequential5` | `#C1E45A` | Step 5 of the chart heat ramp, low to high. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `TranscriberChartMetrics.cellGap` | `Double(TranscriberChartMetrics.cellGap)` | The cell gap of a chart. |
| `TranscriberChartMetrics.cellCornerRadius` | `Double(TranscriberChartMetrics.cellCornerRadius)` | The cell corner radius of a chart. |
| `TranscriberChartMetrics.cellHeight` | `Double(TranscriberChartMetrics.cellHeight)` | The cell height of a chart. |
| `TranscriberChartMetrics.cellHeightNarrow` | `Double(TranscriberChartMetrics.cellHeightNarrow)` | The cell height narrow of a chart. |
| `TranscriberChartMetrics.heatmapWidth` | `Double(TranscriberChartMetrics.heatmapWidth)` | The heatmap width of a chart. |
| `TranscriberChartMetrics.heatmapWidthNarrow` | `Double(TranscriberChartMetrics.heatmapWidthNarrow)` | The heatmap width narrow of a chart. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `TranscriberChartMetrics.legendSwatchSize` | `Double(TranscriberChartMetrics.legendSwatchSize)` | The legend swatch size of a chart. |
| `TranscriberChartMetrics.legendSwatchRadius` | `Double(TranscriberChartMetrics.legendSwatchRadius)` | The legend swatch radius of a chart. |
| `TranscriberChartMetrics.legendGap` | `Double(TranscriberChartMetrics.legendGap)` | The legend gap of a chart. |
| `TranscriberCalendarHeatmapMetrics.compactWidth` | `TranscriberChartMetrics.heatmapWidthNarrow` | The grid width at compact heatmap size. |
| `TranscriberCalendarHeatmapMetrics.regularWidth` | `TranscriberChartMetrics.heatmapWidth` | The grid width at regular heatmap size. |
| `TranscriberCalendarHeatmapMetrics.compactCellHeight` | `TranscriberChartMetrics.cellHeightNarrow` | The cell height at compact heatmap size. |
| `TranscriberCalendarHeatmapMetrics.regularCellHeight` | `TranscriberChartMetrics.cellHeight` | The cell height at regular heatmap size. |
| `TranscriberCalendarHeatmapMetrics.gap` | `TranscriberChartMetrics.cellGap` | The gap between heatmap cells. |
| `TranscriberCalendarHeatmapMetrics.tooltipPaddingVertical` | `TranscriberTheme.spacing4` | The vertical padding of the heatmap tooltip. |
| `TranscriberCalendarHeatmapMetrics.legendGap` | `Double(TranscriberChartMetrics.legendGap)` | The legend gap of a chart. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `TranscriberCalendarHeatmapMetrics.tooltipPaddingHorizontal` | `TranscriberTheme.spacing8` | The horizontal padding of the heatmap tooltip. |
| `TranscriberChartMetrics.tooltipCornerRadius` | `Double(TranscriberChartMetrics.tooltipCornerRadius)` | The tooltip corner radius of a chart. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `TranscriberCalendarHeatmapMetrics.radius` | `TranscriberChartMetrics.cellCornerRadius` | The corner radius of a heatmap cell. |
| `chartTrack` | `#454647` | The empty length of a meter or a bar. Neutral, so it never reads as a heat step. |
| `TranscriberBarChartMetrics.dashOn` | `TranscriberChartMetrics.gridDashOn` | The on length of a dashed grid line. |
| `TranscriberBarChartMetrics.dashOff` | `TranscriberChartMetrics.gridDashOff` | The off length of a dashed grid line. |
| `chartCategory2` | `#59D499` | Categorical series 2 of a chart breakdown, in green. In the Meetings week strip and the older Calendar page it is the line of a meeting in the second top folder in side navigation order. |
| `TranscriberChartMetrics.pastStreakOpacity` | `0.33` | A streak's earlier days draw the series colour this faint, under the current run. |
| `TranscriberChartMetrics.dimmedOpacity` | `0.3` | The dimmed opacity of a chart. |
| `TranscriberChartMetrics.peakWash` | `0.6` | The white laid over a series colour for the peak bar and for today in a streak, so the one that matters reads lighter without a second hue. |
| `TranscriberCalendarHeatmapMetrics.todayOutlineWidth` | `rem(1)` | The width of the today outline on a heatmap cell. |
| `TranscriberCalendarHeatmapMetrics.todayOutlineInset` | `-TranscriberTheme.spacing2` | How far the today outline stands outside its heatmap cell. |
| `TranscriberChartMetrics.cellEntranceScale` | `0.6` | A cell grows from this share of its full size, so the sweep reads as growth beside its neighbours. |
| `TranscriberCalendarHeatmapMetrics.pagerIconSize` | `TranscriberTheme.glyphSmall` | The size of a month pager glyph. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `TranscriberCalendarHeatmapMetrics.swatchRadius` | `TranscriberChartMetrics.legendSwatchRadius` | The radius of a legend swatch corner. |
| `TranscriberCalendarHeatmapMetrics.swatchSize` | `TranscriberChartMetrics.legendSwatchSize` | The size of a legend swatch. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Insights screen: `insights-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The default copy names dictation words. `unitName`, `singularUnitName` and `accessibilityLabel` let another count reuse it.
- The week rows publish bounds through `TranscriberCalendarHeatmapGridKey`, so a loading card draws placeholder cells where the days will stand.
- Keep the week rows, paging, level scale and streak calculations in `TranscriberCalendarHeatmapLogic`.
