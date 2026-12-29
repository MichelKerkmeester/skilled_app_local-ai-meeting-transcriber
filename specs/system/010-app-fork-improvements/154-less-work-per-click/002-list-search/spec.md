---
title: "Feature Specification: Search without rebuilding the list structure"
description: "Typing can hold up the list. Times and folder statistics can also stay stale."
trigger_phrases:
  - "list search spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Search without rebuilding the list structure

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
| **Phase** | 2 of 8 |
| **Predecessor** | 001-width-steps |
| **Successor** | 003-chat-and-page-bar-measuring |
| **Handoff Criteria** | Record the decision and the evidence for every check. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

Run next alongside 001. Repair the three faults first in separate changes, each with its own failing test and separate commit. Measure search against the corrected baseline too. See [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Typing can hold up the list. Times and folder statistics can also stay stale.

### Purpose
Search without rebuilding the list structure.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** Marks, before repairs, in ms (median/p95/worst unless labelled). Letter 72.6/128.8/150.9. Pace §1 counts one content build and one tree build per letter, zero week bodies. The old stop condition misses counts.

```text
$ sed -n '20,20p' specs/system/010-app-fork-improvements/151-speed-and-memory/reports/speed.md
| a letter in the list search | 33.0 | 72.6 | 128.8 | 150.9 | 11 | 19 | 22 | 128.8 | 95.8 |
```

**Estimate.** 20–40% for letters, 5–15% for folders and 5–10% for Back. 12–20 hours, medium risk.

**Source check at 7aeab0ac7.** Three proven faults in folders-page.swift. Lines 140–163,381 skip regional changes before the inner keys at 278–308,875–881,1042. date-formatting.swift:97–107 uses regional clock style. Lines 399–418 insert every visited week until input changes, including the next minute. Growth is bounded in time. Lines 331–343,820–825,973–997 omit loaded overrides from the outer statistics key while folders-panel.swift:229–241 consumes them. Visible failure depends on publication order.

Query enters the outer key and page at folders-page.swift:151,530–557,755,866. folders-tree.swift:223–254,260–339 groups and sorts again. meetings-view.swift:699–719 scans scoped titles separately and 726–739 sleeps 150 ms. Likely cost comes from repeated grouping and broad observation.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Fail region, then repair formatting keys. Fail weekBound, then bound retention. Fail series, then key by effective records. Fail burst and compare scoped IDs. Build the index. Move query observation and guard asynchronous counts.

### Out of Scope
Leave week and row views and dashboard to 001. Preserve their input types. Hand browser state to 004 after integration.

### Files to Change
folders-page.swift, folders-tree.swift, meetings-view.swift, new browser-search.swift and new ListSearch tests.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/folders-page.swift
app/native/sources/native-app/folders-tree.swift
app/native/sources/native-app/meetings-view.swift
app/scripts/speed/run.sh
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | ListSearch.region — Warm rows and week. Change clock convention within one minute and zone. Require one fresh build and fresh labels even with unchanged locale ID. |
| REQ-002 | ListSearch.weekBound — Visit 500 weeks at fixed time. Peak retained entries must be at most five. Revisit neighbours and advance the minute. |
| REQ-003 | ListSearch.series — Change only a loaded occurrence with stable browser and announcement inputs. Require one new statistics key matching uncached output. |
| REQ-004 | ListSearch.burst — Insert six successive letters. Require six projections, zero regroupings, zero unrelated shell or week bodies and zero stale count writes after reversed completions. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-005 | At least 15% lower letter p95 to correct rows. Measure six field-editor insertions together and separately through final matching counts. Neither rows nor decorations may arrive later. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. Pass the count checks and the shared preservation checks. Apply REQ-005 outside baseline spread.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Wrong scope or lost state. See [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
Use REQ-005 and record the worst sample as well as p95.

### Security
Use the isolated fixture in the parent.

### Reliability
Preserve the [shared guarantees](../spec.md#shared-gates) on every path.
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

Compare IDs against existing ordering above the cap. Cover accents, marked text, rapid clear, presets, first-row reveal, rename, filters, live edits and return focus.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

12–20 hours, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Needs measurement. How much time passes between correct titles and final counts? The measured gate decides.
<!-- /ANCHOR:questions -->
