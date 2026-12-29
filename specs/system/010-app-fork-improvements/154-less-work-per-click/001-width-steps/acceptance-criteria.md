---
title: "Acceptance Criteria: Resize without rebuilding each row"
description: "Evidence for width steps."
trigger_phrases:
  - "width steps acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Resize without rebuilding each row

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/154-less-work-per-click/001-width-steps`
**Level:** 2
**Status:** Ready
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the hidden fixture, when WidthSteps.stableRange runs, then apply REQ-001. Warm a full week and populated list. Drive 20 consecutive one-point steps each way per path. Count zero unchanged row and day content bodies and zero preparations. Instrument the same content before extraction. | `app/native/tests/transcriber-tests/width-steps-tests.swift:22` `WidthSteps.stableRange` counters. Failed on the unchanged code: `runs/joined/joined-width-stablefail/tests-0.log`; passed: `runs/joined/joined-width-check3/tests-1.log` and inside the named suites `runs/joined/joined-width-suites3/tests-2.log` | Met | - | 414dd825e |
| AC-002 | REQ-002 | Given the hidden fixture, when WidthSteps.crossings runs, then apply REQ-002. Sweep one point either side of every column, card, header, footer and fluid zoom transition. Require zero stale choices and zero header alignment errors on the crossing step. | `app/native/tests/transcriber-tests/width-steps-tests.swift:91` `WidthSteps.crossings` counters, fresh-host node and bitmap comparison, header column width formula. `runs/joined/joined-width-check3/tests-1.log`; named suites `runs/joined/joined-width-suites3/tests-2.log` | Met | - | 414dd825e |
| AC-003 | REQ-003 | Given the hidden fixture, when the paired runs finish, then apply REQ-003. At least 20% lower per-step ready p95 for both hidden divider and resize sequences. Log layout calls, worst step and missed intervals separately. | `app/native/sources/native-app/speed-walk.swift:542` paired 30-round Release walks on the widened probe: clean pair `walk-base-3`/`walk-cand-3` gave drag 22.6 to 17.8 ms (+21.2%) and resize 19.9 to 17.1 ms (+14.1%); the second pair `walk-base-4`/`walk-cand-4` was dominated by spikes (drag -24.3%, resize -51.5%). Missed 60 and 144 Hz intervals, worst step and memory are in `live/width/report.md` | Unmet | - | 414dd825e |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 and AC-002 are Met. AC-003 remains Unmet: the clean pair met 20% on drag only, resize reached 14.1%, and the second pair was noisy. The report records the remaining owners and the keep decision.
<!-- /ANCHOR:closure -->
