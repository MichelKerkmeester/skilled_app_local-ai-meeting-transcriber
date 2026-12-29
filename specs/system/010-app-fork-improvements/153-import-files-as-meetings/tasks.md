---
title: "Tasks: Import markdown, text, VTT and SRT files as meetings with a preview and a content identity"
description: "Ordered tasks for pure reading, disk reading, storage, command line, tests and documents."
trigger_phrases:
  - "import files as meetings tasks"
importance_tier: "normal"
contextType: "general"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Import markdown, text, VTT and SRT files as meetings with a preview and a content identity

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|--------|---------|
| `[ ]` | Pending |
| `[x]` | Completed |
| `[P]` | Parallelizable |
| `[B]` | Blocked |

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup
- [x] T001 Read the Granola import, store import transaction, exporter, transcript form, MeetingSource uses and CLI patterns (`app/native/sources/transcriber-core/granola-import.swift`). Verify: `grep -rn 'granolaImport' app/native/sources --include='*.swift' | wc -l` prints 33. [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:a8f372d3a14a]
- [x] T002 Open packet `specs/system/010-app-fork-improvements/153-import-files-as-meetings/spec.md`. Verify: `ls specs/system/010-app-fork-improvements/153-import-files-as-meetings` lists `spec.md`, `plan.md`, `tasks.md`, `acceptance-criteria.md`. [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:7356540d5197]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation
- [x] T003 Add MeetingSource.fileImport (`app/native/sources/transcriber-core/storage-models.swift`). Verify: `grep -n 'case fileImport' app/native/sources/transcriber-core/storage-models.swift` prints one line. [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:c6a22f0033a4]
- [x] T004 Add pure parsing, dates, notes, transcripts, pairing, preview value and identity (`app/native/sources/transcriber-core/file-import.swift`). Verify: `grep -n 'struct FileImportPreview' app/native/sources/transcriber-core/file-import.swift` prints one line. [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:a79018dec99c]
- [x] T005 Add disk reader with encodings, limits, folder walk, link guard and cancellation (`app/native/sources/transcriber-core/file-import-reader.swift`). Verify: `grep -n 'enum FileImportReader' app/native/sources/transcriber-core/file-import-reader.swift` prints one line. [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:c166def98fbd]
- [x] T006 Add importFiles transaction, Imported folder, meeting_imports provider and library snapshot (`app/native/sources/transcriber-core/dictation-store.swift`). Verify: `grep -n 'func importFiles' app/native/sources/transcriber-core/dictation-store.swift` prints one line. [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:f301e3a2b7f9]
- [x] T007 Add controller import with no hook or auto-export (`app/native/sources/native-app/controller.swift`). Verify: `grep -n 'func importFileMeetings' app/native/sources/native-app/controller.swift` prints one line. [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:1d2a653d3e79]
- [x] T008 Add import command and spec entry (`app/native/sources/transcriber-cli/import-command.swift`, `app/native/sources/transcriber-cli/cli.swift`). Verify: `grep -n 'struct ImportCommand' app/native/sources/transcriber-cli/import-command.swift` prints one line. [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:b19e418d18ed]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification
- [x] T009 Add reading tests (`app/native/tests/transcriber-tests/file-import-reading-tests.swift`). Verify: `test -f app/native/tests/transcriber-tests/file-import-reading-tests.swift` exits 0. [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:4e82ef17ca62]
- [x] T010 Add store tests (`app/native/tests/transcriber-tests/file-import-store-tests.swift`). Verify: `test -f app/native/tests/transcriber-tests/file-import-store-tests.swift` exits 0. [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:c1b19324003f]
- [x] T011 Add command tests (`app/native/tests/transcriber-tests/file-import-command-tests.swift`). Verify: `test -f app/native/tests/transcriber-tests/file-import-command-tests.swift` exits 0. [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:2df7fc8ee4a2]
- [x] T012 Register suites in gate and core shard (`scripts/gate-config.sh`, `app/scripts/run_ci_test_shard.sh`). Verify: `grep -c 'FileImport' scripts/gate-config.sh` prints 4. [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:ed50427af2b3]
- [x] T013 Add feature catalog and playbook entries (`app/feature-catalog/meetings-library/import-files.md`, `app/manual-testing-playbook/meetings-library/import-files.md`, `app/feature-catalog/command-line/import.md`, `app/manual-testing-playbook/command-line/import.md`). Verify: `python3 -I scripts/checks/check_catalog_anchors.py --catalog app/feature-catalog --root app --features app/maintenance/features.tsv` ends with `violations=0`. [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:cdc4f5806a68]
- [x] T014 Update CLI documents (`app/native/sources/transcriber-cli/README.md`, `sk-cli--skilled-transcriber/references/cli-capabilities.md`). Verify: `grep -n 'transcriber-cli import' app/native/sources/transcriber-cli/README.md` prints a line. [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:dd7c879ac6d4]
- [x] T015 Run the lane build `import/build-1` to its line and read the report (`<lane folder>/live/import/report.md`). Verify: the lane log prints the build line and the report names `FileImportPreview` [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:32f235e6e5d1]
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria
- [x] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining
- [ ] Manual verification passed

