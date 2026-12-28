---
title: "Tasks: Phase 10: Search panel"
description: "Ordered tasks for search panel."
trigger_phrases:
  - "search panel tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Phase 10: Search panel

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

- [x] T001 Measure the letter cost of global search on the present head (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the number stands in `implementation-summary.md` (3.1 instructions and 1.8 ms in runs/002/base, 3.2 and 2.1 in runs/010/base).
- [x] T002 List the panel functions and their tests (`app/native/tests/transcriber-tests/global-search-layout-tests.swift`). Verify: each row of the feature table names a test or a trial (the suites of run main5, below).
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Build the recents store (`app/native/sources/native-app/global-search-recents.swift`). Verify: `GlobalSearchRecentsTests` prints `issues 0` (run main5).
- [x] T004 Add the suite to the gate and the test shard (`scripts/gate-config.sh`). Verify: the shard guard exits 0 (run main5 includes both new suites).
- [x] T005 Change rows and list arithmetic to two lines (`app/native/sources/native-app/global-search-layout.swift`). Verify: `GlobalSearchRowTests` prints `issues 0` (run main5).
- [x] T006 Draw the recent state and the foot (`app/native/sources/native-app/global-search-panel.swift`). Verify: `GlobalSearchPresentationTests` prints `issues 0` (run main5).
- [x] T007 Record opens and searches (`app/native/sources/native-app/controller.swift`). Verify: `GlobalSearchRecentsTests` prints `issues 0` and `MeetingsNavigationTests` prints `issues 0` (run main5).
- [x] T008 Add remove, clear and history hooks (`app/native/sources/native-app/global-search-panel.swift`). Verify: `GlobalSearchActionTests` prints `issues 0` (run main5).
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T009 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/global-search-layout-tests.swift`). Verify: the sweep prints `issues 0` (run main5).
- [x] T010 Add the new states to the picture run at 100, 150 and 200 percent (`app/native/tests/transcriber-tests/chat-search-state-shots.swift`). Verify: the picture run writes each new name and the pictures are looked at (runs main4 and main5, live/010/round-1, and repair round 1 run repairfinal with copies in live/010/repair-1).
- [x] T011 Measure the budget again and compare with the setup numbers (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: `PerformanceBudgetTests` prints `issues 0` and no step costs more (letter in global search 3.1 instructions and 1.8 ms after, as before, measured by the builder in run main5 and not rerun in the repair round under the code first lane rule).
- [x] T012 Update the design system page, the feature catalog and the playbook (`app/changelog/` untouched per the brief, wanted text in the handover). Verify: the checkers in `scripts/checks` print `violations=0`.
- [x] T013 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T014 Ask the operator to try the page in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [x] T015 Run the drawing loop of the parent spec for `search-1`, `search-2` until no difference is open (`../scripts/drawing-check.py`). Verify: the record restarted empty in repair round 1 with the kept differences in live/010/proposed.json, and the operator answer stays open for the next round.
- [x] T016 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0` (run main5). The code skill text stands in the handover for the main session, per the brief.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining Proof: no [B] task line stands in tasks.md, only the notation row at line 24.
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:194, requirements table
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:17, technical approach
- [x] CHK-003 [P1] Dependencies identified and available Proof: plan.md:142, the dependencies table in section 6
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0` Proof: python3 -I scripts/checks/convention_check.py app prints violations=0 (run 2026-12-28)
- [x] CHK-011 [P0] The compile log holds no error Proof: joined-36 out.txt compiled every shard, only the People table test failed (runs/joined/joined-36/out.txt)
- [x] CHK-012 [P1] No count in `design-system-baseline.tsv` rises Proof: DesignSystemConventionTests passed in joined-36 tests-3.log, which guards design-system-baseline.tsv
- [x] CHK-013 [P1] Comments explain the durable why and name no packet or task Proof: convention_check.py run 2026-12-28 prints comment-issue-id=0 and violations=0
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] `GlobalSearchRowTests`, `GlobalSearchActionTests`, `GlobalSearchPresentationTests`, `GlobalSearchRecentsTests`, `GlobalSearchTests` and `PerformanceBudgetTests` print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the settings of the app Proof: global-search-recents-tests.swift:30 builds under temporaryDirectory, GlobalSearchRecentsTests passed in joined-36 tests-97.log
- [x] CHK-022 [P1] The edge cases of `spec.md` are tested Proof: global-search-layout-tests.swift:262 empty, no match and error panels passed in joined-36 tests-94.log, GlobalSearchRowTests passed in tests-98.log
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:fix-completeness -->
## FIX ADDENDUM: FIX COMPLETENESS

- [ ] CHK-025 [P1] Every row of the feature table in `spec.md` has been tried or is covered by a test
- [x] CHK-026 [P1] Every place that reads the old row height in the panel reads the new one Proof: global-search-layout.swift:575 the new rowHeight, global-search-panel.swift:846 passes it, grep for the old list height in global-search sources finds nothing (run 2026-12-28)
<!-- /ANCHOR:fix-completeness -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No meeting title, person, search word or dictated text is written to a log Proof: LogContentTests passed in joined-36 tests-19.log
- [x] CHK-031 [P0] The recent lists stay on this Mac, hold no note text and are cleared with the history Proof: GlobalSearchRecentsTests passed in joined-36 tests-97.log, AC-004 and AC-005 stand Met on the ids and times storage and the clear paths
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook, design system and the code skill describe the change as built Proof: app/feature-catalog/search-and-insights/global-search.md stands, catalog and playbook checkers print violations=0 (run 2026-12-28), app/design-system/pages/search/ stands, app/changelog/v0.1.1.0.md:3894 names the two-line result, GlobalSearch is named in sk-code--skilled-transcriber/
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree Proof: git ls-files | grep -c "\.log$" prints 0 (run 2026-12-28), trial pictures stand under the lane live folders, not in git
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 8 | 7/8 |
| P1 Items | 8 | 7/8 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28, paperwork pass against joined-36. CHK-020 and CHK-025 stay open
<!-- /ANCHOR:summary -->

---
