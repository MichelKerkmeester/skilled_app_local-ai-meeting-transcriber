---
title: "MUE-273 -- Calendar day"
description: "This scenario checks the Calendar day for MUE-273: one day with its hours filling the window and its meetings as blocks, the date picker, the page keys and a sidebar entry that moves no present key."
version: 1.0.0.0
---

# MUE-273 -- Calendar day

---

## 1. OVERVIEW

This scenario checks the Calendar page. A person moves to any day and sees its meetings by the hour across the full width. Each block shows its summary or last time sentence and its open task count. A click opens the meeting in the pane at the right. The date title opens a month picker with week numbers and marks. The reminders keep their window while the page reads its own range.

---

## 2. SCENARIO CONTRACT

Needs: calendar-event, permission

Preconditions:
- Skilled Transcriber is open and reads the calendar that holds the fixture calendar events.
- The fixture calendar holds a recorded meeting yesterday with one open task in its notes. Use a disposable meeting of your own if the library has none.
- The fixture calendar holds one coming event today with a disposable test URL that opens nothing real. Create it if it is not there yet.
- No meeting is recording.

- Feature ID: MUE-273
- Feature Name: Calendar day
- Scenario Objective: The Calendar page shows today and another day by the hour with their blocks, jumps by picker and keys, keeps every present sidebar key and its place, and leaves the reminders as they were.
- Exact Prompt: `I want to look at any day with its meetings and see what to prepare or what was left open.`

### Exact Command Sequence

1. Click **Calendar** in the sidebar under **Meetings** and read the row. Hold the pointer over it and read the key cap.
2. Click the **Calendar** button in the Today header of the Meetings page and read the page. Open **Actions** with Command-K and pick **Calendar**.
3. Press Command-8 and read the page. Open the View menu and read its Calendar item and key.
4. Read the title, the facts line and the blocks. Find the next meeting and its join button.
5. Press Left and read yesterday. Click its first block and read the pane with its summary and open tasks.
6. Press T and read today again. Press Right twice and read the day after tomorrow.
7. Click the date title and read the picker. Press Right and Return and read the day that opens. Open the picker again and press Escape.
8. Tick one open task in the pane of a past meeting, leave the page and come back. Open that meeting and read its notes.
9. Click **Open meeting** in the pane of the chosen past meeting and read the meeting page. Go back with the mouse back button.
10. Drag the Calendar row below Templates in the sidebar. Press Command-2 and read which page opens. Press Command-8 and read the page. Reset the sidebar order from the row menu.
11. Set the window narrow and read the page. Set the zoom to 150 percent and read it again. Set both back.
12. Quit and reopen Skilled Transcriber. Open Calendar and read the day it shows.

### Expected Signals

- Step 1: the Calendar row stands in Library straight after Meetings and its folders, with the calendar icon. The pointer shows Command-8 in place of its count.
- Step 2: the button and the Actions row open the Calendar page on today each time.
- Step 3: Command-8 opens the page. The View menu lists Calendar after the numbered items with Command-8.
- Step 4: the title is today with its weekday. The facts line names the week, the recorded count and length, any live meeting, the count to come and the next time. Every meeting stands as a block at its time across the full width, with a coloured line at its left in the colour of its folder or gray with no folder. Today carries a red line at the present time. Coming blocks carry their join button. No pane stands open. The action bar at the top names Calendar, Previous or next day, the join of the next meeting and Actions with Command-K, and Command-K opens the panel with the day actions by name.
- Step 5: yesterday shows its recorded blocks. A click on a block opens its pane with the summary line and the open tasks, and Open meeting stands at the top of the pane under its facts.
- Step 6: T brings today back. Right moves one day each press and the title, facts and blocks follow.
- Step 7: the picker opens under the title with the month name, week numbers, a filled dot for recorded meetings and an open ring for coming ones, the chosen day filled and its week marked. The days of the months before and after stand dimmed at its corners and its foot reads Pick a day or week. Right rings the next day and Return opens it. Escape closes the picker without moving.
- Step 8: the ticked task shows done in the pane, still shows done after leaving and returning, and the meeting notes hold it done.
- Step 9: Open meeting shows the meeting page of the chosen meeting. The back button returns to the same day.
- Step 10: Calendar stands below Templates and keeps Command-8 wherever it stands. Command-2 opens Templates in the new order as it did before the row existed. Reset puts Calendar back after Meetings.
- Step 11: below 760 unzoomed points the pane covers the grid until closed. At 150 percent blocks show the shorter text level and nothing is cut through its middle. In a narrow window the page bar wraps its choice onto a second line.
- Step 12: the page opens and shows a day with its hours. Reminders and the Today band read the same events as before.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when today and another day show their blocks as described, the picker and the keys move the day, a ticked task stays ticked in the notes, every present sidebar key opens the page it opened before and Calendar keeps Command-8 in every order, and the narrow window covers without cutting.
- FAIL when a present key opens another page than before, a meeting shows twice or not at all, a past day shows a coming event that was never recorded, the picker loses its week numbers or marks, the ticked task is lost, or the reminders change their window.

### Failure Triage

1. Check that the calendar holding the fixture events is turned on under Settings > Meetings, since the page reads only the calendars Skilled Transcriber follows.
2. Check whether only events with a meeting link are shown and the fixture event has its video call link, since that choice hides events without one.
3. Check the time zone of the Mac, since the page reads the local day.
4. Check the saved sidebar order in the row menu when a key opens another page than step 10 expects, since a moved row takes the number of its new place. Calendar alone keeps Command-8.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example no calendar access.
- Undo: untick the fixture task if step 8 ticked a real task of yours, delete the fixture calendar event, put the window width and the zoom back, and reset the sidebar order if step 10 did not.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [`meetings-library/calendar-day.md`](../../feature-catalog/meetings-library/calendar-day.md) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Meetings library
- Playbook ID: MUE-273
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meetings-library/calendar-day.md`
