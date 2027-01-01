---
title: "MUE-110 -- Chat about meetings"
description: "This scenario checks Chat about meetings for MUE-110: a question typed in the composer runs and leaves an answer under it."
version: 1.0.0.0
---

# MUE-110 -- Chat about meetings

---

## 1. OVERVIEW

This scenario checks that a question typed in the Chat composer is sent, that a progress line shows while the answer runs and that an answer appears under the question. It also checks that a second question is added below the first without losing the first answer. Find opens from the header and the first Escape closes it. A second Escape stops the second answer and shows the stopped state. A connected meeting AI provider is required, because the answer comes from that provider.

---

## 2. SCENARIO CONTRACT

Needs: recording, network-backend

Preconditions:
- Skilled Transcriber is installed and open.
- The fixture recording is in the library and its transcript is ready.
- A meeting AI provider is connected and can answer a question from the chat window.

- Feature ID: MUE-110
- Feature Name: Chat about meetings
- Scenario Objective: Two questions about the fixture recording are sent, the first answer completes and Find highlights a query in it. Escape then closes Find and stops the second answer without keeping its incomplete answer text.
- Exact Prompt: `I want to ask a question about my recorded meeting and see the answer under it.`

### Exact Command Sequence

1. Click **Chat** in the sidebar. The Chat page opens in the main window. Open **Actions** in the page bar and choose **Open in window**. Press Escape, verify that the separate window closes, then open **Actions** on the Chat page and choose **Open in window** again.
2. Click **New chat** in the window header.
3. Click the composer field and type `What did we decide about the Kestrelite frames?`
4. Click the square **Send** button at the right end of the composer row. Its tooltip reads **Send question. ⌘↵ sends, ↵ starts a new line.**
5. Wait for the answer to finish.
6. Move the pointer over the new answer. Click the header **Find** button and type a query present in the answer.
7. Click the composer field, type `Who tells the volunteers about the new path?` and press Command Return. After the second answer starts, press Escape once to close Find and a second time to stop the answer.
8. Press and hold on a blank part of the chat window outside any control and drag it a short distance, then close and reopen the chat window with Command-J.
9. In the chat window pull the history edge and the settings panel edge while docked, on the Chat page pull the history edge and the sources pane edge, and beside a page pull the floating panel edge. Double click each edge to reset it.
10. Open the fixture meeting on its finished notes and press Command-J. Type a question about the meeting in the column composer and send it. Wait for the answer, then press Into a note under the answer.
11. Press Discard on the card in the note. Press Into a note again under the same answer, then press Keep. Type one word in My notes without pausing, press Keep on a second waiting line, and undo once with Command-Z in the editor.
12. Shrink the window until the note column grows narrow, then press Command-J again, close the panel, and widen the window. Press Open in Chat in the column head.

### Expected Signals

- Step 1: the Chat page opens in the main window. The separate window opens over the library with the library still visible behind it. Escape closes the separate window, and **Open in window** on the Chat page reopens it.
- Step 2: the composer is empty with the placeholder **Ask a question…**, the header subtitle shows the model, no history row is selected, the sidebar shows one **No chats yet** line if the library is empty and the pane invites **What would you like to know?** with **Use @ to add a meeting or / to choose a skill.**
- Step 3: the text you typed shows in the composer.
- Step 4: the question shows as a gray pill in the conversation above the composer and the composer clears back to its placeholder **Ask a question…**.
- Step 5: a streaming line fades at its foot while the answer runs, the square send button becomes Stop with a visible **Stop** label and the tooltip **Stop answer (esc)**, and the dimmed model, attachment and plus controls read as unavailable.
- Step 6: answer text shows under the question pill. Find in chat marks the typed query with the shared highlight and a **1 match** or **N matches** count. A **Copy** action shows on hover and copies the whole answer text, with citation markers as bracketed numbers and bold markers dropped.
- Step 7: the second question appears below the first and the first answer stays on screen. The first Escape closes Find and the second stops the answer. The stopped turn shows **Request stopped** and **Try again** without the incomplete `originalAnswer` text, and focus returns to the composer draft.
- Step 8: the window moves with the pointer from the non-interactive area, typing and text selection in the composer and messages still work, and reopening the chat window restores the moved frame.
- Step 9: each panel follows the pointer while pulled and keeps the width after the release and after a restart. A double click returns each panel to its fluid width. An overlaid settings panel has no edge to pull.
- The floating chat panel stands 16 points over the foot of the page with a corner of 12, and in a low window it stays inside the window.
- Step 10: the column stands at the right of the notes with the head Ask, Open in Chat and the close cross. The notes stay editable beside it and the meeting rail folds away where both cannot stand. The answer shows its quoted source with the speaker, the time and Play. Into a note turns into the pill Pending review and a card waits below the notes editor with From chat, the line with its time, Keep and Discard. The note text itself is unchanged until Keep.
- Step 11: Discard removes the card and changes no note. A fresh press waits again. Keep appends the line once to My notes below the word typed a moment before. Undo in the open editor takes the kept line back out.
- Step 12: in the narrow window Ask opens the floating panel over the corner and no column is drawn. Open in Chat opens the Chat page on the same conversation with the draft text still in its composer.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when both questions show as messages, the first answer appears under the first question and remains after the second send, Find highlights the typed query and the stopped second turn shows **Request stopped** and **Try again** without its incomplete answer text.
- FAIL when the first answer never appears or disappears after the second send. Find does not highlight the query or the stopped turn keeps the incomplete answer text.

### Failure Triage

1. Look for **Connect your meeting AI provider in Settings. Your question is saved here.** above the composer and connect the provider from **Settings** if it shows.
2. Click the model name on the second line of the chat header and check that the chosen provider is not greyed out in the provider menu.
3. Click **New chat**, open the composer plus menu, choose **@ Attach a meeting…** and ask the same question again.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example no meeting AI provider is connected.
- Undo: right-click the newest row in the Chat page list, choose **Delete chat…** and click **Delete** in the alert.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Chat about meetings](../../feature-catalog/features--meeting-chat-chat.md#chat-about-meetings) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Meeting chat
- Playbook ID: MUE-110
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meeting-chat/meeting-chat.md`
