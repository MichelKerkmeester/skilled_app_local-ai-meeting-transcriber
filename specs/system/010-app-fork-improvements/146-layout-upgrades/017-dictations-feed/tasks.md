---
title: "Tasks: Phase 17: Dictations feed"
description: "Ordered tasks for dictations feed."
trigger_phrases:
  - "dictations feed tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Phase 17: Dictations feed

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

- [x] T001 Measure a scroll and a search letter of the page on the present head (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`.
- [x] T002 Measure the time from stop to paste on the present head (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`.
- [x] T003 List each present function with its new place (`app/native/tests/transcriber-tests/activity-list-layout-tests.swift`). Verify: every row of the feature table names a test or a trial.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T004 Build the audio store with age, delete, clear and private mode (`app/native/sources/native-app/dictation-audio-store.swift`). Verify: `DictationAudioStoreTests` prints `issues 0`.
- [x] T005 Stage the temporary file from the standard path (`app/native/sources/native-app/dictation-recording-cleanup.swift`). Verify: `DictationAudioStoreTests` prints `issues 0`.
- [x] T006 Stage it from the streaming path (`app/native/sources/native-app/streaming-dictation-controller.swift`). Verify: `DictationAudioStoreTests` prints `issues 0`.
- [x] T007 Add the setting with size and delete button (`app/native/sources/native-app/settings-view.swift`). Verify: the settings suites print `issues 0`.
- [x] T008 Run clean up at launch, daily and after sync and delete with the dictation and the history (`app/native/sources/native-app/controller.swift`). Verify: `DictationAudioStoreTests` prints `issues 0`.
- [x] T009 Add the player and Play in the row, the chosen entry and the detail (`app/native/sources/native-app/dictation-audio-player.swift`). Verify: `ActivityActionTests` prints `issues 0`.
- [x] T010 Add day figures to the store (`app/native/sources/transcriber-core/dictation-store.swift`). Verify: `DictationStoreTests` prints `issues 0`.
- [x] T011 Build the feed row (`app/native/sources/native-app/dictation-feed-row.swift`). Verify: `ActivityRowTests` prints `issues 0`.
- [x] T012 Move the page to the feed (`app/native/sources/native-app/dictations-view.swift`). Verify: the activity suites print `issues 0`.
- [x] T013 Wire copy and keys (`app/native/sources/native-app/dictations-view.swift`). Verify: `ActivityKeyTests` prints `issues 0`.
- [x] T014 Add Improve with the card (`app/native/sources/native-app/controller.swift`). Verify: `ActivityActionTests` prints `issues 0`.
- [x] T015 Add Into a note (`app/native/sources/native-app/controller.swift`). Verify: `DictationStoreTests` prints `issues 0`.
- [x] T016 Store the original text and add replace and undo (`app/native/sources/transcriber-core/dictation-store.swift`). Verify: `DictationStoreTests` prints `issues 0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T017 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/activity-list-layout-tests.swift`). Verify: the sweep prints `issues 0`.
- [x] T018 Add the new states to the picture run at 100, 150 and 200 percent (`app/native/tests/transcriber-tests/dictations-state-shots.swift`). Verify: the picture run writes each new name and the pictures are looked at.
- [x] T019 Measure the budget again and compare with the setup numbers (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: `PerformanceBudgetTests` prints `issues 0` and no step costs more.
- [x] T020 Update the design system page, the feature catalog, the playbook and the pending changelog (`app/changelog/`). Verify: the checkers in `scripts/checks` print `violations=0`.
- [x] T021 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T022 Ask the operator to try the page in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T023 Run the drawing loop of the parent spec for `dictations-1` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 017` prints `RESULT: PASSED`.
- [x] T024 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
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

- [x] CHK-001 [P0] Requirements documented in spec.md
- [x] CHK-002 [P0] Technical approach defined in plan.md
- [x] CHK-003 [P1] Dependencies identified and available
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [x] CHK-011 [P0] The compile log holds no error
- [x] CHK-012 [P1] No count in `design-system-baseline.tsv` rises Proof: DesignSystemConventionTests passed in joined-36 tests-3.log, which guards design-system-baseline.tsv
- [x] CHK-013 [P1] Comments explain the durable why and name no packet or task Proof: convention_check.py run 2026-12-28 prints comment-issue-id=0 and violations=0
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] `ActivityRowTests`, `ActivityActionTests`, `ActivityKeyTests`, `DictationStoreTests`, `DictationAudioStoreTests` and `PerformanceBudgetTests` print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the settings of the app
- [x] CHK-022 [P1] The edge cases of `spec.md` are tested Proof: ActivityRowTests passed in joined-36 tests-11.log and DictationAudioStoreTests in tests-19.log cover the edge list of spec.md
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:fix-completeness -->
## FIX ADDENDUM: FIX COMPLETENESS

- [x] CHK-025 [P1] Every row of the feature table in `spec.md` has been tried or is covered by a test
- [x] CHK-026 [P1] The activity feed draws as before
<!-- /ANCHOR:fix-completeness -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No meeting title, person, search word or dictated text is written to a log
- [x] CHK-031 [P0] Dictated text reaches a hosted model only after a yes. Kept sound stays on this Mac, is private to the user, is never synced or exported and is not kept in private mode
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook, design system and the code skill describe the change as built Proof: app/feature-catalog/dictation/dictations-history.md and its playbook stand, catalog and playbook checkers print violations=0 (run 2026-12-28), design system dictations page stands, sk-code--skilled-transcriber/references/swiftui/components.md:160 names DictationStore.dictationDayFigures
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
| P0 Items | 8 | 8/8 |
| P1 Items | 8 | 8/8 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28, paperwork pass against joined-36
<!-- /ANCHOR:summary -->

---
