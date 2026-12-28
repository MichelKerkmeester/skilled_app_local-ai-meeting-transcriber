---
title: "Implementation Summary"
description: "The dictionary review built: one suggestion at a time with its sentence and sound, a checked fix with copies and undo, and near matches behind their own switch."
trigger_phrases:
  - "dictionary review implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/014-dictionary-review"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Permission evidence, budget rerun, drawing review and operator answer stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-014"
      parent_session_id: null
    completion_pct: 80
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 014-dictionary-review |
| **Completed** | Built and drawn. Open: AC-006 permission evidence, the budget rerun, the drawing review and the operator answer |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The To review view shows the waiting suggestions as a queue at the left and the one open suggestion at the right. A row shows the heard word, an arrow and the written word, a badge New word or the words Add variant, and the meeting or app name with its day. The first suggestion is open on entry. The bar on the right counts the answers given today.

The open suggestion shows the meeting title, its day and the time into the meeting. The sentence of the newest saved line that holds the heard word stands under it with the heard word marked. Play starts at the line time of the kept recording and stops at the next line. The wave is the slice of the recording peaks for that stretch, drawn with `RecordingWaveformView`. Where no recording file is kept, a line says the recording for this place is not kept, and there is no play button. Where no saved meeting holds the heard word, the view shows the app name and the count, with no sentence, sound or fix box. Under these stand the field Should be with Heard n times, the category chips Company, Person, Product and Term, the fix box and the buttons Add word, Not a mistake and Later. No category is chosen at first for a new word. For a variant the category of the word it joins is chosen.

Add word stores the entry or the variant under the existing word with the chosen category. It removes the suggestion and counts as reviewed today. Not a mistake records the pair as dismissed, as Ignore does on the floating card. Later hides the suggestion until the next day. The floating card with Add and Ignore stays as it is. The suggestion switch stays in the Actions panel, beside the new near match switch.

The fix box names the count first, such as "Fix all 4 matches across 3 meetings". It stands ticked as drawn and can be unticked. With the box ticked the heard word is replaced as whole words in the transcript body of every listed meeting. Clock times and speaker names never change. Each meeting keeps a transcript-backup copy first, under the shared prefix that clearing meetings removes. A meeting is written only while its text is still the text that was read. A meeting that changed in between, or that records or processes, is skipped. The answer says how many matches changed and how many meetings were skipped, and Undo fix is offered. Undo restores a meeting only while its text is still the text the fix wrote. Summaries, notes and dictation history are not rewritten.

Near matches stand behind their own switch off at first, needing no Accessibility permission. After a meeting transcript is saved the matcher runs off the main thread with each strength lowered by 0.10 to a floor of 0.70. A match under the real strength becomes a suggestion. The pass never changes text and never opens the floating card. It respects dismissed pairs, the cap of 50 and private mode.

Arrows move in the queue. Return adds. Delete says not a mistake. Space plays or stops. While the Should be field holds the keyboard, Delete and Space type in it. Focus goes to the next suggestion after each answer. In a narrow window the queue leaves and the open suggestion fills the page, with previous and next buttons. With nothing to review the view says so. With both switches off it offers Turn suggestions on and Suggest near matches.

Nothing is sent off this Mac for the review. A suggestion holds no sentence, only the heard word, the correction, the app, a count, dates, its source and the day it was put aside until. Log lines for the review carry counts only.

Setup measurement for the near match floor: invented lines were read with the lowered pass. The word tolodo stands at 0.78 against Telodo at a real strength of 0.85, so it is offered at the lowered 0.75. The exact word telodo stands at 1.0 and is not offered. An unrelated word stands under the floor and is not offered. The floor of 0.70 and the drop of 0.10 stand in `DictionarySuggestionEvidenceSearch` and are pinned by tests with those invented words.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Code first. The phase lane built the app and drew the pictures and ran no suites. The suites of the changed files are written and compiled by that build. They did not run on this commit. The full test run belongs to the joined version. No criterion that rests on a test is called Met here.

Every store test uses a synthetic database and support folder of its own. No test reads the library of the app.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Evidence is searched when a suggestion opens | The suggestion holds no meeting text and a copy would be a second place to clear |
| The sound is played only from a kept recording file | A place must be heard from the recording that holds it, and a suggestion without one says so |
| The fix box stands ticked as drawn | The drawing and the open question in the spec say so until the operator says otherwise |
| No category is chosen at first for a new word | The spec asks for it, so the drawing chip that stands chosen gives way to the spec |
| A line without a clock counts its place from the words before it | An imported meeting still has a place for its line, counted from its start at the rate a spoken line runs |
| Near matches have their own switch that needs no Accessibility permission | They read saved transcripts and never watch typing. The switch is off at first, as suggestions are |
| Later lasts until the next day | It puts a suggestion aside without answering it |
| The review draws the waveform the app already has | No second kind of waveform is needed, and a plain bar stands where no peaks can be read |
| One search gathers at most 200 matches | A library with the word in every meeting still answers at once |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Lane build and pictures, round 1 | Build exit 0 after three repairs. Pictures at issues 0 for dictionary-2 and the review states |
| Lane build and pictures, round 2 | Build exit 0. The repaired dictionary-2, its views at the smallest window, 1000 and 1920 points and 150 and 200 percent, and the no recording state drew at issues 0 |
| Lane build and pictures, repair round 1 | Build exit 0 on the clean commit. Every state of the page drew at issues 0 in one run |
| Suites of the changed files | Written and compiled. Not run in the phase lane under Code First |
| Performance budget | Not run in the phase lane under Code First. The before figures stand in runs/002/base |
| `scripts/checks/convention_check.py app` | violations=0 |
| Strict validation of this packet | RESULT: PASSED (errors=0 warnings=0) |
| Drawing loop with an independent reviewer and the operator | Open, in the drawing check record |
<!-- /ANCHOR:verification -->

---

Paperwork pass, 2026-12-28: the four dictionary review suites passed in joined-36. No test covers the near match through a saved transcript with no Accessibility permission, so AC-006 stays open. PerformanceBudgetTests failed in joined-36-speed, so T009 stays open. `drawing-check.py check 014` printed no check yet, RESULT: FAILED.

Strict validation, paperwork pass 2026-12-28: `validate.sh --strict --quiet` prints RESULT: PASSED after repair-derived.

<!-- ANCHOR:limitations -->
## Known Limitations

1. A correction that never appears in a saved meeting has no sentence or sound. The view says so.
2. A resumed meeting can hold several recordings. Sound is offered only where the kept recording of the meeting is known, so a place from another session says the recording for this place is not kept.
3. The suites did not run in the phase lane. The joined run proves them.
4. The operator try in the running app is open. Pulling, hovering, keys and a live fix with Undo are tried there.
<!-- /ANCHOR:limitations -->

---
