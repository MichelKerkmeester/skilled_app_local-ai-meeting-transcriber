---
title: "MUE-247 -- Today overview"
description: "This scenario checks Today overview for MUE-247: the Today band above the Meetings page shows today's meetings and events on an hour axis, pulls between two rows, one row and folded, says what is missing without calendar access and keeps Stop behind its warning."
version: 1.1.0.0
---

# MUE-247 -- Today overview

---

## 1. OVERVIEW

This scenario checks the Today band at the top of the Meetings page. Above All meetings and the Meetings root it shows the recorded, processing, live and upcoming meetings of the day as cards standing at their start times on an hour axis, with a coral now line. It pulls between two rows, one row and folded, steps aside for a search, a person filter, shows a folder only its own meetings of the day, and says what is missing when no calendar can be read. It is the first thing on the page, so a wrong event, a band that vanished without a word or a Stop without its warning misleads every glance at it.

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
- Scenario Objective: The Today band shows the fixture event and today's meetings as cards on an hour axis across the full width, works from the keyboard, pulls between two rows, one row and folded and remembers the stop, steps aside for a search, shows a folder its own meetings, names missing calendar access, and a live card keeps Stop behind its warning.
- Exact Prompt: `I want to see my meetings of today at the top of my meetings.`

### Exact Command Sequence

1. Click **Meetings** in the sidebar. Open **Filter** beside the search field and choose **All meetings**.
2. Read the **Today** band above the list, click **Finished** and read the row that opens.
3. Pick Desk and then Cards in the view switch. Press Command-Up to open the Meetings root, look at the band, then choose **All meetings** in **Filter** again.
4. Press Up until the event's card is marked, then press Left and Right, press Down until the selection leaves the band and press Up once.
5. Right-click the event's card, read the Menu panel, pick **Switch to In person** and right-click the card again.
6. Pull the lower edge of the strip up until it snaps to one row, read the header and the lane that remains, pull it down to two rows again, then double-click the edge. Click the caret at the end of the **Today** header, read the line that remains, quit and reopen Skilled Transcriber, look at All meetings and click the caret again.
7. Type `lantern` in the search field and read the page, then press Escape. Open **Filter** beside the search field and choose **Unfiled**, read the page, move `Lantern Orchard check-in` to a folder, open that folder through **Filter** and read the page, then choose **All meetings** in **Filter** again.
8. Start a disposable live recording named `Fixture live check` and read its card and the event's card. Click a row in the list and press Command-T.
9. Press Command-period, read the warning sheet, press Return to cancel, then press Command-period again and confirm.
10. Set the zoom to 150 percent in a window of 1225 by 800 and look at the band and the list below it. Click the event's card and press Command-L, press Command-K, Down and Escape, open **Finished**, click `Lantern Orchard check-in` once, go back and set the zoom back.
11. Turn Calendar access for Skilled Transcriber off in System Settings, open Skilled Transcriber and read the band. Click **Open System Settings**, turn access on again and return to Skilled Transcriber.
12. Delete the fixture calendar event in your calendar, wait one minute and look at All meetings again.

### Expected Signals

- Step 2: the header reads **Today**, the date and a count such as **1 recorded · 1 to come**. The event is a card standing at its start on the hour axis, reading its start and length, with the short word **Join** on the next card and the full armed action such as **Join & transcribe** in its tooltip. A coral line with the present time crosses the axis. **Finished (1)** opens to `Lantern Orchard check-in` with its time and length.
- Step 3: the band keeps its place and full width in every view and at the root.
- Step 4: Up enters the band and reaches the event's card, Left and Right step between the stops of the band, Down lands on the first row below and Up returns to the band.
- Step 5: the app's own Menu panel opens with the event's join actions, **Add to meetings**, **Add to folder**, **Hide from Today** and the capture mode switch. After the switch the menu offers **Switch to Live meeting**.
- Step 6: pulling the edge shows the line, the up and down pointer and the stop name, the strip already draws that stop, and on release it snaps and stays after a restart. Double-clicking the edge returns to two rows. Folded, the header alone remains: **Today**, the date and the counts, then **Next** with the event's title, its start and wait, the capture mode and model glyph menus, **Join** with Command-T in its tooltip, and the caret. It is still folded after the restart, and the caret brings the strip back at the stored rows.
- Step 7: The band steps aside while the search holds text and comes back after Escape. Unfiled shows its own band with `Lantern Orchard check-in` alone and no event or calendar row. After the meeting moves to the folder, Unfiled has no band and the folder shows the same meeting alone.
- Step 8: the live meeting is a coral card reading **Recording** with its live clock and **Stop** in two rows, and in one row **Stop** stands in the header. The event's card offers **Join only** or **Add to meetings**. Command-T marks the card of `Fixture live check` and joins nothing.
- Step 9: one warning sheet names `Fixture live check` and says the recording will be finalized. Cancel is the default button, Return leaves the recording running, and confirming stops it once.
- Step 10: the band is one header line with Next and its Join, one row of cards on the hour axis, and the list keeps more than half of the page. Command-L switches the capture mode of the selected event, Down moves the selection in the Actions panel, and one click on the finished row opens the meeting.
- Step 11: the recorded meetings stay, and one row reads **Calendar access is off** with **Open System Settings**. After access returns, the row is gone and the event's card is back without a restart.
- Step 12: the event's card is gone, and the header names the next event of the coming days or reads **No more meetings today**.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the band shows today's meetings and the event as cards on the hour axis in every view and at the root, the keyboard enters and leaves it, the edge snaps between two rows, one row and folded and survives a restart, it steps aside for a search, Stop opens one warning that cancels cleanly or stops once, missing access is named with a button that leads to it, and the event returns without a restart.
- FAIL when the band is missing or shows the wrong event, a card stands away from its start time, the strip and the folded header show together, a card's action runs nothing or runs twice, a native menu opens from a card, the fold or the stored rows are forgotten, Stop finalizes without its warning, Cancel stops the recording, the band is silent about missing access, or the deleted event stays after a minute.

### Failure Triage

1. Check that the calendar holding the event is turned on in **Settings**, **Calendar**, **Your calendars**, since the band reads only the calendars Skilled Transcriber follows.
2. Check whether **Only show events with a meeting link** is on and the event has its video call link, since that switch hides events without one.
3. Check whether a person filter chip sits beside the search field, since a person filter hides the band.
4. Check **Settings** > **Calendar** > **Upcoming meetings** > **Calendar reminder on Meetings** when the row about access does not show, since closing the row turns it off.
5. Check the time zone of the Mac, since the band reads the local day.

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
