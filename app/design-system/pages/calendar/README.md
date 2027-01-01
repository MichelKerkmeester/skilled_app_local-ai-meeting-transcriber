# Calendar

Calendar shows recorded meetings and calendar events by day, week and month.

![Calendar](./screenshots/calendar-screen-panel-invite.png)

| Fact | Value |
|---|---|
| Opens from | The sidebar and Command-8 |
| Main code | [`calendar-screen.swift`](../../../native/sources/native-app/calendar-screen.swift) and the other `calendar-screen*.swift` files |
| Words | [`calendar-screen-copy.swift`](../../../native/sources/native-app/calendar-screen-copy.swift) and the other screen copy files |

This is the only calendar page.

## What you can do

- Move by day, week or month, show a run of one to nine days, and return to Today.
- Click a block to read its panel: facts, guests, last time and open tasks.
- Join a coming meeting from its block or from the head row.
- Write a new event in the panel. Without guests it saves itself, while guests need Send invite or Send update and leaving asks first.
- Search the shown events, and show or hide a calendar on this page.
- Pick a day from the small month in the calendar column.
- Play a recorded meeting and tick its open tasks from the panel.

### Every calendar, and events without a meeting

- See every calendar the Mac and the accounts hold, including one turned off in Settings, and show it on this page only.
- Turn on Other events, the switch last under the calendar list. Its help says Events without a meeting, and it shows timed events without a meeting link.

## Layout

| Area | Holds |
|---|---|
| Side nav rail | The pages of the app, left of the page |
| Calendar column | Search, New event, the small month and the calendars |
| Head row | Date title, arrows, Today, the view switch, Join, New event, Ask and Actions |
| All day strip | The all day events of the shown days |
| Day and week grid | Hour rows with the blocks of each shown day |
| Month grid | Week rows of day cells with their entries |
| Details panel | The chosen block, the event form, or the next meeting with open tasks |

## Window width

| Width | What changes |
|---|---|
| A page under 1132 points | The calendar column folds. Its head button opens it over the grid |
| Under 760 points | The details panel covers the page until closed |
| Under 520 points | At most three day columns show |
| 240 points | The covering form keeps its offered width. Footer actions and the four leaving choices stack without clipping |

## States

| State | What shows | Picture |
|---|---|---|
| Chosen event | Its panel beside the week grid | [View](./screenshots/calendar-screen-panel-invite.png) |
| Day | One day with its blocks and the idle panel | [View](./screenshots/calendar-grid-day.png) |
| Month | The month grid with today marked | [View](./screenshots/calendar-screen-reach-month.png) |
| New event without guests | The form has no Save button, only quiet Cancel | [View](./screenshots/calendar-screen-notion-new-without-guests.png) |
| Guests and send choices | Cancel and Send invite, with Save without mail in the open menu More ways to save | [View](./screenshots/calendar-screen-notion-guest-menu.png) |
| Leaving with guests | Send, Save without mail, Keep editing and Discard | [View](./screenshots/calendar-screen-notion-leave.png) |
| Leaving at 240 points | All four choices remain readable | [View](./screenshots/calendar-screen-notion-leave-240.png) |
| Guest suggestions | The shared panel floats under the guest field | [View](./screenshots/calendar-screen-notion-suggestions.png) |
| Typed length | Start, arrow, end and length stand on one line mid-edit | [View](./screenshots/calendar-screen-notion-length.png) |
| Draft hue | The draft block wears the chosen calendar's green | [View](./screenshots/calendar-screen-notion-draft-hue.png) |
| Discard question | Keep editing and Discard on the shared card | [View](./screenshots/calendar-screen-notion-discard.png) |
| Saved notice | Event saved stands with Undo | [View](./screenshots/calendar-screen-notion-saved.png) |
| Form at 240 points | Cancel and Send invite remain readable without clipping | [View](./screenshots/calendar-screen-notion-narrow-240.png) |
| Question before a write | The question card over the page | [View](./screenshots/calendar-screen-write-delete.png) |
| Empty day | The day says so | [View](./screenshots/calendar-grid-day-empty.png) |
| No access | The access notice and the unreadable account | [View](./screenshots/calendar-screen-write-unreadable.png) |
| Narrow window | The page at its smallest width | [View](./screenshots/calendar-screen-reach-520.png) |
| 150 percent | The week at 150 percent | [View](./screenshots/calendar-screen-reach-week-150.png) |
| Every calendar | The column lists every calendar, hidden ones with their eye, the switch last | [View](./screenshots/calendar-screen-every-calendar-column.png) |
| Events without a meeting off | The week with the switch off and its quiet count of held events | [View](./screenshots/calendar-screen-events-without-meeting-off.png) |
| Events without a meeting on | Timed events without a meeting, a step quieter in their own colour | [View](./screenshots/calendar-screen-events-without-meeting-on.png) |
| Event without a meeting chosen | Its panel has no Join button and no Add to meetings, and names its calendar | [View](./screenshots/calendar-screen-event-without-meeting-chosen.png) |
| Month with plain events | Timed events without a meeting in their days, a step quieter than meetings | [View](./screenshots/calendar-screen-month-plain-events.png) |
| Switch at 150 percent | The week with the switch on at 150 percent | [View](./screenshots/calendar-screen-events-without-meeting-150.png) |
| Switch in a narrow window | The column over the grid, its switch row last under the list | [View](./screenshots/calendar-screen-events-without-meeting-narrow.png) |
| Add to meetings at the foot | The quiet button beside the icons of an event no meeting stands behind | [View](./screenshots/calendar-screen-add-meetings.png) |
| Add to meetings at 240 points | The foot gives its label up before it wraps | [View](./screenshots/calendar-screen-add-meetings-240.png) |
| Add to meetings at 150 percent | The same foot, one line, at 150 percent | [View](./screenshots/calendar-screen-add-meetings-150.png) |
| Trash in the form foot | The quiet trash at the leading edge of a stored event's form | [View](./screenshots/calendar-screen-add-trash.png) |
| The trash's question | The same delete question the panel foot asks | [View](./screenshots/calendar-screen-add-trash-open.png) |
| Trash at 240 points | Trash and Cancel remain whole | [View](./screenshots/calendar-screen-add-trash-240.png) |
| Trash at 150 percent | The same foot at 150 percent | [View](./screenshots/calendar-screen-add-trash-150.png) |
| The standing all day row | One line high over a week without all day events | [View](./screenshots/calendar-screen-add-allday.png) |
| The free cell's draft | A click on the free cell makes an all day draft on that day | [View](./screenshots/calendar-screen-add-allday-open.png) |
| The all day form at 240 points | The draft the free cell makes, at 240 points of panel | [View](./screenshots/calendar-screen-add-allday-240.png) |
| The standing row at 150 percent | The row keeps its height at 150 percent | [View](./screenshots/calendar-screen-add-allday-150.png) |
| The zone word | The word beside All day in a new draft's form, with its caret | [View](./screenshots/calendar-screen-add-zone.png) |
| The zone menu | This Mac, then recent, then all, with a search field | [View](./screenshots/calendar-screen-add-zone-open.png) |
| The zone menu at 240 points | The search field and rows remain readable | [View](./screenshots/calendar-screen-add-zone-open-240.png) |
| The zone menu at 150 percent | The rows stay whole at 150 percent | [View](./screenshots/calendar-screen-add-zone-open-150.png) |
| The type row | Event, Focus time, Out of office on a primary Google calendar | [View](./screenshots/calendar-screen-add-type.png) |
| The type menu | The three choices open from the row | [View](./screenshots/calendar-screen-add-type-open.png) |
| The type menu at 240 points | The choices remain readable | [View](./screenshots/calendar-screen-add-type-open-240.png) |
| The type menu at 150 percent | The choices stay whole at 150 percent | [View](./screenshots/calendar-screen-add-type-open-150.png) |

