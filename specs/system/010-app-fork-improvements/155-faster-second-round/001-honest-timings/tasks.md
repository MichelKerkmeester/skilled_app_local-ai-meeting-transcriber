---
title: "Tasks: Prove a gain on a busy Mac"
description: "Checks and tasks for honest timings."
trigger_phrases:
  - "honest timings tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Prove a gain on a busy Mac

<!-- ANCHOR:notation -->
## Task Notation

Mark only verified tasks.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Fail SpeedProof.units on 30 drawn points or one profiled step. Save the original count. Fail receipt and compare separately. Left out, see [implementation summary](implementation-summary.md#left-out).
- [x] T008 Show that the old single-run reading cannot be trusted: one build gave chat page medians from 1,124 to 1,581 M (`L/live/spd1/aa-chat`).
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 Drive previews and verify geometry, commit and readiness generations.
- [ ] T003 Replace settle dependencies with acknowledgements. Separate profiling and timing.
- [ ] T004 Write and verify build metadata, environment and raw groups.
- [ ] T005 Add the paired comparison, replay controls and baseline scenario registry.
- [x] T009 Simpler method instead of T002 to T005: `run.sh pair`, three rounds of A, A and B side by side, one named budget step, counts and executable digests beside the readings (`app/scripts/speed/pair.py`).
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T006 Record controls, ten actions, widened actions and separate first visits.
- [ ] T007 Update README and report gaps. Validate.
- [x] T010 The same build against itself shows no difference (`L/live/spd1/aa-meet`, `aa-chat`).
- [x] T011 A planted slowdown is found in every round, at +490% and at +5% (`L/live/spd1/plant-meet`, `plant20-meet`).
- [x] T012 README section 6 and the gaps in the [implementation summary](implementation-summary.md).
<!-- /ANCHOR:phase-3 -->

<!-- ANCHOR:completion -->
## Completion Criteria

Publish controls and baseline gaps before product changes.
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

- [ ] CHK-001 [P0] SpeedProof.units demonstrates the original failure.
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] Verify rollback.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Reject wrong geometry and missing samples.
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
