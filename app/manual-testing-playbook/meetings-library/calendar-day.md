---
title: "MUE-273 -- Calendar day"
description: "This scenario checks the Calendar page a person sees now: the calendar column with its search and eyes, the head row, the all-day strip, the day, week and month grids, the right panel and the page keys."
version: 1.0.0.0
---

# MUE-273 -- Calendar day

---

## 1. OVERVIEW

This scenario checks the Calendar page that is on by default. A person opens it and sees the calendar column at the left, one head row, the all-day strip, the grid of days or the month, and the details panel at the right. The column searches the shown events and hides a calendar on this page only. The head carries New event, the view menu, Today and the arrows. The panel shows the chosen meeting or event, the chosen day, or the form of a new event. The page reads only the range it shows.

---

## 2. SCENARIO CONTRACT

Needs: calendar-event, permission

Preconditions:
- Skilled Transcriber is open and reads the calendar that holds the fixture calendar events.
- The fixture calendar holds the fixture calendar event today and one more event tomorrow. Create them if they are not there yet.
- The fixture calendar holds one all-day event this week. Create it if it is not there yet.
- No meeting is recording.

- Feature ID: MUE-273
- Feature Name: Calendar day
- Scenario Objective: The Calendar page shows its five areas, moves by views, arrows, keys and the small month, searches and hides in the column, and keeps its stored choices across a relaunch.
- Exact Prompt: `I want to see my week with its calendars beside it, search my events and hide one calendar without turning it off.`

### Exact Command Sequence

1. Click **Calendar** in the sidebar under **Meetings** and read the page. Hold the pointer over the row and read the key cap.
2. Read the head row from left to right. Find the New event button with its key cap, the view menu, Today, the back and forward arrows, Ask, Actions, and the buttons that show and hide the column and the panel.
3. Press D, then W, then M, and read the grid each time. Press 3 and read the run of three days. Press W again.
4. Press Right and Left and read the days that follow. Press J and K and read the same steps. Press T and read today again.
5. Click the fixture event's block and read the panel. Double click another block and read what opens. Right click a block and read its row menu. Press Escape.
6. Press / and type part of the fixture event's title. Read the blocks the search marks. Clear the field and press Escape.
7. Click the eye row of one calendar in the column and read the grid. Click it again and read the grid back.
8. Click a day in the small month of the column and read the day that opens. Fold the column with its head button, click the date title and read the picker. Pick a day and read it.
9. Click the arrow at the left of the all-day strip and read the folded row of counts. Click it again.
10. Press [ and read the column go. Press [ again. Press ] and read the panel go. Press ] again. Press ? and read the list of shortcuts. Press Escape.
11. Set the window narrow and read the page. Set it back.
12. Quit and reopen Skilled Transcriber. Open Calendar and read the page.

### Expected Signals

- Step 1: the page opens with the column at the left, the head row over the grid, the strip under the head and the panel at the right. The sidebar row shows Command-8 in place of its count.
- Step 2: the head names the month and year and the week number. New event stands with its C key cap. The view menu names the current view. Today, the arrows, Ask with Command J and Actions with Command K stand in the row.
- Step 3: D shows one day, W seven, M the week rows of the month, and 3 a run of three day columns. The view menu's closed title says what the grid shows.
- Step 4: Right and Left step by what the view shows. J and K step the same way. T brings today back and the grid brings the present time into view.
- Step 5: a click chooses the block and the panel shows its facts, people, folder and join. A double click opens the meeting or joins the event. The row menu offers the event's actions. Escape closes what stands open.
- Step 6: the search field stands at the top of the column and the blocks that match carry a mark. Clearing the field and Escape close the search.
- Step 7: the hidden calendar's blocks leave the grid and its row shows an outline square and a crossed eye. The reminders and the Today band still read that calendar. A second click brings the blocks back.
- Step 8: the small month picks the day and the grid moves to it. With the column folded the date title opens the same month as a picker, and a pick moves the page.
- Step 9: the strip folds to one row of counts over the day columns and unfolds again.
- Step 10: [ shows and hides the column, ] shows and hides the panel, and ? opens the list of every command with its key.
- Step 11: in a narrow window the column folds away and opens over the grid on its button, and the panel covers the page until it is closed. Nothing is cut through its middle.
- Step 12: the page opens on the day and in the view it was left in, with the column, the strip and the panel as step 10 left them.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the five areas stand as described, the views and the keys move the page, the search marks the matching blocks, the eye hides a calendar on this page only, the small month and the picker move the day, the strip folds, the narrow window folds without cutting, and the stored choices survive a relaunch.
- FAIL when a view shows the wrong days, a key does something another page owns, the search marks nothing or marks the wrong blocks, the eye turns a calendar off everywhere, the picker loses its week numbers or dots, the strip cannot fold, or a stored choice is lost.

### Failure Triage

1. Check that the calendar holding the fixture events is turned on under Settings > Meetings, since the page reads only the calendars Skilled Transcriber follows.
2. Check the time zone of the Mac, since the page reads the local day.
3. Check whether the column was folded by the narrow window rather than by its button, since a folded column opens over the grid instead of beside it.
4. Check the stored choices when a relaunch shows another state, since the hidden calendars, the folded strip and the hidden column are remembered under their own keys.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example no calendar access.
- Undo: put the window width back, show the column and the panel if they were left hidden, unfold the strip if it was left folded, show every calendar again that was left hidden, and delete the fixture calendar events.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Calendar day](../../feature-catalog/features--meetings-library-calendar-page.md#calendar-day) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Meetings library
- Playbook ID: MUE-273
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meetings-library/calendar-day.md`
