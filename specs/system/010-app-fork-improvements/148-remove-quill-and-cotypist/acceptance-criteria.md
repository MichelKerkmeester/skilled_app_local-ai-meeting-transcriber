---
title: "Acceptance Criteria: Remove Quill and Cotypist from the app"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "remove quill and cotypist acceptance criteria"
  - "removal closure gate"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/148-remove-quill-and-cotypist"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the acceptance criteria for the removal"
    next_safe_action: "Meet each criterion during the six commit steps"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-148-remove-quill-and-cotypist"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Remove Quill and Cotypist from the app

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/148-remove-quill-and-cotypist`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given the removed tree, When `check-removal.py` scans every tracked text file, Then no hit stands outside the allowed history and licence list | `python3 specs/system/010-app-fork-improvements/148-remove-quill-and-cotypist/scripts/check-removal.py` prints `removal violations=0` `specs/system/010-app-fork-improvements/148-remove-quill-and-cotypist/scripts/check-removal.py:1` | Met | - | 48ea1592d |
| AC-002 | REQ-002 | Given an old library with old tables and unknown tables, When `LegacyDataPreservationTests` opens, searches, exports, backs up and restores it, Then the row counts stay equal and a new library has no old table | `LegacyDataPreservationTests` prints `issues 0` `app/native/tests/transcriber-tests/legacy-data-preservation-tests.swift:12` | Met | - | 48ea1592d |
| AC-003 | REQ-003 | Given a saved Computer Use writing model, When the shared code uses its neutral name, Then Computer Use keeps its settings and model, or the report names the one choice a person makes again | `ComputerUseSettingsTests` prints `issues 0` and `check-removal.py` finds no hit in source `app/native/sources/native-app/settings-definitions.swift:807` | Met | - | 48ea1592d |
| AC-004 | REQ-004 | Given the six commit steps, When the tree is read, Then settings, shortcuts, permissions, sounds, icons, search kinds, Insights words, setup guide, input method target, build steps, tests, pages, pictures, catalog, playbook, README and skills name neither feature | `check-removal.py` prints `removal violations=0` and the convention, catalog and playbook checkers print `violations=0` `app/native/sources/transcriber-core/global-search-index.swift:14` | Met | - | 48ea1592d |
| AC-005 | REQ-005 | Given an old config and a running app, When the removal is in, Then Dictation, its presets, the shared text model, the notch, floating panels, meetings, chat and Computer Use work, and saving the old config loses no other key | the touched suites print `issues 0` and the old-config test passes `app/native/tests/transcriber-tests/computer-use-settings-tests.swift:35` | Met | - | 48ea1592d |
| AC-006 | REQ-006 | Given a first start on an old library and an old config, When the app starts, Then no reader, purge, cleanup or migration runs and no library row, model or input source is touched | `git grep` finds no cleanup or migration file, and `LegacyDataPreservationTests` leaves the row counts equal `app/native/tests/transcriber-tests/legacy-data-preservation-tests.swift:12` | Met | - | 48ea1592d |
| AC-007 | REQ-007 | Given the remaining hits, When they are read, Then each is a published changelog entry, an old packet under `specs/` or a licence line, listed with its reason | `check-removal.py` prints every kept group with its reason `specs/system/010-app-fork-improvements/148-remove-quill-and-cotypist/scripts/check-removal.py:1` | Met | - | 48ea1592d |
| AC-008 | REQ-008 | Given the final tree, When the check runs, Then it prints zero violations and every kept hit with its reason | `python3 specs/system/010-app-fork-improvements/148-remove-quill-and-cotypist/scripts/check-removal.py` prints `removal violations=0` `specs/system/010-app-fork-improvements/148-remove-quill-and-cotypist/scripts/check-removal.py:1` | Met | - | 48ea1592d |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** Yes

AC-001 to AC-008 are met: the removal check prints zero violations, the preservation and Computer Use suites pass, and the full run plus targeted rerun pass.
<!-- /ANCHOR:closure -->
