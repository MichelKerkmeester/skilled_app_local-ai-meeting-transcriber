---
title: "Acceptance Criteria: Keep width changes in the Meetings layout"
description: "Evidence for meetings shell."
trigger_phrases:
  - "meetings shell acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Keep width changes in the Meetings layout

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/155-faster-second-round/003-meetings-shell`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a fixed clock and zoom, when ShellCost.width runs, then the header fits without revisiting data. | Body, branch and layout counters | Unmet | - | - |
| AC-002 | REQ-002 | Given 100 open, resize and close cycles, when ShellCost.days runs, then the plate owns one monitor when open and none afterwards. | Projection and monitor counts | Unmet | - | - |
| AC-003 | REQ-003 | Given wide, narrow and threshold widths, when meetings-shell runs, then the same frame shows the same controls. | run.sh steps and frame comparisons | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
