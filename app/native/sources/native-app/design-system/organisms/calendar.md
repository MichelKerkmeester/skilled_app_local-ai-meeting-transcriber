# Calendar

The month calendar panel of the date field: month header, weekday row, day grid and typed date entry with error line. Tier 2, a behaviour model and a Root with named slots. Follows Untitled UI's Calendar and React Aria's Calendar.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `model` | `TranscriberDatePickerModel` | - | The model that holds the part's state and rules. | stored property |
| `drawsSurface` | `Bool` | `true` | False inside a menu, which brings its own panel. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: month header with previous and next month buttons of 28 points square holding `caretLeft` and `caretRight` at `glyphSmall` around a centred `calloutSemibold` title, a weekday row of seven locale symbols in `metadata` `textTertiary` starting at the locale calendar's first weekday, day cells in seven fixed 28 point columns with 2 point gaps and clear blanks, a typed date entry with a `yyyy-MM-dd` placeholder and an error line when invalid. The panel is 252 points wide on `backgroundRaised` at corner 12 with a `listBorder` edge, the top highlight and the floating shadow, and is hosted by `TranscriberDatePanelHost`. The month picker part is 290 points wide, adds a week number at the leading edge of every week row in rows 32 points high, spreads its seven day columns over the full panel width, and puts a filled dot under a day that holds a recorded meeting and an open ring under a day that holds a coming one. Its chosen day is filled, its whole week is marked, and its legend names the two marks over a foot that reads Pick a day or week beside Today. The days of the months before and after stand dimmed in its first and last rows and can be pressed like any day. Week numbers follow the ISO 8601 week of the row.

**Variants and sizes.** No variant axis. `TranscriberCalendarLogic` resolves month grids and selection. One day cell size from the panel metrics. Every month has room for six weeks, so the panel keeps its height from month to month. Opening with a date outside the allowed range clamps the highlight to the nearest allowed day.

**States.** Rest, today, selected and disabled. The chosen day is a filled circle and today an outlined one, so the two stay apart without colour. All days of the month have one ink, and only days outside the allowed range are dimmed. In the panel the days of other months stay blank. In the picker they stand dimmed in the first and last rows. The error line shows below the entry. In the panel a day reads `textPrimary` at rest, `onAccent` on the accent circle while selected, a 1 point `accentText` ring while today, and `textTertiary` while disabled, when it also takes no action.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `TranscriberDateFieldMetrics.dayColumnWidth` | `rem(28)` | The width of a calendar day column. |
| `TranscriberDateFieldMetrics.dayGridSpacing` | `TranscriberTheme.spacing2` | The gap between calendar day cells. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `TranscriberDateFieldMetrics.weekdayRowHeight` | `rem(20)` | The height of the calendar weekday row. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `TranscriberDateFieldMetrics.panelWidth` | `rem(252)` | The width of the calendar panel. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` fill: Iron, or white when white contrasts more. |
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `TranscriberDateFieldMetrics.panelCorner` | `rem(TranscriberStep.corner12)` | The corner radius of the calendar panel. |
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
| `captionSemibold` | `fontSize 12 px, fontWeight 600` | The captionSemibold type role at 12 points with semibold weight. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `upcoming` | `#E8C9A0` | A meeting that is still to come. |
| `TranscriberDateFieldMetrics.dotSide` | `3` | The side of a month picker day dot. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `TranscriberDateFieldMetrics.ringSide` | `5` | The open ring stands a little larger than the dot, so its middle stays open at every zoom. |
| `TranscriberDateFieldMetrics.ringWidth` | `1` | The width of the month picker upcoming-day ring. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `TranscriberDateFieldMetrics.minimumPanelHeight` | `rem(300)` | The least height the floating calendar is placed with. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `TranscriberDateFieldMetrics.calendarButton` | `rem(24)` | The least square a pointer target may have, inside the closed field's height. |
| `TranscriberDateFieldMetrics.fieldLeadingInset` | `TranscriberTheme.spacing10` | The leading inset of the date field text. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** A seven-column `LazyVGrid` of native day buttons, mapping to the WAI-ARIA calendar grid. Left and Right move one day, Up and Down move one week, Page Up and Down change months, Home and End are not taken, Return or Space commits the highlighted day and closes, Escape and Command-period close, Tab is ignored, and clicking a day commits it and closes. Typing in the date entry is normal text entry: Return parses and commits, and invalid text keeps the panel open. VoiceOver reads each day as its full localized date with its Selected, Today or disabled state, the month title as a heading, and the weekday symbols hidden.

**Usage.**

- Use it through `TranscriberDateField` rather than mounting the panel alone.
- The floating host is shared with the other Menu panel surfaces.
- An event form asks every date field for the long weekday form. The field shortens it only where its width cannot hold it whole.
- Never use SwiftUI's graphical `DatePicker` or `.popover` for a calendar.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/notes-block-editor.swift`: Notes block editor file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Calendar gallery](../../../../../assets/screenshots/components/dark/calendar.png)

Swift: `TranscriberCalendarPanelView(...)` and `TranscriberMonthPickerView(month:selected:focusDay:today:recordedDays:upcomingDays:calendar:locale:onPick:onToday:)` in `date-field.swift`. A press on a picker day commits it at once. The host page routes the arrow keys and Return while the picker stands open.

## Source

- [`date-field.swift`](date-field.swift)
