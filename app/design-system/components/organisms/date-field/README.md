# Date field

A date entry control with its own calendar panel and a typed date entry.

![Date field gallery](date-field.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberDateField` |
| Code | [`date-field.swift`](../../../../native/sources/native-app/design-system/organisms/date-field.swift) |
| Follows | Untitled UI Date picker and React Aria DateField |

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
- The panel header holds the previous button, month title and next button.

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
- The ends are solid circles joined by a band. Days of the months beside stand quieter and can be picked.
- Today carries the 1 point outline unless an end or the keyboard ring stands on it.
- The arrows move a day or a week, Page Up and Page Down a month, and Return picks.
- Escape steps back. A month arrow takes the keyboard's day into the month it shows.
- The shared focus ring shows once the keyboard is in use, also on an end.

## States

| State | What changes |
|---|---|
| Rest | `surfacePrimary` fill, `surfaceBorder` edge and `textPrimary` date. |
| Hover | `backgroundHover` fill while enabled, unfocused and closed. |
| Focused | The shared focus ring stands outside the field with the shared gap. |
| Open | Panel shows, calendar glyph takes `textSecondary`. |
| Invalid | Edge takes `destructiveText`, or `marksInvalid` forces it for a known wrong date. |
| Disabled | Date takes `textTertiary`, edge `listBorder` and glyph no plate. |
| Panel selected | Chosen day on a `surfaceSelected` circle with the strong edge and `textPrimary` text. |
| Panel today | A 1 point `accentText` ring outlines today. |
| Panel disabled day | `textTertiary`, no action and no focus. |
| Panel outside month | Days of other months stay blank. |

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
| `now` | `() -> Date` | `Date.init` | The current date the part reads. |
| `onTyping` | `((TranscriberTypedDate?) -> Void)?` | `nil` | Told what the text says on every keystroke, and nil once the field shows its own date again. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 51 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `hairline` | `1 px` | A one point rule at every zoom. |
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
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `TranscriberDateFieldMetrics.weekdayRowHeight` | `rem(20)` | The height of the calendar weekday row. |
| `TranscriberDateFieldMetrics.panelWidth` | `rem(260)` | The width of the calendar panel. |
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

- Calendar event editing file: `calendar-event-editing.swift`
- Meeting chat scope picker file: `meeting-chat-scope-picker.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Never use SwiftUI `DatePicker` or a native date control.
- `TranscriberDatePickerModel` and `TranscriberCalendarLogic` hold month math and parsing.
