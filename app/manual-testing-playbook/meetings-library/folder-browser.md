---
title: "MUE-257 -- Folder browser"
description: "This scenario checks Folder browser for MUE-257: Desk, Cards and Timeline, the path row of a folder, the avatar stack and person card, back and forward returning to the same folder and selection, the retired meeting column, the view keys and per-place memory."
version: 1.0.0.0
---

# MUE-257 -- Folder browser

---

## 1. OVERVIEW

This scenario checks the Meetings page. Desk lists the meetings beside a reading area, Cards shows a card per meeting and Timeline sets two weeks on one hour axis. A folder's page carries one row with back and forward, the full path and the meta figure. The chosen meeting shows its people as initials avatars in the reading area, in Cards and Timeline cards and on the Folders page, and a hover opens a person card. It also checks that opening a meeting no longer shows a date meetings column and that Escape returns to the same folder and selection, the view keys Control-Command-4, 5 and 6, the sort and the per-place memory with Use as defaults. A native menu, a second path bar or a person card that runs the wrong person's actions misleads every later step.

Design wave check: at compact width the preview hides before titles squeeze, the path keeps the whole scope and the header bar shows the total with Open meeting and Actions, giving up Ask first and then Move as the window tightens, with Command-J still opening the chat.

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
- Scenario Title: Meetings browser in Desk, Cards and Timeline with people
- Scenario Objective: Desk is the view before a pick, a folder opens with its path row, the path parts and app-owned menus work and the person card opens from an avatar or a chip with working Open in People, Meetings with the person and Rename speaker.
- Exact Prompt: `I want to see all my meetings and my folders in one place, and see who was in each meeting.`

### Exact Command Sequence

