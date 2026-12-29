---
title: "MUE-257 -- Folder browser"
description: "This scenario checks Folder browser for MUE-257: the one Meetings page with its week timeline, the folders tree and its scope, the side panel, the avatar stack and person card, back and forward returning to the same folder and selection, and the stored sort with old view settings decoding to the new page."
version: 1.1.0.0
---

# MUE-257 -- Folder browser

---

## 1. OVERVIEW

This scenario checks the Meetings page. The week timeline stands over one folders tree. On a first use the folders stand by name with the top folders open. A folder in the sidebar scopes the page to that folder, with a way back to all folders. A click on a meeting or a folder opens the side panel, and Esc closes it. Each meeting row shows its people as initials avatars, and a hover opens a person card. It also checks that opening a meeting returns to the same folder and selection, and that a stored Desk, Cards or Timeline pick from before opens this page with its sort kept.

Design wave check: at compact width the panel leaves first and then the columns fold, the count leaves the tools row before anything wraps, and every row, day, block and "+N" shows a hover state.

---

## 2. SCENARIO CONTRACT

Needs: none

Preconditions:
- Skilled Transcriber is open on the Meetings page.
- The library holds at least three folders, one of them with a subfolder and one with no meetings, and at least one meeting in no folder.
- The fixture recording is in the library with the title `Lantern Orchard check-in` and sits in a folder.
- The fixture meetings have people attached, at least one meeting with four or more people.
- The window is at least 1200 points wide at the start.

- Feature ID: MUE-257
- Feature Name: Folder browser
- Scenario Title: Meetings one page with people
- Scenario Objective: The page opens unscoped with the week timeline and the tree, a sidebar folder scopes it with a way back, the panel opens on a click and closes on Esc, and the person card opens from an avatar or a chip with working Open in People, Meetings with the person and Rename speaker.
- Exact Prompt: `I want to see all my meetings and my folders in one place, and see who was in each meeting.`

### Exact Command Sequence

1. Click **Meetings** in the sidebar and read the tools row and the list. Read the sidebar under Meetings.
2. Read the week timeline and one folder row and one meeting row from left to right.
3. Open the Filter menu and pick **Unfiled**, then a top-level folder that holds a subfolder, then the subfolder, reading the list each time.
4. Click the folder in the sidebar. Read the scoped page, then press the Meetings back button in the bar at the top to go back to all folders.
5. Press Command-[, then Command-], reading the page each time. Open a meeting and go back. The scope and selection stand as they were.
6. Click a meeting row, then a folder row, and press Esc after each. Read the panel open and closed.
7. Drag the window edge narrow and widen it again, reading the list each time.
8. Open the Filter menu, sort by **Name** twice, then by Date and time, and read the order.
9. Rest the pointer on an avatar in a meeting row for about half a second and read the card. Move the pointer away, then press Escape if the card is still open.
10. Select a meeting row with the keyboard and press Control-Command-P. Press Down and Return on **Meetings with** the person, read the list and the chip in the tools row, then click the chip's cross. Set the filter again and pick **All meetings** in the Filter scope.
11. Rest the pointer on a person face in the panel and pick **Rename speaker…**. Read the People page, press Escape to leave the name unchanged, and return to Meetings.
12. Click an avatar once without waiting for the card and read where it goes. Return to Meetings.
13. Press Command-K, read the Sort by and Order rows and confirm there is no Group by row, no view switch row and no All folders row. Pick **Sidebar order** and read the order.
14. Turn VoiceOver on with Command-F5, move through a folder row, a meeting row's avatar and the panel close button, use the Actions rotor on the avatar to pick **Show person card**, then turn VoiceOver off.
15. Read the first folder of the list, **Meetings**, and press its row for the older meetings. Right-click it and drag a meeting over it.
16. Drag the edge between two column names, close the window and open it again. Double-click the same edge.

### Expected Signals

