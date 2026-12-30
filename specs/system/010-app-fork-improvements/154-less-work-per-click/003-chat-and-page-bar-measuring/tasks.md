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

Start after the timing gate.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Reproduce BarMeasure.pair or BarMeasure.counts on an affected path. Save counts before changing it.
  Proof: on the pre-repair code `runs/joined/joined-click-1/tests-0.log` failed 4 issues: the question grid asked its children 8 times across sizing and placing (not once each), the two-column layout asked 8 times, the page bar measured 16 widths (not the control and measure once each), and one new count redrew 0 history rows instead of only its own. The same tests pass in `runs/joined/joined-click-3/tests-0.log`.
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Cache intrinsic sizes and verify column rounding.
  Proof: `ChatQuestionGridLayout` in `chat-popover-metrics.swift` and `TranscriberPageBarLayout` in `page-bar.swift` cache intrinsic sizes in their `Layout.Cache`, reset by `updateCache`; the placement plan is recomputed from the cached intrinsics for the width it is given, with the existing half-point rounding rule kept. `BarMeasureTests` passes in `runs/joined/joined-click-3/tests-0.log`.
- [x] T003 Reuse constrained heights and bar plans.
  Proof: `ChatTwoColumnLayout` caches cell heights keyed by cell width, so a placing pass at the same cell width asks nothing again and a new width measures its own heights; the page bar caches the wrapped controls height per controls width, separate from the intrinsic widths. Four children are asked once each across sizing and placing in `runs/joined/joined-click-3/tests-0.log`.
- [x] T004 Move count reads to rows where the trace warrants it.
  Proof: in `chat-popover-chrome.swift` each history row host owns its chat's count in a per-host observable; the sidebar never reads the counts, equal counts publish nothing and cancelled reads publish nothing. One new count redrew exactly its row (0 sidebar passes, 1 row pass, fresh words drawn) in `runs/joined/joined-click-3/tests-0.log`; the existing selection test stays in the passing `ChatPageLayoutTests` suites of the same run.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T005 Compare suites and paired measurements. Record removals.
  Proof: 42 named suites, 821 tests, 0 issues in `runs/joined/joined-click-3/pool.log`. Paired chat-page instructions against the pre-repair base (`live/click/pair-chat/pair.json`, loads 23–65) show no difference (median +1.54%, control gaps to 4.34%); that step is bimodal in the 155 honest-timings record, so changes under about 13% cannot show there. The repairs stay on their counts (page bar 16 measures to 2, grid and two-column 8 child asks to 4). Nothing was taken out.
- [x] T006 Update report and design records. Validate.
  `implementation-summary.md` added; no visible part changed, so no design-system record moved (`page-bar.swift` keeps its public shape). Packet validation and `check.sh` run before the step commits land.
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

- [x] CHK-001 [P0] Save the initial pair or counts failure. Leave an unaffected path alone.
  `runs/joined/joined-click-1/tests-0.log` (4 issues on the pre-repair code); only the three layouts and the count ownership changed.
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Verify scope and rollback.
  Only `chat-popover-metrics.swift`, `chat-popover-chrome.swift`, `page-bar.swift` and the new tests changed for this step; each layout cache can be removed separately and the sidebar count state restored.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Check the [edge cases](spec.md#l2-edge-cases).
  Partly covered by the passing ChatPageLayout, ChatPopover and MeetingPage suites in `joined-click-3`; empty, single and odd grids, long labels and narrow-to-wide changes were not separately proven in this lane.
- [x] CHK-021 [P0] Attach both pairs.
  Before/after counter pair `runs/joined/joined-click-1/tests-0.log` against `runs/joined/joined-click-3/tests-0.log`, plus the instruction pair in `live/click/pair-chat/` with its A/A control rounds.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] Confirm zero visible windows and synthetic inputs only.
  Tests host offscreen windows only; no real library, window, pointer or keyboard was touched.
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Record gaps and decisions.
  AC-003 stays Unmet in `acceptance-criteria.md` (no 10% p95 fall measured), with the reason stated there.
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Link the evidence.
  Run names and the pair folder are named in `implementation-summary.md`.
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

P0 verified 4 of 5 (CHK-020 partly covered, left open). P1 verified 2 of 2. AC-001 and AC-002 are Met; AC-003 remains Unmet.
<!-- /ANCHOR:summary -->