## Rules

### Blocks

- A block takes the hue nearest its own calendar's colour. Coral stands for the present moment only.
- Blocks that start close together share the width of their day.
- A live block stands coral with a recording dot. A declined invitation stays struck through.
- A past block keeps its hue at the past strength.
- An event no meeting stands behind keeps its calendar's hue a step quieter than a meeting. It has no Join button and never counts as a meeting in the day head or the week facts.
- Its month line draws the same quiet step, and it never stands as the next meeting, also beyond the shown range.

### Panel

- A wide window shows the idle panel: the next meeting, last time, open tasks and the week.
- A chosen block opens its own panel. The cross and Escape close it.
- A section stands only while it holds a line: a folder its picker already names takes no second line.
- A new event or an edit opens the form in the panel.

### Writes

- Without guests, Return or Command-Return saves one finished edit through the commit gate.
- A click outside the form, another event or day, or leaving the page saves it too.
- With guests nothing saves or sends by itself. Cancel stands beside Send invite or Send update.
- The menu More ways to save holds Save without mail. Leaving asks Send, Save without mail, Keep editing (the default) or Discard.
- A repeating event asks its scope before any write. A delete keeps its question, and Escape never writes or sends.
- A view only calendar asks to allow editing before it takes a new event.
- A click-away destination opens after the write lands. A notice then offers Undo.
- A failed write keeps the form and offers Try again.

### Column

- The column lists every calendar of the accounts and of the Mac, each shown or hidden here. One turned off in Settings stands hidden with the same eye.
- Showing a calendar here turns on no reminder and no recording. The page reads a calendar only while it shows it, so the eye reads the range again.
- The small month picks a day. The date title opens the picker while the column is folded.
- An account whose calendars were refused says so beside its name, and the notice under the head does not repeat it.
- Without calendar access the On this Mac group says so with the present words and the present button.
- Last under the list stands the switch Other events, one line at every width, with the shared switch part. Its help and spoken name say Events without a meeting.
- The same row stands in the Actions menu as Show events without a meeting, and no key turns it.
- The switch is off by default and stored on the page. While it is off, the row says quietly how many events the shown range holds back, as in 3 events hidden.

## Keyboard and VoiceOver

### Keyboard

- `Command-8`: opens Calendar. `T`: goes to today. `D`, `W` and `M`: switch Day, Week and Month.
- `Left` and `Right`: move a day or a week. `J` and `K`: one step back and on.
- `1` to `9`: a run of that many days. `/`: searches the calendar.
- `?`: opens the Actions panel, which lists every command with its key.
- `[` and `]`: show or hide the calendar column and the details panel.
- `Escape`: closes the picker or panel. In the form it never writes or sends.
- A filled new draft asks before discarding it, and a changed event restores its stored values. `Command-T` joins the next meeting.
- `Return` in a one-line field and `Command-Return`: save a changed event without guests once. Return in Guests only adds the guest.

### Keys for the chosen event

- `Up` and `Down`: choose the block before or after. `Return`: opens the chosen block or day.
- `C`: a new event. `Delete`: deletes the chosen event after the question.
- `Up` and `Down`: choose the block before or after. While the date picker is open the arrows move its day and `Return` takes it.
- `N`: chooses the next event. `B` or `Shift-N`: the one before.
- `Command` with an arrow: moves the chosen event a quarter hour or a day. With `Shift`, moves its end.
- `Command-Z`: takes the last change back.

### VoiceOver

- The date title reads the day and Choose a day.
- A block reads its title, its time range, its state and its folder.
- The column is named Calendar column and the panel Details panel.
- A day head reads the full date and its summary.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
- A picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-picture.md)
