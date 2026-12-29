---
title: "Acceptance Criteria: Day and week grid"
description: "Evidence for day and week grid."
trigger_phrases:
  - "calendar day week grid acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Day and week grid

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/152-calendar-like-notion/003-day-week-grid`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarGrid.places — Overlaps, events over midnight, several days, very short events and both summer time changes draw at the places the layout gives. | `CalendarGrid` suite and hosted pictures of an empty, a full and an overlapping week at 1440 and 1024 points. | Pending | - | - |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: CalendarGrid.once — An event stored as a meeting shows one time, and past events show on past days. | `CalendarGrid` suite and hosted pictures of an empty, a full and an overlapping week at 1440 and 1024 points. | Pending | - | - |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: Coral stands only for now and live. Calendar colours map to the nearest of our hues. | `CalendarGrid` suite and hosted pictures of an empty, a full and an overlapping week at 1440 and 1024 points. | Pending | - | - |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: Text is measured. A title breaks between words, a time stands whole or not at all. | `CalendarGrid` suite and hosted pictures of an empty, a full and an overlapping week at 1440 and 1024 points. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
