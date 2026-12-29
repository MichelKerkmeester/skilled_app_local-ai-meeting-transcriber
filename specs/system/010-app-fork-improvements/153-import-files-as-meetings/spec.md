---
title: "Feature Specification: Import markdown, text, VTT and SRT files as meetings with a preview and a content identity"
description: "Add one pure reader and preview value for Markdown, text, VTT and SRT files, store accepted items as meetings in the Imported folder with a content hash identity, and expose the same preview and confirmed write in transcriber-cli."
trigger_phrases:
  - "import files as meetings"
  - "import markdown text vtt and srt files"
  - "import files preview and identity"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Import markdown, text, VTT and SRT files as meetings with a preview and a content identity

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1, operator request of 28 December 2026 |
| **Status** | In Progress |
| **Created** | 2026-12-28 |
| **Branch** | `layout-import` |
| **Parent** | `specs/system/010-app-fork-improvements` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Skilled Transcriber imports meetings from Granola CSV or ZIP exports and from audio files, but a person with Markdown notes, plain text notes, VTT or SRT transcripts cannot bring them into the library. Reading files from disk directly in a page would mix parsing and writes, and duplicate content could create copies without a stable identity.

### Purpose
One pure reader turns md, txt, vtt and srt files or a folder into a preview value with title, date confidence, notes, transcript, people, tags, identity and warnings. A confirmed write stores accepted items together in the Imported folder with a content hash identity, and the command line exposes the same preview before any write.

### Built state

Reading, storing and the command line are joined in `606f89fb2` and pushed in
public `f4f7b20dd`. The push holds `606f89fb2` plus `995aafa78`. Test 54 passed
10,214 tests on `606f89fb2`, speed 54 passed and the release built. The Import
meetings window is being built in its own lane and is not joined at the handoff.
The joined import build is not installed because the window is missing.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior
```text
$ grep -n 'case granolaImport' app/native/sources/transcriber-core/storage-models.swift
43:    case granolaImport = "granola_import"
$ grep -rn 'granolaImport' app/native/sources --include='*.swift' | wc -l
33
$ sed -n '1,12p' app/native/sources/transcriber-core/granola-import.swift
// MODULE: Granola Import
// ...
public struct GranolaImportRecord: Sendable, Identifiable {
$ grep -n 'switch.*source' app/native/sources/native-app/sync-origin-display.swift
19:    static func badgeLabel(forMeetingSource source: MeetingSource) -> String? {
```
The app has no file import path, and MeetingSource has no file_import value. The 33 mentions of granolaImport tie Granola-specific folder, export, notes and badge behavior to one source.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- A pure reader in TranscriberCore, with no disk access in its parse core, for md, txt, vtt and srt files and folders. Each result carries title, date and confidence, notes, transcript, people, tags, content identity and warnings.
- A preview value the page and command line can read and change before any write: title, date, take it or not, and the paired transcript choice for a vtt or srt beside an md with the same name.
- Date extraction in order from frontmatter keys, a Date line in the first lines, then the file name. Accept ISO, dotted day-first, day-month-name and slash dates. Mark slash dates unclear and ask. Use noon local time with a no time warning for a date alone. Never use the file change date as a date, only name it as a suggestion. No date keeps the item out of the count until a date is chosen.
- Notes extraction as Markdown with unknown frontmatter at the end under File details, links kept, embedded pictures kept as text with a warning, and no HTML or address ever loaded.
- Transcript extraction from a Transcript or Raw Transcript heading at any level, and from VTT and SRT cues with speakers, joined same-speaker cues, duration from the last cue, and directory pairing.
- Round trip of the app's own Markdown export back into title, date, notes and transcript. Export format stays unchanged.
- Storage of accepted preview items in one transaction, in a top-level Imported folder created only for a new meeting, with MeetingSource.fileImport and meeting_imports provider file keyed by a content hash. Repeat content is skipped and reported. A same-name file with other text is a new meeting with a preview warning.
- No automatic model call, title, tag, hook or auto-export on file import. No network access.
- Limits of 50 MB and 10,000 files, UTF-8, UTF-16 and Windows-1252 text, BOM and line ending handling, empty files, broken frontmatter as notes with a warning, skipped and counted folder entries, links outside a folder not followed, per-file isolation and cancelable off-main reading.
- `transcriber-cli import` with the same reader: a preview without `--yes`, and a write after `--yes`.
- Feature catalog, playbook, CLI page and changelog lines in the report.

