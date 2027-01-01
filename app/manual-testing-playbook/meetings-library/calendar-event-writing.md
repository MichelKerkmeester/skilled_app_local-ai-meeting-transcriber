---
title: "MUE-279 -- Calendar event writing"
description: "This scenario makes, changes, copies, moves and removes a test event without guests on the Calendar page, from the head, the form, the grid, the keys and the row menu."
version: 1.0.0.0
---

# MUE-279 -- Calendar event writing

---

## 1. OVERVIEW

This scenario checks the writes of the Calendar page. A person makes a test event without guests from the New event button, changes it from the form and by drag, copies it with the Option key, moves it by keys, and removes it after its question. Every step that writes to a real calendar uses a test event without guests, so no guest gets mail. Editing Google events is not yet proven with a real account. This scenario proves the page on a Mac calendar or with a stand-in, and the real Google account stays the operator's step.

---

## 2. SCENARIO CONTRACT

Needs: calendar-event, permission

Preconditions:
- Skilled Transcriber is open, reads a calendar that takes new events, and that calendar is a Mac calendar or a test calendar of a connected account.
- The test calendar is empty of real meetings. Every event this scenario makes carries the invented title `Lantern Orchard test event` and no guests.
- No meeting is recording.

- Feature ID: MUE-279
- Feature Name: Calendar event writing
- Scenario Objective: A test event without guests is made, changed, copied, moved and removed from the page. Form edits save once through the gate; drags, copies and removes keep their questions.
- Exact Prompt: `I want to plan a test meeting on the Calendar page, move it, copy it and take it back out, without mailing anybody.`

### Exact Command Sequence

1. Click **New event** in the head and read the form in the panel. Type the title `Lantern Orchard test event` and read the block the grid draws as you type.
2. Read the form's fields. Choose a start and an end on a free half hour tomorrow. Type the length `1h 30m` in the field beside the times and read the end move; type a wrong text and read the old length come back without an error. Leave the guests field empty. Press Command-Return to save.
3. Read the question the gate asks, if it asks one. Answer it and read the notice after the write. Read the event in the calendar app itself.
4. Double click on free time and read the form that opens with the caret in the title. Press the draft block once and read the form still open with its text. Read the draft block in the colour of the calendar the form names.
5. Type a word in the title, press Escape and read the question **Discard this event?** with **Keep editing** and **Discard**. Answer Keep editing and read the form still there with its text. Press Escape again, answer Discard and read the draft gone.
6. Press N and read the next event chosen, then B and read the one before.
7. Click the event's block and read the panel. Click the pencil and read the form filled with the event's own values. Change the title to `Lantern Orchard test event changed` and press Command-Return.
8. Drag the block one hour later and read the question. Answer it and read the block in its new place.
9. Drag the block's lower edge half an hour longer and read the question. Answer it.
10. Hold Option and drag the block to the day after. Read the copy that lands and the original that stays. Answer the question.
11. Click the copy, press Command-Right and read the question. Answer it and read the copy a day later.
12. Right click the original and read its row menu. Choose the remove word and read the question. Answer Cancel and read the event still there.
13. Press Delete with the copy chosen and read the question. Answer the delete and read the notice.
14. Read the calendar app itself and count what is left.

### Expected Signals

- Step 1: the form stands in the panel with the title field first and the caret in it. The grid draws the draft block as the title is typed. Nothing is written yet.
- Step 2: the form offers title, times, repeat, guests where the calendar takes them, place, description, calendar, folder, show-as and reminders. The length beside the times takes `1h 30m` and the end moves; a wrong text goes back to the old length with no error window. Without guests there is no Save button; the foot says Saves when you leave beside quiet Cancel, and Command-Return saves.
- Step 3: a write with no guests asks no mail question. The notice says Event added. The event stands in the calendar app with the chosen times.
- Step 4: a double click on free time opens the form like one click, with the caret in the title. A press on the draft block keeps the form and its text. The draft block stands in the colour of the calendar the form names, with its active mark.
- Step 5: Escape on a draft that holds work asks once, Discard this event?, with Keep editing and Discard. Keep editing leaves the form and its text; Discard drops the draft and writes nothing. When a first create's answer was lost and may have landed, the question also says It may already be in your calendar.
- Step 6: N chooses the next event and B the one before, and the list of shortcuts names both keys.
- Step 7: the panel shows the event's facts and its foot icons. The pencil opens the form with the event's own values. Command-Return saves once without a mail question, and the notice says Event saved.
- Step 8: the drag draws the block in its new place while the pointer moves. The release asks the question. The answer writes and the block stays in the new place.
- Step 9: the lower edge takes the resize pointer. The release asks and the answer writes the new length.
- Step 10: with Option held the drag draws a copy and leaves the original in place. The release asks and the answer writes the copy as a new event.
- Step 11: Command-Right moves the chosen event a day on. The question asks and the answer writes.
- Step 12: the row menu offers edit, duplicate, the move to another calendar where the account has one, and the remove word. Cancel keeps the event and writes nothing.
- Step 13: Delete asks the delete question, whose Return keeps the event. The delete answer writes and the notice says Event deleted.
- Step 14: the calendar app holds only what the answers wrote. A cancelled question wrote nothing.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the test event is made, changed, moved, resized, copied and removed as described, each form edit saves once through the gate, every drag, copy and remove waits for its required question, a cancelled question writes nothing, the double click, the discard question, the typed length and the N and B keys work as their steps describe, and no guest gets mail at any step.
- FAIL when a form edit saves more than once, a drag, copy or remove writes before its required question, a copy replaces the original, a cancelled question still writes, a filled draft is dropped without its question, the length field refuses a typed length, or any guest gets mail.

### Failure Triage

1. Check that the test calendar takes new events, since a read-only calendar refuses the write and says why.
2. Check the account's consent to change events, since a connected account writes only after it was allowed.
3. Check whether the event stands in a repeating series, since a series asks which events are meant before the mail question.
4. Check the provider's limits when the form refuses a field, since a Mac calendar takes no guests and Google takes at most five reminders.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when no calendar takes a test event, and name that blocker.
- Undo: delete every `Lantern Orchard test event` left in the calendar app, including the copies, and empty the trash of that calendar where the provider keeps one.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Calendar event writing](../../feature-catalog/features--meetings-library-calendar-writing.md#calendar-event-writing) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Meetings library
- Playbook ID: MUE-279
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meetings-library/calendar-event-writing.md`
