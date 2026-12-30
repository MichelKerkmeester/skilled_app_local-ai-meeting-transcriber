---
title: "Tasks: Do not share: a meeting mark that every way out and every AI reads"
description: "Ordered tasks for the map, the core, the ways out, the words for AIs, the interface and the documents."
trigger_phrases:
  - "do not share tasks"
importance_tier: "normal"
contextType: "general"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Do not share: a meeting mark that every way out and every AI reads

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
- [x] T001 Map every way a meeting leaves the app (`<lane folder>/live/nosh/ways-out.md`). Verify: the guard test names each file.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation
- [x] T002 Add the mark, the rule and the upgrade (`app/native/sources/transcriber-core/meeting-sharing.swift`). Verify: `grep -n 'func decide' app/native/sources/transcriber-core/meeting-sharing.swift` prints one line.
- [x] T003 Add the command line mark and command (`app/native/sources/transcriber-cli/sharing-command.swift`). Verify: `grep -c 'SharingCLI.marked' app/native/sources/transcriber-cli/cli.swift` prints 5.
- [x] T004 Gate the ways out of the app (`app/native/sources/native-app/meeting-sharing-actions.swift`). Verify: the guard suite passes.
- [x] T005 Give the rule to scripts, commands, skills and `AGENTS.md`. Verify: the Python suites in `sk-cli--skilled-transcriber/tests` pass.
- [x] T006 Draw the sign, the menu item, the card and the notice. Verify: the pictures named `do-not-share` are drawn.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification
- [x] T007 Add the tests (`app/native/tests/transcriber-tests/meeting-sharing-tests.swift`, `meeting-sharing-ways-out-tests.swift`). Verify: the lane run names them as passed.
- [x] T008 Add the catalog, playbook, README and command line documents. Verify: `python3 -I scripts/checks/check_catalog_anchors.py --catalog app/feature-catalog --root app --features app/maintenance/features.tsv` ends with `violations=0`.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria
- [x] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining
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
- [x] CHK-001 [P0] Requirements documented in spec.md
- [x] CHK-002 [P0] Technical approach defined in plan.md
- [x] CHK-003 [P1] Dependencies identified and available
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality
- [x] CHK-010 [P0] Convention checker passes
- [ ] CHK-011 [P0] No warnings from new files in the build log
- [x] CHK-012 [P1] Error handling implemented
- [x] CHK-013 [P1] Code follows project patterns
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist
- [x] CHK-020 [P0] All acceptance criteria met
- [ ] CHK-021 [P0] Manual testing complete
- [x] CHK-022 [P1] Edge cases tested
- [x] CHK-023 [P1] Error scenarios validated
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security
- [x] CHK-030 [P0] No hardcoded secrets
- [x] CHK-031 [P0] Input validation implemented
- [x] CHK-032 [P1] A failed read lets nothing leave
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation
- [x] CHK-040 [P1] Spec/plan/tasks synchronized
- [x] CHK-041 [P1] Code comments adequate
- [x] CHK-042 [P2] README updated
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization
- [ ] CHK-050 [P1] Temp files in scratch/ only
- [ ] CHK-051 [P1] scratch/ cleaned before completion
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|----------|-------|----------|
| P0 Items | 8 | 6/8 |
| P1 Items | 8 | 7/8 |
| P2 Items | 1 | 1/1 |

**Verification Date**: 2026-12-30
<!-- /ANCHOR:summary -->
