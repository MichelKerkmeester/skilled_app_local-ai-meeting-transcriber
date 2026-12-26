---
title: "Tasks: Phase 1: shared-page-parts"
description: "Ordered tasks of phase 1, all open."
trigger_phrases:
  - "shared page parts tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Phase 1: shared-page-parts

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|---|---|
| `[ ]` | Pending |
| `[x]` | Completed |
| `[P]` | Parallelizable |
| `[B]` | Blocked |

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`. When `spec.md` declares a Watch Set, a `[x]` task appends `[VERIFIED_AT:<sha>]` naming the commit its Verify ran at, plus `:<digest12>` copied from the `expected_digest` detail EVIDENCE_STATE_FINGERPRINT prints with `--digests`.

`F <Suite>` in a Verify line means the filtered test command of `app/maintenance/README.md`, section 3, with that suite as the filter.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Measure the budget and take pictures of one list and one table (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`.
- [x] T002 List the callers of the plate and highlight (`app/native/sources/native-app/design-system/molecules/list-row.swift`). Verify: the list stands in `implementation-summary.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Drop the highlight from the selection plate (`app/native/sources/native-app/design-system/molecules/list-row.swift`). Verify: `F DesignSystemMoleculeTests` prints `issues 0`.
- [x] T004 Add the named page bar height (`app/native/sources/native-app/design-system/tokens/page-grid.swift`). Verify: `F SizeLadderTests` prints `issues 0`.
- [x] T005 Build the page bar (`app/native/sources/native-app/design-system/molecules/page-bar.swift`). Verify: `F DesignSystemMoleculeTests` prints `issues 0`.
- [x] T006 Add the facts slot and the tab form of the bar (`app/native/sources/native-app/design-system/molecules/section-header.swift`). Verify: `F DesignSystemMoleculeTests` prints `issues 0`.
- [x] T007 Build the detail pane (`app/native/sources/native-app/design-system/organisms/detail-pane.swift`). Verify: `F DesignSystemOrganismTests` prints `issues 0`.
- [x] T008 Show the parts and add their entries (`app/native/sources/native-app/design-system/components-screen.swift`). Verify: `F DesignSystemManifestTests` and `F DesignSystemCatalogTests` print `issues 0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T009 Run the page suites and the budget again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: `issues 0` and no step costs more than in T001.
- [x] T010 Draw the pictures of the states at 100, 150 and 200 percent (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: every state has a picture and nothing is cut.
- [x] T011 Update documents and changelog (`app/design-system/README.md`). Verify: all checkers print `violations=0`.
- [x] T012 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T013 Hand the comparison of the parts to the first page phase (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 001` exits 0.
- [x] T014 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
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
|---|---|---|
| **[P0]** | HARD BLOCKER | Cannot claim done until complete |
| **[P1]** | Required | Must complete OR get user approval |
| **[P2]** | Optional | Can defer with documented reason |
<!-- /ANCHOR:protocol -->

---

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [x] CHK-001 [P0] Requirements documented in spec.md
- [x] CHK-002 [P0] Technical approach defined in plan.md
- [x] CHK-003 [P1] The callers of the plate are listed
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 -I scripts/checks/convention_check.py app` prints `violations=0`
- [x] CHK-011 [P0] The compile log holds no error
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] The design system, list and performance suites print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the settings of the app
- [x] CHK-022 [P1] The edge cases of `spec.md` are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No meeting title or person is written to a log
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, feature catalog, playbook and design system describe the change as built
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
|---|---|---|
| P0 Items | 7 | 7/7 |
| P1 Items | 5 | 5/5 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-26, open is the try by hand
<!-- /ANCHOR:summary -->
