# Calendar

Calendar shows recorded meetings and events by day, week and month.

![Calendar](./screenshots/today-2.png)

| Fact | Value |
|---|---|
| Opens from | The page a person sees opens from the sidebar and Command-8. A stored false brings this older page back |
| Main code | [`calendar-screen.swift`](../../../native/sources/native-app/calendar-screen.swift) for the page a person sees, [`calendar-page-view.swift`](../../../native/sources/native-app/calendar-page-view.swift) for this older page |
| Words | [`calendar-screen-copy.swift`](../../../native/sources/native-app/calendar-screen-copy.swift) and [`calendar-copy.swift`](../../../native/sources/native-app/calendar-copy.swift) |

The page a person sees stands in `calendar-screen*.swift`, with `CalendarScreen` in `calendar-screen.swift` as its root view. An unset stored choice means on, so the new page is the default.

A stored false brings the older page back, and the words below describe that older page.

## What you can do

- Move to the previous or next day, week or month.
- Pick a day from the month picker or return to Today.
- Switch between Day, Week and Month.
- Click a meeting block to read its details in the pane at the right.
- Join or add a coming meeting from its block or from the pane.
- Tick open tasks in the pane.
- Play or stop a recorded meeting from the pane.
- Open the chosen meeting or open a chosen day.

## Layout

| Area | Holds | Built from |
|---|---|---|
| Action bar | Title, Back to today, primary action, Ask and Actions | [Action bar](../../components/organisms/action-bar/README.md) |
| Page bar | Date title, facts, arrows, Today and view switch | [Page bar](../../components/molecules/page-bar/README.md) |
| Notices row | Calendar access notice or a read failure line | [Notice](../../components/molecules/notice/README.md) |
| Day view | A full width timeline of meeting blocks across the shown hours | [Event card](../../components/molecules/event-card/README.md) |
| Week view | Seven equal day columns with the count and total time under each day name | [Event card](../../components/molecules/event-card/README.md) |
| Month view | Week rows of day cells with entries or counts | [Event card](../../components/molecules/event-card/README.md) |
| Detail pane | The chosen meeting with its action at the top, its tasks, people and folder | [Detail pane](../../components/organisms/detail-pane/README.md) |
| Month picker | Month arrows, week numbers and recorded or upcoming dots | [Date field](../../components/organisms/date-field/README.md) |

## Window width

| Width | What changes |
|---|---|
| Under 760 points | The meeting pane covers the whole page until closed. |
| Under 600 points | Month cells show counts only. |
| Under 56 points per Month cell | A Month cell shows a count instead of entries. |
| Under 240 points for the title | The page bar wraps its controls onto a second line. |

## States

| State | What shows | Picture |
|---|---|---|
| Loading | The hours column reads Loading until the range is read. | - |
| Empty day | Nothing on this day, or Nothing recorded on this day. | - |
| Read failure | The failure text and Recorded meetings still show. | - |
| Calendar access off | A notice with Allow access or Open System Settings. | - |
| Picker open | The month grid with recorded and upcoming dots. | - |
| Narrow pane | The chosen meeting covers the grid until closed. | - |

## Rules

### Range

- The page reads only the day, week or month it shows.
- The day and week fill the window height. The hour height grows with the window from a least of 56 points, and below that height the timeline scrolls.
- Empty hours at the start and end of a day stand outside the window. Meetings outside the normal hours widen it.
- An empty day and an empty week show the normal hours from 9 to 18.
- Past days show recorded meetings only. Today and future days hide events already stored as meetings.
- Overlapping blocks take side-by-side columns. A block stops before the next block in its lane, so meetings never cover each other.
- Week and Month count each block on the day it starts.
- The red present time label never covers an hour label. The hour label under it gives way.

### Blocks

- Tall shows the times, the title, the people and the folder. Medium shows the time range and the title.
- Short shows the time and the title on one line.
- A time stands whole as its range, then as its start, then not at all.
- A title breaks between words only. People stand whole or not at all.

### Day blocks

- A day block also shows its summary or last time sentence and its task count at every level.
- Its folder stands in the second column under the tall level. Day blocks share one time column and one action slot.
- A coming day block carries its Join button. A line with no data stands absent.
- A block carries no plate and no border at rest. Coral stands for the present moment only.
- A line at its left carries the colour of its folder. It stands full for a coming meeting and at 55 percent for a past one.

### Pane

- The pane stands closed until a meeting is clicked. Its action stands at the top under the facts.
- The cross and Escape close it, and its width is remembered.
- The pane offers Play only when the kept recording file is on disk.

### Month

- Today is marked only by the mark of the month grid on its number: a quiet disc with a coral dot. A day gets no plate on hover.
- A hovered day shows its state on its number only. The more line carries its own hover.
- A press on a day chooses it without a pane. A press on a meeting line chooses that meeting for the pane beside the month grid.
- The more line, a double press and Return open the day.

### Actions

- Join calls the meeting link, or creates a meeting when no link stands.
- Add to meetings creates a meeting from the event without opening a link.
- A task tick writes the checkbox line back into the meeting notes.
- Allow access requests calendar access when macOS can still ask.
- Open System Settings leads to the calendar privacy pane when access is off.

## Keyboard and VoiceOver

### Keyboard

- `Command-8`: opens Calendar.
- `Left` and `Right`: move a day, a week or one chosen day in Month.
- `Up` and `Down`: walk the chosen block in Week or move seven days in Month.
- `T`: goes to today.
- `D`, `W` and `M`: switch Day, Week and Month.
- `Return`: opens the chosen block or day.
- `Command-T`: joins the next meeting.
- `Escape`: closes the picker or the meeting pane.

### Keys of the page a person sees

The page in `calendar-screen*.swift` is on by default. It keeps the keys above, but not in a field, and no key steps to other days under an open form.

- `C`: a new event.
- `J` and `K`: one step back and on.
- `1` to `9`: a run of that many days.
- `/`: searches the calendar. `?`: opens the Actions panel, which lists every command with its key.
- `[` and `]`: show or hide the calendar column and the details panel.

### Keys for the chosen event, on the page a person sees

- `Up` and `Down`: choose the block before or after. While the date picker is open the arrows move its day and `Return` takes it.
- `Command` with an arrow: moves the chosen event a quarter hour or a day. With `Shift`, moves its end.
- `Delete`: deletes the chosen event after the question. `Command-Z`: takes the last change back.

### VoiceOver

- The date title reads the day, facts and Choose a day.
- Week day heads read the full date and Today.
- Month cells read the date, recorded count and to come count.
- The picker is named Choose a day and reads recorded and upcoming days.
- A block reads its title, start to end, state, folder and trailing fact.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/recipes/change-words.md)
- A picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/recipes/change-a-picture.md)