Joined in `606f89fb2` and pushed in public `4a0ac0984`. Test 54 passed 10,214
tests and speed 54 passed. The Import meetings window is being built and is not
joined. The joined import build is not installed because the window is missing.
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References
- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->

---

## Verification Checklist

<!-- ANCHOR:protocol -->
## Verification Protocol
| Priority | Handling | Completion Impact |
|----------|----------|-------------------|
| **[P0]** | HARD BLOCKER | Cannot claim done until complete |
| **[P1]** | Required | Must complete OR get user approval |
| **[P2]** | Optional | Can defer with documented reason |
<!-- /ANCHOR:protocol -->

---

<!-- ANCHOR:pre-impl -->
## Pre-Implementation
- [x] CHK-001 [P0] Requirements documented in spec.md [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:6b81ec863404]
- [x] CHK-002 [P0] Technical approach defined in plan.md [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:d316328cc723]
- [x] CHK-003 [P1] Dependencies identified and available [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:2001165e038e]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality
- [x] CHK-010 [P0] Convention checker passes on new Swift files [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:5263bb3b60e7]
- [x] CHK-011 [P0] No console errors or warnings in the build log [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:e4454de8e9b0]
- [x] CHK-012 [P1] Error handling implemented [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:dd934bfa2f7e]
- [x] CHK-013 [P1] Code follows project patterns [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:ba2fe092bf9b]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist
- [ ] CHK-020 [P0] All acceptance criteria met
- [ ] CHK-021 [P0] Manual testing complete
- [ ] CHK-022 [P1] Edge cases tested
- [ ] CHK-023 [P1] Error scenarios validated
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security
- [x] CHK-030 [P0] No hardcoded secrets [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:d6fd03a3e829]
- [x] CHK-031 [P0] Input validation implemented [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:69d89683e0db]
- [x] CHK-032 [P1] No HTML or address loading [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:248ab03bc766]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation
- [x] CHK-040 [P1] Spec/plan/tasks synchronized [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:5012391780ba]
- [x] CHK-041 [P1] Code comments adequate [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:2fbaf5b1f0a3]
- [x] CHK-042 [P2] README updated [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:1970bc8177f6]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization
- [x] CHK-050 [P1] Temp files in scratch/ only [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:b276aec41b70]
- [x] CHK-051 [P1] scratch/ cleaned before completion [VERIFIED_AT:07319a871592807311a6170a44813184a37abee7:75917800bdaf]
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|----------|-------|----------|
| P0 Items | 8 | 5/8 |
| P1 Items | 6 | 4/6 |
| P2 Items | 1 | 1/1 |

**Verification Date**: 2026-12-28
<!-- /ANCHOR:summary -->

---
