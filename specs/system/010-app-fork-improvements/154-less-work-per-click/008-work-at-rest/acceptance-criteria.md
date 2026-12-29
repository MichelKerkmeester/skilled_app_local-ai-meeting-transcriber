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
| AC-001 | REQ-001 | Given the hidden fixture, when IdleCalendar.same runs, then apply REQ-001. Deliver ten equal nonempty answers starting empty. Require one assignment and ten notification checks with one successful event publication per tick. | IdleCalendar.same counters | Unmet | - | - |
| AC-002 | REQ-002 | Given the hidden fixture, when IdleCalendar.overlap runs, then apply REQ-002. Overlap two identical requests. Require one reader call. Cancel one waiter, change permissions and reverse completion. Require zero stale writes and no missed reconciliations. | IdleCalendar.overlap counters | Unmet | - | - |
| AC-003 | REQ-003 | Given the hidden fixture, when the paired runs finish, then apply REQ-003. At least 10% fewer process CPU seconds or wakeups over ten idle minutes. Select the affected counter before changes. Record both and compare footprint and leaks after 50 visits and idle. | run.sh comparison and readiness log | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
