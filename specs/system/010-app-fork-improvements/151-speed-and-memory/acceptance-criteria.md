---
title: "Acceptance Criteria: Measure and repair the speed and memory of the app"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "speed and memory acceptance criteria"
  - "speed memory closure gate"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/151-speed-and-memory"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the acceptance criteria for speed and memory"
    next_safe_action: "Run the marks order and the memory repairs in their order"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-151-speed-and-memory"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Measure and repair the speed and memory of the app

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/151-speed-and-memory`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given the release build and the small signpost file, When the ten actions run, Then each mark prints input-to-first-frame and input-to-ready intervals and holds no title, name or text; when nobody records, the mark has no measurable cost | `SpeedSignpostTests` prints `issues 0` and `git grep -n "OSSignposter" app/native/sources` names the file | Unmet | - | - |
| AC-002 | REQ-002 | Given `app/scripts/speed/run.sh`, When it runs on the invented library, Then it walks the ten actions 30 times on a hidden release build with its own bundle id and home, writes median, p95 and worst milliseconds and frames to a table and JSON, and compares two runs | `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py speed-marks` prints PASS | Unmet | - | - |
| AC-003 | REQ-003 | Given the release script, When it runs, Then it never touches the installed app, the real library, its settings, the front window, the pointer or the active Space, and no window appears on a visible screen; an action that cannot be driven hidden is named | the script README and the lane report name the process and the actions not driven | Unmet | - | - |
| AC-004 | REQ-004 | Given the release script, When it runs, Then `footprint` and `leaks` are read at start, after the walk, after 50 open/close meetings and after ten idle minutes when asked, and the load, power and builds of the Mac stand in the result; a load above 8 is marked `busy` | `reports/speed.json` holds `mac` and `memory`, and `verify_item.py speed-marks` prints PASS | Unmet | - | - |
| AC-005 | REQ-005 | Given the ten memory findings in the order M5, M6, M1, M2, M9, M3, M4, M7, M8, M10, When each is checked in the code, Then a real one has a failing test first and a repair that passes, and a wrong one stays unchanged with its reason | `reports/memory-findings.md` names M1 to M10 with their evidence and `verify_item.py memory` prints PASS | Unmet | - | - |
| AC-006 | REQ-006 | Given 1,000 separate edits on 100 KB notes, When undo history is kept, Then recent steps still undo, at least 100 groups stand, a byte limit bounds the rest, and the report says what a person can no longer undo | the undo bound test in `MemoryRegressionTests` prints `issues 0` and the report names the limit | Unmet | - | - |
| AC-007 | REQ-007 | Given a dictation, meeting, summary or chat that runs, When it is cancelled or errors, Then its model is never lost; the ready-dictation exception stands; the fallback keeps the words and times of an invented recording whole and in windows | the model and fallback tests print `issues 0` | Unmet | - | - |
| AC-008 | REQ-008 | Given recordings, clips, logs and the diagnostic log, When clean-up and rotation run, Then no recording, clip or log is deleted earlier than today, the diagnostic log stops at 1 MB with one older file, and video clean-up still runs at start, after a recording and after a deletion | the log, clean-up and fake-clock tests print `issues 0` | Unmet | - | - |
| AC-009 | REQ-009 | Given the whole app, When the four classes are scanned, Then every observer, timer, failed SQLite open and growing collection has a file, line and verdict, and each real one is repaired | `reports/memory-scan.md` names the four classes and `verify_item.py memory` prints PASS | Unmet | - | - |
| AC-010 | REQ-010 | Given the lasting suite, When it opens and closes a page, a meeting, a Terminal tab, a panel and a sheet many times, Then counters and weak references return to their start and the suite takes under one minute | `MemoryRegressionTests` prints `issues 0` in under one minute | Unmet | - | - |
| AC-011 | REQ-011 | Given the test app on the invented library, When memory is measured before and after the repairs, Then `leaks` and `footprint` readings stand in the report and the real library was never used | `reports/speed.json` and the report carry the before and after readings | Unmet | - | - |
| AC-012 | REQ-012 | Given the repaired app, When pictures and documents are checked, Then no look changed, changed promises stand in the feature catalog, playbook, README and architecture page, and changelog lines stand in the report under "Changelog" | convention, catalog and playbook checkers print `violations=0` and the report holds the section | Unmet | - | - |
| AC-013 | REQ-013 | Given the packet, When its reports are read, Then `reports/speed.json`, `reports/speed.md`, `reports/memory-findings.md` and `reports/memory-scan.md` all stand | `test -s` on each report path exits 0 | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 to AC-013 are unmet until the marks order and the ten memory findings are done.
<!-- /ANCHOR:closure -->
