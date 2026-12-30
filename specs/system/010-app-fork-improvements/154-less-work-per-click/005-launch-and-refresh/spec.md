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
| **Status** | In Progress |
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

After the combined gate, open only for a missed navigation budget with refresh cost, or if duplicate derivation or serial independent reads take at least 10% of hidden first-page time. Require the work in the measured interval. May overlap 003 and 004. See [shared gates](../spec.md#shared-gates).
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

**29 December change.** Keep the nine read slots and guarded folder reconciliation. Target remaining derivation and the first uncached reads.

**Proven.** K reports 8.4 M instructions per unchanged refresh against 9.2 M stored. Meetings, folder, Back and Chat each call sync once. A zero new-connection count allows statements on a kept handle. No production launch time follows from these readings.

```text
$ sed -n '2123p' app/native/sources/native-app/controller.swift
        appState.meetingPeopleByMeeting = appState.browserPeople.mapValues { $0.map(\.displayName) }
```

**Source at 5c8ea36bc.** controller.swift:1929–1935,2080–2154 maps people, sorts folders, guards page reconciliation and may fetch the selected record separately. library-read-cache.swift:25–48,98–111 already keys nine slots. Navigation enters sync directly (controller.swift:7443,7467,7498,7598). LaunchProfiling covers database and library in start (1052–1069,1278). app-entry.swift:15–17 bypasses normal start. speed-walk.swift:285–301,329–401 seeds, opens, primes and syncs before the walk.

**Needs measurement.** Distinguish assignments from actual observer invalidations. Time first visits per destination separately from repeated switches. **Estimate** 5–15% where refresh contributes, 12–20 hours, medium risk.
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
| REQ-001 | LibraryRefresh.unchanged: Prime a version then call syncAppState ten times. Require zero remaps and unchanged section assignments, retaining one refresh per navigation. Mutate a section directly and require restoration on a hit. |
| REQ-002 | LibraryRefresh.filters: Change only selectedFolderID. Require one recentMeetings miss, no participant remap and unchanged all-folder results. Remove the version and verify fresh reads and results. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | At least 10% lower targeted navigation or hidden first-page p95. Use fresh processes and identical preseeded fixtures. Report process start to controls and rows, first visits and warm navigation separately. Exclude fixture creation. |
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
Record p95 and worst.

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

No owner decision. Use the measured gate.
<!-- /ANCHOR:questions -->
