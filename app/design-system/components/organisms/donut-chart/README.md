# Donut chart

A donut of shares with its legend and a centre figure.

![Donut chart gallery](donut-chart.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberDonutChart` |
| Code | [`donut-chart.swift`](../../../../native/sources/native-app/design-system/organisms/donut-chart.swift) |
| Based on | [Untitled UI pie charts](https://www.untitledui.com/react/components/pie-charts) |
| Made for this app | Legend rows carry count and share in words. |

## When to use it

### Use it for

- Meetings by type on Insights and later breakdowns of five or six shares.

### Use something else

- A ranked breakdown with many rows, such as Dictations by app: [List row](../../molecules/list-row/README.md) meters.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Tick ring | A dashed `chartGrid` ring around the slices | No |
| Slices | One slice per share with its own colour | No |
| Centre figure | The total or the active slice value, and the caption or slice label | No |
| Legend rows | A dot, label, count and share per slice | No |
| Footer | An action that belongs to the chart | Yes |

- A slice carries its own colour. Insights assigns `chartCategory1` to `chartCategory6` in breakdown order and `chartCategoryRest` for the folded remainder.
- The legend is at most 300 points wide, so a figure stays near its name.
- A legend at its own pitch spreads its rows where the ring's column is taller.
- Side by side, the footer stands under the ring and ends on the legend's last row. It adds no row to a card.
- `stacked` sets the legend under the ring in a tight card. The footer then follows the legend.

## Sizes

- The ring is `donutSize` wide, or `donutSizeNarrow` when `narrow` is true.
- The ring is `donutThickness` wide with a `donutSliceGap` between slices.

## States

| State | What changes |
|---|---|
| Rest | The centre shows the total and caption, with all slices at full opacity. |
| Sweep reveal | The slices sweep in on first show over `pieTick`. |
| Hover on a slice or legend row | That slice grows by `donutHoverGrowth`. The other slices and dots dim to `dimmedOpacity`, their words stay full ink, and the centre names the slice. |
| Reduce Motion | The slices show at once and the growth is skipped. |

## Keyboard and VoiceOver

### VoiceOver

- The ring is one element that reads its caption and every slice with its count.
- Each legend row reads its label, count and share in words, so no slice relies on its hue.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `slices` | `[TranscriberDonutSlice]` | - | The slices the donut draws. |
| `caption` | `String` | - | The centre caption at rest, such as "Meetings". |
| `narrow` | `Bool` | `false` | Whether the part takes its narrow form. |
| `stacked` | `Bool` | `false` | The legend under the donut, for a card too tight to hold them side by side. |
| `restingHighlight` | `String?` | `nil` | A slice shown as hovered without a pointer, for a reference render of the highlight. |
| `footer` | `Footer?` | - | An action that belongs to the chart. Beside the legend it stands under the ring and ends on the line of the legend's last row, so it adds no row to a card. Stacked, it follows the legend. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 25 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `TranscriberChartMetrics.donutSliceGap` | `0.006` | The gap between donut slices as a fraction of the full turn. |
| `TranscriberChartMetrics.dimmedOpacity` | `0.3` | The dimmed opacity of a chart. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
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
| `title1` | `fontSize 20 px, fontWeight 500` | The title1 type role at 20 points with medium weight. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberChartMetrics.legendDotSize` | `Double(TranscriberChartMetrics.legendDotSize)` | The legend dot size of a chart. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `spacing32` | `32 px` | A gap or inset of 32 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `TranscriberDonutLegendMetrics.maxWidth` | `rem(300)` | The most width a donut legend takes. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Insights screen: `insights-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Keep angles, hit testing, shares and dimming in `TranscriberDonutLogic`.
