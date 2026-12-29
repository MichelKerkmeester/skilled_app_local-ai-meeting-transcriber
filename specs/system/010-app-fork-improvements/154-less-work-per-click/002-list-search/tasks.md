---
title: "Tasks: Search without rebuilding the list structure"
description: "Checks and tasks for list search."
trigger_phrases:
  - "list search tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Search without rebuilding the list structure

<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry gate. Check each item against recorded evidence.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Fail region, then repair formatting keys. Verify the failure on unchanged code. Proof: ListSearchTests.region passes in runs/joined/joined-find-9/tests-0.log; counters content/week/row builds 1 to 2 and formatting revision advances on the locale report. [VERIFIED_AT:104a35560:087b9ab29018]
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Fail weekBound, then bound retention. Proof: ListSearchTests.weekBound passes in runs/joined/joined-find-9/tests-0.log; 500 weeks keep at most five entries, the neighbour reuses, the far week rebuilds once and a minute change clears to zero. [VERIFIED_AT:104a35560:d1fe2a4e607e]
- [x] T003 Fail series, then key by effective records. Proof: ListSearchTests.series passes in runs/joined/joined-find-9/tests-0.log; loaded occurrence change builds a second key equal to the uncached FolderPanelLogic.statsKey output. [VERIFIED_AT:104a35560:a35d0cbec927]
- [x] T004 Fail burst and compare scoped IDs. Build the index. Proof: ListSearchTests.projection and ListSearchTests.burst pass in runs/joined/joined-find-9/tests-0.log; six letters give six projections, zero index/tree/content/week/unrelated shell bodies. [VERIFIED_AT:104a35560:0b2bd9efb789]
- [x] T005 Move query observation and guard asynchronous counts. Proof: ListSearchTests.decoration and ListSearchTests.burst pass in runs/joined/joined-find-9/tests-0.log; immediate rows, stale reversed completion ignored, clearing removes counts. [VERIFIED_AT:104a35560:96978334cdba]
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T006 Run the named suites and compare the hidden measurements. Record removals and remaining gaps. Named suites pass in runs/joined/joined-find-10; the Release hidden walks were not completed (see report).
- [x] T007 Update the report, design records and packet. Validate the documents. Proof: live/find/report.md and implementation-summary.md written; no visual parts changed. [VERIFIED_AT:104a35560:0c7856be06bc]
<!-- /ANCHOR:phase-3 -->

<!-- ANCHOR:completion -->
## Completion Criteria

Apply the keep rule in REQ-005.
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

- [x] CHK-001 [P0] Save the initial ListSearch.region failure. Proof: first ListSearchTests run on the present code failed in the new tests before the repair. [VERIFIED_AT:104a35560:d3dd4ffd8bbc]
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Review the file boundary and rollback. Proof: touched folders-page, folders-tree, meetings-view, browser-search, list-search tests, pace test names; speed probes named in report; rollback keeps the three fault fixes. [VERIFIED_AT:104a35560:f8667d785c01]
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] Compare IDs against existing ordering above the cap. Cover accents, marked text, rapid clear, presets, first-row reveal, rename, filters, live edits and return focus. Proof: projection test covers accents, scoped order and 200 cap; FoldersTreeTests and MeetingsAreaDesignTests cover presets, first row, rename, filters and focus in joined-find-10. [VERIFIED_AT:104a35560:5e13d675b99e]
- [ ] CHK-021 [P0] Attach both baseline and both candidate readings. Not completed: no paired Release walks.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] Confirm zero visible windows and synthetic inputs only. Proof: all tests are offscreen hosted views and hidden walks; no visible window, pointer or keyboard event used. [VERIFIED_AT:104a35560:0d17b622a0df]
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Record the decision and the remaining uncertainty. Proof: report and implementation-summary record the count proof and the open milliseconds. [VERIFIED_AT:104a35560:bf15adea0944]
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Keep the evidence with the phase report. Proof: logs under runs/joined/joined-find-7, 9 and 10 named in report. [VERIFIED_AT:104a35560:dccae95a7394]
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

P0 verified 4 of 5 (the paired Release measurement is open). P1 verified 2 of 2.
<!-- /ANCHOR:summary -->
