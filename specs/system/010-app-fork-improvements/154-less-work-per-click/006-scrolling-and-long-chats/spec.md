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
| **Status** | In Progress |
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

After the quiet combined gate, measure each surface in A. Cancel B per passing path (long Chat ≤50 ms first layout and ≤100 ms ready, scroll within one interval at p95) or absent repeated work. C requires proven remaining folder cost. Can overlap 005. Coordinate with 003 and 004. See [shared gates](../spec.md#shared-gates).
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

**29 December change.** Separate the repaired selection path from history reads and continuous scrolling. Keep the one-page table trial here.

**Proven.** Long Chat fell from 373.8 M in 57 to 291.4 M at 5af8ed8f7 (live/longchat/report.md). K reads 296.6 M against 320 M. K's expanded list jump costs 289.5 M against 320 M. Its separate 60.5 M jump resets to the top and has no stored value. Neither times continuous Release scrolling (performance-budget-tests.swift:615–636,816–841).

```text
$ sed -n '1060p' app/native/sources/native-app/meeting-chat-view.swift
                    ForEach(Array(turns.enumerated()), id: \.element.id) { index, turn in
```

**Source at 5c8ea36bc.** meeting-chat-view.swift:1052–1098 uses a lazy stack, stable IDs and an anchor. It still copies enumeration and writes distinct end positions. meeting-transcript-view.swift:485–505,642–669 derives filtered messages and names for rows and the width key. folders-page.swift:1726–1775 uses a lazy stack with first-row reveal. chat-popover-chrome.swift:590–629,871–885 reuses unchanged rows. meeting-chat-coordinator.swift:91–122,674–704,751–759 validates files, reads, then publishes by generation. speed-walk.swift:725–728 stops at loaded turns.

**Needs measurement.** Measure last-turn placement and moving rows independently. **Estimate** 10–20% for slow Chat, 15–35% for qualifying scroll. 12–20 hours plus 24–40 for a table trial, high risk.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Time continuous motion. Separate reads from drawing. Try both containers only on a qualifying folder list.

### Out of Scope
Keep history reads unchanged here. Share timings with 155. Preserve 002 search, 003 layouts and 004 anchors. Reserve folders-page.swift for C only.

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
| REQ-001 | ScrollCost.steady: Feed 100 distinct end positions on one side of the fade threshold. Count zero redundant observable writes. Cross twice and require exactly two changes. |
| REQ-002 | ScrollCost.projection: Warm one transcript then redraw during unchanged scrolling. Require zero new projections and one on speaker edit. Count zero repeated divider builds on unchanged turns. |
| REQ-003 | ScrollCost.folderTrial: If C opens, require ≥25% lower p95 than the best measured lazy stack and zero differences in row identity, anchor, rename, focus, menu, drag, search, first-row reveal or accessibility. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-004 | At least 15% lower affected p95 for B, measured through drawn offsets or usable long Chat. Require 25% lower folder p95 for C. Judge separately. |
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
Record p95 and worst.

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

No owner decision. Use the measured gate.
<!-- /ANCHOR:questions -->
