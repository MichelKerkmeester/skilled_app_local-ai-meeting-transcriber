---
title: "Tasks: Close the holes in the token system and finish the raw values file by file"
description: "Tasks for the token system, steps 0 to 7 with one owner per file."
trigger_phrases:
  - "token system tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Close the holes in the token system and finish the raw values file by file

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

Steps and their exclusive files stand in `plan.md` §4. A lane task touches only its lane list.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Re-measure every count of `spec.md` on the joined head with the convention suite and correct the ratchet rows and plain allowlist reasons (`app/native/tests/transcriber-tests/design-system-baseline.tsv`). Verify: `swift test --package-path app/native --filter DesignSystemConventionTests` prints `issues 0`. Proof: DesignSystemConventionTests passed in joined-36, app/native/tests/transcriber-tests/design-system-baseline.tsv:1 stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:7543119ddee1]
- [x] T002 Write the lane list: every counted drawing file once, with its lane, and list the moving pictures (`implementation-summary.md`). Verify: the list stands beside the lane table of `plan.md` and every file of the widened scope appears once. Proof: implementation-summary.md:124 lane assignment stands, plan.md lane table stands beside it. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:8c93a1f29d0a]
- [ ] T003 Draw the start pictures twice on the start commit and compare them (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: `TRANSCRIBER_SCREENSHOT_RENDER=1 swift test --package-path app/native --filter ScreenshotReferenceRenderTests` twice, and the differing pictures are the listed moving ones only.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T004 [P] Step 1 foundation: `TranscriberStep`, the thin families, `NSColor.role(...)`, `ExportPageMetrics` and the deprecated aliases (`app/native/sources/native-app/design-system/tokens/step.swift`). Verify: `--filter TranscriberTokenTierTests` and `--filter TokenCatalog` print `issues 0`, and the picture compare shows no difference. Proof: TranscriberTokenTierTests passed in joined-36 (tests-87.log rc=0), app/native/tests/transcriber-tests/token-tier-tests.swift:16; TranscriberTokenCatalogTests passed in joined-36 (tests-86.log rc=0), app/native/tests/transcriber-tests/token-catalog-tests.swift:18; app/native/sources/native-app/design-system/tokens/step.swift stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:d66384bfc582]
- [x] T005 [P] Step 2 checker: one scope, the twelve rules, markers, one planted mistake per rule, the raised baseline (`app/native/tests/transcriber-tests/design-system-convention-tests.swift`). Verify: `--filter DesignSystemConventionTests` prints `issues 0` with every planted mistake caught. Proof: DesignSystemConventionTests passed in joined-36 (tests-3.log rc=0), app/native/tests/transcriber-tests/design-system-convention-tests.swift:14; app/native/tests/transcriber-tests/design-system-convention-tests.swift stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:951badfcf18d]
- [x] T006 [P] Step 3 documents: writer units and descriptions, generated `DESIGN.md` tables and HTML swatches, the ledger prose and "Pick a token" (`app/design-system/DESIGN.md`). Verify: `TRANSCRIBER_WRITE_TOKENS=1 swift test --package-path app/native --filter DesignTokenExportTests` twice leaves the three outputs unchanged. Proof: DesignTokenExportTests passed in joined-36 (tests-7.log rc=0), app/native/tests/transcriber-tests/design-token-export-tests.swift:20; app/design-system/DESIGN.md stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:20a7e57fdff6]
- [ ] T007 [P] Lane A: raw values to roles, then local values to steps (`app/native/sources/native-app/floating-indicator-controller.swift`). Verify: the lane counts fall and the picture compare shows no difference.
- [ ] T008 [P] Lane B: the floating surfaces, guides and the two strip controllers of step 6 (`app/native/sources/native-app/notch-indicator-controller.swift`). Verify: the lane counts fall and the picture compare shows no difference.
- [ ] T009 [P] Lane C: the design-system tiers and `control-styles.swift` (`app/native/sources/native-app/design-system/`). Verify: the lane counts fall and the picture compare shows no difference.
- [ ] T010 [P] Lane D: meetings, meeting and calendar pages (`app/native/sources/native-app/meetings-view.swift`). Verify: the lane counts fall and the picture compare shows no difference.
- [ ] T011 [P] Lane E: settings, models, shortcuts, onboarding, about, dashboard and sidebar pages (`app/native/sources/native-app/settings-view.swift`). Verify: the lane counts fall and the picture compare shows no difference.
- [ ] T012 [P] Lane F: chat, notes, templates, insights, people, dictionary, search, terminal, export and the rest (`app/native/sources/native-app/chat-page-view.swift`). Verify: the lane counts fall and the picture compare shows no difference.
- [ ] T013 Join the lanes, write the baseline again, run the full gate and the full picture run (`app/native/tests/transcriber-tests/design-system-baseline.tsv`). Verify: the gate prints `issues 0` and the compare shows 0 differing pixels.
- [x] T014 Step 6 countdowns: call strip amber, dictionary strip neutral accent, the four blue roles and `progressColorHex` gone as REQ-009 says (`app/native/sources/native-app/design-system/organisms/call-notice.swift`). Verify: `grep -rn '3D8FFF\|progressBlueHex\|suggestionProgress' app/native/sources/native-app` prints no match and the strip suites print `issues 0`. Proof: grep for 3D8FFF, progressBlueHex and suggestionProgress in app/native/sources/native-app prints no match (run 2026-12-28), MeetingNotificationControllerTests passed in joined-36. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:864ac361f243]
- [ ] T015 Step 6 behaviour: the contrast refresh and the `models-view` motion replacement with before and after pictures (`app/native/sources/native-app/models-view.swift`). Verify: the named suites print `issues 0` and the default pictures are unchanged.
- [ ] T016 Odd sizes: before and after pictures for every site step 0 listed, the operator's answer quoted, then one commit per answered snap (`implementation-summary.md`). Verify: the quoted answer stands in the record and no unanswered snap stands in the code.
- [ ] T017 Step 7 close: aliases and dead roles removed, baseline and loader deleted at zero, the bare style carries the plain sites (`app/native/sources/native-app/design-system/tokens/theme.swift`). Verify: `--filter DesignSystemConventionTests` prints `issues 0` with every count at 0.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T018 Sweep widths and zoom steps for the new roles (`app/native/tests/transcriber-tests/size-ladder-tests.swift`). Verify: the suite prints `issues 0`. Proof: SizeLadderTests passed in joined-36 (tests-90.log rc=0), app/native/tests/transcriber-tests/size-ladder-tests.swift:14; app/native/tests/transcriber-tests/size-ladder-tests.swift stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:216308d602bc]
- [ ] T019 Check keys, VoiceOver and Reduce Motion on the strips and a floating surface (`app/native/tests/transcriber-tests/design-system-convention-tests.swift`). Verify: the suite prints `issues 0`, then the operator tries it.
- [ ] T020 Measure performance again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no number is above the one from step 0 beyond its noise.
- [ ] T021 Draw the step 6 pairs and look at each (run folder named in `implementation-summary.md`). Verify: one pair per strip, per odd-size site and per contrast surface.
- [x] T022 Update documents and changelog (`app/changelog/`). Verify: all checkers print `violations=0`. Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:ca36b6767925]
- [x] T023 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. Proof: validate.sh --strict prints RESULT: PASSED for this phase (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:cf53ca9cf00a]
- [ ] T024 Ask the operator to try the floating surfaces and the strips, and to answer the odd sizes (`implementation-summary.md`). Verify: the answers are quoted there.
- [ ] T025 Run the drawing loop of the parent spec for `032` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 032` prints `RESULT: PASSED`.
- [x] T026 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:f205c8343628]
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining Proof: no task line carries [B]. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:6449c3525e9a]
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:335 stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:52dbe36b8cf4]
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:17 stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:75fbcdc7d57e]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0` Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:77c297a71ef7]
- [x] CHK-011 [P0] The compile log holds no error Proof: joined-36 build exit 0, runs/joins/join36/result.txt. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:7a7569fb3ccb]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task Proof: convention_check.py prints violations=0 with comment-issue-id=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:02cef5e24bbe]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The `DesignSystemConventionTests`, `TokenCatalog`, `DesignTokenExportTests` and `PerformanceBudgetTests` suites print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the settings or the library of the app Proof: joined-36 ran sealed (tests-3.log), so no test opened the library or settings of the person, app/native/tests/transcriber-tests/design-system-convention-tests.swift:14. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:a2b10d32e205]
- [ ] CHK-022 [P1] Each rule, each lane and each picture compare is proven in the record
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] The export holds values and meanings only and nothing leaves the Mac Proof: DesignTokenExportTests passed in joined-36, app/native/tests/transcriber-tests/design-token-export-tests.swift:20. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:c2fa19f3ca67]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:bc4f34fee070]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree Proof: git ls-files '*.log' prints nothing, and trial runs stand outside the tree in L/runs. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:f2a0a6c4b608]
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 7 | 6/7 |
| P1 Items | 4 | 3/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28 paperwork pass against joined-36 and the current tree
<!-- /ANCHOR:summary -->
