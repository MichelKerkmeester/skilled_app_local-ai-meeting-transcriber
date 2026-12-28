---
title: "Tasks: The design panel: try a value, save it, see every part"
description: "Tasks for the design panel in V1 to V7 order, with the exclusive files of plan.md."
trigger_phrases:
  - "design panel tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: The design panel: try a value, save it, see every part

**On hold:** all Xcode work comes at the very end, after Calendar. The operator said on 28 December 2026: "delay all xcode stuff til lvery end so it uses less ramn / cpu". Where 035 stopped: `layout-035` at `6cc1f9c1d`, four packet files uncommitted (`live/035/at-xcode-pause.patch`), conversation `ses_d44566b55ffeX7dLMjvU3XW4AA` of ds-2; left round 2c, final tests 2, perf 2 and the freeRem baseline fault (35 raw sizes in component-samples and design-panel files). Nobody opens Xcode, runs xcodebuild or writes #Preview or sample files before its turn.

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

Steps and their exclusive files stand in `plan.md` §4. A tier task of V6 touches only its tier folder.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Re-measure Measured Behavior on the build head and write the step 0 inventories with the gate of each open question (`implementation-summary.md`). Verify: the catalog, type role, copy page, sample gap and free file lists stand beside the step table of `plan.md`.
- [ ] T002 Quote the answer of Q3 and confirm the synthetic launch path and the real-home refusal point (`app/native/sources/native-app/sample-library.swift`). Verify: the quoted answer stands in the record before step 1 builds the design command.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 V1 try store and pass-through functions, read once from the try file in Debug only (`app/native/sources/native-app/design-system/tokens/design-try.swift`). Verify: `--filter DesignTry` prints `issues 0` with the planted file, the missing file and the unknown name.
- [ ] T004 V1 route the palette hex values and step lengths through the try functions by catalog name (`app/native/sources/native-app/design-system/tokens/palette.swift`). Verify: `--filter DesignTokenExportTests` prints `issues 0` plain and refuses under `TRANSCRIBER_TRY_TOKENS`.
- [ ] T005 V1 give every catalog entry its plain label and its range where Q4 stands answered (`app/native/sources/native-app/design-system/tokens/token-catalog.swift`). Verify: `--filter TokenCatalog` prints `issues 0` with a planted missing label caught.
- [ ] T006 V1 add `look --try` with the tried mark and `app.sh design` with the synthetic home (`scripts/app.sh`). Verify: the tried sheet and the design launch with its synthetic home path stand quoted in the record.
- [ ] T007 V2 live panel shell with Colour and Space, Reset and the contrast warning (`app/native/sources/native-app/design-system/design-panel.swift`). Verify: `--filter DesignPanel` prints `issues 0` for the rows, the reset and the sample-only cases.
- [ ] T008 V2 menu item and panel window beside the Components screen, ten tokens on three pages tried with timings (`app/native/sources/native-app/app-delegate.swift`). Verify: the ten-token record with focus and scroll kept stands in `implementation-summary.md`.
- [ ] T009 V3 save script with named entries only and its refusals (`app/design-system/scripts/design-save.py`). Verify: `--filter DesignPanel` prints `issues 0` with the unknown name refused and the save-back byte equal.
- [ ] T010 [P] V4 type sizes and weights through the try forms and the Type tab (`app/native/sources/native-app/design-system/design-panel-type.swift`). Verify: `--filter DesignPanel` and `--filter SizeLadderTests` print `issues 0` and the 150 percent pairs stand in the record.
- [ ] T011 [P] V5 Words tab over the copy files with search and use sites (`app/native/sources/native-app/design-system/design-panel-words.swift`). Verify: `--filter DesignPanel` prints `issues 0` and one saved word changes one Swift line in the quoted diff.
- [ ] T012 Register the Type and Words tabs in the panel shell (`app/native/sources/native-app/design-system/design-panel.swift`). Verify: `--filter DesignPanel` prints `issues 0` with all four tabs found.
- [ ] T013 [P] V6 samples for the atoms, beside their part files in Debug (`app/native/sources/native-app/design-system/atoms/`). Verify: `--filter ComponentSamples` counts the atom entries of the manifest with no gap.
- [ ] T014 [P] V6 samples for the molecules, beside their part files in Debug (`app/native/sources/native-app/design-system/molecules/`). Verify: `--filter ComponentSamples` counts the molecule entries of the manifest with no gap.
- [ ] T015 [P] V6 samples for the organisms, beside their part files in Debug (`app/native/sources/native-app/design-system/organisms/`). Verify: `--filter ComponentSamples` counts the organism entries of the manifest with no gap.
- [ ] T016 V6 Components screen over every part: search, forced states and the panel button (`app/native/sources/native-app/design-system/components-screen.swift`). Verify: `--filter DesignSystemComponentsTests` and `--filter ComponentSamples` print `issues 0`.
- [ ] T017 V7 land the two font tie cuts (`app/native/sources/native-app/app-fonts.swift`). Verify: `grep -n 'AppIdentity\|RuntimePaths' app/native/sources/native-app/app-fonts.swift` prints no match and the font suites print `issues 0`.
- [ ] T018 V7 run the trial on its own branch and time six runs on a quiet Mac (`app/native/TranscriberDesign/`). Verify: the six timings and the verdict under the stop rule stand in `implementation-summary.md` and the tree matches the verdict.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T019 Compare the components pictures with the start set (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: byte-equal apart from the listed new gallery pictures.
- [ ] T020 Sweep zoom and widths for the tried type sizes (`app/native/tests/transcriber-tests/size-ladder-tests.swift`). Verify: the suite prints `issues 0`.
- [ ] T021 Measure performance and the panel redraw again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no number is over its budget beyond its noise.
- [ ] T022 Try keys and VoiceOver in the panel and on the screen, then ask the operator (`implementation-summary.md`). Verify: the suite expectations print `issues 0` and the quoted tries stand in the record.
- [ ] T023 Update documents, gate list, shard and changelog (`scripts/gate-config.sh`). Verify: all checkers print `violations=0`.
- [ ] T024 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T025 Run the drawing loop of the parent spec for `035` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 035` prints `RESULT: PASSED`.
- [ ] T026 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [ ] No `[B]` blocked tasks remaining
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

- [ ] CHK-001 [P0] Requirements documented in spec.md
- [ ] CHK-002 [P0] Technical approach defined in plan.md
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [ ] CHK-011 [P0] The compile log holds no error and no try code in the release build
- [ ] CHK-012 [P1] Comments explain the durable why and name no packet or task
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The named suites of `spec.md` print `issues 0`
- [ ] CHK-021 [P0] Tests use a store of their own, never the settings or the library of the app
- [ ] CHK-022 [P1] Each save, each timing and each picture compare is proven in the record
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] The design launch refuses the real home and Save writes only named lines in the named worktree
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [ ] CHK-050 [P1] Try files, sheets and trial pictures live outside the tracked tree
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 7 | 0/7 |
| P1 Items | 4 | 0/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: none, nothing is built
<!-- /ANCHOR:summary -->
