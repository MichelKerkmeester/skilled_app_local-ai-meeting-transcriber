# Calendar

The month calendar panel of a date field and the month picker under a date title.

![Calendar gallery](calendar.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberCalendarPanelView` |
| Code | [`date-field.swift`](../../../../native/sources/native-app/design-system/organisms/date-field.swift) |
| Based on | [Untitled UI date pickers](https://www.untitledui.com/react/components/date-pickers), with React Aria Calendar |
| Made for this app | Monday or Sunday by the Mac's region, typed date under the grid. |

## When to use it

### Use it for

- The calendar behind a [Date field](../date-field/README.md). Use the date field rather than mounting this panel alone.
- The month picker opened under a date title.

### Use something else

- A closed list of options: [Pop-up button](../pop-up-button/README.md).
- A month in a panel of your own: [Month grid](../month-grid/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Month grid | The [Month grid](../month-grid/README.md): arrows, title, weekdays and days | No |
| Date entry | A `yyyy-MM-dd` text field and Today, under a rule | No in the panel |
| Error line | An error sentence below the entry when the text is invalid | Yes |
| Week number | The ISO 8601 week number at the leading edge of each month picker row | Yes |
| Legend | Recorded and Upcoming under the month picker's days | Yes |
| Footer | The line Pick a day or week beside Today, under a rule | Yes |

- Both draw on the month grid's plate. `TranscriberDatePanelHost` floats the panel.
- Both fill their first and last weeks with the days of the months beside. Those days can be pressed like any day.
- The panel always shows six weeks, so it keeps its height from month to month.
- The month picker bands the whole week of its chosen day.

## Variants

### Month picker form

| Value | Looks like | Use it for |
|---|---|---|
| `floating` | The panel with its surface, `Wk` label, legend and Today | A month picker a date title opens |
| `column` | The same month in the denser size, with no surface, no legend and no Today | A month that stays in a page's side column |

- In `column` a day with a mark names it in its tooltip, because there is no legend.

## Sizes

- Calendar panel: 256 points wide. Month picker: 288 points wide with its week numbers.
- Month in a column: 216 points wide with its week numbers.
- Every other measure is the [month grid's](../month-grid/README.md).

## States

- The day states are the [month grid's](../month-grid/README.md).
- A day outside the allowed range of a date field reads `textTertiary` and takes no action.

## Behaviour

### Month grid

- `TranscriberCalendarLogic` resolves month grids and selection.
- Opening with a date outside the allowed range clamps the highlight to the nearest allowed day.

## Keyboard and VoiceOver

### Keyboard

- Left and Right move one day, and Up and Down move one week. Page Up and Page Down change months.
- Home and End are not taken. Return or Space commits the highlighted day and closes.
- Escape and Command-period close. Tab is ignored.
- Clicking a day commits it and closes.
- Typing in the date entry is normal text entry. Return parses and commits, and invalid text keeps the panel open.

### VoiceOver

- Reads each day as its full localized date with its Selected, Today or disabled state.
- Reads the month title as a heading.
- Hides the weekday symbols from VoiceOver.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `model` | `TranscriberDatePickerModel` | - | The model that holds the part's state and rules. |
| `drawsSurface` | `Bool` | `true` | False inside a menu, which brings its own panel. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 33 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `TranscriberMonthGridMetrics.plateWidthPoints` | - | - |
| `TranscriberMonthGridMetrics.blockGap` | `TranscriberTheme.spacing8` | - |
| `TranscriberMonthGridMetrics.inset` | `TranscriberTheme.spacing16` | The one padding of a calendar plate, the same on all four sides and round its footer. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `TranscriberDateFieldMetrics.panelWidth` | `TranscriberMonthGridMetrics.plateWidth(showsWeekNumbers: false)` | The width of the calendar panel. |
| `TranscriberMonthGridMetrics.weekNumberRoomPoints` | `216` | The narrowest side column that still has room for the week numbers, in plain points. |
| `TranscriberMonthGridMetrics.widestColumnCellPoints` | `36` | The widest a day grows in a side column, in plain points. |
| `TranscriberMonthGridMetrics.plateWidth` | - | - |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `upcoming` | `#E8C9A0` | A meeting that is still to come. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `TranscriberDateFieldMetrics.minimumPanelHeight` | `rem(340)` | The least height the floating calendar is placed with. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `cornerField` | `8 px` | The corner of a field and a text area. |
| `cornerTrigger` | `8 px` | The corner of a closed pop-up, menu trigger or chip that opens a list. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `TranscriberListMetrics.topHighlightOpacity` | `0.07` | The white line along the top edge of a raised surface. |
| `TranscriberDateFieldMetrics.highlightInset` | `1` | The inset of the panel top highlight line. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `TranscriberDateFieldMetrics.calendarButton` | `rem(24)` | The least square a pointer target may have, inside the closed field's height. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Other files

- Notes block editor file: `notes-block-editor.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The floating host is shared with the other Menu panel surfaces.
- The month picker is `TranscriberMonthPickerView` in `date-field.swift`.
- An event form asks every date field for the long weekday form. Date field shortens it only where its width cannot hold it whole.
- Never use SwiftUI's graphical `DatePicker` or `.popover` for a calendar.
