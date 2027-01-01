---
title: "MUE-278 -- Do not share"
description: "This scenario marks an invented meeting Do not share and checks the sign, the refusals, the questions and what the command line prints."
version: 1.0.0.0
---

# MUE-278 -- Do not share

---

## 1. OVERVIEW

This scenario checks that a marked meeting is not exported, asks before a copy, carries the rule in the command line and loses the mark only after a question in the app. It uses invented meetings only.

---

## 2. SCENARIO CONTRACT

Needs: none

Preconditions:
- A scratch support folder with an invented library.
- No real meeting, note, transcript, name or settings file is touched.

- Feature ID: MUE-278
- Feature Name: Do not share
- Scenario Objective: A marked meeting is refused on export, asked about on copy and named with the rule in the command line.
- Exact Prompt: `This meeting must not end up anywhere else. Mark it and show me what still works.`

### Exact Command Sequence

1. Mark one meeting from its row menu, then look at the list, the page and the Details facts.
2. Press Export on its page, then export the same meeting from the Meetings list.
3. Copy its notes, then cancel. Copy again and choose Copy anyway.
4. Run `transcriber-cli meetings get <id>` against the scratch library.
5. Uncheck Do not share in the Export menu and choose Cancel, then do it again and allow sharing.

### Expected Signals

- Step 1: a sign in the list with words on hover, a badge beside the folder, a Sharing line in Details and an Undo notice.
- Step 2: on the page the export rows are off with "Marked Do not share" and the item is checked. From the list a notice says nothing was exported and offers "Allow sharing…". No file is written.
- Step 3: the card asks each time, and only Copy anyway puts text on the clipboard.
- Step 4: the answer carries `sharing` with `allowed` false before the text.
- Step 5: Cancel keeps the mark, Allow sharing removes it and Export works again.

### Evidence

The verdict and one line of reason. Copy no real meeting text, name or key.

### Pass/Fail Criteria

- PASS when each step behaves as listed.
- FAIL when a file or clipboard receives text of a marked meeting without the question, or the command line can remove the mark.

### Failure Triage

1. Check that the library is the scratch one.
2. Read the mark with `transcriber-cli meetings get <id>`.

---

## 3. TEST EXECUTION

- Run: do the numbered steps once in order.
- Skip: record `SKIP` when the scratch library is missing and name the blocker.
- Undo: delete only the scratch library.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and run rules |
| [Do not share](../../feature-catalog/features--meetings-library-meeting-detail.md#do-not-share) | Feature catalog entry with behavior, sources and tests |

---

## 5. SOURCE METADATA

- Group: Meetings library
- Playbook ID: MUE-278
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meetings-library/do-not-share.md`
