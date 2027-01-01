---
title: "MUE-285 -- Shared dialog"
description: "This scenario opens several questions of the app and reads that they share one anatomy, one button order and keys that never start a delete on Return."
version: 1.0.0.0
---

# MUE-285 -- Shared dialog

---

## 1. OVERVIEW

This scenario checks the one shared dialog. A person opens a reset question, a cleanup question and a delete question, and reads that each stands centred over a dim with the same header, message and button row, that Escape answers Cancel, and that Return never starts a delete. Every question is cancelled, so nothing changes.

---

## 2. SCENARIO CONTRACT

Needs: none

Preconditions:
- Skilled Transcriber is open with a scratch library that holds only invented items.
- No meeting is recording.

- Feature ID: MUE-285
- Feature Name: Shared dialog
- Scenario Objective: Every question draws the same card, centred over a dim, with the same anatomy and button order, and no key starts a delete by habit.
- Exact Prompt: `I want every question in the app to look the same and to be safe to cancel with the keyboard.`

### Exact Command Sequence

1. Open Settings > Shortcuts and choose Reset all shortcuts to defaults. Read the question before you answer.
2. Read the card from top to bottom: the header with its title, the message, and the buttons in their order.
3. Press Escape and read that nothing changed.
4. Open Settings > Meetings and turn on Delete audio after with a short time. Read the cleanup question.
5. Read its buttons and their key caps. Press Escape and turn the setting off again.
6. Delete an invented dictation from its row menu and read the question that asks before the delete.
7. Press Return and read what it answers. Press Command Delete only if the card names that cap on its delete button, and read the notice that follows.
8. Take the delete back with the notice's Undo.

### Expected Signals

- Step 1: the question stands centred in the window, a little above the middle, over a dim that covers the page behind it.
- Step 2: the header carries the title, the message says what follows from the answer, and the buttons stand in one row at the right in the order other ways, Cancel, main action. A long text stands in a box that scrolls.
- Step 3: Escape answers Cancel and the shortcuts stand as they were.
- Step 4: the cleanup question draws the same card with the meetings, recordings and space it would remove, and its Cancel changes nothing.
- Step 5: a destructive button carries the Command Delete cap, and Return stands on Cancel or on the main action, never on the delete.
- Step 6: the delete question draws the same card and names the item it would remove.
- Step 7: Return keeps the item, because Cancel is the default on a delete question. Command Delete answers the delete only where the card names that cap, and the notice after it offers Undo.
- Step 8: Undo brings the item back, as scenario MUE-283 checks.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when every opened question draws the same centred card over a dim, the button order is the same everywhere, Escape answers Cancel, Return never starts a delete, and every cancelled question changes nothing.
- FAIL when a question draws another anatomy, a native alert appears outside the listed exceptions, Return starts a delete, or a cancelled question still changes something.

### Failure Triage

1. Check which surface opened the question, since the system panels for opening and saving a file and for permissions stay outside the shared dialog by design.
2. Check the key caps on the buttons when Return seems to answer the wrong choice, since a choice may give the delete key away or take it.
3. Check Reduce Motion when the dim does not fade, since the dim stands at once under that setting.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when no question can be opened without touching real data, and name that blocker.
- Undo: turn Delete audio after off again if step 4 turned it on, take back the dictation delete if step 7 ran it, and delete the invented dictation if the run made one.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Shared dialog](../../feature-catalog/features--app-shell-menus-and-dialogs.md#shared-dialog) | Feature catalog entry with the behavior, the source files and the tests |
| [`app-shell/undo-after-delete.md`](undo-after-delete.md) | The scenario that checks the notice after a delete |

---

## 5. SOURCE METADATA

- Group: App shell
- Playbook ID: MUE-285
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `app-shell/shared-dialog.md`
