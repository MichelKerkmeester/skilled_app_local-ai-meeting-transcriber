---
title: "Tasks: Settings in cards grouped by when they apply"
description: "Tasks for the regrouped settings page."
trigger_phrases:
  - "settings grouped cards tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Settings in cards grouped by when they apply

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
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Write the inventory test of rows per pane on today’s code (`app/native/tests/transcriber-tests/settings-grouped-cards-tests.swift`). Verify: it prints `issues 0` before any move. [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:de7f7ae84fa3]
- [x] T002 Measure the resize step of a settings pane (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`. [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:afc4ead94334]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Add the indented row and the card menu width (`app/native/sources/native-app/design-system/organisms/setting-row.swift`). Verify: the suite prints `issues 0`. [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:b068f1f14b98]
- [x] T004 Add the Notifications, Calendar and Privacy panes (`app/native/sources/native-app/settings-page.swift`). Verify: the settings window suite prints `issues 0`. [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:8a414f0abbcb]
- [x] T005 Regroup the Meetings pane and move its rows out (`app/native/sources/native-app/settings-view.swift`). Verify: the inventory test prints `issues 0`. [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:5c956195fd71]
- [x] T006 Regroup Dictation, General, Appearance and Experimental (`app/native/sources/native-app/settings-view.swift`). Verify: the inventory test prints `issues 0`. [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:589b19fd24d8]
- [x] T007 Move the search index and the callers (`app/native/sources/native-app/settings-section-list.swift`). Verify: the index suite prints `issues 0`. [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:94f7a6c1a48c]
- [x] T008 Move the search field to the list and make the narrow header a menu (`app/native/sources/native-app/settings-page.swift`). Verify: the settings window suite prints `issues 0`. [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:f40867c5e9f2]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T009 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/settings-grouped-cards-tests.swift`). Verify: the suite prints `issues 0`. [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:4f44c0a81237]
- [x] T010 Check keys, VoiceOver and Reduce Motion (`app/native/tests/transcriber-tests/settings-grouped-cards-tests.swift`). Verify: the suite prints `issues 0`. [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:1c2c20951f5f]
- [x] T011 Measure performance again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no number is above the one from setup beyond its noise. [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:eb1db66a61f1]
- [x] T012 Add the pictures and look at each (`app/native/tests/transcriber-tests/settings-state-shots.swift`). Verify: one picture per listed state. [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:7b0b45dd9b69]
- [x] T013 Update documents and changelog (`app/changelog/`). Verify: all checkers print `violations=0`. [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:d9874200d0d0]
- [x] T014 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:78d807db8b74]
- [ ] T015 Ask the operator to try the installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T016 Run the drawing loop of the parent spec for `settings-1` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 023` prints `RESULT: PASSED`.
- [x] T017 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:ad754075ac21]
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining Proof: no task line carries [B]. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:6449c3525e9a]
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

- [x] CHK-001 [P0] Requirements documented in spec.md [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:6b81ec863404]
- [x] CHK-002 [P0] Technical approach defined in plan.md [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:d316328cc723]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0` [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:cc49e66790fc]
- [x] CHK-011 [P0] The compile log holds no error [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:127793430ae0]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:ffd352dc97ec]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] The `Settings` and `PerformanceBudgetTests` suites print `issues 0` [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:ce92f719831e]
- [x] CHK-021 [P0] Tests use a store of their own, never the settings or the library of the app [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:e73ce7820646]
- [x] CHK-022 [P1] A disabled child, a missing permission, Privacy mode and an unbundled Cotypist are tested Proof: SettingsGroupedCardsTests passed in joined-36 (tests-66.log rc=0), test "Dependent rows stay visible, indented and disabled under their switch" (settings-grouped-cards-tests.swift:176) passed in joined-36. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:de0c7b113602]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] API keys stay in their present secure fields and no key is written to a log [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:aca39e339db4]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:8e24a3f172e3]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree [VERIFIED_AT:8e68d3f413acb781f72fd42e768162a4b3dda897:7ea6e5a38791]
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 7 | 7/7 |
| P1 Items | 4 | 4/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28 paperwork pass against joined-36 and the current tree
<!-- /ANCHOR:summary -->
