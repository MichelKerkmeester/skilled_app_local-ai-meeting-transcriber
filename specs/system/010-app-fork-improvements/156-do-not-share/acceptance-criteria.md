---
title: "Acceptance Criteria: Do not share: a meeting mark that every way out and every AI reads"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "do not share acceptance criteria"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/156-do-not-share"
    last_updated_at: "2026-12-30T12:00:00Z"
    last_updated_by: "layout-nosh"
    recent_action: "Passed the suites and committed the lane"
    next_safe_action: "Join the lane, then run the manual scenario MUE-278"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-nosh-156"
      parent_session_id: null
    completion_pct: 85
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Do not share: a meeting mark that every way out and every AI reads

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** system/010-app-fork-improvements/156-do-not-share
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given an old or half upgraded library, When opened twice, Then every meeting is not marked | app/native/tests/transcriber-tests/meeting-sharing-tests.swift:101. Run `joined-nosh-2` passed 3,564 tests | Met | - | 5646bee69 |
| AC-002 | REQ-002 | Given each way out and state, When decided, Then marked and unknown ask or refuse | app/native/tests/transcriber-tests/meeting-sharing-tests.swift:61. Run `joined-nosh-2` passed 3,564 tests | Met | - | 5646bee69 |
| AC-003 | REQ-003 | Given a marked meeting, When exported, handed off or copied, Then it is refused or asked about | app/native/tests/transcriber-tests/meeting-sharing-tests.swift:252. Run `joined-nosh-2` passed 3,564 tests | Met | - | 5646bee69 |
| AC-004 | REQ-004 | Given a marked meeting, When read through the CLI, Then the rule stands before the text | app/native/tests/transcriber-tests/meeting-sharing-tests.swift:174. Run `joined-nosh-2` passed 3,564 tests | Met | - | 5646bee69 |
| AC-005 | REQ-005 | Given the command line, When listed, Then it can set the mark and has no removal | app/native/tests/transcriber-tests/meeting-sharing-tests.swift:200. Run `joined-nosh-2` passed 3,564 tests | Met | - | 5646bee69 |
| AC-006 | REQ-006 | Given sync or a split, When the meeting is copied, Then the mark stays | app/native/tests/transcriber-tests/meeting-sharing-tests.swift:121. Run `joined-nosh-2` passed 3,564 tests | Met | - | 5646bee69 |
| AC-007 | REQ-007 | Given a marked source, When chat or the terminal gets it, Then the rule goes with it | app/native/tests/transcriber-tests/meeting-sharing-tests.swift:209. Run `joined-nosh-2` passed 3,564 tests | Met | - | 5646bee69 |
| AC-008 | REQ-008 | Given a marked meeting, When drawn, Then the page, list and menus show it with design-system parts | app/native/tests/transcriber-tests/meeting-sharing-tests.swift:316. Run `joined-nosh-2` passed 3,564 tests | Met | - | 5646bee69 |
| AC-009 | REQ-009 | Given a new way out, When the guard runs, Then it fails | app/native/tests/transcriber-tests/meeting-sharing-ways-out-tests.swift:59. Run `joined-nosh-2` passed 3,564 tests | Met | - | 5646bee69 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No. The nine criteria are met by their suites. The lane is not joined or installed and the manual scenario has not run.
<!-- /ANCHOR:closure -->
