# Date field

A date entry control with its own calendar panel, month header, weekday row, day cells and a typed date entry. Tier 2, a behaviour model and a Root with named slots. Follows Untitled UI's Date picker and React Aria's DateField.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `itemID` | `String` | - | The id of the item the part stands for. | stored property |
| `label` | `String?` | `nil` | The label the caller supplies. | stored property |
| `selection` | `Binding<Date>` | - | The chosen value, held by the caller. | stored property |
| `range` | `ClosedRange<Date>?` | `nil` | The date range on offer, when one stands. | stored property |
| `width` | `CGFloat?` | `nil` | The width in points, when the caller names one. | stored property |
| `fillsWidth` | `Bool` | `false` | Takes the width of its form column instead of a fixed one. | stored property |
| `display` | `TranscriberDateDisplay` | `.medium` | How the field shows its date. | stored property |
| `alongside` | `[Date]` | `[]` | The dates of other fields as wide as this one, so all of them write in one form: the longest that holds every one of these dates. | stored property |
| `marksInvalid` | `Bool` | `false` | Draws the invalid edge for a form that already knows the date is wrong, such as an end before its start. | stored property |
| `locale` | `Locale` | `.autoupdatingCurrent` | The locale the calendar reads. | stored property |
| `now` | `() -> Date` | `Date.init` | The current date the part reads. | stored property |
| `onTyping` | `((TranscriberTypedDate?) -> Void)?` | `nil` | Told what the text says on every keystroke, and nil once the field shows its own date again. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: date text in `callout` `textPrimary` with 10 points of leading padding, calendar button holding `calendarBlank` at `glyphSmall` in a 24 point square, month header, weekday row, day cell and date entry. The plain closed field stands 28 points high at the pop-up corner of 7 on `surfacePrimary`, with a 1 point `surfaceBorder` edge while valid, `listBorder` while disabled and `destructiveText` while invalid, under the 7 percent top highlight. The panel opens under the field and uses the same Menu panel surface. It keeps to its window where the window holds it beside the field, and takes the screen otherwise. The panel reads the person's locale calendar, which sets its month names, weekday symbols and first weekday. Two date fields that share a width write their dates in one form. `TranscriberDatePickerModel` and `TranscriberCalendarLogic` hold month math and parsing.

**Variants and sizes.** Two axes. `fillsWidth` is `false` (its own width) or `true` (the width of the form column). `display` sets how the closed field writes its date: `medium` by default, `weekday` such as "Thursday, 9 October 2025" wherever the field has room for the long form whole, and `shortWeekday` such as "Thu, 9 Oct 2025" only where it does not, two dates sharing a row among them. When the field is not focused, changes to `selection` or `shownDisplay` rewrite its text. A focused field preserves its in-progress text until submission or focus loss commits a readable date or restores the selected date. A field too narrow for its form writes a shorter one (`weekday`, then `shortWeekday`, then `medium`) and never cuts a date mid-word, while its chrome and what VoiceOver reads stay those of `display`. A weekday display takes the boxed chrome of the form fields beside it. The width defaults to 150 points, or takes the caller's fixed width. A typed date is read with or without its weekday, and the day number decides: `yyyy-MM-dd` first, then the locale medium, short and long forms. The field accepts a date range and locale rules. Typed entry validates the date.

**States.** Rest, focused, open, hover, selected, today, outside month, invalid and disabled. The calendar button is a 24 point square inside the closed field, with the hover, press and focus ring of the quiet button. The focus ring stands outside the field with the shared gap, so the coral edge of a wrong date stays visible under it. A form that already knows a date is wrong passes `marksInvalid`. A disabled field writes its date in `textTertiary` once, as every disabled word beside it, and its calendar glyph draws no plate of its own. The panel highlights the chosen day and the month header holds the previous button, the month title and the next button. Panel days draw selected on a filled accent circle with `onAccent` text, today on a 1 point `accentText` ring, and out of range in `textTertiary` with no action, and disabled days take no focus.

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

**Keyboard and accessibility.** Native text entry with date parsing. The calendar button opens the panel, arrows move days, Page Up and Down change month, Return chooses and Escape closes. While the grid holds the keys, Up and Down move a week and Tab is ignored. A click outside the panel keeps a readable date typed in it. The open calendar panel shows `Enter a date like 2026-12-18.` below its typed entry when the text is invalid and its day buttons read the full date with `Selected` or `Today` values. The month title is a header and the weekday row is hidden from VoiceOver. The closed field marks invalid text with its destructive edge. Its VoiceOver value is the selection formatted with `display` and does not separately announce an error or selected state.

**Usage.**

- Use it for date range filters in the Chat scope picker and any form date.
- Pass `fillsWidth: true` when the field shares a form column with other fields, so it takes the column's width instead of a fixed one.
- Pass `onTyping` in a form that acts on a button. A button leaves the caret in the field, so the form reads `TranscriberTypedDate` instead of the last committed date, and refuses text that cannot be read.
- Use `TranscriberPopUpButton` for a closed list of options.
- Use `TranscriberCalendarPanelView` directly for a graphical day picker button inside a menu panel.
- Never use SwiftUI `DatePicker` or a native date control.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/calendar-event-editing.swift`: Calendar event editing file, 1 mention.
- `app/native/sources/native-app/meeting-chat-scope-picker.swift`: Meeting chat scope picker file, 2 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Date field gallery](../../../../../assets/screenshots/components/dark/date-field.png)

Swift: `TranscriberDateField(...)` and `TranscriberDatePickerModel` in `date-field.swift`.

## Source

- [`date-field.swift`](date-field.swift)
