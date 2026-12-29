---
title: "Acceptance Criteria: Avoid repeating work while the app rests"
description: "Evidence for work at rest."
trigger_phrases:
  - "work at rest acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Avoid repeating work while the app rests

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/154-less-work-per-click/008-work-at-rest`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given ten equal lists, when IdleCalendar.same runs, then one list assignment and ten prompt checks occur. | IdleCalendar.same counters | Unmet | - | - |
| AC-002 | REQ-002 | Given identical simultaneous reads, when IdleCalendar.overlap runs, then one call suffices until a change invalidates it. | IdleCalendar.overlap counters | Unmet | - | - |
| AC-003 | REQ-003 | Given ten idle minutes, when paired readings finish, then the chosen CPU or wake-up rate drops ≥10% and deadlines hold. | run.sh comparison and readiness log | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
