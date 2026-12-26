#### Calendar

The month calendar panel of the date field: month header, weekday row, day grid and typed date entry with error line. Tier 2, a behaviour model and a Root with named slots. Follows Untitled UI's Calendar and React Aria's Calendar.

**Anatomy.** Slots: month header with previous and next, weekday row, day cells, typed date entry and error line. The panel floats on the Menu panel surface and is hosted by `TranscriberDatePanelHost`. The month picker part adds a week number at the leading edge of every week row, spreads its seven day columns over the full panel width, and puts a filled dot under a day that holds a recorded meeting and an open ring under a day that holds a coming one. Its chosen day is filled, its whole week is marked, and its legend names the two marks over a foot that reads Pick a day or week beside Today. The days of the months before and after stand dimmed in its first and last rows and can be pressed like any day. Week numbers follow the ISO 8601 week of the row.

**Variants and sizes.** No variant axis. `TranscriberCalendarLogic` resolves month grids and selection. One day cell size from the panel metrics. Every month has room for six weeks, so the panel keeps its height from month to month.

**States.** Rest, today, selected and disabled. The chosen day is a filled circle and today an outlined one, so the two stay apart without colour. All days of the month have one ink, and only days outside the allowed range are dimmed. In the panel the days of other months stay blank. In the picker they stand dimmed in the first and last rows. The error line shows below the entry.

**Keyboard and accessibility.** A seven-column `LazyVGrid` of native day buttons. Arrow keys move across days. Page Up and Down change months, Return chooses a day and Escape closes the panel. VoiceOver reads the full date and selection state.

**Usage.**

- Use it through `TranscriberDateField` rather than mounting the panel alone.
- The floating host is shared with the other Menu panel surfaces.
- An event form asks every date field for the long weekday form. The field shortens it only where its width cannot hold it whole.

Swift: `TranscriberCalendarPanelView(...)` and `TranscriberMonthPickerView(month:selected:focusDay:today:recordedDays:upcomingDays:calendar:locale:onPick:onToday:)` in `date-field.swift`. A press on a picker day commits it at once. The host page routes the arrow keys and Return while the picker stands open.

---

## Gallery

![Calendar gallery](../../../assets/screenshots/components/dark/calendar.png)

## Source

- [`date-field.swift`](../../../native/sources/native-app/design-system/organisms/date-field.swift)
