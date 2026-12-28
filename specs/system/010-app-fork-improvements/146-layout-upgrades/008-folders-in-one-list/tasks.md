---
title: "Tasks: Phase 8: Folders in one list"
description: "Ordered tasks for folders in one list."
trigger_phrases:
  - "folders in one list tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Phase 8: Folders in one list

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

- [x] T001 Confirm phases 030 and 003 are built with the open count and the guarded tick (`app/native/sources/native-app/meetings-list-layout.swift`). Verify: `git log` shows both phases and the names are written in `plan.md`. Proof: plan.md:43 names phases 030 and 003 with the open count and guarded tick, git log shows both phase summaries (029646717 and f9fe9e942)
- [ ] T002 Measure the cost of opening a folder, a letter in the list search and a list scroll on the present head (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

The code of T003 to T011 and T013 is written and builds. The boxes stay open because each Verify line needs a test run and none ran.

- [x] T003 Extend the list rows with meetings, the more row and search opening (`app/native/sources/native-app/meetings-list-layout.swift`). Verify: `FolderBrowserTests` prints `issues 0`. Proof: FolderBrowserTests passed in joined-36 tests-72.log
- [x] T004 Add the page state, the history and the ways in (`app/native/sources/native-app/controller.swift`). Verify: `MeetingsNavigationTests` prints `issues 0`. Proof: MeetingsNavigationTests passed in joined-36 tests-51.log
- [x] T005 Build the tree row with guide lines and the columns (`app/native/sources/native-app/design-system/organisms/meetings-folder-browser.swift`). Verify: the design system suites print `issues 0`. Proof: DesignSystemOrganismTests passed in joined-36 tests-6.log and DesignSystemMoleculeTests in tests-5.log, meetings-folder-browser.swift stands
- [x] T006 Build the Folders page with search row and keys (`app/native/sources/native-app/folders-page.swift`). Verify: `FolderBrowserTests` prints `issues 0`. Proof: FolderBrowserTests passed in joined-36 tests-72.log, folders-page.swift stands
- [ ] T007 Add the entry All folders (`app/native/sources/native-app/meetings-view.swift`). Verify: `MergedMeetingsBrowserTests` prints `issues 0`. Superseded by 037-meetings-one-view.
- [x] T008 Open the page from a sidebar folder (`app/native/sources/native-app/design-system/organisms/sidebar-view.swift`). Verify: the sidebar suites print `issues 0`. Proof: SidebarSectionTests passed in joined-36 tests-86.log, SidebarShortcutTests in tests-87.log and SidebarTreeAndRailTests in tests-89.log
- [x] T009 Draw the preview with ticking and the Open meeting button (`app/native/sources/native-app/folders-page.swift`). Verify: the store tests print `issues 0`. Proof: FolderBrowserTests passed in joined-36 tests-72.log, FolderMeetingRowsStoreTests passed in tests-75.log, meetings-task-tick.swift:22 guarded write
- [x] T010 Fold the columns in narrow windows (`app/native/sources/native-app/folders-page.swift`). Verify: the width sweep prints `issues 0`. Proof: FolderBrowserTests passed in joined-36 tests-72.log (width sweep in the suite)
- [x] T011 Carry the present drag and drop onto the Folders page (`app/native/sources/native-app/folders-page.swift`). Verify: `FolderMenuTests` prints `issues 0`. Proof: FolderMenuTests passed in joined-36 tests-76.log
- [x] T012 Test every row of the function table while the old views stand (`app/native/tests/transcriber-tests/meetings-folder-browser-tests.swift`). Verify: each row names a passing test or trial. Proof: the Feature Table Map in implementation-summary.md names a passing test for every row, proof suite run in runs/joined/joined-mtg-proof2
- [x] T013 Last step: remove the three views, their code, tests and design entries in one commit and read old stored values as no pick (`app/native/sources/native-app/meetings-view.swift`). Verify: the build passes, the suites print `issues 0` and a search of each removed name finds nothing. Proof: tile-grid.swift and the columns-browser, folder-tile and tile-grid design folders are gone, grep -rnw TranscriberBrowserColumns finds nothing (run 2026-12-28), FolderBrowserTests passed in joined-36 tests-72.log and joined-36 compiled every shard
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T014 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/meetings-folder-browser-tests.swift`). Verify: `FolderBrowserTests` prints `issues 0`. Proof: FolderBrowserTests passed in joined-36 tests-72.log
- [x] T015 Add the new states to the picture run at 100, 150 and 200 percent (`app/native/tests/transcriber-tests/meetings-state-shots.swift`). Verify: the picture run writes each new name and the pictures are looked at. Proof: ScreenshotPictureHostTests passed in joined-36 tests-59.log, state pictures stand in app/design-system/pages/meetings/screenshots/
- [ ] T016 Measure the budget again and compare with the setup numbers (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: `PerformanceBudgetTests` prints `issues 0` and no step costs more.
- [x] T017 Update the design system page, the feature catalog, the playbook and the pending changelog (`app/changelog/`). Verify: the checkers in `scripts/checks` print `violations=0`. Proof: check_catalog_anchors.py, check_playbook_scenarios.py and convention_check.py print violations=0 (run 2026-12-28), app/feature-catalog/meetings-library/folder-browser.md stands
- [x] T018 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. Proof: bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh specs/system/010-app-fork-improvements/146-layout-upgrades/008-folders-in-one-list --strict --quiet prints RESULT: PASSED (2026-12-28, after repair-derived)
- [ ] T019 Ask the operator to try the page in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there. Superseded by 037-meetings-one-view.
- [ ] T020 Run the drawing loop of the parent spec for `folders-1` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 008` prints `RESULT: PASSED`. Superseded by 037-meetings-one-view.
- [x] T021 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. Proof: DesignSystemManifestTests passed in joined-36 tests-4.log, DesignSystemCatalogTests passed in joined-36 tests-1.log, design system folders page stands at app/design-system/pages/folders/
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`. T007, T019 and T020 are superseded by 037-meetings-one-view, T002 and T016 stay open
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:281, requirements table
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:17, technical approach
- [x] CHK-003 [P1] Dependencies identified and available Proof: plan.md:153, the dependencies table in section 6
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

- [ ] CHK-020 [P0] `FolderBrowserTests`, `MergedMeetingsBrowserTests`, `FolderMenuTests`, `MeetingsNavigationTests`, `PathBarNavigationTests`, `TranscriberActionPanelTests` and `PerformanceBudgetTests` print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the settings of the app Proof: meetings-folder-browser-tests.swift:649 builds its store under temporaryDirectory, FolderBrowserTests passed in joined-36 tests-72.log
- [x] CHK-022 [P1] The edge cases of `spec.md` are tested Proof: FoldersTreeTests.emptyFolderOpensToNothing, manyMeetings, deletedOpenFolder, storedValues, FoldersOnePageTreeTests.longFolderNameCutWithTooltip, liveGlyphInTree, tickRefusedWhenNotesChanged, emptyLibraryWelcomes and FolderBrowserTests.perFolderMemory passed in runs/joined/joined-mtg-proof2
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:fix-completeness -->
## FIX ADDENDUM: FIX COMPLETENESS

- [x] CHK-025 [P1] Every row of the feature table in `spec.md` has been tried or is covered by a test Proof: the Feature Table Map in implementation-summary.md names a passing test for every row, proof suite run in runs/joined/joined-mtg-proof2
- [x] CHK-026 [P1] Every switch over the navigation state handles the Folders page and no caller of a removed type is left Proof: grep -rnw TranscriberBrowserColumns finds nothing in sources, tests and app/design-system (run 2026-12-28), MeetingsNavigationTests passed in joined-36 tests-51.log
<!-- /ANCHOR:fix-completeness -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No meeting title, person, search word or dictated text is written to a log Proof: LogContentTests passed in joined-36 tests-19.log
- [x] CHK-031 [P0] A tick writes to the local library only and copies no note text elsewhere Proof: meetings-task-tick.swift:22 writes only through controller.updateMeetingNotes with the guarded replace, the file holds no copy or export call
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook, design system and the code skill describe the change as built Proof: app/feature-catalog/meetings-library/folder-browser.md and its playbook stand, catalog and playbook checkers print violations=0 (run 2026-12-28), design system folders page stands, FoldersPage is named in sk-code--skilled-transcriber/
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
| P1 Items | 8 | 8/8 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28, proof pass after runs/joined/joined-mtg-proof2. T002, T016 and CHK-020 stay open
<!-- /ANCHOR:summary -->

---
