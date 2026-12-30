---
title: "Acceptance Criteria: Phase 7: safety-stand-ins"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "safety stand ins acceptance criteria"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/158-cli-app-usage/007-safety-stand-ins"
    last_updated_at: "2026-12-30T10:31:20Z"
    last_updated_by: "scaffold"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-007-safety-stand-ins"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Safety and stand-ins
<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/158-cli-app-usage/007-safety-stand-ins`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: every row of the safety design has a test proving the refusal or the stand-in, each with a mutant that fails. | BotSafetyTests names one test per safety.md row and each passes; each fails when its guard is removed. | Pending | - | - |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: the real library is unreachable without the explicit word on the same call. | real home, support folder, database and a com.skilled.transcriber.* copy all exit 13 before any read. | Pending | - | - |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: Do not share holds in bot mode: a marked meeting refuses tree, snapshot and input with exit 12. | a planted marked meeting refuses tree, snapshot and input with exit 12; no command removes the mark. | Pending | - | - |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: no foreign program can drive the session or the running app. | a tokenless request gets no reply; the session cannot be aimed at the running app; the ui server is untouched. | Pending | - | - |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: nothing ships switched on: the Release build contains no bot code and the CLI refuses with exit 9 when no session exists. | the Release build check finds no bot symbols; the CLI refuses with exit 9 when no session exists. | Pending | - | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: no recording, microphone, calendar write, mail, ClickUp/Notion, network or keys in bot mode; each has a stand-in. | each capture, calendar-write, network, Keychain, hook, export and sync attempt exits 13 with its stand-in named; no capture session, network request or Keychain call occurs. | Pending | - | - |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: hiddenness holds while the owner works: pointer unmoved, frontmost unchanged across a batch. | with another app frontmost, pointer unmoved and frontmost unchanged across a batch. | Pending | - | - |
| AC-008 | REQ-008 | Given the phase entry condition, when the named check runs, then REQ-008 holds: every stand-in names itself in the refusal fix. | each exit-13 fix names the stand-in that answered instead. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
