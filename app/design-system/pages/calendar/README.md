# Calendar

Calendar shows recorded meetings and events by day, week and month.

![Calendar](../../components/organisms/calendar/calendar.png)

| Fact | Value |
|---|---|
| Opens from | Sidebar, Command-8 |
| Main code | [`calendar-page-view.swift`](../../../native/sources/native-app/calendar-page-view.swift) |
| Words | [`calendar-copy.swift`](../../../native/sources/native-app/calendar-copy.swift) |

## What you can do

- Move to the previous or next day, week or month.
- Pick a day from the month picker or return to Today.
- Switch between Day, Week and Month.
- Select a block, card or day to read its details.
- Join or add the next meeting.
- Tick open tasks on cards and in the pane.
- Play or stop a recorded meeting from the pane.
- Open the chosen meeting or open a chosen day.

## Layout

| Area | Holds | Built from |
|---|---|---|
| Action bar | Title, Back to today, primary action, Ask and Actions | [Action bar](../../components/organisms/action-bar/README.md) |
| Page bar | Date title, facts, arrows, Today and view switch | [Page bar](../../components/molecules/page-bar/README.md) |
| Notices row | Calendar access notice or a read failure line | [Notice](../../components/molecules/notice/README.md) |
| Day view | Hour column and Prepare or Left open cards | [Card](../../components/organisms/card/README.md) |
| Week view | Seven day columns on an hour grid | [Card](../../components/organisms/card/README.md) |
| Month view | Week rows of day cells with entries or counts | [Calendar](../../components/organisms/calendar/README.md) |
| Detail pane | Chosen meeting or day with tasks, people and actions | [Detail pane](../../components/organisms/detail-pane/README.md) |
| Month picker | Month arrows, week numbers and recorded or upcoming dots | [Date field](../../components/organisms/date-field/README.md) |

## Window width

| Width | What changes |
|---|---|
| Under 760 points | Day stacks cards above hours, and the Week or Month pane covers the grid. |
| Under 600 points | Weekend columns match weekday width and Month cells show counts only. |
| Under 64 points per Week column | A Week block shows its time only. |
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
| Narrow pane | The chosen meeting or day covers the grid until closed. | - |
| Finished group | Finished today, N meetings rests under the cards. | - |

## Rules

### Range

- The page reads only the day, week or month it shows.
- Day starts at hours 9 to 18 and widens to fit blocks and now.
- Past days show recorded meetings only.
- Today and future days hide events already stored as meetings.
- Overlapping blocks take side-by-side columns.
- Week and Month count each block on the day it starts.

### Cards and pane

- Left open cards list tasks a past meeting left open.
- Prepare cards list tasks and a summary from the last meeting of the same series.
- The next upcoming card carries Join or Add to meetings.
- Week pane shows the chosen meeting and Month pane shows the chosen day.
- Week pane offers Play only when the kept recording file is on disk.
- A finished row opens its meeting and the group shows five cards.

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
- `Escape`: closes a covering pane in Week or Month.

### VoiceOver

- The date title reads the day, facts and Choose a day.
- Week day heads read the full date and Today.
- Month cells read the date, recorded count and to come count.
- The picker is named Choose a day and reads recorded and upcoming days.
- A block reads its title, start to end, state and trailing fact.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/recipes/change-words.md)
- A picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/recipes/change-a-picture.md)
