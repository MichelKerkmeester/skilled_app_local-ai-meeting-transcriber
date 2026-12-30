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
| **Status** | In Progress |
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

After the quiet combined comparison, split first Chat from reopen. Open only a path missing 50 ms first layout or 100 ms ready at p95 with duplicate sizing or count publication in that interval. Cancel a passing path. May overlap 004 and 005. See [shared gates](../spec.md#shared-gates).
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

**29 December change.** Keep the new equatable rows and measure only remaining layout or count work.

**Proven.** Width §3 reports Chat ready p95 74.2 and 63.9 ms on two earlier candidates. The old 142.9 ms in Marks predates the repairs. Debug Chat entry fell from 1,477.5 M in 57 to 1,317.0 M in K, stored 1,460 M. A conversation selection is a different action. The existing three-row selection test expects one changed body (chat-page-layout-tests.swift:1107–1128).

```text
$ sed -n '784p' app/native/sources/native-app/chat-popover-chrome.swift
        .task(id: coordinator.sessions.map(\.updatedAt)) { messageCounts = await coordinator.messageCounts() }
```

**Source at 5c8ea36bc.** chat-popover-metrics.swift:488–508 calls the grid twice with different placement rules. Lines 539–560 request cell heights again. design-system/molecules/page-bar.swift:47–81 repeats the plan. Wrapped control height uses a distinct proposal. chat-popover-chrome.swift:590–629,698,784,866–892 already compares counts in row equality. The sidebar still owns the dictionary. speed-walk.swift:290–292,722–724 can see preloaded sessions before counts or controls.

**Needs measurement.** The ten old grid samples in Marks §3 concern two-column sizing. They include reset in the profile. Count actual subview work separately from size requests and isolate focus. **Estimate** 5–15% for a qualifying Chat interval, 8–14 hours, medium risk.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Probe all three layouts and trace count publication. Fail only the qualifying checks. Cache intrinsic sizes and verify column rounding. Reuse constrained heights and bar plans. Move count reads to rows where the trace warrants it.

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
| REQ-001 | BarMeasure.pair: Count one explicit request per child per distinct proposal across matched sizing and placement. Change label, font, zoom or constraints and verify fresh affected geometry. Do not merge intrinsic and wrapped sizes. |
| REQ-002 | BarMeasure.counts: After focus settles, change one visible count with selection fixed. Require no sidebar body, exactly one updated row, fresh help and spoken text. Discard reversed completions. Retain the existing selection test. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | At least 10% lower targeted Chat p95 for first layout or ready. Split first appearance and reopen. Check controls, focus, history, latest counts and help separately. No later result. |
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
Record p95 and worst.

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

No owner decision. Use the measured gate.
<!-- /ANCHOR:questions -->
