---
title: "Acceptance Criteria: Let every panel be dragged to another width"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "resizable panels acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/144-resizable-panels"
    last_updated_at: "2026-12-25T22:00:00Z"
    last_updated_by: "scaffold"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-144-resizable-panels"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Let every panel be dragged to another width

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/144-resizable-panels`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-25
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a panel in scope, When its divider is dragged, Then the panel follows the pointer and stops at its limits | `PanelWidthTests` prints `issues 0` | Unmet | - | - |
| AC-002 | REQ-002 | Given a chosen width that no longer fits, When the window gets narrower, Then the panel gives way and the chosen width returns when there is room | `PanelWidthTests` sweeps every window width at 100 and 150 percent | Unmet | - | - |
| AC-003 | REQ-003 | Given the measured cost of a resize step before the change, When a window or a divider is dragged after it, Then a step costs no more | `PerformanceBudgetTests` and each `WindowResize` suite print `issues 0`, with the numbers before and after | Unmet | - | - |
| AC-004 | REQ-004 | Given a dragged panel, When the app opens again or the zoom changes, Then the panel has the same share of the content | `PanelWidthStorageTests` with a store of their own print `issues 0` | Unmet | - | - |
| AC-005 | REQ-005 | Given a dragged panel, When its divider is double clicked, Then it follows the window again as before | `PanelWidthTests` prints `issues 0` | Unmet | - | - |
| AC-006 | REQ-006 | Given a divider beside a row with a drag handle, When the pointer crosses both, Then each shows its own cursor | `PanelDividerCursorTests` prints `issues 0`, tried by the operator | Unmet | - | - |
| AC-007 | REQ-007 | Given a focused divider, When an arrow key is pressed, Then the width changes by a step and VoiceOver says the new value | `PanelDividerAccessibilityTests` prints `issues 0` | Unmet | - | - |
| AC-008 | REQ-008 | Given the documents, When the checkers run, Then they print zero violations | All checkers print `violations=0` | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Built and compiled beside the page builds, with pictures at least and most widths. No criterion
rests on a test run yet, so all stay Unmet. The full test run and the performance budget run
once on the joined version, and the operator drags panels in the installed app after that.
<!-- /ANCHOR:closure -->
