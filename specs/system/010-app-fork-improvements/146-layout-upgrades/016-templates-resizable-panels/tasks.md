---
title: "Tasks: Drag the panels of the Templates page wider or narrower"
description: "Ordered tasks for templates resizable panels."
trigger_phrases:
  - "templates resizable panels tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Drag the panels of the Templates page wider or narrower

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

- [x] T001 Confirm the shared divider offers limits, reset, keyboard and a label slot (`app/native/sources/native-app/design-system/`). Verify: the panel width suite of packet 144 prints `issues 0` [VERIFIED_AT:2eb6f8d23e584b69a87f87b7a8216ab81c782ee5:2143465051fe]
- [x] T002 Note the layout cost of the page before the change (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: T PerformanceBudgetTests prints `issues 0` [VERIFIED_AT:2eb6f8d23e584b69a87f87b7a8216ab81c782ee5:d4a13830d620]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Write the fit rule with limits and order (`app/native/sources/native-app/meeting-templates-layout.swift`). Verify: T TemplatePanelWidthTests prints `issues 0` [VERIFIED_AT:2eb6f8d23e584b69a87f87b7a8216ab81c782ee5:374c73f20d33]
- [x] T004 Put the shared divider on both edges (`app/native/sources/native-app/meeting-templates-blocks-view.swift`). Verify: T TemplatePanelWidthTests prints `issues 0` [VERIFIED_AT:2eb6f8d23e584b69a87f87b7a8216ab81c782ee5:3d24b5242d81]
- [x] T005 Add the rest mark and the widths label (`app/native/sources/native-app/design-system/`). Verify: T TemplatePanelWidthTests prints `issues 0` [VERIFIED_AT:2eb6f8d23e584b69a87f87b7a8216ab81c782ee5:f4bb3143c309]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T006 Run the width, template and budget suites (`app/native/tests/transcriber-tests/template-panel-width-tests.swift`). Verify: the three filters print `issues 0`
- [x] T007 Draw and look at the pulled edge (`app/native/tests/transcriber-tests/templates-state-shots.swift`). Verify: the picture run writes `templates-panels-pulling` [VERIFIED_AT:2eb6f8d23e584b69a87f87b7a8216ab81c782ee5:2701c6830311]
- [x] T008 Update documents and changelog (`app/design-system/README.md`). Verify: `python3 scripts/checks/convention_check.py app` prints `violations=0` [VERIFIED_AT:2eb6f8d23e584b69a87f87b7a8216ab81c782ee5:14674a2a9203]
- [x] T009 Validate this phase (`specs/system/010-app-fork-improvements/146-layout-upgrades/016-templates-resizable-panels/spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED` Proof: bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh specs/system/010-app-fork-improvements/146-layout-upgrades/016-templates-resizable-panels --strict --quiet prints RESULT: PASSED (2026-12-28, after repair-derived)
- [ ] T010 Run the drawing loop of the parent spec for `templates-4` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 016` prints `RESULT: PASSED`.
- [x] T011 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. Proof: DesignSystemManifestTests passed in joined-36 tests-4.log, DesignSystemCatalogTests passed in joined-36 tests-1.log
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
|----------|----------|-------------------|
| **[P0]** | HARD BLOCKER | Cannot claim done until complete |
| **[P1]** | Required | Must complete OR get user approval |
| **[P2]** | Optional | Can defer with documented reason |
<!-- /ANCHOR:protocol -->

---

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:151, requirements table
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:17, technical approach
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0` Proof: python3 -I scripts/checks/convention_check.py app prints violations=0 (run 2026-12-28)
- [x] CHK-011 [P0] The compile log holds no error Proof: joined-36 out.txt compiled every shard, only the People table test failed (runs/joined/joined-36/out.txt)
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task Proof: convention_check.py run 2026-12-28 prints comment-issue-id=0 and violations=0
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The template panel width, template page and budget suites print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the data of the app Proof: meeting-templates-page-tests.swift:2807 builds under temporaryDirectory, TemplatePanelWidthTests passed in joined-36 tests-57.log
- [x] CHK-022 [P1] Narrow windows, a zoom change and broken stored values are tested Proof: template-panel-width-tests.swift:94 width and zoom sweep and :140 broken stored value passed in joined-36 tests-57.log
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No template text is written to a log or to the width store Proof: LogContentTests passed in joined-36 tests-19.log
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built Proof: app/feature-catalog/summaries-and-templates/meeting-templates.md stands, catalog and playbook checkers print violations=0 (run 2026-12-28), design system templates page stands at app/design-system/pages/templates/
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
|----------|-------|----------|
| P0 Items | 7 | 6/7 |
| P1 Items | 4 | 4/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28, paperwork pass against joined-36. CHK-020 stays open (budget suite failed in joined-36-speed)
<!-- /ANCHOR:summary -->

---
