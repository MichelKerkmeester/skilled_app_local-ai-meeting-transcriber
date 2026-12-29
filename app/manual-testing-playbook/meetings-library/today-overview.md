---
title: "MUE-247 -- Today overview"
description: "This scenario checks Today overview for MUE-247: the week timeline above the Meetings page shows the days that hold meetings and events, a busy day ends in a count that opens Calendar, an empty rest of the week opens the next busy week with its first day ringed, and the live meeting keeps Stop behind its warning."
version: 1.2.0.0
---

# MUE-247 -- Today overview

---

## 1. OVERVIEW

This scenario checks the week timeline at the top of the Meetings page. Seven day columns stand in every scope, also on an empty day or week. Today is its number in a filled circle. A live block is coral, a coming block carries the colour line of its folder, and a busy day ends in "+N" that opens the day in Calendar. When the rest of this week holds nothing, the strip opens on the next week that has a meeting and rings its first busy day. While a recording runs, one line under the week header shows its clock, capture mode and Stop. While no calendar can be read, one quiet line under the strip names the missing access with the Calendar page button, and the fold folds it away. A coming meeting keeps its join, capture mode and models in its panel and in the menu of its block. It is the first thing on the page, so a wrong event, a strip that vanished, or a Stop without its warning misleads every glance at it.

---

## 2. SCENARIO CONTRACT

Needs: recording, calendar-event

Preconditions:
- Skilled Transcriber is open and reads the calendar that holds the fixture calendar event.
- The fixture recording is in the library with the title `Lantern Orchard check-in` and was made today.
- The fixture calendar event starts 30 minutes from now. Create it if it is not there yet, with a disposable test URL that opens nothing real.
- No meeting is recording.

- Feature ID: MUE-247
- Feature Name: Today overview
- Scenario Objective: The week timeline shows the fixture event and today's meetings as blocks in their day columns, works from the keyboard and pointer, folds to its header and line, opens the next busy week ringed when this week is empty, and a live block keeps Stop behind its warning.
- Exact Prompt: `I want to see my meetings of today at the top of my meetings.`

### Exact Command Sequence

1. Click **Meetings** in the sidebar. Open **Filter** beside the search field and choose **All meetings**.
2. Read the week strip above the list, press the columns button in its header to show all seven days, and read it again. Click the block of `Lantern Orchard check-in` and read the panel, then press Esc.
3. Press the right arrow of the week header, then **Today**, then open the month picker under the week label and pick a day of another week, then press **Today** again.
4. Press Up and Down in the list and read the selection. Click a day block with a Join pill and read its menu without running it.
5. Right-click the event's block, read the Menu panel, pick **Switch to In person** and right-click the block again.
6. Click the fold caret at the end of the week header, read the header and line that remain, quit and reopen Skilled Transcriber, look at All meetings and click the caret again.
7. Type `lantern` in the search field and read the page, then press Escape. Open **Filter** beside the search field and choose **Unfiled**, read the page, move `Lantern Orchard check-in` to a folder, open that folder through **Filter** and read the page, then choose **All meetings** in **Filter** again.
8. Start a disposable live recording named `Fixture live check` and read its block and the event's block. Click a row in the list and press Command-T.
9. Press Command-period, read the warning sheet, press Return to cancel, then press Command-period again and confirm.
10. Set the zoom to 150 percent in a window of 1225 by 800 and look at the strip and the list below it. Click the event's block and press Command-L, press Command-K, Down and Escape, click `Lantern Orchard check-in` once, go back and set the zoom back.
11. Turn Calendar access for Skilled Transcriber off in System Settings, open the Calendar page and read the access row there, turn access on again and return to Meetings.
12. Delete the fixture calendar event in your calendar, wait one minute and look at All meetings again.

### Expected Signals

- Step 2: the header names the week and its range. Before the button is pressed only the days with meetings stand, after it all seven days stand. Today's column carries today's number in a filled circle. The event stands as a block at its start with the short word **Join** where a call can start, and the full armed action such as **Join and transcribe** in its tooltip. A click on the meeting block opens its panel, and Esc closes it. A click on the coming block opens its panel under the timeline with **Join & transcribe** at the top and the capture mode and the models under it. The menu of the coming block holds the same choices.
- Step 3: the arrows step whole weeks, **Today** returns to the opening week, and the month picker shows the chosen week as one plate with today filled. A pick moves the strip to that week.
- Step 4: Up and Down walk the tree rows. The block menu is the app's own Menu panel, never a native menu.
- Step 5: the app's own Menu panel opens with the event's join actions, **Add to meetings**, **Add to folder**, **Hide from Today** and the capture mode switch. After the switch the menu offers **Switch to Live meeting**.
- Step 6: folded, the header alone remains with the week controls and the caret. While a recording runs its line stands under the header. It is still folded after the restart, and the caret brings all seven days back.
- Step 7: the strip stands while the search holds text, over the filtered tree. Unfiled shows the same strip with `Lantern Orchard check-in` in its day column. After the meeting moves to the folder, the strip is unchanged.
- Step 8: the live meeting is a coral block with **Recording** on the line under the header, its live clock and **Stop**. The event's block offers **Join only** or **Add to meetings** while it runs. Command-T joins nothing while a recording runs.
- Step 9: one warning sheet names `Fixture live check` and says the recording will be finalized. Cancel is the default button, Return leaves the recording running, and confirming stops it once.
- Step 10: the strip stands at 150 percent. No day name breaks and no block title is cut through a word. A block too narrow for a word of its title shows its time and line only. Command-L switches the capture mode of the selected event, Down moves the selection in the Actions panel, and one click on the meeting chooses it and opens its panel.
- Step 11: the recorded meetings stay in the strip. One quiet line under the week stands on Meetings as on the Calendar page, with **Open System Settings** after the refusal, and the fold folds it away. After access returns, the line is gone and the event's block is back without a restart.
- Step 12: the event's block is gone. With nothing left this week, the strip opens on the next week that has a meeting and rings its first busy day with a neutral circle, apart from today's filled circle.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the strip hides the empty days until the columns button is pressed, shows seven days in every scope after it, today is only its filled circle, a busy day ends in a count that opens Calendar, the picker and arrows move whole weeks, an empty rest of the week opens the next busy week ringed, the fold survives a restart, Stop opens one warning that cancels cleanly or stops once, and the event returns without a restart.
- FAIL when the strip is missing or shows the wrong event, a block stands on the wrong day, today takes a ring or another background, the ring reads as today, a block's action runs nothing or runs twice, a native menu opens from a block, the fold is forgotten, Stop finalizes without its warning, Cancel stops the recording, or the deleted event stays after a minute.

### Failure Triage

1. Check that the calendar holding the event is turned on in **Settings**, **Calendar**, **Your calendars**, since the strip reads only the calendars Skilled Transcriber follows.
2. Check whether **Only show events with a meeting link** is on and the event has its video call link, since that switch hides events without one.
3. Check whether the events stand in the days the calendar read covers, since a week past its window shows no blocks.
4. Check the time zone of the Mac, since the strip reads the local day.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example no calendar access.
- Undo: Delete the fixture calendar event if step 12 did not, delete the disposable fixture recording if it remains, and switch the event's capture mode back if it still exists. Set the zoom and Calendar access back if a step failed in between.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [`meetings-library/today-overview.md`](../../feature-catalog/meetings-library/today-overview.md) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Meetings library
- Playbook ID: MUE-247
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meetings-library/today-overview.md`
