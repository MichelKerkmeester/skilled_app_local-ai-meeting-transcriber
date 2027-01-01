---
title: "Tasks: Screen text and word alerts in meetings"
description: "Task Format: T### [P?] Description (file path). Verify: <command> prints <expected output>"
trigger_phrases:
  - "screen text and word alerts tasks"
importance_tier: "normal"
contextType: "general"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Screen text and word alerts in meetings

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
- [ ] T002 Show the owner a picture of the notice, the marked line and the two lists in the details pane (`app/design-system/pages/meeting`). Verify: the owner said yes.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation
**Part A, word alerts**
- [ ] T003 Write the rule with its tests (`live-word-alert.swift`). Verify: the `LiveWordAlert` suite passes.
- [ ] T004 Call the rule on each fixed live line and show the notice (`controller.swift`, `meeting-notification-controller.swift`). Verify: one hit gives one notice in the controller test.
- [ ] T005 Add the word list to Settings, with the name of the person as a suggestion (`settings-definitions.swift`). Verify: the settings suites pass.
- [ ] T006 Mark hits in the live transcript and list them after the meeting (`live-transcript-view.swift`, `meeting-detail-view.swift`). Verify: the page tests pass.
- [ ] T007 Ship part A with its catalog entry, scenario, changelog and README line. Verify: the full run is green.

**Part B, screen text**
- [ ] T008 Measure first: screen reading beside a sound recording for 30 minutes in the test app. Verify: no lost sound, and the numbers of REQ-010 hold. Otherwise stop and report.
- [ ] T009 Read Dutch and English, and give the app context its own permission check (`screen-context-capture.swift`, `meeting-session.swift`). Verify: both slide tests pass.
- [ ] T010 Read the meeting window on change (`screen-context-capture.swift`). Verify: the picture rule reads once for a changed picture and never for the same one.
- [ ] T011 Store the rows and delete them with the meeting (`dictation-store.swift`). Verify: the store, resume and delete tests pass.
- [ ] T012 Ask before screen text goes to an outside summary service (`meeting-summary-client.swift`). Verify: the rule test passes for every case.

**Part C, use of the screen text**
- [ ] T013 Show the rows in the details pane and jump to their moment (`meeting-detail-view.swift`). Verify: the page tests pass.
- [ ] T014 Add the text to search with a raised view version (`global-search-index.swift`). Verify: an old test library finds a slide sentence after opening.
- [ ] T015 Let chat cite screen text (`meeting-chat-passages.swift`, `meeting-chat-sql.swift`). Verify: the chat and Do not share tests pass.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification
- [ ] T016 Run everything (`full.sh`) and the speed group. Verify: every part prints `gate exit=0`.
- [ ] T017 Walk both features in the bot test app with an invented meeting. Verify: pictures of the notice, the marks and a found slide.
- [ ] T018 Update the README, ROADMAP, catalog, playbook and changelog. Verify: the checks in `scripts/checks` pass.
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
