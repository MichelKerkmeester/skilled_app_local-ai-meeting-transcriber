---
title: "Acceptance Criteria: Phase 3: person-input"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "person input acceptance criteria"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/158-cli-app-usage/003-person-input"
    last_updated_at: "2026-12-30T10:31:16Z"
    last_updated_by: "scaffold"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-003-person-input"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Person input
<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/158-cli-app-usage/003-person-input`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: bot hover moves the in-process pointer over the element; the reply names the hover state and the pointer fact. | hovering an invented row shows its hover state and the reply says hand or arrow from the pointer facts. | Pending | - | - |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: bot click --double and --right behave as a person's double and right click. | double click opens the invented title field; right click opens the row's context menu. | Pending | - | - |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: bot drag presses, moves in steps and releases, with a drop verdict in the reply. | dragging an invented meeting onto an invented folder files it with a drop verdict; a refused drop says why. | Pending | - | - |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: bot scroll, bot type, bot key and bot press act as a person's. | scroll moves the list; typing enters text; return, esc and cmd+k act as for a person; press runs the element's action. | Pending | - | - |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: bot wait waits for idle or a text condition; exit 14 on timeout with a fix. | a condition that comes true exits 0; one that does not exits 14 naming bot tree. | Pending | - | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: hiddenness is re-proved after every input batch. | no own window on screen, pointer unmoved, frontmost unchanged after each command; the transparent order-in never leaves alpha above 0. | Pending | - | - |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: the three research UNKNOWNs are rehearsed on the scratch build before any claim. | hover state, drag sequence and focus-ring reading each have a rehearsal test whose result is recorded. | Pending | - | - |
| AC-008 | REQ-008 | Given the phase entry condition, when the named check runs, then REQ-008 holds: focus is readable: responder, field editor, view-layer ring from the Debug facts. | the focus reply names what holds focus; the AppKit-ring difference is recorded. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
