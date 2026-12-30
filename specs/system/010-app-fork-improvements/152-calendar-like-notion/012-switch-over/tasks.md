---
title: "Tasks: Switch over, tests and docs"
description: "Make the new page the page, remove the old one, prove nothing was lost"
trigger_phrases:
  - "calendar switch over tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Switch over, tests and docs

<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry condition. Check each item against recorded evidence.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Walk the function list.
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 Switch on and remove the old views. — Half done 2026-12-30 (order-3 round): the switch
  is on. `CalendarScreenPreference.isOn()` in `app/native/sources/native-app/calendar-screen-seams.swift`
  now reads `store.object(forKey: key) == nil || store.bool(forKey: key)`, so an unset key means
  on and a stored choice is honoured either way; going back stays one defaults command. The old
  views are NOT removed, so this task stays open.
- [ ] T003 Update the documents and pictures.
- [ ] T004 Run the full tests and checks.
- [ ] T005 List what only the owner can judge.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T006 Run the named checks and record proof and gaps.
- [ ] T007 Write the implementation summary and validate this folder.
<!-- /ANCHOR:phase-3 -->

<!-- ANCHOR:completion -->
## Completion Criteria

Every P0 requirement is Met or the gap is recorded and accepted by the owner.
<!-- /ANCHOR:completion -->

<!-- ANCHOR:cross-refs -->
## Cross-References

[Requirements](spec.md) · [Plan](plan.md) · [Acceptance](acceptance-criteria.md)

## Verification Checklist
<!-- /ANCHOR:cross-refs -->

<!-- ANCHOR:protocol -->
## Verification Protocol

Use the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:protocol -->

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [ ] CHK-001 [P0] Record that the entry condition holds.
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] Only the named files changed, or the extra one is reported.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Every requirement has its proof.
- [ ] CHK-021 [P0] Name the tests that did not run.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] Invented data and fakes only; no real account, calendar or library.
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Design records of changed parts are updated in the same commit.
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [ ] CHK-050 [P1] Keep evidence names in the implementation summary.
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

2026-12-30 (order-3 round): the default-on switch is built and proven by
`CalendarScreenFrameTests.preferenceThreeCases` (unset, true, false), passed in run
`joined-calnew-10` (build `calnew/10-build` at `08ee14366`, 61 suites `RESULT PASSED`); the old
page stays in the code and its tests and pictures name `usesCalendarScreen = false` themselves.
Nothing else of this phase is done: no view is removed, no document or picture list is updated
(the design-system folder and the root README still present the old page — T003), no full run.
<!-- /ANCHOR:summary -->
