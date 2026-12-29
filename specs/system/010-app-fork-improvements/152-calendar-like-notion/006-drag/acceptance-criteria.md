---
title: "Acceptance Criteria: Make, move and resize within one frame"
description: "Evidence for make, move and resize within one frame."
trigger_phrases:
  - "calendar drag acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Make, move and resize within one frame

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/152-calendar-like-notion/006-drag`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarDragSpeed.frame — In a hidden Release build with a full week of invented events, 200 consecutive drag steps each for make, move and resize take at most 8.3 ms per step from input to committed drawing, at p95 and at worst, at 100 and 150 percent. | `CalendarDragSpeed` numbers for p95 and worst in the implementation summary, with the revision, build and load. A hidden window cannot prove what reaches the glass, so the owner judges feel. | Pending | - | - |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: If the SwiftUI layer misses REQ-001, the dragged layer moves to AppKit and is measured again with the same probe. Nothing else moves. | `CalendarDragSpeed` numbers for p95 and worst in the implementation summary, with the revision, build and load. A hidden window cannot prove what reaches the glass, so the owner judges feel. | Pending | - | - |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: CalendarDragSpeed.stillGrid — Zero unchanged blocks and zero day columns rebuild during a drag. | `CalendarDragSpeed` numbers for p95 and worst in the implementation summary, with the revision, build and load. A hidden window cannot prove what reaches the glass, so the owner judges feel. | Pending | - | - |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: Escape gives the first state back and sends no proposal. A read-only event does not move. | `CalendarDragSpeed` numbers for p95 and worst in the implementation summary, with the revision, build and load. A hidden window cannot prove what reaches the glass, so the owner judges feel. | Pending | - | - |
| AC-005 | REQ-005 | Given invented data, when the phase is checked, then REQ-005 holds: A drag that ends where it began sends no proposal. | `CalendarDragSpeed` numbers for p95 and worst in the implementation summary, with the revision, build and load. A hidden window cannot prove what reaches the glass, so the owner judges feel. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
