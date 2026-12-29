---
title: "Feature Specification: Measure scrolling before changing long lists"
description: "A long conversation may open slowly or catch while the owner scrolls."
trigger_phrases:
  - "scrolling and long chats spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Measure scrolling before changing long lists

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
| **Phase** | 6 of 8 |
| **Predecessor** | 005-launch-and-refresh |
| **Successor** | 007-clicks-while-recording |
| **Handoff Criteria** | Record the decision and the evidence for every check. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After the parent timing gate, collect missing baseline scroll samples in A. Cancel B if long Chat meets 100 ms p95 and each scroll p95 fits a display interval. Can overlap 005 after 002. Wait for 004 before touching folder results. See [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
A long conversation may open slowly or catch while the owner scrolls.

### Purpose
Measure scrolling before changing long lists.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** Marks, before repairs, in ms (median/p95/worst unless labelled). Long Chat 106.1/133.5/137.8. Marks recorded 61.7 ms to first layout at p95 for 40 turns. There is no scroll trace.

```text
$ sed -n '19,19p' specs/system/010-app-fork-improvements/151-speed-and-memory/reports/speed.md
| open a long chat | 100.0 | 106.1 | 133.5 | 137.8 | 16 | 20 | 20 | 61.7 | 33.5 |
```

**Estimate.** 10–20% for long Chat, 15–35% for scroll steps if repeated work matters. 12–20 hours plus 24–40 for a table trial, high risk.

**Source check at 7aeab0ac7.** meeting-chat-view.swift:1037–1083 already identifies turns by ID but materializes enumeration and writes changing end coordinates. meeting-transcript-view.swift:477–504,642–654 derives visible messages and shared names in multiple places. folders-page.swift:1411–1454 already uses LazyVStack. meeting-chat-coordinator.swift:104–110,662–676 loads sessions and turns with a generation check. Which part dominates needs measurement.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Fail steady with moving geometry and add projection counters. A. Record hidden steps and history split. Document which surfaces qualify and stop for review of the numbers. B. Implement only qualifying projections and fade changes. Measure again. C. Record a separate decision. Trial both alternatives only on a proven folder bottleneck.

### Out of Scope
Leave history loading in meeting-chat-coordinator.swift untouched. Leave folders-page.swift to 002 until a separate table decision. Leave Chat layouts to 003.

### Files to Change
new scroll fixtures, meeting-chat-view.swift and meeting-transcript-view.swift in B, isolated folder results prototype in C only and new ScrollCost tests.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meeting-chat-view.swift
app/native/sources/native-app/meeting-transcript-view.swift
app/scripts/speed/run.sh
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | ScrollCost.steady — Feed 100 distinct end positions on one side of the fade threshold. Count zero redundant observable writes. Cross twice and require exactly two changes. |
| REQ-002 | ScrollCost.projection — Warm one transcript then redraw during unchanged scrolling. Require zero new projections and one on speaker edit. Count zero repeated divider builds on unchanged turns. |
| REQ-003 | ScrollCost.folderTrial — If C opens, compare folder step p95 to the optimized stack and require at least 25% reduction with zero row identity errors. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-004 | At least 15% lower affected scroll-step or long Chat ready p95 for B. Require 25% lower folder p95 for C. Judge separately. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. Pass the count checks and the shared preservation checks. Apply REQ-004 outside baseline spread.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Cell reuse may lose rename focus or anchors. See [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
Use REQ-004 and record the worst sample as well as p95.

### Security
Use the isolated fixture in the parent.

### Reliability
Preserve the [shared guarantees](../spec.md#shared-gates) on every path.
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

Compare first-row reveal, drag, context menu, selection, reading order, draft, bottom pinning, day rollover and live playback.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

12–20 hours plus 24–40 for a table trial, high risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Needs measurement. Does row layout dominate enough to justify a table trial? The measured gate decides.
<!-- /ANCHOR:questions -->
