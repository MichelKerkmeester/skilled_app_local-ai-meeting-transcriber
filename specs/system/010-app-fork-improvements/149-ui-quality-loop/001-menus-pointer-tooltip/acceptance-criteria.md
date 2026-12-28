---
title: "Acceptance Criteria: Menus as wide as their content, the pointer everywhere, and full text on hover"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "menus-pointer-tooltip acceptance criteria"
  - "menus-pointer-tooltip closure gate"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/001-menus-pointer-tooltip"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the acceptance criteria for the child packet"
    next_safe_action: "Meet each criterion during the order"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-001"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Menus as wide as their content, the pointer everywhere, and full text on hover

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/149-ui-quality-loop/001-menus-pointer-tooltip`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given every dropdown, When rows are laid out, Then one 16 point side padding is used and section titles and the More below foot share the left edge | menu width test and pictures pass | Unmet | - | - |
| AC-002 | REQ-002 | Given any menu page, When text and zoom change, Then width is the measured widest row, the Return key cap room counts for every row and no letter count remains | menu width tests pass and `git grep` shows no 7.2 letter factor in menu layout | Unmet | - | - |
| AC-003 | REQ-003 | Given a submenu, a pop-up over its field, a filter field or a long name, Then the width rules hold, the submenu takes its own width and clamps inside its window | submenu and width tests pass | Unmet | - | - |
| AC-004 | REQ-004 | Given every fixed-width caller, When the audit is read, Then each is named, removed or has a reason; Command-K and calendar panels keep their width | the lane report lists every caller with verdict | Unmet | - | - |
| AC-005 | REQ-005 | Given every clickable shared control, When hovered enabled and disabled, Then the pointer is the hand, the text cursor over the whole field and the arrow elsewhere, and drag grips keep their owner | pointer kind tests pass and `verify_item.py menus` prints PASS | Unmet | - | - |
| AC-006 | REQ-006 | Given the pointer moves, When a page is open, Then no page body runs again and the pointer returns to the arrow on disappear, close or focus loss; the convention check passes with reasoned exceptions | row and scroll speed tests pass and the pointer convention check passes | Unmet | - | - |
| AC-007 | REQ-007 | Given cut and uncut text, Then only really cut text shows the full text on hover over the whole element, existing explanations stay after it, calendar blocks show title and time, Private mode hides names and VoiceOver reads full text once | cut-text and calendar block tests pass and the convention check passes | Unmet | - | - |
| AC-008 | REQ-008 | Given the search window before typing, with no results, loading or an error, Then the content stands at the top on the search icon edge and grows without a jump under the pointer | search tests pass and pictures show the top edge | Unmet | - | - |
| AC-009 | REQ-009 | Given the present code, When the new tests run, Then they fail on the named faults and pass after the repair | the recorded run log shows the failed-first step and the pass | Unmet | - | - |
| AC-010 | REQ-010 | Given every dropdown kind, When pictures at 100 and 150 percent are opened, Then before beside after is filed and read and the report names five places to try | pictures in `live/menu/round-1` and the report section | Unmet | - | - |
| AC-011 | REQ-011 | Given the convention checks, When they run, Then no unexpected failure stands and each exception has a reason | convention check output | Unmet | - | - |
| AC-012 | REQ-012 | Given the documents, When checkers run, Then component pages, pictures, DESIGN.md, catalog, skill and changelog name the change | convention and catalog checkers print `violations=0` | Unmet | - | - |
| AC-013 | REQ-013 | Given the order suite filter, When it runs, Then it prints `issues 0` and speed stays inside its limits | the recorded receipt run | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 to AC-013 are unmet until the order lands and its proofs stand.
<!-- /ANCHOR:closure -->
