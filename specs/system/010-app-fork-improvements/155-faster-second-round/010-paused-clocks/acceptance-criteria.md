---
title: "Acceptance Criteria: Let paused recording clocks rest"
description: "Evidence for paused clocks."
trigger_phrases:
  - "paused clocks acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Let paused recording clocks rest

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/155-faster-second-round/010-paused-clocks`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given pause in line, card, dot, sidebar, detail and today, when RecordingClockCost.frozen runs, then all schedules stop advancing. | Schedule iterator and accessibility tree | Unmet | - | - |
| AC-002 | REQ-002 | Given interleaved pause and resume publications, when RecordingClockCost.transition runs, then focus and control identities survive every transition. | Mounted trace and synthetic clock | Unmet | - | - |
| AC-003 | REQ-003 | Given paused capture and a separate active control, when paused-clocks runs, then the chosen rate falls and live progress stays exact. | run.sh idle comparison | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
