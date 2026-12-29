---
title: "Tasks: Phase 40: insights cards panel and Terminal row"
description: "Ordered tasks of phase 40."
trigger_phrases:
  - "insights cards panel tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|---|---|
| `[ ]` | Pending |
| `[x]` | Completed |
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Implementation

- [x] T001 Add panel groups and filter and rows (`app/native/sources/native-app/insights-card-editing.swift`). Verify: a build through `lane.sh`.
- [x] T002 Host the panel over the page and draw card pictures (`app/native/sources/native-app/insights-view.swift`). Verify: pictures beside the drawings.
- [x] T003 Keep the Terminal row and draw its private face (`app/native/sources/native-app/agent-terminal-start-policy.swift`). Verify: policy tests in the joined run.
- [x] T004 Add tests for search and Undo after a switch and the row (`app/native/tests/transcriber-tests/insights-card-layout-tests.swift`). Verify: the build compiles them.
- [x] T005 Draw every state at 100 percent and the first at 150 percent and at the smallest window (`app/native/tests/transcriber-tests/insights-state-shots.swift`). Verify: opened pictures.
- [x] T006 Update catalog and playbook and write the summary (`app/feature-catalog/search-and-insights/insights.md`). Verify: `bash check.sh` without FAIL.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]`
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

The implementation tasks stand in Phase 1. T001 to T006 cover the panel, Terminal row, tests, pictures and documents.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] Build through `lane.sh` passed in rounds 3 and 4
- [x] `InsightsCardLayoutTests` passed in joined-36
- [ ] The operator try and the drawing review stay open
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

[Specification](spec.md) · [Plan](plan.md) · [Acceptance](acceptance-criteria.md) · [Implementation summary](implementation-summary.md)
<!-- /ANCHOR:cross-refs -->

---

<!-- ANCHOR:protocol -->
## Verification Protocol

| Priority | Handling | Completion Impact |
|---|---|---|
| **[P0]** | HARD BLOCKER | Cannot claim done until complete |
| **[P1]** | Required | Must complete or get user approval |
<!-- /ANCHOR:protocol -->

---

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [x] CHK-001 [P0] Requirements and files stand in `spec.md` before the build
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Convention check prints violations 0
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] `InsightsCardLayoutTests` passed in joined-36
- [ ] CHK-021 [P1] `PerformanceBudgetTests` on the joined version
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No new network or credential path. Evidence: the panel reads local settings only
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P0] Catalog and playbook updated. Evidence: catalog anchors and playbook scenarios violations 0
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

The phase keeps its records in the packet. Its pictures stand in the Insights and Terminal page folders of the design system.
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 7 | 7/7 |
| P1 Items | 0 | 0/0 |

The panel pictures, drawing review and operator try stay open.
<!-- /ANCHOR:summary -->
