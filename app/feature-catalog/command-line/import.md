---
title: "Import files from the command line"
description: "transcriber-cli import reads markdown, text, VTT and SRT files or a folder with the same reader as the app, prints the preview and writes only with --yes."
trigger_phrases:
  - "transcriber-cli import"
  - "import files from the command line"
  - "preview file import"
version: 1.0.0.0
---

# Import files from the command line

## 1. OVERVIEW

`transcriber-cli import <path>...` runs the file import reader over files or folders and prints the preview as JSON. Without `--yes` it writes nothing and names the confirming command. With `--yes` it stores the ready items in one transaction in the Imported folder and reads the new meetings back.

## 2. HOW IT WORKS

The command resolves the support folder and store like the other commands. It reads the earlier file import identities from `meeting_imports` for the duplicate and same-name warnings, then calls `FileImportReader.read` and shapes `ImportPayload`. Each item carries id, file names, kind, title, date and confidence, suggested date, notes, transcript, duration, people, tags, identity, warnings and readiness. Skipped files stand in their own list.

With `--yes` it calls `DictationStore.importFiles`, checks that every returned meeting exists with source `file_import`, posts the data change notice when something arrived and prints `written`, `imported`, `skippedMeetings`, `meetingIDs` and `verified`. Limits are 50 MB and 10,000 files with an `invalid_input` refusal. A missing path or an empty list is refused the same way. No model summary runs and nothing is sent anywhere.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/import-command.swift` | Handler | line 205: ImportCommand declares import with --yes |
| `native/sources/transcriber-cli/import-command.swift` | Shared | line 65: ImportCLI previews and writes through FileImportReader and importFiles |
| `native/sources/transcriber-cli/cli.swift` | Handler | line 409: TranscriberCLI registers the import command |
| `native/sources/transcriber-core/file-import-reader.swift` | Shared | line 9: FileImportReader is the shared reader behind the app and command |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/file-import-command-tests.swift` | Automated test | FileImportCommandTests covers preview, confirmed write, repeat skip, same-name warning and refusals |
| `native/tests/transcriber-tests/cli-tests.swift` | Automated test | TranscriberCLITests checks the spec payload lists the command set |

---

## 4. SOURCE METADATA

- Group: Command line
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `command-line/import.md`
- Origin: fork-added (file-import)

Related references:
- [import-files.md](../meetings-library/import-files.md) - The reader, preview value and storage
- [settings.md](settings.md) - The same preview-first and --yes write pattern
