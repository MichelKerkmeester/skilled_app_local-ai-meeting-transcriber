---
title: "Feature Specification: Keep clicks responsive while recording"
description: "A click can coincide with incoming words. It must never cost a word or make a caption late."
trigger_phrases:
  - "clicks while recording spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Keep clicks responsive while recording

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
| **Phase** | 7 of 8 |
| **Predecessor** | 006-scrolling-and-long-chats |
| **Successor** | 008-work-at-rest |
| **Handoff Criteria** | Record the decision and the evidence for every check. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After the parent timing gate and 005 or its cancellation, open only if synthetic chunks push an action over goal with a repeatable extra cost beyond spread attributable to callback work. Otherwise cancel. May overlap 006. Finish before 008. See [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
A click can coincide with incoming words. It must never cost a word or make a caption late.

### Purpose
Keep clicks responsive while recording.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** Marks, before repairs, in ms (median/p95/worst unless labelled). Unloaded search p95 was 128.8 ms and Back 136.8 ms. Marks measured no coincident chunks. Loaded latency and impact need measurement.

```text
$ sed -n '14,14p' specs/system/010-app-fork-improvements/151-speed-and-memory/reports/speed.md
| back to the list | 50.0 | 92.5 | 136.8 | 143.0 | 14 | 20 | 21 | 136.7 | 86.8 |
```

**Estimate.** 10–30% lower loaded p95 across the ten actions. No expected idle gain. 16–24 hours, high risk.

**Source check at 7aeab0ac7.** controller.swift:11421–11465 starts a MainActor task, checks session, trims segments, adjusts timestamps for pauses, appends checkpoints, then updates transcript and indicator. Lines 11468–11532 handle other callbacks and generation. Lines 2657 and 11681 guard or clear ownership. Main-thread work is proven. Its click cost is unknown.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Fail order on main-actor writes. Capture reference timelines and recovery prefixes. Add ordered intake and immutable inputs. Move append and formatting together. Guard every publication. Seal and drain on stop. Replay interruption and failure cases.

### Out of Scope
Leave refresh and calendar sections to 005 and 008. Do not change audio capture, transcription models, schema or recovery format.

### Files to Change
controller.swift recording callbacks and session shutdown, new live-transcript-worker.swift and new RecordingClicks tests.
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
| REQ-001 | RecordingClicks.order — Feed 1,000 synthetic chunks. Require zero main-actor checkpoint writes. Assert exact expected nonblank segment, word, checkpoint and caption sequences with zero omissions, duplicates or cross-session lines. |
| REQ-002 | RecordingClicks.deadlines — For each input sequence compare callback-to-durable-read, transcript word and indicator caption times against paired baseline. Require zero later outputs, zero extra pending writes at stop and identical recovery prefixes. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | At least 10% lower targeted loaded p95. Run all ten actions with chunks at the same boundaries and again unloaded. Any single missing, reordered or later output vetoes the change even if averages improve. Inconclusive timing also blocks acceptance. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. Pass the count checks and the shared preservation checks. Apply REQ-003 outside baseline spread.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Reentrancy, storage failure or shutdown races. See [rollback](plan.md#7-rollback-plan).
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

Inject out-of-order task arrival and cancellation at each await. Compare against the input oracle as well as the old path so an existing loss cannot pass.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

16–24 hours, high risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Needs measurement. Can an ordered worker meet every existing delivery time? The measured gate decides.
<!-- /ANCHOR:questions -->
