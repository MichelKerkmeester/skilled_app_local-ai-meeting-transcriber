---
title: "MUE-283 -- Undo after a delete"
description: "This scenario deletes an invented meeting and an invented dictation, takes them back with the notice and Command Z, and lets one delete run out."
version: 1.0.0.0
---

# MUE-283 -- Undo after a delete

---

## 1. OVERVIEW

This scenario checks the wait before a delete runs. A person deletes an invented meeting and an invented dictation, sees them leave the pages at once, takes them back with the notice's Undo and with Command Z, and lets one delete run out to the end. Only invented items are deleted.

---

## 2. SCENARIO CONTRACT

Needs: recording

Preconditions:
- Skilled Transcriber is open with a scratch library that holds only invented items.
- The library holds one fixture recording and one dictation of a few invented words. Make them if they are not there yet.
- No meeting is recording or processing.

- Feature ID: MUE-283
- Feature Name: Undo after a delete
- Scenario Objective: A deleted item leaves the pages at once, the notice offers Undo, Command Z takes the delete back, and a delete that is not taken back runs when the seconds are over.
- Exact Prompt: `I want to delete something by mistake and take it back before it is really gone.`

### Exact Command Sequence

1. Delete the fixture recording from its row menu, answer the delete question, and read the list at once.
2. Read the notice at the foot of the window. Read its words and its Undo button.
3. Click Undo and read the meeting back in the list, in its old place.
4. Delete the dictation, answer its question, and within the seconds delete the fixture recording too. Read the one notice and its count.
5. Press Command Z while the caret is in no text field. Read both items back.
6. Delete the dictation again, answer its question, and let the notice fold away on its own. Read the list after the seconds.
7. Open the Dictations page and read that the dictation is gone for real.
8. Delete the fixture recording and hover the pointer over the notice. Read that the seconds wait while the pointer rests there. Move the pointer away.

### Expected Signals

- Step 1: the delete question asks first. Once it is answered, the meeting leaves the list, the counts and the search results at once. Nothing else on the page moves.
- Step 2: the notice says Meeting deleted and offers Undo. It stands over the foot of the window and covers nothing that moves.
- Step 3: the meeting stands back in the list with its notes, its recording and its place, as if it had not left.
- Step 4: the second delete joins the first. One notice stands with a fresh count, and one undo takes back both.
- Step 5: Command Z answers through the window's undo history and both items stand back. A text field keeps its own undo.
- Step 6: the notice folds away after about eight seconds and the delete runs. The dictation does not come back.
- Step 7: the Dictations page no longer holds the dictation, and no list of deleted things is kept anywhere.
- Step 8: the seconds do not run while the pointer or VoiceOver rests on the notice, so no delete runs out unseen. Moving the pointer away starts them again.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when a deleted item leaves the pages at once, the notice offers Undo, Command Z takes the delete back with the item's place, a second delete joins the first, an untaken delete runs after the seconds, and the pointer on the notice holds the seconds.
- FAIL when an item leaves before the delete was asked, the notice offers no Undo, Command Z is swallowed by a text field it should not touch, two deletes need two undos, or a delete runs while the pointer rests on the notice.

### Failure Triage

1. Check whether the item records or is processing, since such a meeting is never deleted and the delete asks again at the end.
2. Check whether another writer removed the item meanwhile, since no Undo is offered for an item that is already gone.
3. Check the Mac's sleep, since the clock stands still while the Mac sleeps and the seconds start again after it wakes.
4. Check the window's undo history when Command Z does nothing, since a text field keeps its own undo.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when no scratch library with invented items is available, and name that blocker.
- Undo: delete the fixture recording and the dictation that are left, so the scratch library holds nothing of the run.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Undo after a delete](../../feature-catalog/features--app-shell-preferences.md#undo-after-a-delete) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: App shell
- Playbook ID: MUE-283
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `app-shell/undo-after-delete.md`
