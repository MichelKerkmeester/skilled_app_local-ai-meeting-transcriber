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
**Status:** In Progress
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarDragSpeed.frame — In a hidden Release build with a full week of invented events, 200 consecutive drag steps each for make, move and resize take at most 8.3 ms per step from input to committed drawing, at p95 and at worst, at 100 and 150 percent. | Debug build only. Median 1.7 to 2.1 ms and p95 2.4 to 7.9 ms at 100 and 150 percent; worst up to 19.8 ms. No Release reading. | Pending | - | - |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: If the SwiftUI layer misses REQ-001, the dragged layer moves to AppKit and is measured again with the same probe. Nothing else moves. | Depends on AC-001 in a Release build. | Pending | - | - |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: CalendarDragSpeed.stillGrid — Zero unchanged blocks and zero day columns rebuild during a drag. | `CalendarScreenDragWindowTests`: page, grid, block, strip and month drawing counts do not move during a drag. | Met | - | 2026-12-29 |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: Escape gives the first state back and sends no proposal. A read-only event does not move. | `CalendarScreenDragTests` escape and rule, `CalendarScreenDragWindowTests` escape. | Met | - | 2026-12-29 |
| AC-005 | REQ-005 | Given invented data, when the phase is checked, then REQ-005 holds: A drag that ends where it began sends no proposal. | `CalendarScreenDragTests` move and dayShift: the same place asks nothing. | Met | - | 2026-12-29 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

The drag is built. AC-001 and AC-002 stay pending: the optimised readings on a loaded Mac miss 8.3 ms at worst, and the owner has to judge the feel.
<!-- /ANCHOR:closure -->
