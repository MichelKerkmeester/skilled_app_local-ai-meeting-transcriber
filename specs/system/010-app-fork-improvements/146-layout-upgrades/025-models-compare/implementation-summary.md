---
title: "Implementation Summary"
description: "Built in code and drawn. The comparison runs two downloaded models on one temporary minute and stores nothing."
trigger_phrases:
  - "models compare implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/025-models-compare"
    last_updated_at: "2026-12-28T07:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Operator try and drawing review stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-025"
      parent_session_id: null
    completion_pct: 79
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
| **Spec Folder** | 025-models-compare |
| **Completed** | Built and joined. The operator try, the drawing review and the budget box stay open |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The Meetings card of the Models page holds a Compare two on my recording button in its footer row. It opens the comparison over the job cards, with Back to models and Escape in the Settings page bar.

The player plays one minute of the newest meeting with a saved recording. The minute starts at the first minute with speech, found with the silence scan of the meeting path. Other minute moves to the next minute with speech and wraps. The title is a menu of the meetings with a recording. Left and Right arrows move inside the minute. With Reduce Motion the playhead stands still and the progress stands in words.

Both columns transcribe the same temporary mono clip on this Mac, one pass after the other in one task. The first model is released before the second loads unless a job uses it. The seconds of a column measure its pass without loading. Words that differ are marked in both columns with a single underline on the neutral plate of the design system, neighbouring differing words under one mark. A dictionary name that one text has and the other lacks is named in the count line. No line says a name is wrong or right. Each column counts its differing words. The two cards stand at one height with their seconds, counts and buttons on shared lines, ruled off by hairlines under the maker and over the evidence.

Use for meetings writes the final model of Meetings only, through the same setter as the job cards. Keep changes nothing. The effect line of the jobs stands below both columns and names what a switch changes. When live captions write the final transcript, the Use buttons stand disabled and the line says to change Live captions first.

A comparison writes nothing to the library, the config or the meeting. The pass counts no meeting transcription and records no speed. The clip is a temporary file that the run removes on cancel and on failure and the view removes on closing. A comparison does not start during a recording, a re-transcription, an import or a model change. While it runs, re-transcription, import and model file changes wait, through the reload at the end of the run. Starting a meeting or a dictation cancels it without waiting and silences the player first. After every ending the models in use load again, and every model the run loaded that no job uses is released, a cancel included.

A new choice of model, meeting or minute cancels the run in flight, waits for its end and starts again over a clip of its own name, so a column never shows one choice's words under another's name. One owner holds the choice with its clip and one task, so two quick choices leave the newest standing, a clip never stands under another meeting or minute, and closing the page starts nothing and leaves no clip file. The controller keeps a runner whose page closed until its reload ends. A meeting or dictation that stops the comparison leaves both columns stopped with Run again. Cancelling a finished run changes nothing but the sound: its texts and clip stay.

Without a saved recording, with fewer than two downloaded models or without a minute of speech, the page names what is missing and offers Back to models. While another transcription uses the models, when the recording is no longer there or when the minute cannot be read, the page says so over the player and columns with Try again. No hosted model is offered and nothing is downloaded from this view.

New files: `models-compare-view.swift` (the page, its player and columns), `models-compare-run.swift` (the two passes with handed in prepare, transcribe, release, reload, dictionary, cleanup and clock steps), `models-compare-diff.swift` (the word alignment as a pure function) and `models-compare-clip.swift` (the minutes with speech and the temporary mono clip). Changed: the footer row of the Meetings job table in `models-view.swift`, one preview field in `models-list-layout.swift`, the pass flags and a per-backend unload in `transcription-runtime.swift`, the comparison gate in `controller.swift`, the waveform data type widened by one word in `meeting-recording-player-view.swift`, and the picture states in `models-state-shots.swift`.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Built on branch `layout-025` from the branch of phase 024, in three commits: the alignment, clip and run. The runtime flags and the controller gate. The page, its button, the tests and the pictures. The title bar, the table columns and the pane of phase 024 were not changed. What this phase needs from the later commits of phase 024 stands in the live handover of this phase.

The tests feed made up texts through handed in transcribers and a made up clock. No test loads a model, plays sound, calls a service or opens the real library. The clip of a test is a made up file in a temporary folder. One test per way out proves the run stops and changes no store file: the view closes, a meeting starts through the controller helper, and a pass fails.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Call the pass that returns text, never re-transcribe | The stored meeting stays as it is |
| Order the passes in the run itself | The model gates are per backend and do not order two backends |
| No right or wrong names | There is no true text to check against |
| No count of wrong names. The page counts differing words and marks dictionary names that one text has and the other lacks. | the app cannot know which text is right. |
| A menu on the title picks the meeting. | the drawing shows the title and no other picker. |
| The minute starts at the first minute with speech. | a fixed start can be silent or past the end. |
| Only Meetings gets the comparison first. | the drawing shows it for Meetings and dictation and captions work differently. |
| A differing run takes the neutral plate with a single underline, dictionary names included | The mark says a difference and never a verdict, and the underline carries it without colour alone |
| The pass counts no meeting transcription and records no speed | A trial minute is not a meeting and must not move the stored measurements |
| Try again reruns the failed pass and a left pass carries the right pass behind it | The done column keeps its text while the other pass runs again |
| The way back stands in the Settings section bar as Back to models with Escape | The section bar is the one bar the Settings page draws for Models |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Build and pictures | `bash ~/transcriber-recovery/lanes/d129/layout/lane.sh start 025 r6 . 'models-2@1120x660@scale100,25-models-failed'` printed `RESULT BUILT AND DRAWN, NO TESTS` at the built commit. The other sizes and states stand in runs r2 to r5 of this phase |
| Unit suites | Written and registered in the gate and a shard. They did not run in this phase by the code-first rule. The joined run of the main session runs `--filter ModelsCompare` |
| Budget before and after | None taken after, by the code-first rule. The before numbers stand in runs/002/base |
| Document checkers | `python3 scripts/checks/convention_check.py app` printed violations=0. `python3 -I scripts/checks/check_playbook_scenarios.py --playbook app/manual-testing-playbook --catalog app/feature-catalog` printed violations=0. The catalog anchor checker counts 74 violations of line drift outside this page, none in it |
| Packet strict validation | `validate.sh <packet> --strict` printed RESULT: PASSED |
| Operator tries in the running app | Open. The operator answer and the tries stand open |

Paperwork pass on 2026-12-28 against the current tree and the joined runs joined-36 (10,046 tests at 24a7e1c93) and joined-34 (at d994873de).

- ModelsCompareTests passed in joined-36 (tests-80.log rc=0), app/native/tests/transcriber-tests/models-compare-tests.swift:16.
- Budget boxes stay open. PerformanceBudgetTests stands in neither joined run.
- Boxes that need a person stay open. They name the operator try, the drawing review, a keyboard try, a VoiceOver pass or a real device, as the row says.
- Strict validation ran in this pass with the strict validate script. Its result stands in the phase commit.

<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. One minute cannot show how a model does on a whole meeting.
2. The meeting menu lists the meetings of the current library rows with a saved recording.
3. The seconds of a pass exclude loading by preparation before the timed span. A first chunk can still pay voice detection loading inside its pass.
<!-- /ANCHOR:limitations -->

---