### Out of Scope
- The Import meetings sheet, drop area and preview list in the page. They arrive later. Open: the window is being built in its own lane and is not joined at the handoff.
- Editing or deleting an imported meeting from the command line.
- Summary, title or tag generation after import.
- Changing the app's Markdown export format or adding frontmatter to it.

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/transcriber-core/file-import.swift` | Create | Pure parsing, dates, notes, transcripts, pairing, preview types and content identity |
| `app/native/sources/transcriber-core/file-import-reader.swift` | Create | Disk reader with encodings, limits, folder walking, link guard and cancellation |
| `app/native/sources/transcriber-core/storage-models.swift` | Modify | Add MeetingSource.fileImport |
| `app/native/sources/transcriber-core/dictation-store.swift` | Modify | importFiles transaction, Imported folder, meeting_imports provider and library snapshot |
| `app/native/sources/transcriber-cli/import-command.swift` | Create | import command preview and confirmed write |
| `app/native/sources/transcriber-cli/cli.swift` | Modify | Register import and its spec entry |
| `app/native/sources/native-app/controller.swift` | Modify | importFileMeetings without hooks or auto-export |
| `app/native/tests/transcriber-tests/file-import-reading-tests.swift` | Create | Pure reader, dates, notes, transcripts, pairing, limits, encodings and export round trip |
| `app/native/tests/transcriber-tests/file-import-store-tests.swift` | Create | Storage, folder, transaction, identity, source and sync behavior |
| `app/native/tests/transcriber-tests/file-import-command-tests.swift` | Create | Command preview, confirmed write and refusals |
| `app/feature-catalog/meetings-library/import-files.md` | Create | Feature entry for file import |
| `app/manual-testing-playbook/meetings-library/import-files.md` | Create | Playbook scenario for file import |
| `app/feature-catalog/command-line/import.md` | Create | CLI page entry |
| `app/manual-testing-playbook/command-line/import.md` | Create | CLI playbook scenario |
| `app/feature-catalog/feature-catalog.md` | Modify | Add the two catalog entries |
| `app/manual-testing-playbook/manual-testing-playbook.md` | Modify | Add the two scenarios |
| `app/maintenance/features.tsv` | Modify | Add the file-import feature row |
| `app/native/sources/transcriber-cli/README.md` | Modify | Document import command |
| `sk-cli--skilled-transcriber/references/cli-capabilities.md` | Modify | Add import command contract |
| `scripts/gate-config.sh` | Modify | Add new suites |
| `app/scripts/run_ci_test_shard.sh` | Modify | Add new suites to the core shard |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/transcriber-core/file-import.swift
app/native/sources/transcriber-core/file-import-reader.swift
app/native/sources/transcriber-core/storage-models.swift
app/native/sources/transcriber-core/dictation-store.swift
app/native/sources/transcriber-cli/import-command.swift
app/native/sources/transcriber-cli/cli.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|----|-------------|
| REQ-001 | The pure reader returns one record per file with title, date and confidence, notes, transcript, people, tags, content identity and warnings, and a preview value can change title, date, included state and paired transcript use before any write. |
| REQ-002 | Date extraction follows frontmatter, Date line, file name order; accepts the named formats; marks an ambiguous slash date as check; uses noon local time with a no time warning when the time is absent; never uses the file change date as a date and names it only as a suggestion; leaves a file without a date not ready. |
| REQ-003 | Title comes from frontmatter, else the first level-one heading which leaves the notes, else the file name without its date. |
| REQ-004 | Notes keep all non-transcript text as Markdown, unknown frontmatter keys under File details, links and embedded picture text, with a picture warning and no execution or loading of HTML, scripts or addresses. |
| REQ-005 | Transcript comes from a Transcript or Raw Transcript heading at any level, and from VTT and SRT files with cue times, speakers, joined same-speaker cues, no numbering, NOTE or STYLE blocks and duration equal to the last cue end. A vtt or srt beside an md of the same name pairs into one preview item by default. |
| REQ-006 | A meeting exported by the app as Markdown reads back with equal title, date, notes and transcript, and the export format is left unchanged. |
| REQ-007 | Accepted items store in one transaction in a top-level Imported folder created only when a new meeting arrives, with source file_import and meeting_imports provider file keyed by content hash. The same content skips and says so. A same-name file with other text is a new meeting with a preview warning. A deleted import stays deleted. |
| REQ-008 | No model summary, title or tag runs after import, nothing is sent anywhere, and hooks and auto-export do not run. A person can start a summary by hand when a transcript exists. |
| REQ-009 | Limits are 50 MB in all and 10,000 files with clear messages; UTF-8, UTF-16 and Windows-1252 text, BOM and Windows line ends read; empty files and broken frontmatter are handled; other folder files are skipped and counted; links out of the folder are not followed; one bad file never stops the others; reading checks cancellation and runs off the main thread. |
| REQ-010 | `transcriber-cli import` shows the preview first and writes only with `--yes`, then reads the new meetings back. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|----|-------------|
| REQ-011 | Every one of the 33 granolaImport places is decided per place and file_import follows normal meeting behavior unless a place needs it. Granola tests stay unchanged. |
| REQ-012 | Feature catalog, playbook, CLI page and README documents match the change, new suites are in the gate and core shard, and the report carries the type the page reads from and the Changelog lines. |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Reading invented md, txt, vtt and srt files and a folder produces preview items with dates, notes, transcripts, warnings and identities; pairing and date confidence rules hold.
- **SC-002**: Storing accepted items creates one meeting per content hash in Imported, skips repeats and deleted imports, keeps other text as a new meeting, and writes all in one transaction.
- **SC-003**: `transcriber-cli import` writes nothing without `--yes`, writes with `--yes` and reports the imported and skipped counts.
- **SC-004**: Export round trip tests pass for invented meetings and Granola behavior stays green.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | Frontmatter or Markdown variants make a parser drop note text | Notes differ or content is lost | Keep unknown frontmatter under File details, keep body text intact and test invented variants |
| Risk | A file import changes existing meeting display or export behavior | Normal meetings regress | Leave granolaImport-only branches unchanged and test file_import as a normal structured meeting |
| Dependency | SwiftPM TranscriberCore and TranscriberCLI targets | Builds fail if new types are not public | Keep the reader and preview types public and test through the package |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: Reading works outside the main thread and checks cancellation between files and chunks.

### Security
- **NFR-S01**: No HTML or script from a file is evaluated and no address in a file is loaded. File access never follows a link out of the chosen folder.

### Reliability
- **NFR-R01**: One bad file is reported with a warning or skip and does not stop the other files.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty input: an empty file becomes an item with an empty-file warning and no invented content.
- Maximum input: 50 MB total and 10,000 files are refused with a clear message.
- Failure path: a malformed or unreadable file becomes a warning or skipped entry while valid files stay in the preview.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|-----------|-------|-------|
| Scope | 18/25 | Pure reader, disk reader, store transaction, CLI and tests |
| Risk | 14/25 | New source value, content identity and round trip |
| Research | 8/20 | Existing Granola import, exporter and transcript form already read |
| **Total** | **40/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Open:** the Import meetings window is being built and is not joined. The joined import build is not installed because the window is missing.
- **Open:** the installed app has not been opened with this feature.
<!-- /ANCHOR:questions -->

---
