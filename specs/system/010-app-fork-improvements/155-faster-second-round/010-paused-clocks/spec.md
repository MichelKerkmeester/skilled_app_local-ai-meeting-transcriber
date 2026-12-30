---
title: "Feature Specification: Let paused recording clocks rest"
description: "When a recording pauses, the clock stops changing. Several clocks still ask SwiftUI to update, even on the tiny hidden recorder."
trigger_phrases:
  - "paused clocks spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Let paused recording clocks rest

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
| **Phase** | 10 of 10 |
| **Predecessor** | 009-import-preview |
| **Successor** | None |
| **Handoff Criteria** | Keep only with measurable idle savings and immediate, accurate resume. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After 001, mount a paused synthetic recording in hidden hosts and count future schedule entries. See the [common rules and sources](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
When a recording pauses, the clock stops changing. Several clocks still ask SwiftUI to update, even on the tiny hidden recorder.

### Purpose
Spend less CPU during a pause while keeping every live control and elapsed value current.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** meeting-recording-readings.swift:25–45 fixes elapsed time at pause. The hidden dot requests 1 Hz to supply an accessibility value, the visible clock 2 Hz (meeting-recorder-view.swift:416–438,548–557). K:59–60 measures paused playback. **Needs measurement.** SwiftUI may coalesce these requests. No recording wake rate was measured.

```text
$ sed -n '426p' app/native/sources/native-app/meeting-recorder-view.swift
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
```

**Proven.** design-system/organisms/sidebar-view.swift:250–275,387–412,433–445 requests a one-second timeline for a paused live row too. So do meeting-detail-view.swift:4904–4917 and folders-page.swift:2709–2735. The island already bypasses it (recording-island.swift:256–266). Paused bars already stop (meeting-recorder-view.swift:746–783).

**Estimate.** Remove 1–2 scheduled updates per second per mounted paused surface. Actual CPU and energy savings could be zero.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Schedules for elapsed text and accessibility on four recording surfaces.

### Out of Scope
Keep 152 Calendar work, 154/008 reminders and 154/007 recording writes separate. Leave playback, island, audio callbacks and power sampling untouched.

### Files to Change
New RecordingClockSchedule and RecordingClockCost tests, meeting-recorder-view.swift, design-system/organisms/sidebar-view.swift, meeting-detail-view.swift recordingBar and folders-page.swift FoldersLiveClock only.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meeting-recording-readings.swift
app/native/sources/native-app/meeting-recorder-view.swift
app/native/sources/native-app/design-system/organisms/sidebar-view.swift
app/native/sources/native-app/meeting-detail-view.swift
app/native/sources/native-app/folders-page.swift
app/native/sources/native-app/meetings-today-overview.swift
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | RecordingClockCost.frozen: Allow zero future elapsed entries in a simulated minute after pause on each surface. Require exact labels and elapsed text. |
| REQ-002 | RecordingClockCost.transition: Over 100 cycles require zero extra schedules on each pause and exactly one schedule per running clock on resume. The first correct value must appear on the state update. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | paused-clocks: Require ≥10% lower CPU per second or ≥0.5 fewer interrupt wake-ups per second. Preselect one metric before comparison. Neither may regress. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. No clock-related periodic work while paused. Keep the existing running cadence and frozen pictures.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Swapping an entire button or recording bar can lose focus. Missing clock publication could freeze a running label. See [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
Measure the same surfaces and exclude the probe heartbeat. Count callbacks separately from wake-ups.

### Security
Generated state without live microphone, meeting, notification or audio device.

### Reliability
Keep Stop, pause, warning, note, mark, processing progress, live event delivery and VoiceOver actions available.
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

Collapsed sidebar, paused while another meeting processes, missing recorded time, hour rollover, rapid resume, pinned dates and Reduce Motion.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Estimate 1 day, low risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Use one schedule type so keyboard and accessibility focus can stay on the same control.
<!-- /ANCHOR:questions -->
