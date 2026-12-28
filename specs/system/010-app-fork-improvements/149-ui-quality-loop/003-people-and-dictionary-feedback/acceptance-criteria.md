---
title: "Acceptance Criteria: One click on Add and you type, the ring only on the input, and the search row uses the whole width"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "people-and-dictionary-feedback acceptance criteria"
  - "people-and-dictionary-feedback closure gate"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/003-people-and-dictionary-feedback"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the acceptance criteria for the child packet"
    next_safe_action: "Meet each criterion during the order"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-003"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: One click on Add and you type, the ring only on the input, and the search row uses the whole width

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/149-ui-quality-loop/003-people-and-dictionary-feedback`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given a hosted key window and a click anywhere in an Add row, Then the field is open active with cursor, ring and field drawn at once and typing works in the same click | hosted tests pass for every kind and `verify_item.py people` prints PASS | Unmet | - | - |
| AC-002 | REQ-002 | Given an open empty field and a filled value, Then Add goes and a hint stands; a filled value opens with cursor at its end; every kind and Add field work | kind tests pass | Unmet | - | - |
| AC-003 | REQ-003 | Given another row clicked, changed text and keyboard keys, Then the switch is one click, changed text is never lost, Return and Space work, Escape returns focus and Tab saves nothing silently | switch and keyboard tests pass | Unmet | - | - |
| AC-004 | REQ-004 | Given the same class elsewhere, Then each named place is tested and the report lists those outside People and Dictionary with file and line | tests and the report section | Unmet | - | - |
| AC-005 | REQ-005 | Given an inline field in the form or editor, Then the ring and fill wrap only the input, the label stays quiet on the same line, each own field has its own ring, a refused field has its red edge and reason, and a Tab-reached closed row keeps its ring | ring tests pass and no label carries a ring | Unmet | - | - |
| AC-006 | REQ-006 | Given People and Dictionary at 1024, 1440, 1920 and 2560 with panel open and closed, Then search row, filter, table and page bar share edges and no column has a senseless hole | edge tests pass and pictures show the widths | Unmet | - | - |
| AC-007 | REQ-007 | Given the other seven pages, Then each row is checked at four widths with the panel open and closed and every missed edge is listed with file and line | the report section lists each place | Unmet | - | - |
| AC-008 | REQ-008 | Given the present code, When the hosted tests run, Then they fail and pass after the repair | the recorded run and tests | Unmet | - | - |
| AC-009 | REQ-009 | Given the shared edge test, Then it holds for People and Dictionary at the four widths and both panel states | the test passes | Unmet | - | - |
| AC-010 | REQ-010 | Given the pictures, Then the open empty field at 100 and 150 percent and People at 1440, 1920 and 2560 are drawn and looked at | pictures in the lane folder and the report | Unmet | - | - |
| AC-011 | REQ-011 | Given component page, catalog and changelog, Then they name the change and checkers print `violations=0` | convention and catalog checkers pass | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 to AC-011 are unmet until the order lands and its proofs stand.
<!-- /ANCHOR:closure -->
