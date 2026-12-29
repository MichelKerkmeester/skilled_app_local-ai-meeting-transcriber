# Calendar

The month calendar panel of a date field and the month picker under a date title.

![Calendar gallery](calendar.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberCalendarPanelView` |
| Code | [`date-field.swift`](../../../../native/sources/native-app/design-system/organisms/date-field.swift) |
| Follows | Untitled UI Calendar and React Aria Calendar |

## When to use it

### Use it for

- The calendar behind a [Date field](../date-field/README.md). Use the date field rather than mounting this panel alone.
- The month picker opened under a date title.

### Use something else

- A closed list of options: [Pop-up button](../pop-up-button/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Month header | Previous and next month buttons around a centred title | No |
| Weekday row | Seven locale weekday symbols from the first weekday | No |
| Day grid | Seven day columns with clear blanks | No |
| Date entry | A `yyyy-MM-dd` text field | No |
| Error line | An error sentence below the entry when the text is invalid | Yes |
| Week number | The ISO 8601 week number at the leading edge of each month picker row | Yes |
| Day dots | A filled dot for a recorded meeting and an open ring for an upcoming one | Yes |
| Footer | The legend over the line Pick a day or week beside Today | Yes |

- The panel draws on `backgroundRaised` with a `listBorder` edge, a top highlight and the floating shadow. `TranscriberDatePanelHost` hosts it.
- The month header buttons hold `caretLeft` and `caretRight` at `glyphSmall` around a `calloutSemibold` title.
- The weekday row uses `metadata` in `textTertiary` and starts at the locale calendar's first weekday.
- The month picker spreads its seven day columns over the full panel width.
- The month picker fills its first and last rows with the dimmed days of the neighbouring months. Those days can be pressed like any day.
- Week numbers follow the ISO 8601 week of the row.
- The month picker fills its chosen day, marks its whole week and names Recorded and Upcoming in its legend.

## Sizes

- Calendar panel: `panelWidth` (252 points) wide with `panelCorner` (12 points).
- Day cells: `dayColumnWidth` (28 points) columns with `dayGridSpacing` (2 points) gaps.
- Month picker: `monthPickerWidth` (290 points) wide with `monthPickerRowHeight` (32 points) rows.

## States

| State | What changes |
|---|---|
| Rest | A day of the month reads `textPrimary`. |
| Today | A 1 point `accentText` ring outlines the day when it is not selected. |
| Selected | The day is a `surfaceSelected` circle with the strong edge and `textPrimary` text. |
| Disabled | A day outside the allowed range reads `textTertiary` and takes no action. |

- In the panel the days of other months stay blank.

## Behaviour

### Month grid

- `TranscriberCalendarLogic` resolves month grids and selection.
- Every month has room for six weeks, so the panel keeps its height from month to month.
- Opening with a date outside the allowed range clamps the highlight to the nearest allowed day.

## Keyboard and VoiceOver

### Keyboard

- The seven-column `LazyVGrid` of native day buttons maps to the WAI-ARIA calendar grid.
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
<summary><b>All 51 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `TranscriberDateFieldMetrics.dayColumnWidth` | `rem(32)` | The width of a calendar day column. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `TranscriberDateFieldMetrics.dayGridSpacing` | `TranscriberTheme.spacing2` | The gap between calendar day cells. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `surfaceMark` | `#454647` | Initials, an icon square and a label on a Mist fill. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `TranscriberDateFieldMetrics.weekdayRowHeight` | `rem(20)` | The height of the calendar weekday row. |
| `TranscriberDateFieldMetrics.panelWidth` | `rem(260)` | The width of the calendar panel. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `TranscriberDateFieldMetrics.panelCorner` | `TranscriberTheme.cornerDatePanel` | The corner radius of the calendar panel. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `TranscriberListMetrics.topHighlightOpacity` | `0.07` | The white line along the top edge of a raised surface. |
| `TranscriberDateFieldMetrics.highlightInset` | `1` | The inset of the panel top highlight line. |
| `TranscriberDateFieldMetrics.monthPickerWidth` | `rem(290)` | The lengths of the month picker a page opens under its date title. The seven day columns share what the panel padding and the week column leave, so no empty strip stands at the trailing edge and the chosen week band reaches it. |
| `TranscriberDateFieldMetrics.monthPickerWeekWidth` | `rem(24)` | The width of the month picker week number column. |
| `TranscriberDateFieldMetrics.monthPickerDayWidth` | `(monthPickerWidth - TranscriberTheme.spacing12 * 2 - monthPickerWeekWidth) / 7` | The width of a month picker day column. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `TranscriberDateFieldMetrics.monthPickerRowHeight` | `rem(32)` | The height of a month picker week row. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `captionSemibold` | `fontSize 13 px, fontWeight 600` | The captionSemibold type role at 13 points with semibold weight. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `upcoming` | `#E8C9A0` | A meeting that is still to come. |
| `TranscriberDateFieldMetrics.dotSide` | `3` | The side of a month picker day dot. |
| `TranscriberDateFieldMetrics.ringSide` | `5` | The open ring stands a little larger than the dot, so its middle stays open at every zoom. |
| `TranscriberDateFieldMetrics.ringWidth` | `1` | The width of the month picker upcoming-day ring. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `TranscriberDateFieldMetrics.minimumPanelHeight` | `rem(340)` | The least height the floating calendar is placed with. |
| `cornerField` | `8 px` | The corner of a field and a text area. |
| `cornerTrigger` | `8 px` | The corner of a closed pop-up, menu trigger or chip that opens a list. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `TranscriberDateFieldMetrics.calendarButton` | `rem(24)` | The least square a pointer target may have, inside the closed field's height. |
| `cornerDatePanel` | `16 px` | The corner of the date field panel. |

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
