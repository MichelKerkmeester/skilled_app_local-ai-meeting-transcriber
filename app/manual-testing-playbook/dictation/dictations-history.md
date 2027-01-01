---
title: "MUE-015 -- Dictations history"
description: "This scenario checks Dictations history for MUE-015: a new take appears in full in the feed under Today with Play, copies on Return and Command C, and leaves the list after Delete dictation."
version: 1.1.0.0
---

# MUE-015 -- Dictations history

---

## 1. OVERVIEW

This scenario checks that a dictation lands in the feed in full under the day it was made, that its sound plays from the row, that Return and Command C copy it and that the action panel deletes it. It uses one fixture take so no earlier dictation is touched.

Design wave check: with no dictation yet, the page hides counts, filters and formatting tips and centers Dictate into any text field, the cursor line, the Hold and Release to insert gesture row with the configured binding in the prompt key cap, Change shortcut, and the action bar No dictations yet with Ask and Actions.

---

## 2. SCENARIO CONTRACT

Needs: recording, model-download, permission

Preconditions:
- Skilled Transcriber is installed and open.
- A local dictation model is downloaded from **Models**.
- Microphone and Accessibility are granted to Skilled Transcriber in System Settings.
- The **Privacy** switch on the **Meetings** page is off.
- The **Keep dictation sound** setting in Settings under General, **Sync and storage**, is not Off.
- Note the active **Date range** filter on **Dictations** before the run.
- TextEdit is open with an empty document.

- Feature ID: MUE-015
- Feature Name: Dictations history
- Scenario Objective: One fixture take shows in full under **Today** and is chosen, plays its sound, copies on Return and leaves the list after **Delete dictation…**.
- Exact Prompt: `I want to find an earlier dictation in the list and read it again or remove it.`

### Exact Command Sequence

1. Click in the empty TextEdit document.
2. Start a dictation with your dictation shortcut, read aloud the first three fixture lines about the planning check-in, the budget and the Kestrelite frames, then stop it.
3. Open **Dictations** in the sidebar.
4. Click **Play** on the new entry, listen, then click **Stop**.
5. Press Return.
6. Type `the` into the search field, read the entry and the search bar, then press Escape twice.
7. Press Command-K and choose **Delete dictation…**.
8. Click **Delete** in the alert.

### Expected Signals

- Step 2: the words you read appear in TextEdit.
- Step 3: the action bar heads the page with the search field under it and the **All apps** and **Date range** chips beside it. A **Today** heading says how many dictations and words the day holds. The new entry shows its whole text with its time, **TextEdit**, its words, a Play button with the length and Copy. The newest entry is chosen and shows Improve and Into a note under its text. The action bar reads **Copy text** with a Command C key cap.
- Step 4: the words you read play back, the button reads **Stop** while they play, and **Stop** ends the sound.
- Step 5: the action bar at the top reads **Copied** for about three seconds.
- Step 6: the field shows only its caret with no colored ring or border, the matches are highlighted in the text, and the search bar shows the total after the field. The first Escape empties the field and the second takes the caret out of it.
- Step 7: the panel lists **Copy**, **Paste to front app** with Command-Return, **Play sound**, **Improve writing**, **Into a note**, **Into a note in folder…**, **Show details** with Command-Y only when the entry has a trace, and **Delete dictation…** in coral with Control-X, and an alert titled **Delete dictation** appears with the text **Are you sure you want to delete this dictation? This cannot be undone.**
- Step 8: the entry leaves the list and, when no entry is left, the empty state is titled **Dictate into any text field** and the action bar reads **No dictations yet**.
- Library page review: the date filter is a labelled chip beside All apps, each day heading counts its dictations and words, search highlights every occurrence, the panel header names time and source, paste names the destination, Setup groups formatting and sync, and dismissing a setup tip keeps the slot quiet for the session.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the take shows in full under **Today** and is chosen, **Play** plays it and **Stop** ends it, Return shows **Copied** and **Delete** removes the entry.
- FAIL when no entry appears under **Today**, the text shows only one line, **Play** shows no button for the new take, **Copied** never shows or the entry stays after **Delete**.

### Failure Triage

1. Reopen **Dictations** and check whether the row is still missing. Click the search field once if a key does nothing, since the list keys work only while the keyboard sits in the window.
2. Open the date menu and choose **All time** in case a time range hides the row. Restore the filter noted before the run after this check.
3. Check the app filter menu reads **All apps** in case an app filter hides the row.
4. Open Settings under General, **Sync and storage**, and check **Keep dictation sound** is not Off in case the new take shows its length without Play.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example no local dictation model is downloaded.
- Undo: delete the take with **Delete dictation…** in the action panel, restore the date filter to the value noted before the run and close the TextEdit document without saving.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Dictations history](../../feature-catalog/features--dictation-history.md#dictations-history) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Dictation
- Playbook ID: MUE-015
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `dictation/dictations-history.md`
