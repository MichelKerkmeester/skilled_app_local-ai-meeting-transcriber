---
title: "Tasks: Research and the way to use the app headless"
description: "Ordered tasks so that the operator can choose the way with facts, and the phases after it are ready to build."
trigger_phrases:
  - "research and the way to use the app headless tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Research and the way to use the app headless

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|--------|---------|
| `[ ]` | Pending |
| `[x]` | Completed |

**Task Format**: `T### Description (file path). Verify: <check>`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Read the present behaviour and draw it (`app/native/sources/transcriber-cli/README.md`, `app/native/sources/native-app/ui-inspection-server.swift`, `app/native/tests/headless-presentation-test-support/README.md`, `app/native/sources/native-app/speed-walk.swift`). Verify: `proof-inventory.py` prints 48 checks, 48 PASS, each with file:line evidence.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 REQ-001: Each way is judged on hover, drag, menus, dialogs, text, focus and pointer, with a proof or the word unknown (`001-research-and-way/ways-compared.md`). Verify: `proof-approaches.py` prints the tally A YES=11 PARTIAL=6, B YES=2 PARTIAL=3 NO=1, C YES=2 PARTIAL=2 NO=8, D YES=1 NO=2 UNKNOWN=1; every row names its evidence or settling check.
- [x] T003 REQ-002: The safety rules are part of the design (`001-research-and-way/safety.md`). Verify: sections 1-7 state each rule, its mechanism and the phase-007 test that holds it.
- [x] T004 REQ-003: Three complete examples show the commands at work (`001-research-and-way/commands.md`). Verify: `proof-protocol.py` runs rename-and-take-back, drag-into-folder and the audit walk end to end, exit 0.
- [x] T005 REQ-004: One page in plain English for the operator (`L/live/drive/overview.md`). Verify: the overview names the way, the phases, the risks and each decision with advice.
- [x] T006 Write the phases after this one and the coverage list (`../coverage.md`, `002-headless-first-light/` … `008-coverage-docs-rehearsal/`). Verify: the parent phase map lists 8 phases; each phase spec carries requirements with acceptance criteria, files, tests and what is not covered.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T007 Validate the packet as 157 was validated (`specs/system/010-app-fork-improvements/158-cli-app-usage`). Verify: `validate.sh <packet> --strict` and the same per phase folder print `RESULT: PASSED`.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining
- [ ] The joined round passes — no code changed, so there is no round to join; the operator's way decision is the next gate
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
- **Findings**: See `findings.md`
- **Ways compared**: See `ways-compared.md`
- **Commands**: See `commands.md`
- **Safety**: See `safety.md`
- **Coverage**: See `../coverage.md`
<!-- /ANCHOR:cross-refs -->
