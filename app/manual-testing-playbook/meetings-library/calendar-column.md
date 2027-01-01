---
title: "MUE-281 -- Calendar column"
description: "This scenario searches the shown events, hides a calendar on the page only, picks a day in the small month and chooses the default calendar for new events."
version: 1.0.0.0
---

# MUE-281 -- Calendar column

---

## 1. OVERVIEW

This scenario checks the calendar column of the Calendar page. A person searches the shown events, hides one calendar on this page only, picks a day in the small month, folds the column in a narrow window, chooses the default calendar for new events, and turns the page's switch for events without a meeting on and off. No step writes to a calendar.

---

## 2. SCENARIO CONTRACT

Needs: calendar-event, permission

Preconditions:
- Skilled Transcriber is open and reads at least two calendars, so that hiding one leaves another visible.
- The fixture calendar holds the fixture calendar event today.
- No meeting is recording.

- Feature ID: MUE-281
- Feature Name: Calendar column
- Scenario Objective: The column searches the shown events, hides a calendar on this page only, picks a day, folds in a narrow window and keeps the default calendar for new events.
- Exact Prompt: `I want to search my events in the column, hide one calendar just on this page, and choose where new events go.`

### Exact Command Sequence

1. Open Calendar and read the column from top to bottom. Find the magnifier, the small month and the list of calendars grouped by account.
2. Click the magnifier or press / and type part of the fixture event's title. Read the blocks the search marks in the grid.
3. Clear the field and press Escape. Read the search go.
4. Click the row of one calendar and read the grid. Read the row's square and eye. Open Settings > Meetings and read that the calendar is still turned on there.
5. Click the row again and read the blocks back.
6. Click a day in the small month and read the day the grid moves to. Read the dots on the days with recorded meetings and coming events.
7. Click **Make default for new events** in the row menu of a calendar that takes events. Read the Default mark.
8. Click **New event** in the head and read the calendar the form stands on. Close the form with Escape.
9. Set the window narrow and read the column fold away. Click the column button in the head and read it open over the grid. Set the window back.
10. Read the last row under the calendar list: the switch **Other events**, off by default, whose help and spoken name say Events without a meeting. Turn it on and read the timed events without a meeting link appear in the grid, a step quieter than meetings in their own calendar's colour. Turn it off again and read the row say quietly how many the shown range holds back, as in 3 events hidden.
11. Quit and reopen Skilled Transcriber. Open Calendar and read the column.

### Expected Signals

- Step 1: the column stands at the left with the search mark at its top, the small month under it with week numbers and dots, and the calendars under their account names. The Mac's calendars stand under On this Mac.
- Step 2: the search field takes the typed text and the matching blocks carry a mark in the grid. Command F still opens the global search, not this field.
- Step 3: an empty field that loses the caret closes itself. Escape clears the text and closes the field.
- Step 4: the hidden calendar's blocks leave the grid and its all-day bars leave the strip. The row shows an outline square and a crossed eye. Settings still lists the calendar as turned on, and the reminders still read it.
- Step 5: the blocks and bars come back and the row shows its filled square.
- Step 6: the grid moves to the picked day. A filled dot marks a day with recorded meetings and an open ring a day with coming events.
- Step 7: the row carries the Default mark and the mark leaves the earlier default.
- Step 8: the form's calendar field stands on the default calendar. Escape drops the draft and writes nothing.
- Step 9: below the fold width the column leaves the page and its head button opens it over the grid. A click beside it closes it.
- Step 10: with the switch on, timed events without a meeting link stand in the grid a step quieter than meetings, with no Join button on their blocks. With it off they leave again and the row says quietly how many the shown range holds back, or says nothing when none are held.
- Step 11: the hidden calendar stays hidden, the default stays chosen, the switch keeps its stored state and the column stands as it was left.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the search marks the matching blocks, the eye hides a calendar on this page only, Settings and the reminders are untouched, the small month picks a day, the default calendar takes new events, the switch shows and hides the events without a meeting with its quiet count, the narrow window folds the column over the grid, and the choices survive a relaunch.
- FAIL when the search marks nothing or the wrong blocks, the eye turns a calendar off in Settings or for the reminders, the switch changes any reminder or list outside the page, the default mark sticks to a calendar that cannot take events, or a stored choice is lost.

### Failure Triage

1. Check that at least two calendars are read, since hiding the only calendar leaves an empty grid by design.
2. Check whether the calendar was turned off in Settings rather than hidden on the page, since it then stands in the column hidden until the eye shows it on this page, and showing it here never turns it on in Settings.
3. Check the account whose list could not be read, since its group says why under its name instead of showing rows.
4. Check the stored choices when a relaunch shows another state, since the hidden calendars, the shown calendars, the switch and the default are remembered under their own keys.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when fewer than two calendars are read, and name that blocker.
- Undo: show every calendar again that step 4 hid, make the calendar that was the default before the run the default again from its row menu, put the switch back as it was before step 10, put the window width back, and delete the fixture calendar event.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Calendar column](../../feature-catalog/features--meetings-library-calendar-page.md#calendar-column) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Meetings library
- Playbook ID: MUE-281
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meetings-library/calendar-column.md`
