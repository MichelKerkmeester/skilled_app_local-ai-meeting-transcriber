---
title: "Acceptance Criteria: Sweep the whole app area by area until one round is clean"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "sweep acceptance criteria"
  - "sweep closure gate"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/007-sweep"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the acceptance criteria for the child packet"
    next_safe_action: "Meet each criterion during the order"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-007"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Sweep the whole app area by area until one round is clean

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/149-ui-quality-loop/007-sweep`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given the child loop files, When `loop.cjs check` runs, Then it prints `ok: true` with rotation shape, cap at most 4 rotations, a no-progress exit and the repeat line over nine areas | `node .skilled/skills/system-deep-loop/deep-loop/scripts/loop.cjs check --packet specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep` prints `ok: true` | Unmet | - | - |
| AC-002 | REQ-002 | Given an area and a step, Then `sweep-proof.py` passes only when find output, refuted list, repair commits with tests and receipts, and clean refind stand | `python3 .../007-sweep/scripts/sweep-proof.py <step>` passes per area | Unmet | - | - |
| AC-003 | REQ-003 | Given a repair, Then it is in the shared part behind a failing-first test, the builder does not judge it, and shared repairs are joined one at a time | repair receipts and main session join records | Unmet | - | - |
| AC-004 | REQ-004 | Given one full rotation with no P0 or P1, Then the loop stops done and the finder stays in the full test; a rotation without repairs stops for the owner | `loop.cjs status` prints done and the full test includes the finder | Unmet | - | - |
| AC-005 | REQ-005 | Given a page state trial, Then Chat is tried first and kept only at 15 percent gain or more | the trial record names the measured gain | Unmet | - | - |
| AC-006 | REQ-006 | Given the present Calendar, Then only P0 repairs land and other findings stay as follow-ups | evidence and report list the P0 only rule | Unmet | - | - |
| AC-007 | REQ-007 | Given each check, Then this area and its neighbours pass and speed stays inside limits | check receipts pass | Unmet | - | - |
| AC-008 | REQ-008 | Given the protected line, Then it lists the proof script, receipt helper and held-out list, and no builder edits them | `loop.cjs check` lists protected files and changed protected files are refused | Unmet | - | - |
| AC-009 | REQ-009 | Given a cap or a no-progress stop, Then the status shows what is left | `loop.cjs status` open items list | Unmet | - | - |
| AC-010 | REQ-010 | Given every area, Then find and refute cover rule 7 gray inks with the inks per kind, each repair moves the line to the token its kind names with a failing-first test, and stored Markdown marks are found too | per-area evidence, repair commits and finder checks pass | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 to AC-010 are unmet until the order lands and its proofs stand.
<!-- /ANCHOR:closure -->
