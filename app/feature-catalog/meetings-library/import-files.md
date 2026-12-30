---
title: "Import files as meetings"
description: "Read markdown, text, VTT and SRT files or a folder into a preview of meetings with dates, notes, transcripts and a content identity, then store accepted items in the Imported folder."
trigger_phrases:
  - "import files as meetings"
  - "import markdown file"
  - "import vtt or srt transcript"
  - "imported folder"
version: 1.0.0.0
---

# Import files as meetings

## 1. OVERVIEW

File import reads `.md`, `.txt`, `.vtt` and `.srt` files, one, many or a folder, and turns each file into a preview item. The preview item carries its title, date and how sure that date is, notes, transcript, people, tags, content identity and warnings. The sheet "Import meetings" or the command line can change title, date, inclusion and paired transcript use before anything is written.

The sheet takes files by dropping, by "Choose files…" and by files dropped on the Meetings page, where a white outline names the folder they go to. A wrong kind of file is named. The preview rows hold a title and a date to change, a file without a date is not taken until it has one, the file's change date is only offered and the button names the number that will be stored. Files land in **Imported** and Granola meetings in **Granola**, said above the button. A dropped recording imports as before.

Accepted items are stored in the top folder **Imported**. A file that was imported before is skipped, also after its meeting was deleted and purged. The same file name with other text becomes a new meeting with a preview warning.

## 2. HOW IT WORKS

`FileImport.parse` is pure and works without disk. It reads YAML frontmatter, dates, notes and transcript sections from markdown and text, and cues from VTT and SRT. `FileImportReader` walks files and folders, decodes UTF-8, UTF-16 and Windows-1252, applies the 50 MB limit, counts only supported files towards 10,000, stops a walk after 200,000 entries, skips unsupported entries and links out of the folder, and checks cancellation off the main thread. It returns `FileImportPreview` with `FileImportPreviewItem` rows.

Dates come from frontmatter keys first, then a `Date:` or `**Date:**` line in the first lines, then the file name. Accepted forms include `2026-12-28`, `2026-12-28 14:30`, ISO with a zone, `28.12.2026` and `28 Dec 2026`. A slash date such as `03/04/2026` is marked unclear and is not guessed. A date alone uses noon local time with a no time warning. No date leaves the item not ready and asks for a date; the file change date is only a named suggestion and never used as the date. Titles come from frontmatter, else the first level-one heading which then leaves the notes, else the file name without its date.

UTF-16 without a byte order mark is read as such only when one byte order alone reads as one alphabet. Otherwise the file is read as before and warns that the encoding is unclear.

Lines that continue a value in the frontmatter are kept. A list or a continued value of people becomes people, and a line that says more than a name stays under **File details**. A `.vtt` or `.srt` with lines that are in no cue keeps its raw text as transcript and warns. When a markdown file and its paired file both hold a transcript, the chosen one is the transcript and the other stands in the notes under `Transcript from <file name>`, with a warning.

The identity is a hash of the text. A title or date that only the file name supplies is part of it, so one text under two such names is two meetings. Nothing changed in the preview changes it. A pair also records the identity of each file, so neither comes in again alone, and a pair with one file already imported lists the two separately.

Notes keep every non-transcript word as Markdown. Tags and unknown frontmatter keys stay at the end of the notes under **File details**, because a meeting has no tags of its own. Links and embedded picture text stay, and a picture gives a warning without being loaded. No HTML or script runs. A transcript heading at any level moves that section to the transcript. VTT and SRT cues become stored timestamped speaker lines, same-speaker neighbours join, numbering, NOTE and STYLE blocks go, and the last cue end sets the duration. A `.vtt` or `.srt` beside a `.md` of the same name pairs into one item by default and the preview value keeps that choice.

`MeetingExporter` output reads back with equal title, date, notes and transcript without changing the export format. `DictationStore.importFiles` stores accepted items, provenance and participants in one transaction. `MeetingSource.fileImport` (`file_import`) behaves as a normal structured meeting; Granola-only branches stay Granola-only. No model summary, title or tag runs, nothing is sent anywhere, and hooks and auto-export do not run. `transcriber-cli import` shows the same preview first and writes only with `--yes`.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-core/file-import.swift` | Shared | line 385: FileImport parses files, dates, notes, transcripts, pairing and preview values |
| `native/sources/transcriber-core/file-import.swift` | Shared | line 215: FileImportPreviewItem is the preview row the page reads and edits |
| `native/sources/transcriber-core/file-import.swift` | Shared | line 356: FileImportPreview holds the items and skipped files |
| `native/sources/transcriber-core/file-import-reader.swift` | Shared | line 9: FileImportReader walks files and folders with limits and cancellation |
| `native/sources/transcriber-core/storage-models.swift` | Shared | line 39: MeetingSource.fileImport is the stored source value |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 8843: importFiles stores accepted items in one transaction |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 8785: fileImportLibrarySnapshot supplies earlier identities and file names |
| `native/sources/native-app/import-meetings-view.swift` | Handler | line 31: ImportMeetingsView draws the sheet |
| `native/sources/native-app/import-meetings-model.swift` | Shared | line 65: ImportPreview holds what was read, its edits and the number to be stored |
| `native/sources/native-app/meetings-page-alerts.swift` | Handler | line 64: MeetingsPageDrop opens the sheet and draws the outline |
| `native/sources/native-app/controller.swift` | Handler | line 1708: importFileMeetings stores items without a hook or auto-export |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/file-import-reading-tests.swift` | Automated test | FileImportReadingTests covers dates, titles, notes, transcripts, pairing, encodings, limits and cancellation |
| `native/tests/transcriber-tests/file-import-reading-tests.swift` | Automated test | FileImportExportTests covers the app export round trip for invented meetings |
| `native/tests/transcriber-tests/import-meetings-tests.swift` | Automated test | ImportMeetingsTests covers the kinds taken, the button number, dates, the drop label and that reading writes nothing |
| `native/tests/transcriber-tests/file-import-store-tests.swift` | Automated test | FileImportStoreTests covers Imported, transactions, identity, duplicates, deletion and source behavior |

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/import-files.md`
- Origin: fork-added (file-import)

Related references:
- [meeting-export.md](../export-and-hooks/meeting-export.md) - Exports a meeting that file import reads back
- [command-line/import.md](../command-line/import.md) - The same reader behind transcriber-cli
