---
title: "MUE-284 -- Hide past days"
description: "This scenario hides the days before today in the week strip of the Meetings page, reads a week wholly past keep its days, and turns the choice off again."
version: 1.0.0.0
---

# MUE-284 -- Hide past days

---

## 1. OVERVIEW

This scenario checks the Hide past days choice of the week strip. A person turns it on in the week header, reads the days before today leave the strip, steps to a week wholly past and reads it keep its days, finds the same choice in Actions, and turns it off again. No step writes anything.

---

## 2. SCENARIO CONTRACT

Needs: recording

Preconditions:
- Skilled Transcriber is open on the Meetings page with the week strip visible.
- The library holds one fixture recording from earlier this week, so the strip has a past day with content. Make it if it is not there yet.
- Today stands late enough in the week that at least one day before it shows in the strip.

- Feature ID: MUE-284
- Feature Name: Hide past days
- Scenario Objective: The days before today leave the week strip only in the week that holds today, today always stays, and the choice is remembered.
- Exact Prompt: `I want the week strip to give its width to today and the days ahead, without losing a week that is wholly past.`

### Exact Command Sequence

1. Open Meetings and read the week strip with its day columns.
2. Click the clock button beside Hide empty days in the week header and read the strip.
3. Read the button's help and its spoken value.
4. Step to the previous week with the back arrow and read the strip.
5. Step back to this week and open Actions with Command K. Find the Hide past days row and read its mark.
6. Choose Show past days in Actions and read the strip back to its full week.
7. Turn Hide past days on again and quit and reopen Skilled Transcriber. Open Meetings and read the strip.

### Expected Signals

- Step 1: the strip shows the whole week, past days and all, with the days sharing the width.
- Step 2: the days before today leave the strip and the days that stay share the width as before. Today stays in every case.
- Step 3: the help reads Hide past days or Show past days, and the spoken value says how many days before today are hidden.
- Step 4: a week wholly past keeps all its days, because the choice hides past days only in the week that holds today.
- Step 5: the Actions row names the same choice with its on mark, beside the Hide empty days row.
- Step 6: the full week stands back and the days share the width again.
- Step 7: the strip opens with the past days still hidden, because the choice is remembered.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the past days leave only in the week that holds today, today always stays, a week wholly past or ahead keeps its days, the header button and the Actions row agree, and the choice survives a relaunch.
- FAIL when a week wholly past loses its days, today leaves the strip, the two places disagree, or the choice is lost on a relaunch.

### Failure Triage

1. Check the day of the week, since early in the week no past day shows and the choice seems to do nothing.
2. Check Hide empty days beside it, since both choices together can leave only today.
3. Check the stored choice when a relaunch shows the full week, since the choice is remembered under its own key.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when the week strip is not visible or no day before today shows, and name that blocker.
- Undo: turn Hide past days off again from the week header or Actions, and delete the fixture recording if the run made one.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Hide past days](../../feature-catalog/features--meetings-library-meetings-list.md#hide-past-days) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Meetings library
- Playbook ID: MUE-284
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meetings-library/hide-past-days.md`
