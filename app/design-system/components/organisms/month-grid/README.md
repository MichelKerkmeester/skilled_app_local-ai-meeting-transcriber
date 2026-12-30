# Month grid

The one month of the app: arrows and title, weekday row, weeks and day cells, on the calendar plate.

![Month grid gallery](month-grid.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberMonthGrid` |
| Code | [`month-grid.swift`](../../../../native/sources/native-app/design-system/organisms/month-grid.swift) |
| Based on | [Untitled UI date pickers](https://www.untitledui.com/react/components/date-pickers) |
| Made for this app | Week numbers, meeting marks and a coral dot for today. |

## When to use it

### Use it for

- Any calendar that picks a day, a week or a range.
- The [Calendar](../calendar/README.md) panel, Pick dates, the month picker and the week picker of Meetings.
- A small month beside a page: `TranscriberMonthHeader` over `TranscriberMonthGrid`.

### Use something else

- A month that fills a page and lists what happens in each day: the Calendar page draws its own.
- Activity over time: [Calendar heatmap](../calendar-heatmap/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Month header | Previous arrow, month title and next arrow (`TranscriberMonthHeader`) | No |
| Weekday row | Two letter weekday names from the calendar's first weekday | No |
| Week number | The ISO 8601 week number in a column of its own | Yes |
| Day cell | The day number, its disc, the dot of today and its marks | No |
| Day marks | A filled dot for a recorded meeting and an open ring for a coming one | Yes |
| Band | One band with round ends behind a chosen week or range | Yes |
| Plate | `TranscriberCalendarSurface`: fill, edge, top highlight and shadow | Yes |

- What a day shows and says comes from the caller as a `TranscriberMonthDay`.

## Sizes

| Part | Untitled UI | Here | Why |
|---|---|---|---|
| Day cell | 40 by 40 | 32 by 32 | One step denser, on the spacing scale |
| Column gap | 0 | 0 | The band stays whole |
| Row gap | 4 | 4 | Kept |
| Weekday row | 40 | 32 | The same square as a day |
| Arrow button | 32 with a 20 glyph | 28 with a 16 glyph | The regular control of the app |
| Panel padding | 24 at the sides, 20 above and below | 16 on all four sides | One padding, round the footer too |
| Header to grid | 12 | 8 | One step denser |
| Title | 14 semibold | 13 semibold | The callout size |
| Day and weekday | 14 | 13 | The caption size |
| Panel corner | 16 | 16 | Kept |

- The plate is 256 points wide, 288 with week numbers.
- `TranscriberMonthGridSize.column` is denser, for the side column of a page: 27 point cells and 2 point row gaps.
- Each arrow stands on the middle of an outer column. Untitled UI sets its 32 arrows flush with the grid edges.
- The footer lies under a rule across the whole plate, as in Untitled UI.

## States

| State | What changes | Against Untitled UI |
|---|---|---|
| Rest | `textPrimary` number | Theirs is a gray number |
| Hover | `backgroundHover` disc | The same idea |
| Chosen | `surfaceMark` disc without an edge, semibold number | Theirs is a brand colour disc. The app has no blue |
| Band | `surfaceSelected` with round ends at its first and last day | The same shape |
| Today | A 4 point `recording` dot under the number, on a quiet `surfaceSelected` disc | The same form. A coral dot is today, a gray one or a ring is a meeting |
| Today outside a month | `TranscriberMonthGrid.todayMark`, the same disc and dot at 24 points, over a day column and in a month page | So today looks the same wherever the Calendar shows it |
| Outside month | `textTertiary` | Theirs is half opacity |
| Disabled | `textTertiary`, no action | Theirs is half opacity |
| Keyboard day | The shared focus ring inside the cell | The same idea |
| Marks on a chosen day | Turn `textPrimary` | Theirs turn white too |

## Keyboard and VoiceOver

### Keyboard

- Each day is a button. The calendar that hosts the grid routes its own arrows, Page Up, Page Down, Return and Escape.

### VoiceOver

- Each day reads the label and value its caller gives, with Selected where the caller marks it.
- The title is a header. The weekday row and the week numbers are hidden.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `cells` | `[TranscriberCalendarCell]` | - | - |
| `calendar` | `Calendar` | - | The calendar the heatmap reads. |
| `showsWeekNumbers` | `Bool` | `false` | - |
| `size` | `TranscriberMonthGridSize` | `.regular` | The size step the part takes. |
| `day` | `@MainActor (TranscriberCalendarCell) -> TranscriberMonthDay` | - | - |
| `onPick` | `@MainActor (Date) -> Void` | - | - |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 32 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `TranscriberMonthGridMetrics.cell` | `rem(TranscriberStep.space32)` | - |
| `TranscriberMonthGridMetrics.rowGap` | `TranscriberTheme.spacing4` | - |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `TranscriberMonthGridMetrics.columns` | - | - |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `captionSemibold` | `fontSize 13 px, fontWeight 600` | The captionSemibold type role at 13 points with semibold weight. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `surfaceMark` | `#454647` | Initials, an icon square and a label on a Mist fill. |
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |
| `TranscriberMonthGridMetrics.todayDotSide` | `TranscriberStep.space4` | - |
| `upcoming` | `#E8C9A0` | A meeting that is still to come. |
| `TranscriberMonthGridMetrics.todayMarkSide` | `TranscriberStep.space24` | The disc of today where it stands outside a month. |
| `TranscriberMonthGridMetrics.dotSide` | `TranscriberStep.space3` | - |
| `TranscriberMonthGridMetrics.ringSide` | `TranscriberStep.space5` | The open ring stands a little larger than the dot, so its middle stays open at every zoom. |
| `TranscriberMonthGridMetrics.ringWidth` | `TranscriberStep.strokeHairline` | - |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerDatePanel` | `16 px` | The corner of the date field panel. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `TranscriberListMetrics.topHighlightOpacity` | `0.07` | The white line along the top edge of a raised surface. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Calendar month screen: `calendar-month-view.swift`
- Calendar screen grid screen: `calendar-screen-grid-view.swift`
- Calendar screen month screen: `calendar-screen-month-view.swift`
- Calendar week screen: `calendar-week-view.swift`
- Components screen: `design-system/components-screen.swift`
- Meetings week screen: `meetings-week-view.swift`

### Parts

- [Date field](../date-field/README.md), [Calendar](../calendar/README.md)
<!-- component-pages:where-used:end -->
