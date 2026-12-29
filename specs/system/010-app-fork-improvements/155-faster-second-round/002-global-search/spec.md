---
title: "Feature Specification: Start transcript search with the first letter"
description: "A finished search can sit behind a fifth of a second of deliberate waiting."
trigger_phrases:
  - "global search spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Start transcript search with the first letter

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
| **Phase** | 2 of 10 |
| **Predecessor** | 001-honest-timings |
| **Successor** | 003-meetings-shell |
| **Handoff Criteria** | Keep only a faster complete panel with identical ranked results. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After 001, measure from an edit in the hidden global panel. Open if the wait appears. Cancel if a newer implementation already removed it. See the [common rules and sources](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
A finished search can sit behind a fifth of a second of deliberate waiting.

### Purpose
Start useful work immediately. Let a newer query replace an obsolete one.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** K:38–40 reports 3.1 M against 3.5 M stored and no main-thread searches. performance-budget-tests.swift:580–594 calls the worker six times directly. No panel elapsed result follows.

```text
$ sed -n '206p' app/native/sources/native-app/global-search-panel.swift
            if debounce { try await Task.sleep(for: .milliseconds(200)) }
```

**Proven.** global-search-panel.swift:791–808 takes a change token and requests a typed refresh. Both People and results sleep for 200 ms (138–151,178–209). The flag also controls earlier rows, selection and typedAnswers (242–264). Passing false changes behaviour. global-search-worker.swift:101–148 validates Chat. In core/global-search-index.swift:348–375,391–449, cancellation between rows or batches cannot interrupt a running sort.

**Estimate.** 150–200 ms sooner on an isolated local query. Busy queues and misses need measurement.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Typed global search, including People, page counts and interrupted full-text reads.

### Out of Scope
Leave Meetings title filtering to 154/002, Calendar to 152 and trigger SQL to 004.

### Files to Change
global-search-panel.swift, global-search-worker.swift, read loops in core/global-search-index.swift, new SpeedGlobalSearch scenario and SearchStart tests.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/global-search-panel.swift
app/native/sources/native-app/global-search-worker.swift
app/native/sources/transcriber-core/global-search-index.swift
app/native/sources/transcriber-core/global-search-service.swift
app/native/tests/transcriber-tests/global-search-presentation-tests.swift
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | SearchStart.immediate: Inject a suspended worker and a counted delay hook. One typed request per mode must enter the free worker with zero scheduled delays. On six changes during a held read, run only the first and newest. |
| REQ-002 | SearchStart.interrupt: Cancel a broad MATCH during its first SQLite step. Require one cancellation, zero partial pages or errors and zero installed callbacks afterwards. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | global-panel: Require ≥40% and ≥100 ms lower edit-to-correct-page p95 on the standard fixture. No later counts, People or burst completion. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. A fast clear cannot resurrect old rows or navigate to obsolete evidence.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Dropping the delay alone can queue expensive prefix queries. See [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
Count new SQL starts and CPU for both one-letter and burst cases.

### Security
Keep deletion checks, hidden sources, privacy transitions and suppressed snippets intact.

### Reliability
Retain typed best match, live selection, paging and focus.
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

Empty, accented, common-prefix, transcript-only and no-hit queries. Change the library and sort mid-read. Cancel on close.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Estimate 2 days, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

No owner choice. Keep the existing loading indicator policy. Only query scheduling changes.
<!-- /ANCHOR:questions -->
