---
title: "Implementation Plan: Import markdown, text, VTT and SRT files as meetings with a preview and a content identity"
description: "Pure TranscriberCore parsing and preview types, a disk reader with limits and cancellation, one store transaction with content hash identities, and a preview-first CLI command."
trigger_phrases:
  - "import files as meetings plan"
importance_tier: "normal"
contextType: "general"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Import markdown, text, VTT and SRT files as meetings with a preview and a content identity

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|--------|-------|
| **Language/Stack** | Swift 6, SwiftPM, SQLite |
| **Framework** | TranscriberCore, TranscriptionApp, ArgumentParser |
| **Storage** | meetings, meeting_folders, meeting_imports, meeting_participants |
| **Testing** | Swift Testing suites in the gate |

### Overview
TranscriberCore gains a pure parser and `FileImportPreview` value, plus a disk reader that decodes supported files and enforces limits off the main thread. `DictationStore.importFiles` stores accepted items in one transaction under a content hash identity in the Imported folder. `transcriber-cli import` reuses the reader and writes only with `--yes`.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [x] Problem statement clear and scope documented
- [x] Success criteria measurable
- [x] Dependencies identified

### Definition of Done
- [ ] All acceptance criteria met
- [x] Lane build compiles the new suites and the app
- [x] Docs updated (spec/plan/tasks)

Reading, storing and the command line are joined in `606f89fb2` and pushed in
public `f4f7b20dd`. The window is open and is being built.
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Pure core with an adapter for disk and store boundaries.

### Key Components
- **FileImport in `file-import.swift`**: pure parsing, date rules, notes, transcript parsing, VTT/SRT, pairing and identity.
- **FileImportReader in `file-import-reader.swift`**: folder walking, encodings, size and file limits, symlink guard and cancellation.
- **FileImportPreview and FileImportPreviewItem**: the one type the page and CLI read and change before writing.
- **DictationStore.importFiles**: one transaction for Imported folder, meetings, provenance and participants.
- **ImportCommand in `import-command.swift`**: preview payload and `--yes` write with read-back.

### Data Flow
Paths go to `FileImportReader.read`, which decodes and parses each file into records, pairs md with beside vtt or srt, applies the library snapshot and returns `FileImportPreview`. The page or CLI changes title, date, included state or pairing on preview items. Confirmed items go to `DictationStore.importFiles`, which skips duplicates and writes new meetings and provenance in one transaction.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---------|--------------|--------|--------------|
| `MeetingSource` | Granola source enum | Add fileImport raw value and leave Granola branches untouched | File import source tests and grep for 33 granolaImport decisions |
| `MeetingExporter` | Markdown export of meetings | Unchanged, read back in import tests | Export round trip test |
| `meeting_imports` | Granola import provenance | Reuse with provider file and content hash | Store tests on provider and skip |
| `transcriber-cli` | Command dispatch and spec | Register import command and spec entry | CLI tests and spec check |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup reads Granola import, the store import transaction, exporter header and footer, transcript storage form and CLI command patterns. Implementation adds the pure parser and preview types, the disk reader, store import, source value, controller method and CLI command. Verification writes suites per requirement, builds through the lane and checks documents and checkers.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|-----------|-------|-------|
| Unit | Pure parsing, dates, notes, transcripts, pairing, encodings, limits | Swift Testing |
| Integration | Store transaction, identity, folder, sync, export round trip | Swift Testing with temporary library |
| CLI | Preview payload, no-write default, write with yes, read-back | Swift Testing |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|------------|------|--------|-------------------|
| CryptoKit | Internal | Green | Content identity cannot be hashed |
| SQLite3 | Internal | Green | Store transaction blocked |
| ArgumentParser | Internal | Green | CLI command blocked |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: File import writes wrong notes, dates or duplicates into the library.
- **Procedure**: Revert the lane commits; no meeting or recording is deleted by the code.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|-------|------------|--------|
| Setup | None | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
