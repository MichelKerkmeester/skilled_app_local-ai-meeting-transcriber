---
title: "Update meeting notes"
description: "The meetings update-notes command replaces the stored notes of one meeting with text supplied on standard input or in a file."
trigger_phrases:
  - "update meeting notes"
  - "transcriber-cli meetings update-notes"
  - "replace meeting notes"
  - "meeting notes from a file"
version: 1.0.0.0
---

# Update meeting notes (transcriber-cli meetings update-notes)

## 1. OVERVIEW

The meetings update-notes command replaces the stored notes of one meeting with text supplied on standard input or in a file.

An agent or a script uses it when it already holds the full notes body for an existing meeting. The command updates `formatted_notes` and leaves the title, transcript and manual notes untouched.

---

## 2. HOW IT WORKS

### Input and validation

The caller passes the meeting ID as an argument and supplies the new body with `--stdin` or `--file`. `validate()` accepts exactly one of the two options and rejects a call that uses both or neither with "Use exactly one of --stdin or --file."

Before the write, the command calls `ensureDatabaseAvailable` and reads the meeting by ID. An unknown ID fails with `not_found` and "No meeting exists with id ...". The global `--db-path` or `--support-dir` option selects the database.

### Write and response

`--stdin` reads all of standard input and decodes it as UTF8. `--file` reads the path as UTF8. The command trims the body only to test it. A body of whitespace alone fails with "Meeting notes cannot be empty." Otherwise the command merges the body over the stored notes before `updateMeetingNotes` saves it, `postDataDidChange` posts the data-change notification and the success envelope carries a fresh `MeetingDetailPayload`.

Stored notes can hold text colors as `<span data-color="...">` tags and other inline marks. The CLI prints notes without color tags. On a write, a line whose words did not change keeps its stored colors, wherever it stands in the new body. A changed line keeps the stored colors of words that stayed the same in the same order, and drops the colors of changed words instead of guessing. Bold, links and every other mark follow the new body. A deleted line takes its colors with it. A new line keeps the marks in the body. Code fence lines stay literal. The command still refuses an empty body and leaves the stored notes unchanged.

The command reads the meeting's applied speaker names and the fresh payload resolves `rawTranscript` through `SpeakerNameLayer.resolve`. The response reports the same names as `meetings get`.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Handler | line 747: MeetingsUpdateNotesCommand declares the command, its ID argument and its notes source options, merges stored colors and emits a fresh payload with the meeting's applied speaker names |
| `native/sources/native-app/notes-markup-merge.swift` | Shared | NotesMarkupMerge keeps stored colors on unchanged lines and unchanged words of a changed line |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 4704: updateMeetingNotes writes `formatted_notes` for the meeting row |
| `native/sources/transcriber-core/paths.swift` | Shared | line 78: postDataDidChange posts the local data-change notification after the write |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Automated test | Checks that `updateMeetingNotes` changes `formattedNotes` and keeps the meeting title |
| `native/tests/transcriber-tests/update-notes-command-tests.swift` | Automated test | Runs the built CLI on a temporary library: reads notes, changes one line, writes back and compares every mark; covers a repeated word, a moved line, a deleted line and an empty note |

---

## 4. SOURCE METADATA

- Group: Command line
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `command-line/meetings-update-notes.md`
- Origin: fork-changed (speaker-identification)

Related references:
- [meetings-get.md](meetings-get.md) - Reads a full meeting record by ID
- [meetings-search.md](meetings-search.md) - Searches meeting words from the command line
- [speaker-names-in-outputs.md](../meetings-library/speaker-names-in-outputs.md) - The full story of the applied names in exports and command output
