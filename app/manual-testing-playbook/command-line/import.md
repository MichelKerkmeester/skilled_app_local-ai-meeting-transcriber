---
title: "MUE-276 -- Import files from the command line"
description: "This scenario checks transcriber-cli import on invented files and a temporary library: the preview writes nothing, --yes writes and reads back, repeats skip and bad paths refuse."
version: 1.0.0.0
---

# MUE-276 -- Import files from the command line

---

## 1. OVERVIEW

This scenario checks that `transcriber-cli import` previews invented files without writing, writes only with `--yes`, stores ready meetings in Imported and reports duplicate and same-name results.

---

## 2. SCENARIO CONTRACT

Needs: none

Preconditions:
- A temporary support folder and library with an invented database.
- An invented markdown file with a date and transcript heading in a scratch folder.
- No real library, notes or settings file is used.

- Feature ID: MUE-276
- Feature Name: Import files from the command line
- Scenario Objective: The preview shows items, dates and warnings and writes nothing; `--yes` stores ready meetings in Imported and a second run skips the same content.
- Exact Prompt: `I want to preview file imports from the command line before anything is added to the library.`

### Exact Command Sequence

1. Run `transcriber-cli import` on the invented file without `--yes` and read the JSON payload.
2. Read the written flag, confirmation command, ready count, target folder and item fields.
3. Run the command again with `--yes` on the same file and read `imported`, `meetingIDs` and `verified`.
4. Run the command without `--yes` again and read the item's already-imported mark and warning.
5. Run the command with `--yes` again and read `written` and `skippedMeetings`.
6. Change the file text under the same file name, preview it and read the same-name warning, then import with `--yes` and count the meetings.
7. Run the command with a missing path and with no path and read both refusals.
8. Run the export round trip tests on invented meetings and read the results.

### Expected Signals

- Step 1: a success envelope carries the import action and the preview items; no meeting and no Imported folder exists.
- Step 2: `written` is false, `confirmationRequired` is true, the confirmation command ends with `--yes`, `readyCount` is 1 and `targetFolder` is `Imported`.
- Step 3: `written` is true, `imported` is 1, `skippedMeetings` is 0, `verified` is true; the meeting has source file_import and sits in the top Imported folder.
- Step 4: the item has `alreadyImported` true, `ready` false and the duplicate warning.
- Step 5: `written` is false, `imported` is 0 and `skippedMeetings` is 1; the library still holds one meeting.
- Step 6: the preview has `sameNameOtherContent` true and the same-name warning; the confirmed import adds one meeting and keeps the first text unchanged.
- Step 7: both calls exit 4 with `invalid_input` and write nothing.
- Step 8: each invented export reads back with equal title, date, notes and transcript.

### Evidence

The verdict and one line of reason. Copy no real meeting text, name or key.

### Pass/Fail Criteria

- PASS when preview writes nothing, `--yes` writes and verifies, repeats skip, a same-name change is a new meeting and bad calls refuse.
- FAIL when a preview writes, `--yes` adds a duplicate, a same-name change overwrites a meeting or a refusal exits without the error envelope.

### Failure Triage

1. Confirm the support folder and library are temporary.
2. Read `meta.warnings` and the item warning codes before trusting the counts.
3. Check the target folder name and the source value of the stored meeting.

---

## 3. TEST EXECUTION

- Run: do the numbered steps once in order on the invented files and temporary library.
- Skip: record `SKIP` when the temporary library or invented file is missing and name the blocker.
- Undo: delete only the temporary support folder and invented files made for this scenario.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and run rules |
| [Import files from the command line](../../feature-catalog/features--command-line-meetings.md#import-files-from-the-command-line) | Feature catalog entry with behavior, sources and tests |

---

## 5. SOURCE METADATA

- Group: Command line
- Playbook ID: MUE-276
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `command-line/import.md`
