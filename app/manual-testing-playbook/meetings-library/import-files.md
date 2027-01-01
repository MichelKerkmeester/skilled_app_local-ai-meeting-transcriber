---
title: "MUE-277 -- Import files as meetings"
description: "This scenario checks the file import reader on invented markdown, text, VTT and SRT files, a folder, frontmatter dates, pairing, export round trip and the Imported folder storage rules."
version: 1.0.0.0
---

# MUE-277 -- Import files as meetings

---

## 1. OVERVIEW

This scenario checks that markdown, text, VTT and SRT files become meeting preview items with dates, notes, transcripts and warnings, and that accepted items store in the Imported folder once per content hash. It uses invented files only.

---

## 2. SCENARIO CONTRACT

Needs: none

Preconditions:
- A scratch support folder with an empty invented library or a temporary database.
- Invented files in a scratch folder: one markdown file with frontmatter and a transcript heading, one text file, one VTT beside a markdown file of the same name, and one picture file.
- No real meeting, note, transcript, name or settings file is touched.

- Feature ID: MUE-277
- Feature Name: Import files as meetings
- Scenario Objective: Reading invented files returns a preview with dates, notes, transcripts, warnings and identities, and writing stores accepted items in Imported while repeats skip.
- Exact Prompt: `I want to import my markdown notes and transcript files as meetings and see which ones are ready before they are added.`

### Exact Command Sequence

1. Run the reading tests for invented markdown, text, VTT and SRT files and check dates from frontmatter, a Date line and a file name, including a slash date marked check and a date alone at noon.
2. Run the reading tests for a markdown transcript heading, VTT and SRT cue lines, joined same-speaker cues, duration and the beside pairing default.
3. Run the reading tests for unknown frontmatter under File details, a link, an embedded picture warning, broken frontmatter, encodings, a folder with another file, a link out of the folder and cancellation.
4. Run the export round trip tests with invented meetings and compare title, date, notes and transcript.
5. In a temporary library, import one invented file twice and check the second run reports it as already imported.
6. Change the file text under the same file name and check the preview warns and the import adds a new meeting without changing the first.
7. Delete the imported meeting and run the same import again and check it does not return.
8. Preview a markdown file with its own transcript beside a `.vtt` of the same name, and read the notes and warnings with the paired transcript on and off.
9. Import that pair, then preview each of the two files alone.
10. Preview a `.srt` with a broken line, a frontmatter `people` value continued on two lines and two files with one text whose names carry different dates.

### Expected Signals

- Step 1: frontmatter wins over the Date line and the file name, dotted and day-month names parse, an ambiguous slash date has no date and is marked check, a date alone is noon local time with a no time warning, and a missing date has no date and a separate named suggestion.
- Step 2: the transcript section leaves the notes, VTT and SRT lines carry timestamps and speakers, neighbouring cues of one speaker join, metadata blocks vanish, duration is the last cue end, and the beside transcript is one item while the choice stands on.
- Step 3: unknown keys stand under File details, links and picture text stay with the picture warning, broken frontmatter stays as notes with a warning, encodings decode, other files are skipped and counted, an outside link is not followed and cancellation throws.
- Step 4: exported invented meetings read back with equal title, date, notes and transcript and the export still has no frontmatter.
- Step 5: the first import adds one meeting in the top Imported folder with source file_import; the second adds nothing and reports the skip.
- Step 6: the changed file is ready, carries the same-name warning and becomes a second meeting while the first keeps its text.
- Step 7: the deleted meeting stays gone and the same content is skipped again.
- Step 8: the transcript that is not chosen stands in the notes under its file name, with a warning.
- Step 9: each file alone is marked as imported before.
- Step 10: the broken file keeps its raw text and warns, both people are listed, and the two dated files are two ready meetings.

### Evidence

The verdict and one line of reason. Copy no real meeting text, name or key.

### Pass/Fail Criteria

- PASS when each reading, round trip and storage check behaves as listed and only invented files are used.
- FAIL when a date is guessed, a note loses text, a repeat adds a copy, a same-name change overwrites the first meeting or a deleted import returns.

### Failure Triage

1. Check that the scratch folder and library are temporary and invented.
2. Read the warning codes on the preview item and compare them with the date and picture rules.
3. Check the folder name and the source value of the stored meetings.

---

## 3. TEST EXECUTION

- Run: do the numbered steps once in order on the invented files and the temporary library.
- Skip: record `SKIP` when the temporary library or invented files are missing and name the blocker.
- Undo: delete only the temporary library and invented files made for this scenario.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and run rules |
| [Import files as meetings](../../feature-catalog/features--meetings-library-folders.md#import-files-as-meetings) | Feature catalog entry with behavior, sources and tests |

---

## 5. SOURCE METADATA

- Group: Meetings library
- Playbook ID: MUE-277
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meetings-library/import-files.md`
