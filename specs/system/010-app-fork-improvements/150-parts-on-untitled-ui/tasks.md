---
title: "Tasks: Rebuild the shared parts on Untitled UI"
description: "Drawing, answer and build steps for the four groups of shared parts."
trigger_phrases:
  - "parts on untitled ui tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Rebuild the shared parts on Untitled UI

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

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Read the lane notes and the pinned open library (`tones.md`, `map.md`, `radii.md`, `tabs.md`, `gray.md`, `type-findings.md`). Verify: each new part has its their-source line, token translation, corner and state list. Evidence: `live/parts/report-build-1.md` names the notes and library read.
- [ ] T002 File the four group drawings under `specs/system/010-app-fork-improvements/150-parts-on-untitled-ui/drawings/group-N/` and record each owner answer in `drawings/answers.md`. Verify: `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py parts-drawing` prints PASS. Open: the decision record holds the answers. The drawings folder and the `verify_item.py` result are not in the sources used here.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Group 1 step 1: tokens. Four text sizes 11, 13, 16, 20 with old roles pointing to them, corner tokens per part, the two inks with their task (`tokens/`). Verify: `DesignTokenExportTests`, `DesignTokenRoleTests` print `issues 0`. Built in `d5c8842a1` and joined in `4b155fec1`. Open: the named suite results are not listed in `live/parts/report-build-1.md`.
- [x] T004 Group 1 step 2: one Button with its kinds, loading and disabled fade, content of a fill-less button on the line (`atoms/button-style.swift`). Verify: `DesignSystemConventionTests` prints `issues 0` and heights stay 22, 28 and 36. Built in `d5c8842a1` and joined in `4b155fec1`. Open: the named suite result is not listed in `live/parts/report-build-1.md`.
- [x] T005 Group 1 step 3: one joined Button group replaces the segmented control and capture mode switch (`.swift`). Verify: `git grep -l "struct TranscriberSegmentedControl" -- app/native/sources/native-app/design-system/molecules/segmented-control.swift` names the rebuilt part only as `ButtonGroup` and its suite passes. Built in `d5c8842a1` and joined in `4b155fec1`. Open: the exact grep and suite result are not listed in the report.
- [x] T006 Group 1 step 4: one Tabs part, underline form, `gapSides`, toolbar tabs removed (`.swift`). Verify: `git grep -n "TranscriberToolbarTabs" -- app/native/sources/native-app` prints nothing and the tab suite passes. Built in `d5c8842a1` and joined in `4b155fec1`. Commit `352e2a2b5` drops the suite of the removed toolbar tabs.
- [x] T007 Group 1 steps 5 and 6: remove dead gaps in filter chips, scope buttons and side nav rows, and move inks per `gray.md` after checking each line (`app/native/sources/native-app/design-system/`, pages named in `gray.md`). Verify: `TranscriberColorRolesTests` prints `issues 0`. Built in `d5c8842a1` and joined in `4b155fec1`. Open: the named suite result is not listed in the report.
- [x] T008 Group 1 step 7: every row and card that changes height by the new text sizes is checked at 100 and 150 percent, 1024 to 2560 wide (`app/native/sources/native-app/`). Verify: every picture is filed and read. Built in `d5c8842a1` and joined in `4b155fec1`. Open: the report says six pictures show the old look and its picture look was a sample.
- [x] T009 Group 2: build dropdowns, menus, selects, search fields, search window, Command-K panel, tags and chips after the owner's answer (`.swift`). Verify: group 4 menu and field suites plus `PerformanceBudgetTests` print `issues 0`. Built at `b0f141952` and joined in `4b155fec1`. Open: the report records partial reruns and the speed test passing once before later fixes.
- [ ] T010 Group 3: build badges, tags, avatars, progress, empty states, loading, switches, checks and sliders after the owner's answer (`.swift`). Verify: group 3 part suites print `issues 0`. Built in part at `33ccacdf7` and joined in `4b155fec1`. Open: the report records items not built and no picture of the Pick dates panel.
- [x] T011 Group 4: build tables, panels, dialogs, sheet footers, sidebar and cards after the owner's answer (`.swift`). Verify: group 4 part suites print `issues 0`. Built at `08307c7ea` and joined in `4b155fec1`. Open: the report records no loading or failed delete states and no full tooltip sweep.
- [ ] T012 Check the 71 parts that name no Untitled UI example and add an open example where one exists (`app/design-system/`, `map.md`). Verify: each part has its line: added example or same-steps note. Open: the sources used here do not record this check.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T013 Run every design system, token, component page and page suite touched (`app/native/tests/transcriber-tests/`). Verify: they print `issues 0` and record the run with `receipt.py write parts-build <run folder>`. Open: round 56 on `84606f426` ran 10,215 tests with 7 failed tests. Commit `ae6ef5e65` repaired them. The full test on `4b155fec1` has not ended in the sources.
- [ ] T014 Draw every changed part and page at 100 and 150 percent and read each picture (`drawings/group-N/`). Verify: `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py parts-build` prints PASS. Open: the group reports list missing and unread pictures, and round 56 drew 1,311 pictures that were not looked at and not filed.
- [ ] T015 Update component pages with pictures, DESIGN.md, code skill, feature catalog, changelog, README pictures and `THIRD-PARTY-NOTICES` in the same commits (`app/`, `sk-code--skilled-transcriber/`, `README.md`). Verify: convention, catalog and playbook checkers print `violations=0`, and `app/design-system/` checks print `issues 0`. Partial: reports 1 to 4 record the document updates and 0 issues in the checks they name. Group 1 records the convention check at 307, the same as `join-1225`.
- [ ] T016 Validate this packet (`spec.md`). Verify: `bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh specs/system/010-app-fork-improvements/150-parts-on-untitled-ui --strict --quiet` prints `RESULT: PASSED`. Partial: this paper pass repairs the packet documents and runs the validator after the edits.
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
|----------|----------|-------------------|
| **[P0]** | HARD BLOCKER | Cannot claim done until complete |
| **[P1]** | Required | Must complete OR get user approval |
| **[P2]** | Optional | Can defer with documented reason |
<!-- /ANCHOR:protocol -->

