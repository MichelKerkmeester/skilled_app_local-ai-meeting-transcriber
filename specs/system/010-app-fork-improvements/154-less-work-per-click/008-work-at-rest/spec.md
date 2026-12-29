---
title: "Feature Specification: Avoid repeating work while the app rests"
description: "The app can keep doing work between meetings even when calendars have not changed."
trigger_phrases:
  - "work at rest spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Avoid repeating work while the app rests

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Planned |
| **Created** | 2026-12-28 |
| **Branch** | `layout-astra` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements/154-less-work-per-click |
| **Phase** | 8 of 8 |
| **Predecessor** | 007-clicks-while-recording |
| **Successor** | None |
| **Handoff Criteria** | Record the decision and the evidence for every check. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After the parent timing gate and 005 and 007 decisions, open only if ten hidden idle minutes show repeated equal assignments or duplicate reads with measurable CPU or wakeup cost above noise. Otherwise cancel. Can overlap 006 outside measurement. See [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
The app can keep doing work between meetings even when calendars have not changed.

### Purpose
Avoid repeating work while the app rests.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** Marks, before repairs, in ms (median/p95/worst unless labelled). Marks measured 77.939 MB at start, 117.157 after the walk and 110.126 after 50 visits. Zero leaks at each point. No ten-minute idle sample, CPU time or wakeup count.

```text
$ sed -n '26,28p' specs/system/010-app-fork-improvements/151-speed-and-memory/reports/speed.md
| start | 77.939 | 0 | 0 |
| after_walk | 117.157 | 0 | 0 |
| after_50_meetings | 110.126 | 0 | 0 |
```

**Estimate.** 0–5% for clicks and 10–30% fewer idle UI updates. 4–8 hours, low risk.

**Source check at 7aeab0ac7.** controller.swift:4694–4700 reads calendars on a detached task then assigns every uncancelled answer. Lines 4996–5018 run a 60-second timer and a separate change path. Lines 4713–4756 guard event freshness and run callbacks. calendar-monitor.swift:66 makes AvailableCalendar Equatable. app-state.swift:191–192,413 uses Observation. Equal assignments are proven. Observer invalidation and wakeup cost need measurement.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Fail same and overlap with an injected reader. Guard equal assignments and verify deadlines. Share only proven duplicate reads and test cancellation. Compare ten-minute idle counters and all four memory readings.

### Out of Scope
Leave syncAppState to 005 and recording to 007. Keep calendar-monitor.swift, account queries and notification scheduling unchanged.

### Files to Change
controller.swift calendar refresh functions and new calendar refresh tests and new IdleCalendar tests.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/controller.swift
app/scripts/speed/run.sh
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | IdleCalendar.same — Deliver ten equal nonempty answers starting empty. Require one assignment and ten notification checks with one successful event publication per tick. |
| REQ-002 | IdleCalendar.overlap — Overlap two identical requests. Require one reader call. Cancel one waiter, change permissions and reverse completion. Require zero stale writes and no missed reconciliations. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | At least 10% fewer process CPU seconds or wakeups over ten idle minutes. Select the affected counter before changes. Record both and compare footprint and leaks after 50 visits and idle. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. Pass the count checks and the shared preservation checks. Apply REQ-003 outside baseline spread.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

A changed event can arrive with an unchanged calendar list. See [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
Use REQ-003 and record the worst sample as well as p95.

### Security
Use the isolated fixture in the parent.

### Reliability
Preserve the [shared guarantees](../spec.md#shared-gates) on every path.
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

Replay moves, account disablement, midnight and access loss with invented events. Compare reminder IDs, order and deadlines.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

4–8 hours, low risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Needs measurement. Do equal assignments cause measurable idle work? The measured gate decides.
<!-- /ANCHOR:questions -->
