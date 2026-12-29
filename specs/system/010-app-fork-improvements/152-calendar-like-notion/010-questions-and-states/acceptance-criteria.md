---
title: "Acceptance Criteria: Questions, limits and failures"
description: "Evidence for questions, limits and failures."
trigger_phrases:
  - "calendar questions and states acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Questions, limits and failures

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/152-calendar-like-notion/010-questions-and-states`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarCommit.mail — No proposal for an event with guests reaches a client before the person answers. There is no remembered answer. | `CalendarCommit` suite with a fake client counting writes per answer, and hosted pictures of each card. | Pending | - | - |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: CalendarCommit.cancel — Cancel and Escape write nothing and put the block back. | `CalendarCommit` suite with a fake client counting writes per answer, and hosted pictures of each card. | Pending | - | - |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: CalendarCommit.limits — Each row the facts table marks Not possible or Open shows its sentence and never offers the control. | `CalendarCommit` suite with a fake client counting writes per answer, and hosted pictures of each card. | Pending | - | - |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: Return takes the named default and never a choice that is off. | `CalendarCommit` suite with a fake client counting writes per answer, and hosted pictures of each card. | Pending | - | - |
| AC-005 | REQ-005 | Given invented data, when the phase is checked, then REQ-005 holds: Undo of a mailed change asks again before it sends. | `CalendarCommit` suite with a fake client counting writes per answer, and hosted pictures of each card. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