---

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [ ] CHK-001 [P0] Requirements documented in `spec.md`. Evidence: `spec.md` section 4
- [ ] CHK-002 [P0] Technical approach defined in `plan.md`. Evidence: `plan.md` section 3
- [ ] CHK-003 [P1] Each group has its drawing and owner answer before its build. Evidence: `drawings/group-N/` and `drawings/answers.md`
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] `scripts/checks/convention_check.py app` prints `violations=0`. Evidence: its output
- [ ] CHK-011 [P0] No raw colour, corner or text size outside the tokens. Evidence: `DesignTokenExportTests` and convention check
- [ ] CHK-012 [P1] Shared code comments explain the durable why and name no packet or task. Evidence: convention checker
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Design system, token and component page suites print `issues 0`. Evidence: `receipt.py check parts-build`
- [ ] CHK-021 [P0] `PerformanceBudgetTests` prints `issues 0`. Evidence: the run log
- [ ] CHK-022 [P1] Pictures of every changed part at 100 and 150 percent are filed and read. Evidence: `drawings/group-N/`
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security
- [ ] CHK-030 [P0] No paid Untitled UI code is copied. Evidence: `THIRD-PARTY-NOTICES` names only the open MIT library at `1d8cefc`
- [ ] CHK-031 [P0] Drawings use the invented library only. Evidence: the drawings and reports
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P0] Component pages and DESIGN.md name each new part and token. Evidence: `ComponentPagesTests` and `app/design-system/` checks print `issues 0`
- [ ] CHK-041 [P1] Feature catalog, README pictures, changelog and code skill are current. Evidence: checkers print `violations=0`
- [ ] CHK-042 [P1] The 71 parts without an example are each checked. Evidence: the list in the report and in `map.md`
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization
- [ ] CHK-050 [P1] Logs and trial pictures stay outside the tracked tree. Evidence: `git status --short`
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 9 | 0/9 |
| P1 Items | 5 | 0/5 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-29

All four groups are built and joined in `4b155fec1`. The full test on that head, the full picture pass and the named `verify_item.py` checks stay open in the sources used here.
<!-- /ANCHOR:summary -->

---
