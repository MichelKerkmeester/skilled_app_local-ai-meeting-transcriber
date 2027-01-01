---
title: "MUE-280 -- Calendar commit gate"
description: "This scenario answers the questions before a calendar write and takes the last write back with Undo, on a test event without guests."
version: 1.0.0.0
---

# MUE-280 -- Calendar commit gate

---

## 1. OVERVIEW

This scenario checks the commit gate of the Calendar page. A person meets the question before a write, answers it, reads what became of the write, and takes the write back with Undo or Command Z. Every step that writes to a real calendar uses a test event without guests. A delete with guests and a mail question with real guests stay out of this scenario, because no guest may get mail from a test. Editing Google events is not yet proven with a real account.

---

## 2. SCENARIO CONTRACT

Needs: calendar-event, permission

Preconditions:
- Skilled Transcriber is open, reads a calendar that takes new events, and that calendar is a Mac calendar or a test calendar of a connected account.
- Every event this scenario makes carries the invented title `Lantern Orchard gate test` and no guests.
- No meeting is recording.

- Feature ID: MUE-280
- Feature Name: Calendar commit gate
- Scenario Objective: The question before a write is asked and answered, the notice after a write offers Undo, and Command Z takes the last write back.
- Exact Prompt: `I want to see what the page asks before it changes my calendar, and to take a change back.`

### Exact Command Sequence

1. Make a test event without guests from New event, as scenario MUE-279 does, and save it.
2. Drag the event one hour later and read the card over the page before you answer. Press Escape and read the block go back.
3. Drag it one hour later again. This time answer the question and read the notice after the write.
4. Press Command Z while the caret is in no text field. Read what the page asks or says, answer it, and read the event back in its old place.
5. Click the event and press Delete. Read the delete question and press Return. Read the event still there.
6. Press Delete again and answer the delete. Read the notice and its Undo button. Click Undo and read the event back.
7. Make a second test event and delete it. Let the notice fold away on its own and read the calendar app.
8. Read the Actions panel with Command K and find the Undo row while a write can be taken back.

### Expected Signals

- Step 1: the save asks no mail question for an event without guests. The notice says Event added.
- Step 2: the card stands over the whole page with the question, the event's new time and the choices. A press beside the card does nothing. Escape cancels and the block goes back to its old place. Nothing was written.
- Step 3: the answer writes and the notice says Event saved, with the provider's own note where it has one.
- Step 4: Command Z takes the last write back. Where the write mailed nobody it goes back at once or after its question. The event stands in its old place again and the notice says Change undone.
- Step 5: the delete question names the event and says it is removed from its calendar. Return keeps the event, because Cancel is the default.
- Step 6: the delete answer writes and the notice says Event deleted with an Undo button. Undo brings the event back where the provider restores it, and says so where it makes a new event with a new id.
- Step 7: the notice folds away after eight seconds. The delete has run and the calendar app no longer holds the event.
- Step 8: the Actions panel lists Undo with Command Z while the last write can be taken back, and drops the row when it cannot.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when every drag, delete and undo that needs an answer waits for its question, the automatic form save without guests writes once without a mail question, Escape and Cancel write nothing, Return never starts a delete, the notice offers Undo while the write can be taken back, Command Z works outside a text field, and the calendar app holds exactly what the answers wrote.
- FAIL when a write that needs an answer happens before its question, the automatic form save writes more than once, a press beside the card answers it, Return deletes, Undo is offered for a write that cannot be taken back, or Command Z is swallowed by a text field it should not touch.

### Failure Triage

1. Check whether the event has guests, since a write that concerns guests asks the mail question before it writes.
2. Check whether the event repeats, since a series asks which events are meant first.
3. Check the provider when an undo says there is no way back, since only Google restores a deleted event with its guests.
4. Check the caret when Command Z does nothing, since a text field keeps its own undo.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when no calendar takes a test event, and name that blocker.
- Undo: delete every `Lantern Orchard gate test` left in the calendar app, and take back any write the scenario left answered.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Calendar commit gate](../../feature-catalog/features--meetings-library-calendar-writing.md#calendar-commit-gate) | Feature catalog entry with the behavior, the source files and the tests |
| [`meetings-library/calendar-event-writing.md`](calendar-event-writing.md) | The scenario that makes the test event this one uses |

---

## 5. SOURCE METADATA

- Group: Meetings library
- Playbook ID: MUE-280
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meetings-library/calendar-commit-gate.md`