- Step 1: the page opens unscoped with the week timeline, the search field, the count, Filter and New folder in one tools row, and no panel. The Move, Open meeting, Ask and Actions bar is the first row of the page. The sidebar shows the Meetings row with the nested, collapsible folder tree under it.
- Step 2: seven day columns stand over the tree. A folder row shows its name, count, newest date and total length. A meeting row shows the title, its state marks, an N open tag where tasks wait, its people and its date and length.
- Step 3: Unfiled lists only meetings with no folder. A folder scope lists only its subfolders and direct meetings.
- Step 4: the sidebar folder scopes the page at once, the search field names the folder, and the Meetings back button in the bar at the top returns to all folders.
- Step 5: Command-[ returns to the page left behind and Command-] goes forward again, with the scope kept. Back from a meeting returns to the same folder and selection.
- Step 6: a click on a meeting opens its panel with Open meeting at the top, and a click on a folder opens the folder panel with Open folder at the top. Esc closes each panel and no panel stands at rest. A chosen folder that can move keeps Move in the bar beside the first action, and it opens the folder destinations. The folder panel names its next coming meeting from the calendar, and its week bars stand as narrow chart bars.
- Step 7: the panel leaves first as the window narrows, then Tasks, People, Length and Date and time fold in that order. The name and the tree stay.
- Step 8: the first pick of Name sorts A to Z, the second Z to A, and Date and time orders meetings by their day.
- Step 9: after a short rest the person card opens beside the avatar: initials, name, how many meetings together, the last meeting, up to three shared folders with counts, then Open in People with its Return key, Meetings with the person and Rename speaker. Escape or a click outside closes it. A pointer that only crosses an avatar opens nothing.
- Step 10: Control-Command-P opens the card for the selected row's first person, and the arrows walk its actions. Meetings with the person narrows the tree to that person's meetings and shows a chip with their name in the tools row. The cross removes the filter, and so does All meetings in the scope.
- Step 11: People opens on that person with their name field ready to edit. Escape leaves it unchanged.
- Step 12: a single click opens that person on the People page without showing the card.
- Step 13: the action panel has no Group by row and no view rows. New folder sits in its own New group. Sidebar order returns the folders to the sidebar order.
- Step 14: VoiceOver reads a folder row's name, count and newest date, an avatar as Open and the person's name in People with a Show person card action, and the close button as Close. The card's header reads as one element followed by its three actions.
- Step 15: Meetings stands above every folder and lists all meetings from the newest to the oldest, first five and then the rest. It has no menu and takes no drop.
- Step 16: the pointer turns to the resize arrows and a line shows at the edge. The two columns trade room and the others stay. The width stands after the window opens again, and the double click brings the standard width back.
- On a narrow page the panel is closed at rest, and a click opens it over the fitted width beside the list.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the page opens unscoped with the week timeline and no panel, a sidebar folder scopes it with a way back, a click opens the panel and Esc or the cross closes it, the sidebar lists the folder tree and the person card opens by hover, key and VoiceOver action with Open in People, Meetings with the person and Rename speaker working.
- FAIL when a view switch or an All folders entry stands on the page, a panel stands at rest, a scope cannot be left, a native menu opens from the header or a card, the person card names or filters the wrong person, a rename forks from the People page's rename, a click on an avatar shows the card instead of People, or VoiceOver cannot reach the card.

### Failure Triage

1. Check whether a folder scope stands, since a scoped page narrows the tree and the totals.
2. Check the user defaults key `meetings.folderBrowser.v1` when an old sort seems to survive: its stored view name is ignored and its sort stands.
3. Check whether a search or a person filter is set, since both narrow the rows.
4. Check that the meeting's people have a person id on the People page when a card shows no meetings together.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example a library with no folder.
- Undo: clear the person filter, pick All meetings in the scope, and undo any rename on the People page.

---

### Panel and ticking

Use an invented library with a meeting that has a summary, a decision and two action items.

1. Click the meeting. Its panel opens with the summary, decisions and action items.
2. Tick an action item. The count on its row drops by one. Open the meeting and see the box ticked.
3. Press Esc. The panel closes and the list keeps the selection.
4. Press Up and Down, then Return. The meeting opens. Command-K lists the meeting menu with "Copy notes".
5. Quit and reopen the app. The page opens unscoped with no panel, and the sort stands as you left it.
6. Make the window narrow. The panel leaves first, then the columns fold.
7. Click a folder. Its panel shows the total length and average, the longest meeting, the next planned meeting, its folders, meetings per week, people most often there, open tasks with dates and recent meetings. A line with no data is absent.
8. Pull the panel edge wider and narrower. The width stands after the release and after a restart.
9. Press Command-T with a meeting coming up. The next meeting joins or records as its card names, with its capture mode and models on the line under the week header.

---

### Folders page

1. Click **Meetings** in the sidebar. The one page opens with Unfiled first.
2. Open two folders. Their folders and two newest meetings stand under them in the same columns.
3. Press the row for older meetings. All meetings of that folder show.
4. Choose a meeting and tick a task in the panel. The count in the Tasks column follows.
5. Press Right, Left, Return and type a name. Each acts on the chosen row.
6. Drag a meeting onto a folder and a folder onto a sibling. Watch the closed hand, the faint row, the plate, the lit folder, the line and the bar words. Rest on a closed folder, rest at the foot of the list and press Escape in one more drag.
7. Narrow the window. The panel leaves first and then the columns.
8. Scope a folder in the sidebar and go back with the Meetings back button in the bar at the top.
9. Read the week head. Only the busy days stand and share the width, unless the choice was changed before. Press the columns button. All seven days stand. Press it again, and only the busy days stand.
10. Press Timeline in the week head. The week folds to its head, and the button reads Timeline with a closed eye. Press it again. The week stands again.

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [`meetings-library/folder-browser.md`](../../feature-catalog/meetings-library/folder-browser.md) | Feature catalog entry with the behavior, the source files and the tests |
| [`meetings-library/meeting-folders.md`](../../feature-catalog/meetings-library/meeting-folders.md) | Feature catalog entry for the folder tree and the Move to folder flow |

---

## 5. SOURCE METADATA

- Group: Meetings library
- Playbook ID: MUE-257
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meetings-library/folder-browser.md`
