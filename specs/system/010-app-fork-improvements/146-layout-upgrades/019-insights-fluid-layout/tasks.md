---
title: "Tasks: Let every Insights card follow the window width"
description: "Ordered tasks for insights fluid layout."
trigger_phrases:
  - "insights fluid layout tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Let every Insights card follow the window width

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

- [ ] T001 Write column rule and packing tests (`app/native/tests/transcriber-tests/insights-card-layout-tests.swift`). Verify: T InsightsCardLayoutTests fails on the new cases only
- [ ] T002 Note the resize cost before the change (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: T PerformanceBudgetTests prints `issues 0`
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Pack cards with spans into one to three columns (`app/native/sources/native-app/insights-layout.swift`). Verify: T InsightsCardLayoutTests prints `issues 0` Proof: InsightsCardLayoutTests passed in joined-36 tests-118.log, insights-layout.swift packing stands
- [x] T004 Place spans and drop marks (`app/native/sources/native-app/insights-card-editing.swift`). Verify: T InsightsCardLayoutTests prints `issues 0` Proof: InsightsCardLayoutTests passed in joined-36 tests-118.log, insights-card-editing.swift stands
- [x] T005 Set column count, figure and chart folding (`app/native/sources/native-app/insights-view.swift`). Verify: T InsightsLayoutTests prints `issues 0` Proof: InsightsLayoutTests passed in joined-36 tests-119.log, insights-view.swift column count stands
- [x] T006 Set the folding of the ranking page (`app/native/sources/native-app/insights-ranking-view.swift`). Verify: T InsightsLayoutTests prints `issues 0` Proof: InsightsLayoutTests passed in joined-36 tests-119.log, insights-ranking-view.swift folding stands
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T007 Sweep widths and zooms and run the budget (`app/native/tests/transcriber-tests/insights-layout-tests.swift`). Verify: T Insights prints `issues 0` and T PerformanceBudgetTests prints `issues 0`
- [x] T008 Draw the named widths and compare 1000 and 1920 with the drawings (`app/native/tests/transcriber-tests/insights-state-shots.swift`). Verify: the picture run writes the pictures [VERIFIED_AT:c5ad41c657b720d95718f885547638066f93378d:5989d81dc9f7]
- [x] T009 Update design system, catalog, playbook and changelog (`app/design-system/README.md`). Verify: `python3 scripts/checks/convention_check.py app` prints `violations=0` [VERIFIED_AT:c5ad41c657b720d95718f885547638066f93378d:ca372ebb7065]
- [x] T010 Validate this phase (`specs/system/010-app-fork-improvements/146-layout-upgrades/019-insights-fluid-layout/spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED` [VERIFIED_AT:c5ad41c657b720d95718f885547638066f93378d:703ac90d79e3]
- [ ] T011 Run the drawing loop of the parent spec for `insights-4`, `insights-5` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 019` prints `RESULT: PASSED`.
- [x] T012 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. Proof: DesignSystemManifestTests passed in joined-36 tests-4.log, DesignSystemCatalogTests passed in joined-36 tests-1.log
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining [VERIFIED_AT:c5ad41c657b720d95718f885547638066f93378d:dfdf9422c311]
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:187, requirements table
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:17, technical approach
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0` [VERIFIED_AT:c5ad41c657b720d95718f885547638066f93378d:cc49e66790fc]
- [x] CHK-011 [P0] The compile log holds no error [VERIFIED_AT:c5ad41c657b720d95718f885547638066f93378d:127793430ae0]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task [VERIFIED_AT:c5ad41c657b720d95718f885547638066f93378d:ffd352dc97ec]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The Insights layout, card layout and budget suites print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the data of the app [VERIFIED_AT:c5ad41c657b720d95718f885547638066f93378d:0e0ec64429c7]
- [x] CHK-022 [P1] Hidden cards, zoom 200 percent and scales 1.02 and 1.12 are tested Proof: insights-layout-tests.swift:441 zoom and scale columns and :137 hidden cards passed in joined-36 tests-119.log
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No figure or name is written to a log [VERIFIED_AT:c5ad41c657b720d95718f885547638066f93378d:02a9e9016e48]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built [VERIFIED_AT:c5ad41c657b720d95718f885547638066f93378d:8e24a3f172e3]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree [VERIFIED_AT:c5ad41c657b720d95718f885547638066f93378d:7ea6e5a38791]
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|----------|-------|----------|
| P0 Items | 7 | 6/7 |
| P1 Items | 4 | 4/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28, paperwork pass against joined-36. CHK-020 stays open (budget suite failed in joined-36-speed)
<!-- /ANCHOR:summary -->

---