1. Click **Meetings** in the sidebar and read the page bar and the preview. Read the sidebar under Meetings.
2. Read the Today band, the day headers and one meeting row from left to right.
3. Open the Filter menu and pick **Unfiled**, then a top-level folder that holds a subfolder, then the subfolder, reading the list each time.
4. Press Command-Up, then Command-[, then Command-], reading the path row each time.
5. In the subfolder select a meeting. Rest the pointer on each part of the path and watch the other parts. Click the parent folder, then **Meetings**, then Command-[ twice. Then click the caret after **Meetings**, read the menu and pick a folder, and right-click a part. Narrow the window until the path shows **…**, click it and pick a hidden part. Widen the window.
6. Press Control-Command-5 and Control-Command-4 and read the two views.
7. Drag the window edge narrow and widen it again, reading the view each time.
8. Open the Filter menu, sort by **Name** twice, then by recorded time, and read the order.
9. Rest the pointer on an avatar in the reading area beside the list for about half a second and read the card. Move the pointer away, then press Escape if the card is still open.
10. Select a meeting row with the keyboard and press Control-Command-P. Press Down and Return on **Meetings with** the person, read the browser and the chip beside the search field, then click the chip's x. Set the filter again and click **All meetings** in the path.
11. Rest the pointer on a person chip in the preview pane and pick **Rename speaker…**. Read the People page, press Escape to leave the name unchanged, and return to Meetings.
12. Click an avatar once without waiting for the card and read where it goes. Return to Meetings.
13. Press Command-K, read the View, Sort by, Order and Use as defaults rows and confirm there is no Group by and no Icon size row. Pick **Use as defaults**, open another folder and read its view.
14. Turn VoiceOver on with Command-F5, move through a folder row on the Folders page, a meeting row's avatar and a header path part, use the Actions rotor on the avatar to pick **Show person card**, then turn VoiceOver off.

### Expected Signals

- Step 1: the page opens in Desk with search, Filter and the Desk and Cards switch in one bar. The Move, Open meeting, Ask and Actions bar is the first row of the page. The sidebar shows the Meetings row with the nested, collapsible folder tree under it.
- Step 2: the Today band stands above the meetings across the full width, then the Desk group headers follow. A Desk row shows the title over its start and length, with its state marks and an N open badge where tasks wait.
- Step 3: Unfiled lists only meetings with no folder. A folder lists its meetings in the same Desk groups. The path grows with each level.
- Step 4: Command-Up returns to the enclosing place. Command-[ returns to the place left behind and Command-] goes forward again, and the forward chevron dims when there is nothing ahead. Mouse button 3 and a swipe left do the same as Command-[, and mouse button 4 and a swipe right the same as Command-].
- Step 5: a part lights up under the pointing hand and no other part moves. The parent folder opens its own page and Meetings opens the library root. The caret opens the app's own Menu panel anchored under it, with the places inside that part and the current one checked, never a system menu, and a right click on the part opens the same list. **…** lists the hidden parts and a pick opens that place.
- Step 6: Control-Command-5 draws a card per meeting and Control-Command-4 returns to the day list. Control-Command-1, 2 and 3 do nothing.
- Step 7: the picked view stays at every width.
- Step 8: the first pick of Name sorts A to Z, the second Z to A, and recorded time orders by length.
- Step 9: after a short rest the person card opens beside the avatar: initials, name, how many meetings together, the last meeting, up to three shared folders with counts, then Open in People with its Return key, Meetings with the person and Rename speaker. Escape or a click outside closes it. A pointer that only crosses an avatar opens nothing.
- Step 10: Control-Command-P opens the card for the selected row's first person, and the arrows walk its actions. Meetings with the person narrows every view to that person's meetings and shows a chip with their name beside the search field. The x removes the filter, and so does a click on a part of the path, which then shows every meeting.
- Step 11: People opens on that person with their name field ready to edit. Escape leaves it unchanged.
- Step 12: a single click opens that person on the People page without showing the card.
- Step 13: the action panel has no Group by row. New folder sits in its own New group apart from the View choices. Use as defaults makes the current place's choices the default for every folder.
- Step 14: VoiceOver reads a folder row's name and count, an avatar as Open and the person's name in People with a Show person card action, and a path part as a link such as Open Meetings and the caret beside it as Places in Meetings. The card's header reads as one element followed by its three actions.
- On a narrow page the reading area folds away, and a long last path part keeps its first three letters and the dots.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when Desk is the view before a pick and a picked view stays, a folder opens with its path row whose parts open their places in one click, with app-owned menus on the carets, the sidebar lists the folder tree and the person card opens by hover, key and VoiceOver action with Open in People, Meetings with the person and Rename speaker working.
- FAIL when a click on a path part opens a menu or does nothing, a part moves while the pointer rests on the path, a native menu opens from the header or a card, a second path bar appears, a Group by choice remains, the person card names or filters the wrong person, a rename forks from the People page's rename, a click on an avatar shows the card instead of People, or VoiceOver cannot reach the card.

### Failure Triage

1. Check whether a view was picked for the place earlier: a picked view wins over the width, and Use as defaults spreads it.
2. Check the user defaults key `meetings.folderBrowser.v1` and its `.responsive` marker when old view choices seem to survive.
3. Check whether a search or a person filter is set, since both hide the Today band and narrow the rows.
4. Check that the meeting's people have a person id on the People page when a card shows no meetings together.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example a library with no folder.
- Undo: clear the person filter, pick the view you started with, open Command-K and pick Use as defaults only if you meant to, and undo any rename on the People page.

---

### Desk and Cards

Use an invented library with a meeting that has a summary, a decision and two action items.

1. Open a place without a picked view. It opens in Desk, with the meeting read beside the list.
2. Tick an action item. The count on the row drops by one. Open the meeting and see the box ticked.
3. Press Cards. The same count stands on the card. Tick every item in Desk and the card reads "All done".
4. In Desk press Up and Down, then Return. In Cards press the four arrows. Command-K lists the meeting menu with "Copy notes".
5. Quit and reopen the app. Each place opens in the view you picked.
6. Make the window narrow. The reading area folds away and a click opens the meeting.
7. Press Timeline or Control-Command-6. Two weeks stand on one hour axis with no day strip above them. Click a meeting of last week. Its range stands on the axis and its summary, decisions and action items stand in the pane. Press Return and the meeting opens.
8. In Timeline press Up and Down across the days and Left and Right inside a day. Tick an action item in the pane and open the meeting to see the box ticked. Make the window narrow. The pane folds away and a click opens the meeting.
9. Press Desk. The day strip stands above the list again at the height you left it. Press Command-T and the next meeting joins as it does in Desk.

---

### Folders page

1. Press All folders on the Meetings page. The page All folders opens with Unfiled first.
2. Open two folders. Their folders and two newest meetings stand under them in the same columns.
3. Press the row for older meetings. All meetings of that folder show.
4. Choose a meeting and tick a task in the preview. The count in the Tasks column follows.
5. Press Right, Left, Return and type a name. Each acts on the chosen row.
6. Drag a meeting onto a folder and a folder onto a sibling. Watch the closed hand, the faint row, the plate, the lit folder, the line and the bar words. Rest on a closed folder, rest at the foot of the list and press Escape in one more drag.
7. Narrow the window. The preview leaves first and then the columns.
8. Press Meetings. The list of meetings returns.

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
