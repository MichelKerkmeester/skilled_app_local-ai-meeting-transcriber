---
title: "Tasks: Screen text in meetings"
description: "Task Format: T### [P?] Description (file path). Verify: <command> prints <expected output>"
trigger_phrases:
  - "screen text in meetings tasks"
importance_tier: "normal"
contextType: "general"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Screen text in meetings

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
- [x] T001 Run five research rounds and check their sources (`research/research.md`). Verify: `ls research/iterations/*.md | wc -l` prints 5.
- [ ] T002 Show the owner a picture of the switch and of the list in the details pane. Verify: the owner said yes.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation
**Part 1, screen text**
- [x] T003 Measure the cost first with drawn slides. Verify: the numbers of REQ-007 hold, see Measured Behavior in `spec.md`.
- [ ] T004 Read Dutch and English, and give the app context its own permission check (`screen-context-capture.swift`, `meeting-session.swift`). Verify: both slide tests pass.
- [ ] T005 Read the meeting window on change (`screen-context-capture.swift`). Verify: the picture rule reads once for a changed picture and never for the same one.
- [ ] T006 Store the rows and delete them with the meeting (`dictation-store.swift`). Verify: the store, resume and delete tests pass.
- [ ] T007 Ask before screen text goes to an outside summary service (`meeting-summary-client.swift`). Verify: the rule test passes for every case.

**Part 2, use of the screen text**
- [ ] T008 Show the rows in the details pane and jump to their moment (`meeting-detail-view.swift`). Verify: the page tests pass.
- [ ] T009 Add the text to search with a raised view version (`global-search-index.swift`). Verify: an old test library finds a slide sentence after opening.
- [ ] T010 Let chat cite screen text (`meeting-chat-passages.swift`, `meeting-chat-sql.swift`). Verify: the chat and Do not share tests pass.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification
- [ ] T011 Run everything (`full.sh`) and the speed group. Verify: every part prints `gate exit=0`.
- [ ] T012 Walk the feature in the bot test app with an invented meeting. Verify: pictures of the list and a found slide.
- [ ] T013 Update the README, ROADMAP, catalog, playbook and changelog. Verify: the checks in `scripts/checks` pass.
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
