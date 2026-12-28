---
title: "Acceptance Criteria: A row with an arrow is one button, and no text is cut without need"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "whole-rows acceptance criteria"
  - "whole-rows closure gate"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/004-whole-rows"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the acceptance criteria for the child packet"
    next_safe_action: "Meet each criterion during the order"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-004"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: A row with an arrow is one button, and no text is cut without need

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/149-ui-quality-loop/004-whole-rows`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given the meeting side panel, Then In <folder> is one whole-row button at least 28 points high with hover plate, ring, hand, turning arrow, Return and Space and one VoiceOver button with state | rail tests pass and `verify_item.py rows` prints PASS | Unmet | - | - |
| AC-002 | REQ-002 | Given every arrow row of the class, Then each uses the extended shared disclosure part and no second style exists | class tests pass and the report lists each place | Unmet | - | - |
| AC-003 | REQ-003 | Given a folder row, split button or previous/next arrow, Then the exception arrow is at least 24 by 24 with hover plate and tooltip, listed with its reason | exception tests pass and the report lists reasons | Unmet | - | - |
| AC-004 | REQ-004 | Given Show more in an empty row, Then its real cut cause is repaired | picture and test show the whole label | Unmet | - | - |
| AC-005 | REQ-005 | Given every button text in the drawn pages at 100, 110, 125, 150 and 200 percent, Then no label is cut while room larger than the missing width stands beside it | the label sweep test passes | Unmet | - | - |
| AC-006 | REQ-006 | Given every section head, tab and chip, Then the same no-cut-with-free-room check passes | the sweep test passes | Unmet | - | - |
| AC-007 | REQ-007 | Given the present code, When the new tests run, Then they fail for both picture points and one more place of each class and pass after | the recorded run and tests | Unmet | - | - |
| AC-008 | REQ-008 | Given the pictures, Then before beside after at 100 and 150 percent are drawn into `live/rows/round-1` and looked at | pictures and report | Unmet | - | - |
| AC-009 | REQ-009 | Given shared faults in other lanes, Then they are named in the report and changed only after those merges | report section | Unmet | - | - |
| AC-010 | REQ-010 | Given docs, Then component pages, skill rule, catalog and changelog name the change and checkers print `violations=0` | convention and catalog checkers pass | Unmet | - | - |
| AC-011 | REQ-011 | Given the order suite filter, Then it prints `issues 0` | the recorded receipt run | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 to AC-011 are unmet until the order lands and its proofs stand.
<!-- /ANCHOR:closure -->
