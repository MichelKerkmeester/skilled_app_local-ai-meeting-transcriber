---
title: "Feature Specification: Resize without rebuilding each row"
description: "Moving the divider or resizing the window can make the list and calendar stutter."
trigger_phrases:
  - "width steps spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Resize without rebuilding each row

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
| **Phase** | 1 of 8 |
| **Predecessor** | None |
| **Successor** | 002-list-search |
| **Handoff Criteria** | Record the decision and the evidence for every check. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

Run next alongside 002 on the latest measured repair. Keep the public inputs fixed. See [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Moving the divider or resizing the window can make the list and calendar stutter.

### Purpose
Resize without rebuilding each row.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** Marks, before repairs, in ms (median/p95/worst unless labelled). Divider 35.8/39.6/39.9 and resize 35.7/42.8/48.6. Pace §1 still counts 12 tree row and seven day bodies per step. Row preparation, week preparation and column measurement each fell to zero.

```text
$ sed -n '21,22p' specs/system/010-app-fork-improvements/151-speed-and-memory/reports/speed.md
| one step of dragging a panel edge | 6.9 | 35.8 | 39.6 | 39.9 | 6 | 6 | 6 | 39.6 | 32.7 |
| one step of resizing the window | 6.9 | 35.7 | 42.8 | 48.6 | 6 | 7 | 7 | 42.6 | 35.8 |
```

**Estimate.** 25–45% for width steps and 5–12% for Meetings, folders and Back. 14–22 hours, medium risk.

**Source check at 7aeab0ac7.** dashboard-root-view.swift:214–228,244–268 uses a local preview until commit, then reads stored width. folders-page.swift:945–955,1050–1063 gives Name the remainder. design-system/organisms/folder-tree-row.swift:65–80 pins every cell and adds a spacer. meetings-week-view.swift:73–99,209–214,334–351,457–466 carries exact width through equality and seven columns. design-system/organisms/sidebar-view.swift:577–584 switches the footer by height. Likely cost comes from changing geometry reaching unchanged content.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Add stableRange counters and crossing fixtures. Split the row shell and verify header edges. Separate day content and test live updates. Isolate sidebar height and verify preview versus commit.

### Out of Scope
Leave folders-page.swift, folders-tree.swift and meetings-view.swift to 002.

### Files to Change
dashboard-root-view.swift, design-system/organisms/sidebar-view.swift, design-system/organisms/folder-tree-row.swift, meetings-week-view.swift and new WidthSteps tests.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/dashboard-root-view.swift
app/native/sources/native-app/design-system/organisms/sidebar-view.swift
app/native/sources/native-app/design-system/organisms/folder-tree-row.swift
app/native/sources/native-app/meetings-week-view.swift
app/scripts/speed/run.sh
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | WidthSteps.stableRange — Warm a full week and populated list. Drive 20 consecutive one-point steps each way per path. Count zero unchanged row and day content bodies and zero preparations. Instrument the same content before extraction. |
| REQ-002 | WidthSteps.crossings — Sweep one point either side of every column, card, header, footer and fluid zoom transition. Require zero stale choices and zero header alignment errors on the crossing step. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | At least 20% lower per-step ready p95 for both hidden divider and resize sequences. Log layout calls, worst step and missed intervals separately. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. Pass the count checks and the shared preservation checks. Apply REQ-003 outside baseline spread.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Stale closures or clipped names. See [rollback](plan.md#7-rollback-plan).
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

Compare narrow and wide images, live recording badges, event edits, rename focus, selection, hover and drop targets.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

14–22 hours, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Needs measurement. How much of a width step remains in placement after stable content is isolated? The measured gate decides.
<!-- /ANCHOR:questions -->
