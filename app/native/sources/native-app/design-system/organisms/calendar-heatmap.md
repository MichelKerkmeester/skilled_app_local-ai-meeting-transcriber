# Calendar heatmap

A numbered calendar of daily counts: Monday to Sunday weekday columns, week rows, five sequential steps from the empty neutral to the peak, today outlined, a hover or focus tooltip and month paging for long ranges. Tier 2, a behaviour model and a Root with named slots. Follows Untitled UI's calendar grid for the weekday columns and numbered cells and bklit's heatmap for the sweep, sequential scale and dimming.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `days` | `[TranscriberCalendarHeatmapDay]` | - | The days the heatmap draws. | stored property |
| `now` | `Date` | - | The current date the part reads. | stored property |
| `calendar` | `Calendar` | `.current` | The calendar the heatmap reads. | stored property |
| `size` | `TranscriberCalendarHeatmap.Size` | `.regular` | The size step the part takes. | stored property |
| `showsLegend` | `Bool` | `true` | Whether the heatmap shows its legend. | stored property |
| `width` | `CGFloat?` | `nil` | The width in points, when the caller names one. | stored property |
| `legendHeight` | `CGFloat?` | `nil` | The line the key stands on, for a card that lines it up with a footer beside it. | stored property |
| `restingDate` | `Date?` | `nil` | Resting day for the gallery and screenshot harness, since a render cannot hover. | stored property |
| `accessibilityLabel` | `String` | `"Dictation calendar"` | VoiceOver label for the calendar grid. | stored property |
| `unitName` | `String` | `"words"` | Plural count unit named in tooltips, accessibility values and the legend. | stored property |
| `singularUnitName` | `String` | `"word"` | Singular count unit used when a day holds exactly one. | stored property |
| `pageIndex` | `Binding<Int>?` | `nil` | The month page shown, when the card draws its pager beside its own title. | stored property |
| `coloring` | `TranscriberCalendarHeatmapColoring` | `.words` | How the heatmap colours its days. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: the numbered day cells, the Monday to Sunday weekday labels, the optional month pager, the in-surface tooltip and the `TranscriberCalendarHeatmapLegend` key from Fewer words to More. A card with a footer beside it gives the key that line's height through `legendHeight`. Each cell is 24 points high at regular size or 20 points high at compact size, with 4 point corners and 4 point gaps. At the default grid widths, its width is (298 - 6 × 4) / 7, about 39.14 points, or (266 - 6 × 4) / 7, about 34.57 points. A custom grid width uses the same formula. The cells draw the five `chartSequential1` to `chartSequential5` steps and today takes the `textPrimary` outline. Day numbers read `textTertiary` on the empty step, `textPrimary` on the first coloured step and `backgroundBase` on the brighter steps.

**Variants and sizes.** Two axes, `size` and `coloring`. `size` has `regular` and `compact`: regular uses the 298 point grid and cells 24 points high, compact the 266 point grid and cells 20 points high for the narrow layout. `coloring` has `words` and `streak`: words colours a day by its count on the five steps, streak colours it by its place in the run that ends today, with the run day in full `chartCategory2`, earlier dictated days at `pastStreakOpacity`, today washed lighter at `peakWash`, empty days on the empty step and the days after today as dashed upcoming cells with their day numbers. The streak key names the span drawn, then No dictation and Upcoming, in `TranscriberCalendarStreakLegend`. The day numbers are 11 point medium with tabular digits. The default copy names dictation words, and `unitName`, `singularUnitName` and `accessibilityLabel` let another count reuse the same calendar.

**Grid place.** The week rows publish their bounds through `TranscriberCalendarHeatmapGridKey`, so a card that hides the calendar while it loads can draw its placeholder cells where the days will stand.

**States.** Rest, hover, keyboard focus, today, dimmed neighbours, the reveal sweep and Reduce Motion. While a day is active the fill of every other cell dims to 0.3 while its day number stays in `textSecondary` and the tooltip names that day's count and date. Cells sweep in left to right over the sweep window with a 450 ms settle and grow in from sixty percent of their size (`cellEntranceScale`). Reduce Motion places the cells at once.

## Tokens

<!-- component-pages:tokens:start -->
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
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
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
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `TranscriberCalendarHeatmapMetrics.tooltipPaddingHorizontal` | `TranscriberTheme.spacing8` | The horizontal padding of the heatmap tooltip. |
| `TranscriberChartMetrics.tooltipCornerRadius` | `Double(TranscriberChartMetrics.tooltipCornerRadius)` | The tooltip corner radius of a chart. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `TranscriberCalendarHeatmapMetrics.radius` | `TranscriberChartMetrics.cellCornerRadius` | The corner radius of a heatmap cell. |
| `chartTrack` | `#454647` | The empty length of a meter or a bar. Neutral, so it never reads as a heat step. |
| `TranscriberBarChartMetrics.dashOn` | `TranscriberChartMetrics.gridDashOn` | The on length of a dashed grid line. |
| `TranscriberBarChartMetrics.dashOff` | `TranscriberChartMetrics.gridDashOff` | The off length of a dashed grid line. |
| `chartCategory2` | `#59D499` | Categorical series 2 of a chart breakdown. |
| `TranscriberChartMetrics.pastStreakOpacity` | `Double(TranscriberChartMetrics.pastStreakOpacity)` | The past streak opacity of a chart. |
| `TranscriberChartMetrics.dimmedOpacity` | `Double(TranscriberChartMetrics.dimmedOpacity)` | The dimmed opacity of a chart. |
| `TranscriberChartMetrics.peakWash` | `Double(TranscriberChartMetrics.peakWash)` | The peak wash of a chart. |
| `TranscriberCalendarHeatmapMetrics.todayOutlineWidth` | `rem(1)` | The width of the today outline on a heatmap cell. |
| `TranscriberCalendarHeatmapMetrics.todayOutlineInset` | `-TranscriberTheme.spacing2` | How far the today outline stands outside its heatmap cell. |
| `TranscriberChartMetrics.cellEntranceScale` | `Double(TranscriberChartMetrics.cellEntranceScale)` | The cell entrance scale of a chart. |
| `TranscriberCalendarHeatmapMetrics.pagerIconSize` | `TranscriberTheme.glyphSmall` | The size of a month pager glyph. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `TranscriberCalendarHeatmapMetrics.swatchRadius` | `TranscriberChartMetrics.legendSwatchRadius` | The radius of a legend swatch corner. |
| `TranscriberCalendarHeatmapMetrics.swatchSize` | `TranscriberChartMetrics.legendSwatchSize` | The size of a legend swatch. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The grid is one focusable element: the left and right arrows move the focused day by one day and the up and down arrows by one week, and its accessibility value reads the focused day's date and count. Every cell is its own accessibility element with the date and count in words, so the number never depends on the colour step alone.

**Usage.**

- Use it for Dictation streaks on Insights and any later calendar of daily counts.
- Use `TranscriberBarChart` for a bar series over time and `TranscriberStatStrip` for the streak figures above it.
- Keep the week rows, paging, level scale and streak calculations in `TranscriberCalendarHeatmapLogic`.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Calendar heatmap gallery](../../../../../assets/screenshots/components/dark/calendar-heatmap.png)

Swift: `TranscriberCalendarHeatmap(days:now:calendar:size:showsLegend:width:legendHeight:restingDate:accessibilityLabel:unitName:singularUnitName:pageIndex:coloring:)` in `design-system/organisms/calendar-heatmap.swift`.

## Source

- [`calendar-heatmap.swift`](calendar-heatmap.swift)
