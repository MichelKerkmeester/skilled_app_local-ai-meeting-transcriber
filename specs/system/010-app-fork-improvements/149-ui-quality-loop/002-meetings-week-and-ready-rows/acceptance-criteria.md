---
title: "Acceptance Criteria: Repair the Meetings findings, hide empty days and keep ready rows and week"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "meetings-week-and-ready-rows acceptance criteria"
  - "meetings-week-and-ready-rows closure gate"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/002-meetings-week-and-ready-rows"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the acceptance criteria for the child packet"
    next_safe_action: "Meet each criterion during the order"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-002"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Repair the Meetings findings, hide empty days and keep ready rows and week

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/149-ui-quality-loop/002-meetings-week-and-ready-rows`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given Meetings and folders, Then the full list is read without limited rows, the week has one entry per meeting, only the shared clock ticks small text and only the recording meeting is live | tests for findings 1 to 3 and 8 plus the week match-call test pass | Unmet | - | - |
| AC-002 | REQ-002 | Given a selection, a deleted or changed folder or meeting, Then one selection clears in one place and no stale choice, scope or panel fact stands and the cache keys stay bounded | tests for findings 4 to 7 and 9 pass | Unmet | - | - |
| AC-003 | REQ-003 | Given the menu actions and VoiceOver, Then Command-T, Date range, the fold action and an old stored sort work and VoiceOver opens the older meetings row | tests for findings 12 to 15 pass | Unmet | - | - |
| AC-004 | REQ-004 | Given the hide-empty-days button off and on, Then off looks as today, on keeps days with blocks sharing width, today without meetings goes while Today stays, an empty week shows seven days and VoiceOver says how many are hidden | empty-day tests pass and pictures show each state | Unmet | - | - |
| AC-005 | REQ-005 | Given a week block at rest and under the pointer, Then the title takes the row at rest, Join lies over the end without moving text, and the adapted tests are named | Join room tests pass and the report names adapted tests | Unmet | - | - |
| AC-006 | REQ-006 | Given the week head, Then the right group is pinned at the content edge in order, Timeline has its eye state and tooltip, the eye right edge equals New folder in four states, and hidden and narrow states follow the order | week head tests pass and pictures show 100 and 150 percent and the smallest window | Unmet | - | - |
| AC-007 | REQ-007 | Given the notice line, Then it stands as first quiet line inside the scrolling list with no keyboard stop and one VoiceOver read, and other fixed notices are moved or kept with verdicts in the report | notice tests pass and the report names each notice | Unmet | - | - |
| AC-008 | REQ-008 | Given the speaker icon, Then it leaves rows and panel, the panel row is tidy, the fact stays in player and panel line, and other bare icons are listed with meanings | rail and meeting tests pass and the report lists icons | Unmet | - | - |
| AC-009 | REQ-009 | Given twenty width steps, Then content builds stay at zero and rise by one per real change; `events()` returns the same cards with about half the match calls; freshness tests pass | content-build and match-call tests pass; `verify_item.py meetings-week` prints PASS | Unmet | - | - |
| AC-010 | REQ-010 | Given `ready-week-rows.swift`, Then `ReadyWeek` and `ReadyRow` are plain value types with no view and `ReadyWeekRowsTests` passes | `verify_item.py ready-rows` prints PASS | Unmet | - | - |
| AC-011 | REQ-011 | Given the five speed steps, Then three runs each before and after stand in the report and a step without gain is taken out; packet 133 caches stay out | the report numbers and speed runs | Unmet | - | - |
| AC-012 | REQ-012 | Given the pictures, Then every listed state at 100 and 150 percent was drawn and looked at | pictures in the lane folder and the report | Unmet | - | - |
| AC-013 | REQ-013 | Given the documents, Then catalog, playbook, changelog and event card component page name the change | convention and catalog checkers print `violations=0` | Unmet | - | - |
| AC-014 | REQ-014 | Given the report, Then it names adapted tests, notice verdicts, other bare icons with meaning and speed numbers | the report sections exist and `verify_item.py meetings-week` prints PASS | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 to AC-014 are unmet until the order lands and its proofs stand.
<!-- /ANCHOR:closure -->
