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
| **Status** | In Progress |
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

After the combined gate and 005 and 007 decisions, require equal assignments or overlapping reads with measurable cost over ten hidden idle minutes. The default walk alone cannot qualify this phase. Cancel below noise. May overlap 006 away from timing. See [shared gates](../spec.md#shared-gates).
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

**29 December change.** Exercise the real minute and change handlers with invented answers, separate from the idle driver's own wake-ups.

**Proven.** K reports 0.2 M instructions/s at list rest and 0.3 M paused. Its five short samples (performance-budget-tests.swift:480–486) omit a minute cycle. Width §3 reports 112.3–114.7 MB after fifty visits, zero detected leaks. Neither measures idle energy.

```text
$ sed -n '4585p' app/native/sources/native-app/controller.swift
        appState.availableEventKitCalendars = calendars
```

**Source at 5c8ea36bc.** controller.swift:4579–4585 assigns detached answers. Lines 4593–4651 publish local and account events separately. Lines 4863–4913 distinguish changes, timer, launch and permission. calendar-monitor.swift:66–89 defines ordered equatable values and injected readers. app-state.swift:184–186,411 uses Observation. An equal setter attempt need not redraw.

**Needs measurement.** speed-walk.swift:391–400 injects empty readers without production start. Lines 309–311,483–490 wake each second in the idle helper. **Estimate** 10–30% fewer redundant UI updates if observed, 4–8 hours, low risk.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Fail same and overlap with an injected reader. Guard equal assignments and verify deadlines. Share only proven duplicate reads and test cancellation. Compare ten-minute idle counters and all four memory readings.

### Out of Scope
Leave syncAppState to 005 and recording to 007. Keep calendar-monitor.swift, account queries and notification scheduling unchanged.

### Files to Change
controller.swift calendar refresh functions and new IdleCalendar tests. Leave range reads and Calendar page work to 152.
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
| REQ-001 | IdleCalendar.same: Starting empty, deliver ten equal nonempty lists with ten successful local-only event ticks. Require one list assignment and ten prompt checks. Separately match every account callback, monitor refresh and attendee reconciliation to the reference. |
| REQ-002 | IdleCalendar.overlap: For two identical simultaneous list reads require one reader call. Advance permissions or change generation and require a new read. Cancel one waiter and reverse completions. No stale writes or missed event checks. |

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
Record p95 and worst.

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

No owner decision. Use the measured gate.
<!-- /ANCHOR:questions -->
