---
title: "MUE-282 -- Calendar invitation answer"
description: "This scenario answers an invented invitation Yes, Maybe and No from the panel and the row menu, and reads the question about mail before each answer."
version: 1.0.0.0
---

# MUE-282 -- Calendar invitation answer

---

## 1. OVERVIEW

This scenario checks how an invitation is answered on the Calendar page. A person answers an invented invitation from the panel's answer card and from the row menu, and reads the question about mail before each answer. The invitation is invented and its organizer is the tester's own second account or a test account, so no real guest gets mail. Editing Google events is not yet proven with a real account.

---

## 2. SCENARIO CONTRACT

Needs: calendar-event, permission

Preconditions:
- Skilled Transcriber is open and reads a test calendar of a connected account that takes answers.
- The test calendar holds one invented invitation that waits for an answer, organized by a test account the tester controls, with the invented title `Lantern Orchard invitation`. Create it in the calendar app if it is not there yet.
- The invitation comes at a time still ahead, so it can be answered.
- No meeting is recording.

- Feature ID: MUE-282
- Feature Name: Calendar invitation answer
- Scenario Objective: An invented invitation is answered Yes, Maybe and No from the panel and the row menu, each answer asks about mail first, and a declined event stays struck through.
- Exact Prompt: `I want to answer an invitation from the Calendar page and see what the page asks before it tells the organizer.`

### Exact Command Sequence

1. Open Calendar and find the invented invitation. Read its block and click it.
2. Read the panel's answer card. Read the question Going and the buttons Yes, Maybe and No, and the sentence that names who invited.
3. Click Maybe and read the question the gate asks before the answer is sent.
4. Answer the question and read the notice. Read the answer the calendar app shows for the tester's own account.
5. Right click the invitation and read the row menu's answers under Going, with the checkmark on Maybe.
6. Choose No in the row menu and read the question. Answer it and read the block struck through and the panel's sentence.
7. Click Yes in the panel's answer card and read the question. Answer it and read the block back to normal.
8. Undo the last answer with Command Z and read what the page asks or says.

### Expected Signals

- Step 1: the invitation's block carries the pending strength of its calendar's colour. The panel names the organizer and says the answer is open.
- Step 2: the answer card stands at the top of the panel with Going and the three buttons. No answer stands filled while none was given.
- Step 3: the gate asks whether the organizer gets mail, with Send answer, Answer without mail where the provider allows it, and Cancel. No answer is remembered from an earlier answer.
- Step 4: the notice says Answer saved. The calendar app shows Maybe for the tester's own account.
- Step 5: the row menu lists Yes, Maybe and No under Going, with a checkmark on the current answer.
- Step 6: the decline writes after its question. The block stays on the page struck through and the panel says You declined.
- Step 7: the yes writes after its question and the block returns to its normal strength.
- Step 8: Command Z takes the answer back to the answer before it, and asks about mail again where the first answer mailed the organizer.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the answer card and the row menu offer the same three answers, every answer asks about mail before it is sent, the current answer carries the checkmark, a declined event stays struck through, and Undo puts the previous answer back.
- FAIL when an answer is sent before its question, the row menu and the panel disagree, a declined block leaves the page, or Undo is offered where the provider took no answer.

### Failure Triage

1. Check that the invitation still waits for an answer, since an answered invitation shows its current answer instead of the card's open state.
2. Check that the event has not ended, since a past event takes no answer.
3. Check the account's consent to change events, since an account that may not change events shows the invitation read only.
4. Check the provider when no quiet answer is offered, since a Mac calendar takes no answer at all and Microsoft always mails on some writes.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when no test account can organize an invented invitation, and name that blocker.
- Undo: answer the invitation back to its first state from the calendar app, or delete the invented invitation there, so no test account keeps a wrong answer.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Calendar invitation answer](../../feature-catalog/features--meetings-library-calendar-page.md#calendar-invitation-answer) | Feature catalog entry with the behavior, the source files and the tests |
| [`meetings-library/calendar-commit-gate.md`](calendar-commit-gate.md) | The scenario that checks the gate an answer goes through |

---

## 5. SOURCE METADATA

- Group: Meetings library
- Playbook ID: MUE-282
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meetings-library/calendar-invitation.md`
