---
title: "Feature Specification: Measure Chat and page bars once"
description: "Opening Chat can leave the owner waiting for controls and history."
trigger_phrases:
  - "chat and page bar measuring spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Measure Chat and page bars once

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
| **Phase** | 3 of 8 |
| **Predecessor** | 002-list-search |
| **Successor** | 004-meeting-entry-and-back |
| **Handoff Criteria** | Record the decision and the evidence for every check. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After the parent timing gate, open only for Chat p95 above 100 ms with repeated measurements or count-driven sidebar work. Otherwise cancel. Can overlap 004 and 005. See [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Opening Chat can leave the owner waiting for controls and history.

### Purpose
Measure Chat and page bars once.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** Marks, before repairs, in ms (median/p95/worst unless labelled). Chat 75.1/142.9/166.7. Marks §3 found 10 samples in two-column sizing. Pace §1 counts one history build and two sidebar bodies.

```text
$ sed -n '18,18p' specs/system/010-app-fork-improvements/151-speed-and-memory/reports/speed.md
| open Chat | 100.0 | 75.1 | 142.9 | 166.7 | 11 | 21 | 25 | 142.9 | 92.9 |
```

**Estimate.** 10–25% for Chat and 5–12% for Meetings. 8–14 hours, medium risk.

**Source check at 7aeab0ac7.** chat-popover-metrics.swift:488–508 repeats intrinsic measurements but places at bounds.width + 0.5 with minimum zero. Lines 539–560 repeat constrained heights. design-system/molecules/page-bar.swift:47–71 repeats plan and measures wrapped controls at a second proposal. chat-popover-chrome.swift:643,726,808–818 installs counts on the sidebar and reads them for individual rows. Their share of the delay needs measurement.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Fail pair on all three layouts and trace count publication. Cache intrinsic sizes and verify column rounding. Reuse constrained heights and bar plans. Move count reads to rows where the trace warrants it.

### Out of Scope
Leave meeting-chat-view.swift to 006 and meeting-detail-view.swift to 004.

### Files to Change
chat-popover-metrics.swift, chat-popover-chrome.swift, design-system/molecules/page-bar.swift and new BarMeasure tests.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/chat-popover-metrics.swift
app/native/sources/native-app/chat-popover-chrome.swift
app/native/sources/native-app/design-system/molecules/page-bar.swift
app/scripts/speed/run.sh
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | BarMeasure.pair — Size then place at matching constraints. Count one measurement per child per distinct proposal. Change a label, font, zoom or width and require fresh affected sizes. |
| REQ-002 | BarMeasure.counts — Publish a changed count. Require zero sidebar body runs and one updated row with current help and spoken text. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | At least 10% lower Chat ready p95. Split first appearance from reopen. Require correct laid-out controls, history and count readiness in both. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. Pass the count checks and the shared preservation checks. Apply REQ-003 outside baseline spread.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Wrong wrapping near half points. See [rollback](plan.md#7-rollback-plan).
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

Compare empty, single and odd grids, long labels, wrapped controls and narrow to wide changes.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

8–14 hours, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Needs measurement. Do count updates actually invalidate the sidebar shell? The measured gate decides.
<!-- /ANCHOR:questions -->
