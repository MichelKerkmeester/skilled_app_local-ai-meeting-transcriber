---
title: "Feature Specification: Prove a gain on a busy Mac"
description: "A faster run can simply be the one that met less work from other apps."
trigger_phrases:
  - "honest timings spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Prove a gain on a busy Mac

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-29 |
| **Branch** | `layout-speed2` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements/155-faster-second-round |
| **Phase** | 1 of 10 |
| **Predecessor** | None |
| **Successor** | 002-global-search |
| **Handoff Criteria** | Publish controls and baseline gaps before product changes. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

154's quiet pairs lack same-build controls, grouped samples and binary verification. See the [common rules and sources](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
A faster run can simply be the one that met less work from other apps.

### Purpose
Measure usable results. Reject false gains.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** Width §3 reports drag p95 changes of +21.2% and −24.3% in savings, resize +14.1% and −51.5%. Base 3 had one build. The older source and its replacement both carry the same tree label. The current walker arrived later. Its two new faults are independent of those readings.

```text
$ sed -n '636p' app/native/sources/native-app/speed-walk.swift
        240 - CGFloat(step + 1)
```

**Proven at 5c8ea36bc.** speed-walk.swift:317–324,625–674,708–755 accepts one stored point. At 150% this requests 1.5 drawn points (dashboard-root-view.swift:58–66,216–230). Real previews write no defaults. Profile at 821–867 repeats step zero. Lines 921–949 drop individual samples. run.sh:77–86,219–220,286–312,396–419 uses the caller's revision and compares unmatched aggregates. performance-budget-tests.swift:411,428 subtracts literal zeros.

**Estimate.** No direct speed change. Noise needs measurement.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Preserve all ten labels and three extensions. Add corrected probes, grouped samples and build identity.

### Out of Scope
No installed app, flag changes or relaxed 154 gates.

### Files to Change
app/scripts/speed/{run.sh,README.md}, speed-walk.swift, speed-signposts.swift, a speed-only preview hook at DashboardRootView, performance-budget-tests.swift and new SpeedProof tests. Later scenarios live in separate files.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/scripts/speed/run.sh
app/native/sources/native-app/speed-walk.swift
app/native/sources/native-app/speed-signposts.swift
app/native/sources/native-app/dashboard-root-view.swift
app/native/tests/transcriber-tests/performance-budget-tests.swift
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | SpeedProof.units: At 150%, both walk and profile must produce 20 consecutive one-point preview moves, 20 geometry receipts and no preference writes before one commit. Repeat for resize. |
| REQ-002 | SpeedProof.receipt: Deliberately lag rows behind selection. Require zero early stops, six separately acknowledged prefixes in the paced probe and one final exact answer in the unpaced burst. Inject one width measurement and require one count. |
| REQ-003 | SpeedProof.compare: Reject mismatched binaries, settings or missing groups. Replay equal, swapped, spiked, clustered and known-effect samples. Require zero false wins. Recover a uniform 25% cut within 0.1 percentage point. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-004 | proof-control: Run independent identical binaries as A/A. Require zero approved gains and below 2% median overhead in lightweight mode versus bare marks. Timeouts fail. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. Raw replay reproduces the verdict. Missing provenance blocks comparison.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Adjacent steps share noise. Instrumentation may dominate a short action. See [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
Flush, usable result, CPU and instructions have separate columns.

### Security
Store only numeric synthetic events, hashes and conditions.

### Reliability
Legacy output remains readable. Reject a visible, active or frontmost host, changed pointer or invalid fixture.
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

Cross a fold, cancel search, change a binary in place and inject a reset spike.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Estimate 3 days, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Use the lower bound because the existing pairs disagree.
<!-- /ANCHOR:questions -->
