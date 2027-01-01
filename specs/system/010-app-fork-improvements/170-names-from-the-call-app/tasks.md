---
title: "Tasks: Names from the call app"
description: "Task Format: T### [P?] Description (file path). Verify: <command> prints <expected output>"
trigger_phrases:
  - "names from the call app tasks"
importance_tier: "normal"
contextType: "general"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Names from the call app

<!-- SPECKIT_LEVEL: 1 -->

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
- [x] T001 Run three research rounds and check their sources (`research/research.md`). Verify: `ls research/iterations/*.md | wc -l` prints 3.
- [ ] T002 Save the structure of a call window without names or sentences (`call-name-reader.swift`). Verify: the test finds no invented name and no sentence in the saved file.
- [ ] T003 Save one real Google Meet call, with captions off and on. Verify: the owner made the call, and the file shows where the name of the speaker stands.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation
- [ ] T004 Join names and voices (`call-name-matching.swift`). Verify: the join tests pass.
- [ ] T005 Read Google Meet in Chrome (`call-name-reader.swift`). Verify: the good structure gives names, the changed one gives nothing.
- [ ] T006 Store and show the suggestions, and apply a name when voice and call agree (`dictation-store.swift`, `speaker-stop-naming.swift`). Verify: the decision and delete tests pass.
- [ ] T007 Add the switch, off at first (`models.swift`, `settings-definitions.swift`). Verify: the settings tests pass.
- [ ] T008 [B] Read the Teams app. Blocked: needs one saved structure from a Mac with Teams.
- [ ] T009 [B] Read the Zoom app. Blocked: needs one saved structure from a Mac with Zoom.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification
- [ ] T010 Run everything (`full.sh`) and the speed group. Verify: every part prints `gate exit=0`.
- [ ] T011 Try one real Meet call with the owner. Verify: SC-001 holds.
- [ ] T012 Update the README, ROADMAP, catalog, playbook and changelog. Verify: the checks in `scripts/checks` pass.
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
