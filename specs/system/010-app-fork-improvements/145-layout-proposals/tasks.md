---
title: "Tasks: Propose new layouts for every page of the app"
description: "Tasks for the layout proposals."
trigger_phrases:
  - "layout proposals tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Propose new layouts for every page of the app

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

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`. When `spec.md` declares a Watch Set, a `[x]` task appends `[VERIFIED_AT:<sha>]` naming the commit its Verify ran at, plus `:<digest12>` copied from the `expected_digest` detail EVIDENCE_STATE_FINGERPRINT prints with `--digests`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Write the references and the proposal set (`specs/system/010-app-fork-improvements/145-layout-proposals/research/research.md`). Verify: `grep -c` prints 18 pages.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Draw three mock-ups per page on a private live page (`implementation-summary.md`). Verify: the page shows 54 mock-ups.
- [x] T003 Add a pick per page that is kept (`implementation-summary.md`). Verify: a pick is there after a reload.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T004 Look at every mock-up in a wide and a narrow window (`implementation-summary.md`). Verify: nothing is cut or covered.
- [x] T005 Ask the operator for the picks (`implementation-summary.md`). Verify: the picks are written there.
- [x] T008 Draw round 2 for the 13 pages with a note (`implementation-summary.md`). Verify: the page shows 34 new mock-ups.
- [x] T009 Read the answers to round 2 (`implementation-summary.md`). Verify: the answers are written there.
- [x] T010 Draw round 3 for the four pages with a note (`implementation-summary.md`). Verify: the page shows 21 new mock-ups.
- [x] T012 Refine the 46 current mock-ups after an analysis of the references (`implementation-summary.md`). Verify: the page shows 46 refined mock-ups.
- [x] T013 Answer the notes on round 4 with one shared part set (`implementation-summary.md`). Verify: the page shows 14 open and four settled pages.
- [x] T011 Read the answers to rounds 5 and 6 (`implementation-summary.md`). Verify: the answers are written there.
- [x] T006 Write a packet for each layout that is to be built (`spec.md`). Verify: each stands in the parent map.
- [x] T007 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining
- [x] Manual verification passed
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

- [x] CHK-001 [P0] Requirements documented in spec.md
- [x] CHK-002 [P0] Technical approach defined in plan.md
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] No file under `app/` changes in this packet
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] Every mock-up was looked at on the live page
- [ ] CHK-021 [P1] Every reference link opens the screen it names. All 62 links answer with 200. The 12 Refero links return a general title, so their screens are not confirmed by name
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] Every name is invented and no foreign picture is used
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] The picks of round 1 stand in this packet and in the finish loop
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Downloaded references stay outside the repository
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 5 | 5/5 |
| P1 Items | 3 | 2/3 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-26, one P1 item partly
<!-- /ANCHOR:summary -->

---
