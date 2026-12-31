# Date field

A date entry control with its own calendar panel and a typed date entry.

![Date field gallery](date-field.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberDateField` |
| Code | [`date-field.swift`](../../../../native/sources/native-app/design-system/organisms/date-field.swift) |
| Based on | [Untitled UI date pickers](https://www.untitledui.com/react/components/date-pickers), with React Aria DateField |
| Made for this app | A date typed as text in the local form, with a calendar beside it. |

## When to use it

### Use it for

- Date range filters in the Chat scope picker and any form date.
- A field that shares a form column, with `fillsWidth: true`.
- A graphical day picker button in a menu panel: `TranscriberCalendarPanelView`.

### Use something else

- A closed list of options: [Pop-up button](../pop-up-button/README.md).
- The calendar panel in detail: [Calendar](../calendar/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Date text | The date in `callout` `textPrimary` with `fieldLeadingInset` padding | No |
| Calendar button | `calendarBlank` at `glyphSmall` in a `calendarButton` square | No |
| Calendar panel | The [Calendar](../calendar/README.md) panel with month header, weekday row, day cells and date entry | Yes |

- The plain closed field stands 28 points high at the pop-up corner of 7 on `surfacePrimary`.
- It draws a 1 point `surfaceBorder` edge while valid, `listBorder` while disabled and `destructiveText` while invalid, under the 7 percent top highlight.
- The calendar button is a 24 point square with the quiet button's hover, press and focus ring. A gallery's forced focus draws no ring or plate on it, because the field owns the one ring.
- The panel opens under the field on the Menu panel surface. It keeps to its window where it fits beside the field, else takes the screen.
- The panel reads the person's locale calendar for month names, weekday symbols and first weekday.
- The panel draws the [Month grid](../month-grid/README.md) over its date entry.

## Variants

### Width

| Value | Looks like | Use it for |
|---|---|---|
| `fillsWidth` false | A fixed width from `width`, 150 points by default | A field with its own width |
| `fillsWidth` true | The width of its form column | A field in a form column |

### Display

| Value | Looks like | Use it for |
|---|---|---|
| `medium` | Locale medium date with plain chrome | The default |
| `weekday` | A long weekday date such as "Thursday, 9 October 2025", with boxed chrome | A field with room for the long form whole |
| `shortWeekday` | A short weekday date such as "Thu, 9 Oct 2025", with boxed chrome | Where the long form does not fit, such as two dates in a row |

- `alongside` takes other dates of fields as wide as this one, so all write in one form. The longest form that holds every date wins.

### Pick dates

`TranscriberRangeCalendarPage` picks a range in one panel, as Filter and Command-K do.

- The first pick is a range of one day. The next pick stretches it, and an earlier day swaps the ends.
- It draws the [Month grid](../month-grid/README.md), 256 points wide, over the two date fields.
- The ends are solid circles joined by a band. Days of the months beside stand quieter and can be picked.
- Today carries the 1 point outline unless an end or the keyboard ring stands on it.
- The arrows move a day or a week, Page Up and Page Down a month, and Return picks.
- Escape steps back. A month arrow takes the keyboard's day into the month it shows.
- Today carries a small coral dot under its number, also on an end of the range.
- The shared focus ring shows once the keyboard is in use, also on an end.

## States

| State | What changes |
|---|---|
| Rest | `surfacePrimary` fill, `surfaceBorder` edge and `textPrimary` date. |
| Hover | `backgroundHover` fill while enabled, unfocused and closed. |
| Focused | The shared focus ring stands outside the field with the shared gap. |
| Open | Panel shows, calendar glyph takes `textRow`. |
| Invalid | Edge takes `destructiveText`, or `marksInvalid` forces it for a known wrong date. |
| Disabled | Date takes `textTertiary`, edge `listBorder` and glyph no plate. |
| Panel selected | Chosen day on a `surfaceMark` circle with the strong edge. |
| Panel today | A 4 point `recording` dot stands under today. |
| Panel disabled day | `textTertiary`, no action and no focus. |
| Panel outside month | Days of other months read `textTertiary` and can be picked. |

## Behaviour

- Unfocused, changes to `selection` or `shownDisplay` rewrite its text.
- A focused field keeps its text until submission or focus loss commits a date or restores the selection.
- A narrow field writes a shorter form: `weekday`, then `shortWeekday`, then `medium`. It never cuts a date mid-word.
- Its chrome and what VoiceOver reads stay those of `display`.
- A typed date is read with or without its weekday, and the day number decides. The `yyyy-MM-dd` form comes first, then the locale medium, short and long forms.
- The field reads a date range and locale. Typed entry validates and clamps the date.
- Pass `onTyping` in a form that acts on a button. A button leaves the caret in the field, so the form reads `TranscriberTypedDate`.
- The form refuses text that cannot be read, instead of trusting the last committed date.

## Keyboard and VoiceOver

### Keyboard

- Native text entry with date parsing. The calendar button opens the panel, arrows move days and Page Up and Page Down change month.
- In the range calendar, Home and End go to the first and last day of the week.
- While the grid holds the keys, Up and Down move a week and Tab is ignored.
- Return chooses and closes. Escape or Command-period closes.
- A click outside the panel keeps a readable date typed in it.

### VoiceOver

- The open calendar panel shows `Enter a date like 2026-12-18.` below its typed entry when the text is invalid.
- Its day buttons read the full date with `Selected` or `Today` values.
- The month title is a header and the weekday row is hidden from VoiceOver.
- The closed field's value is the selection formatted with `display`. It does not announce an error or selected state.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 15 properties</b></summary>

| Property | Type | Default | Meaning |
|---|---|---|---|
| `itemID` | `String` | - | The id of the item the part stands for. |
| `label` | `String?` | `nil` | The label the caller supplies. |
| `selection` | `Binding<Date>` | - | The chosen value, held by the caller. |
| `range` | `ClosedRange<Date>?` | `nil` | The date range on offer, when one stands. |
| `width` | `CGFloat?` | `nil` | The width in points, when the caller names one. |
| `fillsWidth` | `Bool` | `false` | Takes the width of its form column instead of a fixed one. |
| `display` | `TranscriberDateDisplay` | `.medium` | How the field shows its date. |
| `alongside` | `[Date]` | `[]` | The dates of other fields as wide as this one, so all of them write in one form: the longest that holds every one of these dates. |
| `marksInvalid` | `Bool` | `false` | Draws the invalid edge for a form that already knows the date is wrong, such as an end before its start. |
| `locale` | `Locale` | `.autoupdatingCurrent` | The locale the calendar reads. |
| `timeZone` | `TimeZone?` | `nil` | The zone the field shows and reads in; nil keeps the locale calendar's own zone. A form whose draft stands in another zone passes it, so the day named matches the clock times. |
| `now` | `() -> Date` | `Date.init` | The current date the part reads. |
| `onTyping` | `((TranscriberTypedDate?) -> Void)?` | `nil` | Told what the text says on every keystroke, and nil once the field shows its own date again. |
| `onSubmit` | `() -> Void` | `{}` | Called after Return has committed the typed date, so the form can make its one decision. |
| `externalFocus` | `FocusState<Bool>.Binding?` | `nil` | A form can hold this binding to put the caret back after a refused save. |

</details>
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

- Calendar event editing file: `calendar-event-editing.swift`
- Calendar screen event form file: `calendar-screen-event-form.swift`
- Meeting chat scope picker file: `meeting-chat-scope-picker.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Never use SwiftUI `DatePicker` or a native date control.
- `TranscriberDatePickerModel` and `TranscriberCalendarLogic` hold month math and parsing.
