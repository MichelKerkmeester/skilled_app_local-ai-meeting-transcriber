---
title: "Tasks: Balanced headings and pretty longer text"
description: "Ordered tasks so that headings and short texts have lines of about the same length, and longer texts never end with one lonely word."
trigger_phrases:
  - "balanced headings and pretty longer text tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Balanced headings and pretty longer text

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

- [x] T001 Read the present behaviour and draw it (`app/native/sources/native-app/design-system/atoms/text-wrap.swift`). Verify: a test or a picture shows it.
  Proof: the present behaviour was read in the shared parts and drawn before any change: `L/live/wrap/shots/*-before.png` come from the pre-wrap code (the modal lane's cache at `e7273bf`, whose rendering sources are identical to this branch's head), and the way there was probed in `L/live/wrap/probe1-16.swift`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 REQ-001: Balance keeps the number of lines and makes the lines as even as the words allow (`app/native/sources/native-app/design-system/atoms/text-wrap.swift`). Verify: A test over real app texts at three widths, in English, German and Portuguese
  Proof: `TextWrapReadingTests.balanceKeepsLines` and `wrapAddsNoLine` run the real app copy in English with invented German and Portuguese samples at 180, 240 and 320 points and hold the line count and the container size; `TextWrapLogicTests.balanceNarrows` pins the narrowest even width. All pass in `runs/joined/joined-wrap-1/tests-8.log`.
- [x] T003 REQ-002: Pretty leaves no last line of one short word when the text has room for a better break, and adds no line (`app/native/sources/native-app/design-system/organisms/dialog.swift`). Verify: A test over the longer Settings texts
  Proof: `TextWrapReadingTests.prettyJoinsOrphan`, `prettyLeavesWholeLines` and `wrapAddsNoLine` run the longer settings and notice texts (`DictationsCopy.Formatting.footnote`, `activeFootnote`, `ProgressStatusRow.processingDetail`, the delete and stop messages): the lonely last word joins, whole lines stay untouched, and no line is added. All pass in `runs/joined/joined-wrap-1/tests-8.log`; the pictures `L/live/wrap/shots/settings-defaults-after.png` and `dialogs-after.png` show the joins.
- [x] T004 REQ-003: Notes, transcript, editor, chat messages and input fields are drawn exactly as before (`app/design-system/README.md`). Verify: A guard test over the sources and equal pictures
  Proof: `TextWrapPlacesTests` holds the whitelist of the seven files that take the part and fails if a notes, transcript, editor, chat, terminal, table, list-row, field or input source references it; it passes in `runs/joined/joined-wrap-1/tests-8.log`. The pictures that should not move are equal before and after (blurred diff, `L/live/wrap/shots/`): `settings-wide`, `settings-narrow`, `empty-state`, `dialog-rename-wide`, `dialog-stop-wide` and `dialog-stop-narrow`.
- [x] T005 REQ-004: A text is measured once per text, width and zoom, and a page opens as fast as before (`app/native/tests/transcriber-tests/text-wrap-tests.swift`). Verify: Counts of the measuring and the instruction budget of the pages
  Proof: `TextWrapMeasuringTests` counts the engine measurements in `runs/joined/joined-wrap-1/tests-6.log`: a width step that searches costs 29 to 31 measurements, a step whose orphan guard closes early costs 2, a width already measured costs 0, and a one-line text costs 0 per new width, all inside the budget of 64. The instruction budget of the pages belongs to the speed groups, which the order leaves to the joined round; they were left out of this run by name.
- [x] T006 REQ-005: VoiceOver, copying of text, bold parts and links work as before (`app/native/tests/transcriber-tests/text-wrap-tests.swift`). Verify: Tests on a text with a link and a bold part
  Proof: `TextWrapReadingTests.voiceOverReadsWholeText` reads the whole text and the link through VoiceOver on a text with a bold part and a link and finds no probe leaked; `passThrough` holds the container size of the attributed text equal to the plain text. Both pass in `runs/joined/joined-wrap-1/tests-8.log`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T007 Run the named suites and look at the pictures (`app/native/tests/transcriber-tests/text-wrap-tests.swift`). Verify: `RESULT PASSED` in the run's `out.txt`.
  Proof: `RESULT PASSED` in `runs/joined/joined-wrap-1/out.txt`: 58 named suites, 592 tests, the four text wrap suites among them, the speed groups left out by name. The pictures were judged one by one in `L/live/wrap/shots/` with `before.png` and `after.png` of the dialog sheet: the orphans join, the lines even out, and the containers, the notice panel and the one-line texts stay exactly as before.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining
- [ ] The joined round passes — the full round with the speed groups is the main session's run; the named-suite joined run of this lane passed (`runs/joined/joined-wrap-1/out.txt`).
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->
