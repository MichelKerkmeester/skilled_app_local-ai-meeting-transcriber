---
title: "Acceptance Criteria: Import markdown, text, VTT and SRT files as meetings with a preview and a content identity"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "import files as meetings acceptance criteria"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/153-import-files-as-meetings"
    last_updated_at: "2026-12-29T06:00:00Z"
    last_updated_by: "layout-paper"
    recent_action: "Recorded the joined test run at 606f89fb2 and the open window"
    next_safe_action: "Join the Import meetings window and install after it"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-import-153"
      parent_session_id: null
    completion_pct: 80
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Import markdown, text, VTT and SRT files as meetings with a preview and a content identity

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** system/010-app-fork-improvements/153-import-files-as-meetings
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given an md or transcript file, When read, Then one record carries title, date and confidence, notes, transcript, people, tags, identity and warnings, and preview fields can change before writing | app/native/tests/transcriber-tests/file-import-reading-tests.swift:126. Full test 54 passed on `606f89fb2` | Met | - | 606f89fb2 |
| AC-002 | REQ-002 | Given dates in frontmatter, a Date line, a file name or slash ambiguity, When parsed, Then order, formats, noon local time, no time warning, check mark, suggestion-only change date and not-ready missing date hold | app/native/tests/transcriber-tests/file-import-reading-tests.swift:37. Full test 54 passed on `606f89fb2` | Met | - | 606f89fb2 |
| AC-003 | REQ-003 | Given frontmatter title, a first heading or neither, When title is chosen, Then the order holds and the used heading leaves the notes | app/native/tests/transcriber-tests/file-import-reading-tests.swift:110. Full test 54 passed on `606f89fb2` | Met | - | 606f89fb2 |
| AC-004 | REQ-004 | Given unknown frontmatter, a link, a picture tag or broken frontmatter, When notes are built, Then values stay under File details, links and picture text remain with a warning, and no loader exists | app/native/tests/transcriber-tests/file-import-reading-tests.swift:157. Full test 54 passed on `606f89fb2` | Met | - | 606f89fb2 |
| AC-005 | REQ-005 | Given a Transcript heading, VTT or SRT cues or a beside file, When read, Then transcript lines, joined same-speaker cues, removed metadata, duration and default pairing hold | app/native/tests/transcriber-tests/file-import-reading-tests.swift:192. Full test 54 passed on `606f89fb2` | Met | - | 606f89fb2 |
| AC-006 | REQ-006 | Given an invented meeting exported by `MeetingExporter`, When read back, Then title, date, notes and transcript equal, and the exporter is unchanged | app/native/tests/transcriber-tests/file-import-reading-tests.swift:386. Full test 54 passed on `606f89fb2` | Met | - | 606f89fb2 |
| AC-007 | REQ-007 | Given preview items, When imported twice or with same name and other text, Then one transaction stores new meetings in Imported with source file_import and provider file, repeats skip, other text is new and deleted imports stay deleted | app/native/tests/transcriber-tests/file-import-store-tests.swift:52. Full test 54 passed on `606f89fb2` | Met | - | 606f89fb2 |
| AC-008 | REQ-008 | Given a stored file import, When stored, Then no model summary, title, tag, hook or auto-export runs and a transcript enables a manual summary | app/native/tests/transcriber-tests/file-import-store-tests.swift:201. Full test 54 passed on `606f89fb2` | Met | - | 606f89fb2 |
| AC-009 | REQ-009 | Given encodings, limits, broken files, links and cancellation, When read, Then clear limits, decoded text, skipped counts, unfollowed outside links, other files still returned and cancellation throws | app/native/tests/transcriber-tests/file-import-reading-tests.swift:312. Full test 54 passed on `606f89fb2` | Met | - | 606f89fb2 |
| AC-010 | REQ-010 | Given paths to `transcriber-cli import`, When run without and with `--yes`, Then preview writes nothing and `--yes` writes and reads back | app/native/tests/transcriber-tests/file-import-command-tests.swift:41. Full test 54 passed on `606f89fb2` | Met | - | 606f89fb2 |
| AC-011 | REQ-011 | Given the 33 granolaImport places, When reviewed, Then each has a recorded decision and the Granola suite source is unchanged | app/native/sources/transcriber-core/storage-models.swift:44. The report records all 33 places. Full test 54 passed on `606f89fb2` | Met | - | 606f89fb2 |
| AC-012 | REQ-012 | Given the finished change, When checkers run, Then catalog, playbook and convention checkers pass, the new suites are registered and the report names the preview type and Changelog lines | app/feature-catalog/meetings-library/import-files.md:1. The report records checkers with violations 0 and names `FileImportPreview`. Full test 54 passed on `606f89fb2` | Met | - | 606f89fb2 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** Yes for reading, storing and the command line. The window stays
open in its own lane.

AC-001 to AC-012 are Met at `606f89fb2`. Test 54 passed 10,214 tests and speed
54 passed. The Import meetings window is being built and is not joined. The
joined import build is not installed because the window is missing.
<!-- /ANCHOR:closure -->
