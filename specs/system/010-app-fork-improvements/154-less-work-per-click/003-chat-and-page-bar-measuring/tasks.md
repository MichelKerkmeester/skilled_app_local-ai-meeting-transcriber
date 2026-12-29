---
title: "Tasks: Measure Chat and page bars once"
description: "Checks and tasks for chat and page bar measuring."
trigger_phrases:
  - "chat and page bar measuring tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Measure Chat and page bars once

<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry gate. Check each item against recorded evidence.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Fail pair on all three layouts and trace count publication. Verify the failure on unchanged code.
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 Cache intrinsic sizes and verify column rounding.
- [ ] T003 Reuse constrained heights and bar plans.
- [ ] T004 Move count reads to rows where the trace warrants it.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T005 Run the named suites and compare the hidden measurements. Record removals and remaining gaps.
- [ ] T006 Update the report, design records and packet. Validate the documents.
<!-- /ANCHOR:phase-3 -->

<!-- ANCHOR:completion -->
## Completion Criteria

Apply the keep rule in REQ-003.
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

- [ ] CHK-001 [P0] Save the initial BarMeasure.pair failure.
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] Review the file boundary and rollback.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Compare empty, single and odd grids, long labels, wrapped controls and narrow to wide changes.
- [ ] CHK-021 [P0] Attach both baseline and both candidate readings.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] Confirm zero visible windows and synthetic inputs only.
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Record the decision and the remaining uncertainty.
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [ ] CHK-050 [P1] Keep the evidence with the phase report.
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

P0 verified 0 of 5. P1 verified 0 of 2. No verification yet.
<!-- /ANCHOR:summary -->
