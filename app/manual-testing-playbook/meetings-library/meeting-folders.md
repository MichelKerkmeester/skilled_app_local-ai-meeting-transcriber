---
title: "MUE-079 -- Meeting folders"
description: "This scenario checks Meeting folders for MUE-079: a new folder starts empty in column 1, takes a moved meeting, lists it in the folder's date groups and gives the meeting back to Unfiled when it is deleted."
version: 1.0.0.0
---

# MUE-079 -- Meeting folders

---

## 1. OVERVIEW

This scenario checks a new folder in column 1 of the meetings browser, the **Move to folder** action that puts a meeting into it, and how the folder's meetings show inside it. The folder count and the folder's column are how a long library stays sorted. A search narrows the folder's meetings, and deleting a folder must never take the meetings with it: they return to Unfiled.

---

## 2. SCENARIO CONTRACT

Needs: recording

Preconditions:
- Skilled Transcriber is open.
- The fixture recording is in the library with the title `Lantern Orchard check-in` and sits in no folder. Record the fixture script through the app if no such recording is there yet and set that title on the meeting.
- No meeting folder named `Lantern Orchard` exists.
- The Folders page is reached with **All folders** on the Meetings page.

- Feature ID: MUE-079
- Feature Name: Meeting folders
- Scenario Objective: A new folder shows a count of `0`. Moving the meeting into it raises the count to `1` and lists the meeting under the folder, a search keeps the matches, deleting the folder leaves the meeting in Unfiled, and the narrow window and VoiceOver checks pass.
- Exact Prompt: `I want to put a meeting into a new folder, see it there and then remove the folder again.`

### Exact Command Sequence

1. Click **Meetings** in the sidebar, click **All folders** and read the list and the sidebar.
2. Click the folder button of the Folders page.
3. Type `Lantern Orchard` in the name field that shows `New Folder` and press Return.
4. Click the `Lantern Orchard` row and open it.
5. Open **Unfiled**.
6. Select the `Lantern Orchard check-in` row, press Shift-Command-M and choose `Lantern Orchard`.
7. Open the `Lantern Orchard` row again and read its count and what stands under it.
8. Type `lantern` in the search field, read the list, then press Escape.
9. Right-click the `Lantern Orchard` row, choose **Rename**, type `Lantern Grove`, press Escape and read the name.
10. Right-click the `Lantern Orchard` row, choose **Delete folder…** and confirm with **Delete**.
11. Open **Unfiled** and read it.
12. Drag the window edge until it is narrower than about 700 points and read the page, then widen it again.
13. Turn VoiceOver on with Command-F5, move through the new folder button and a folder row, then turn VoiceOver off.

### Expected Signals

- Step 1: folders stand in one list with **Unfiled** first. The sidebar shows the **Meetings** row with its nested, collapsible folder tree under it.
- Step 3: a folder row named `Lantern Orchard` appears with a count of `0`.
- Step 4: the folder opens with nothing under it and its summary stands beside the list.
- Step 6: a card over the list shows "Moved to Lantern Orchard" with **Undo** for about twelve seconds.
- Step 7: the count beside the folder row reads `1` and the `Lantern Orchard check-in` row stands under it.
- Step 8: while `lantern` is typed the folder stays open over the matching row, and after Escape the list is back.
- Step 9: Escape reverts the name field and the folder keeps the name `Lantern Orchard`.
- Step 10: the `Lantern Orchard` row leaves the list.
- Step 11: Unfiled lists the `Lantern Orchard check-in` row.
- Step 12: the preview leaves first and then the columns fold, and widening brings them back.
- Step 13: VoiceOver reads the folder row's name and count, and the button as New folder.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

#### Check Verdicts

| Check | Expected | Verdict |
|---|---|---|
| Folder list | The folder's meetings show under it after its subfolders | SKIP: the worker does not run the installed app; the operator records the manual pass |
| Search | The list keeps the matches under their open folder | SKIP: the worker does not run the installed app; the operator records the manual pass |
| Deleted folder | The folder row drops and its meetings appear in Unfiled | SKIP: the worker does not run the installed app; the operator records the manual pass |
| Narrow window | The preview and then columns leave and the names stay readable | SKIP: the worker does not run the installed app; the operator records the manual pass |
| VoiceOver | Folder rows read their name and count, the plus button reads New folder | SKIP: the worker does not run the installed app; the operator records the manual pass |

### Pass/Fail Criteria

- PASS when the folder count goes from `0` to `1` as the meeting moves in, the folder lists the meeting under it, a search keeps the match, Escape reverts a rename, deleting the folder leaves the meeting in Unfiled, the sidebar folder tree follows the folder and shows its count, the narrow window keeps the names readable and VoiceOver reads the rows and the plus button.
- FAIL when the count never changes, the folder does not list the moved meeting, the sidebar folder tree does not match the page, deleting a folder takes the meeting out of the library, or the narrow window or VoiceOver check misses its expected signal.

### Failure Triage

1. Look for a second `New Folder` row, since each click on the button creates another folder.
2. Open the meeting and read its folder to see where it is filed.
3. Reopen the folder row after a moment, since the counts follow the meeting list.
4. Check that the folder is open, since a closed folder hides its meetings.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example the fixture recording is missing from the library.
- Undo: Nothing to undo when every step finishes, because the delete step removes the folder. If a step stops earlier, right-click the `Lantern Orchard` row, choose **Delete folder…** and confirm with **Delete**, then check the meeting is back in **Unfiled**.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [`meetings-library/meeting-folders.md`](../../feature-catalog/meetings-library/meeting-folders.md) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Meetings library
- Playbook ID: MUE-079
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meetings-library/meeting-folders.md`
