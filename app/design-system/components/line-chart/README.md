#### Line chart

The shared line chart for a measure over time, one dot per point. Tier 2, a behaviour model and a Root with named slots. Follows bklit's chart chrome and motion: a dashed grid, a crosshair and tooltip, a left to right reveal and a morph when the figures change.

**Anatomy.** Slots: the points, the dashed horizontal grid with whole hour or minute labels at the left, the line and its dots, a value over each dot that has room, the active crosshair and tooltip, and the point labels under the axis. A value that would touch its neighbour's label waits for the pointer or the arrow keys. The first and last points stand inside the plot by `pointInset`, so their labels stay whole.

**Variants and sizes.** The plot height is `TranscriberChartMetrics.plotHeightNarrow` by default. A chart over two lines of text takes `plotHeightStory` at 80. The dashed grid lines draw in the axis label ink at the medium opacity, quiet but visible over a raised card. The colour is a series role, `chartCategory1` for meetings and `chartCategory2` for dictation on Insights. The axis counts in whole hours, or in minutes while every value stays under an hour, with `intervals` grid lines. Points are spaced evenly between the insets, and one point stands in the middle.

**States.** Rest, hover or keyboard focus on one point, first-load reveal from the left over the reveal role, a morph over the morph role when the points change, and Reduce Motion, which draws the end state at once. The resampled old values tween into the new points, so a range change moves the line on screen instead of starting again from zero.

**Keyboard and accessibility.** The plot is one focusable adjustable element: the left and right arrows move the active point, and VoiceOver reads the active point or every point in order. Meaning never rests on the line alone, because every point has its value label or its tooltip.

**Usage.**

- Use it for the Insights story and the ranking page's hours per week.
- Use `TranscriberBarChart` for one bar per day and `TranscriberSparkline` for a trend inside a figure cell.
- Keep bucket, axis and label rules in `TranscriberLineChartLogic` and the active position in `TranscriberChartCursor`.

Swift: `TranscriberLineChart(points:plotHeight:color:intervals:accessibilityLabel:restingIndex:)` in `line-chart.swift`.

---

## Gallery

![Line chart gallery](../../../assets/screenshots/components/dark/line-chart.png)

## Source

- [`line-chart.swift`](../../../native/sources/native-app/design-system/organisms/line-chart.swift)
