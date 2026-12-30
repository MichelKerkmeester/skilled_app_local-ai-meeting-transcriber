---
title: "Tasks: One dialog for every question and message"
description: "Ordered tasks so that every question and message looks and speaks the same, and says what happens."
trigger_phrases:
  - "one dialog for every question and message tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: One dialog for every question and message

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

- [x] T001 Read the present behaviour and draw it (`app/native/sources/native-app/design-system/organisms/dialog.swift`). Verify: a test or a picture shows it. Proof: the sheet `dlg-kinds` was drawn again on the merged tree in run `modal/r5` (`shots-0 19s rc=0 issues=0`, picture `runs/modal/r5/shots-0/screens/dark/dlg-kinds.png`) and looked at: every kind stands as one card, Cancel left of the main action, Return on Cancel, the red action last with Command-Delete, the stop warning stacked with Discard recording under a line.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 REQ-001: No plain alert is left without a written reason (`app/native/sources/native-app/design-system/organisms/dialog.swift`). Verify: A search over the sources finds none outside the listed ones. Proof: searched again on the merge commit of join-1225; the merge added no alert line (`git diff be0e7135e join-1225 -- app/native/sources | grep '^+' | grep -E '\.alert\(|NSAlert|confirmationDialog'` prints nothing). `.alert(` stands only in dialog.swift:701 (the shared dialog's own modifier), `confirmationDialog` nowhere, `NSAlert()` direct only in app-delegate.swift:79, identity-launch.swift:149 and post-install-checker.swift:321,503 (all before the app window exists), and every `NSAlert` type annotation was read and builds a `TranscriberConfirmationAlert`. Written in `L/live/modal/dialogs.md`, section "Search again after the merge".
- [x] T003 REQ-002: Return never starts a delete (`app/design-system/README.md`). Verify: A test over every dialog with a red action. Proof: `MeetingDiscardSheetTests` ("Cancel takes Return and only the last button needs Command-Delete", "Return, Escape and the middle button never discard, and only the third does") and `MeetingConfirmationCardTests` in meeting-discard-tests.swift passed in run joined-modal-3 (tests-2.log, rc=0 issues=0); the drawn sheet shows the Return key cap on Cancel beside every red button.
- [x] T004 REQ-003: A text says what happens in plain words, and only says final where it is final (`app/design-system/README.md`). Verify: The word list of the lane. Proof: the old and new words stand in `L/live/modal/words.md` and `words-new.md`; `PageCopyTests` and the activity-row suites that pin them passed in joined-modal-3. What still cannot be undone keeps saying so (dictation sound, legacy models, clear history, discard of a running recording).
- [x] T005 REQ-004: A failed delete offers Try again when it can be repeated (`app/design-system/README.md`). Verify: A test of the meeting delete. Proof: `deleteMeeting` presents its error with `retry:` (controller.swift, "The meeting was not deleted"); `RemovalAndSpeechTests` "A deleted folder is said, and a delete that fails names the folder and offers Try again" passed in joined-modal-3, and the drawn sheet shows the meeting-delete error card with Close and Try again (dialog-shots.swift:84).
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T006 Run the named suites and look at the pictures (`app/design-system/README.md`). Verify: `RESULT PASSED` in the run's `out.txt`. Proof: run `joined-modal-3` on the merge commit `3406cd8ad` printed `RESULT PASSED`, 1927 tests in 141 suites over 23 batches, every batch rc=0 issues=0, including the suite that ended red in joined-modal-2 ("Terminal meeting files", its repaired test passed in tests-2.log) and the suites of dialogs, pending deletes, sharing questions, terminal and settings. The build that drew the pictures was run `modal/r5`: `build 1 exit 0`, `COMMIT 3406cd8ad...`, `RESULT PASSED`.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining
- [x] The joined round passes — joined-modal-3 on the merge commit `3406cd8ad`: `RESULT PASSED`, 1927 tests in 141 suites. The installed app showing the dialogs is the operator's step; the owner has seen the pictures and asked for them in.
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->
