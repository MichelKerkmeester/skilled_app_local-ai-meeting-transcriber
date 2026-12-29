---
title: "Feature Specification: Refresh only changed library sections"
description: "The owner can wait for unrelated lists while opening the first page or changing folders."
trigger_phrases:
  - "launch and refresh spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Refresh only changed library sections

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
| **Phase** | 5 of 8 |
| **Predecessor** | 004-meeting-entry-and-back |
| **Successor** | 006-scrolling-and-long-chats |
| **Handoff Criteria** | Record the decision and the evidence for every check. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After the parent timing gate, open if a missed navigation goal includes redundant refresh work or repeated derivation or serial independent reads consume at least 10% of hidden first-page time. Otherwise cancel. May overlap 003 and 004. See [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
The owner can wait for unrelated lists while opening the first page or changing folders.

### Purpose
Refresh only changed library sections.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** Marks, before repairs, in ms (median/p95/worst unless labelled). Meetings 64.1/85.2/87.9, folder 52.6/70.4/91.2, Chat 75.1/142.9/166.7. No cold launch time was recorded.

```text
$ sed -n '13,15p' specs/system/010-app-fork-improvements/151-speed-and-memory/reports/speed.md
| go to Meetings | 50.0 | 64.1 | 85.2 | 87.9 | 10 | 13 | 13 | 85.2 | 35.2 |
| back to the list | 50.0 | 92.5 | 136.8 | 143.0 | 14 | 20 | 21 | 136.7 | 86.8 |
| open a folder | 50.0 | 52.6 | 70.4 | 91.2 | 8 | 11 | 14 | 70.4 | 20.4 |
```

**Estimate.** 5–15% for navigation and 5–20% for launch. 12–20 hours, medium risk.

**Source check at 7aeab0ac7.** controller.swift:1346,1980–1986,2131–2176 calls refreshUI and syncAppState. It assigns timeline, dictation and meeting data and maps participant names every refresh. library-read-cache.swift:98–110 already reuses SQL results by version and key. app-entry.swift:15–16 diverts speed mode. speed-walk.swift:260–268 prepares and refreshes before timing actions. Production launch impact needs measurement.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Fail unchanged and filters. Measure hidden launch separately. Introduce section keys and map reuse. Publish changed results with consistent pagination. Overlap only proven independent cold reads.

### Out of Scope
Leave recording and calendar functions to 007 and 008. Serialize all three edits to controller.swift.

### Files to Change
controller.swift refreshUI and syncAppState, library-read-cache.swift, new library-snapshot.swift and new LibraryRefresh tests.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/controller.swift
app/native/sources/native-app/library-read-cache.swift
app/scripts/speed/run.sh
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | LibraryRefresh.unchanged — Prime a version then call syncAppState ten times. Expect zero name maps and zero unchanged section assignments. Count setter attempts separately from observer calls. |
| REQ-002 | LibraryRefresh.filters — Change folder only. Require zero participant remaps and one fresh meeting section. Remove the version and verify real reads and fresh changed data. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | At least 10% lower affected navigation or first-page p95. Use fresh hidden processes with preseeded identical fixtures. Time process start through first usable rows and controls. Split fixture setup and LaunchProfiling library time. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. Pass the count checks and the shared preservation checks. Apply REQ-003 outside baseline spread.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Stale filters or mixed snapshots. See [rollback](plan.md#7-rollback-plan).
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

Inject slow old reads, missing versions, failures, empty pages and live additions. Verify selection and recording indicators.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

12–20 hours, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Needs measurement. Which refreshes run inside navigation rather than setup? The measured gate decides.
<!-- /ANCHOR:questions -->
