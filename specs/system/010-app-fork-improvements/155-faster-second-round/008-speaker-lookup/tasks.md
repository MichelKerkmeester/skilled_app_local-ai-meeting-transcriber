---
title: "Tasks: Find speakers sooner after Stop"
description: "Checks and tasks for speaker lookup."
trigger_phrases:
  - "speaker lookup tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Find speakers sooner after Stop

<!-- ANCHOR:notation -->
## Task Notation

Mark only verified tasks.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Fail SpeakerCost.sparse and SpeakerCost.imported against exhaustive lookup.
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 Freeze exact reference results and stage boundaries.
- [ ] T003 Build paired bounds and preserve original order.
- [ ] T004 Wire the two lookup policies separately.
- [ ] T005 Compare recovery, speaker transitions and summary inputs.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T006 Compare stop-local and imported formatting. Report both local and unmeasurable intervals.
- [ ] T007 Save parity evidence and stop milestones. Validate.
<!-- /ANCHOR:phase-3 -->

<!-- ANCHOR:completion -->
## Completion Criteria

Keep only with byte-identical input and a faster local path to finished notes.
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

- [ ] CHK-001 [P0] SpeakerCost.sparse demonstrates the original failure.
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] Verify rollback.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Compare every transcript byte and summary input.
- [ ] CHK-021 [P0] Retain paired readings.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] Verify isolation.
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Record unknowns.
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [ ] CHK-050 [P1] Link evidence.
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

Verified 0/5 P0 and 0/2 P1.
<!-- /ANCHOR:summary -->
