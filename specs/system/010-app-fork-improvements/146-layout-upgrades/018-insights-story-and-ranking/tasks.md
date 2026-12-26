---
title: "Tasks: Tell how meeting time changed and rank who you meet with"
description: "Ordered tasks for insights story and ranking."
trigger_phrases:
  - "insights story and ranking tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Tell how meeting time changed and rank who you meet with

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|--------|---------|
| `[ ]` | Pending |
| `[x]` | Completed |
| `[P]` | Parallelizable |
| `[B]` | Blocked |

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`. `T <Suite>` means `swift test --package-path app/native --filter <Suite>`. When `spec.md` declares a Watch Set, a `[x]` task appends `[VERIFIED_AT:<sha>]` naming the commit its Verify ran at, plus `:<digest12>` copied from the `expected_digest` detail EVIDENCE_STATE_FINGERPRINT prints with `--digests`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Write story and ranking figures with tests on invented data (`app/native/sources/native-app/insights-ranking.swift`). Verify: T InsightsRankingTests prints `issues 0`
- [x] T002 Add meeting seconds per day and earlier period and the ranking queries (`app/native/sources/transcriber-core/dictation-store.swift`). Verify: T InsightsRankingTests prints `issues 0`
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Build the line chart part (`app/native/sources/native-app/design-system/organisms/line-chart.swift`). Verify: T InsightsBklitChartTests prints `issues 0`
- [x] T004 Build the page bar and move the three actions to Actions only (`app/native/sources/native-app/insights-view.swift`). Verify: T InsightsBklitChartTests prints `issues 0`
- [x] T005 Add the story block with Fold (`app/native/sources/native-app/insights-view.swift`). Verify: T InsightsRankingTests prints `issues 0`
- [x] T006 Set figures and Daily activity as drawn (`app/native/sources/native-app/insights-view.swift`). Verify: T InsightsBklitChartTests prints `issues 0`
- [x] T007 Add the ranking card and the standard order (`app/native/sources/native-app/insights-layout.swift`). Verify: T InsightsCardLayoutTests prints `issues 0`
- [x] T008 Add the hidden Words per day card and set the streak colours (`app/native/sources/native-app/insights-view.swift`). Verify: T InsightsCardLayoutTests prints `issues 0`
- [x] T009 Build the ranking page and its links (`app/native/sources/native-app/insights-ranking-view.swift`). Verify: T InsightsRankingTests prints `issues 0`
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T010 Run the Insights and budget suites (`app/native/tests/transcriber-tests/insights-ranking-tests.swift`). Verify: T Insights prints `issues 0` and T PerformanceBudgetTests prints `issues 0`
- [x] T011 Draw and look at the states (`app/native/tests/transcriber-tests/insights-state-shots.swift`). Verify: the picture run writes one picture per state
- [x] T012 Update design system, catalog, playbook and changelog (`app/design-system/DESIGN.md`). Verify: `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [x] T013 Validate this phase (`specs/system/010-app-fork-improvements/146-layout-upgrades/018-insights-story-and-ranking/spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`
- [ ] T014 Run the drawing loop of the parent spec for `insights-1`, `insights-2`, `insights-3` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 018` prints `RESULT: PASSED`.
- [ ] T015 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining
- [ ] Manual verification passed
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->

---

## Verification Checklist

<!-- ANCHOR:protocol -->
## Verification Protocol

| Priority | Handling | Completion Impact |
|----------|----------|-------------------|
| **[P0]** | HARD BLOCKER | Cannot claim done until complete |
| **[P1]** | Required | Must complete OR get user approval |
| **[P2]** | Optional | Can defer with documented reason |
<!-- /ANCHOR:protocol -->

---

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [x] CHK-001 [P0] Requirements documented in spec.md
- [x] CHK-002 [P0] Technical approach defined in plan.md
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [x] CHK-011 [P0] The compile log holds no error
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] The Insights and budget suites print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the data of the app
- [x] CHK-022 [P1] Old card orders, empty periods, merged people and missing voice data are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No person or folder name reaches an export or a log
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|----------|-------|----------|
| P0 Items | 7 | 0/7 |
| P1 Items | 4 | 3/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-26, runs r018-repair1 to r018-repair3. The suites run on the joined version under the lane CODE-FIRST switch. CHK-040 stays open until the main session joins the changelog text from the handover. T014 stays open until an independent reviewer judges the pairs and the operator answers. T015 stays open until the main session joins the code skill text from the handover
<!-- /ANCHOR:summary -->

---
