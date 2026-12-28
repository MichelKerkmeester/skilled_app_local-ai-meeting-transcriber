---
title: "Implementation Summary"
description: "Step 3 is a voice test with live words and a loud and match verdict, and the dictation practice moved into the Dictation key step. Built and drawn in lane runs. Tests run on the joined version by lane rule, and the operator answer stays open."
trigger_phrases:
  - "first start voice test implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/028-first-start-voice-test"
    last_updated_at: "2026-12-28T07:00:00Z"
    last_updated_by: "builder-layout-028"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "A voice try and the operator try stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-028"
      parent_session_id: null
    completion_pct: 72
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
| **Spec Folder** | 028-first-start-voice-test |
| **Completed** | Built and joined. A voice try, the operator try, the drawing review and the budget box stay open |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

Step 3 Try your voice now holds the voice test card (`app/native/sources/native-app/voice-test-card.swift`). The card names a sentence in the language the chosen model is set to and records from the chosen microphone with no key to hold. It shows the words while the person speaks with the unfinished end dimmed, and it works with a live Parakeet, Whisper or Bodhan session. Apple Speech records the same way and shows its words after a pause of about one second. The card says Loud enough and whether the words match. That works is enabled only when the voice was loud enough for one second in total at a level of at least 0.35 and at least three quarters of the sentence words appear in order. Skip is there in every state, Again starts over and That works marks the step Voice test passed and opens the next step that waits. Escape is Skip and Return is That works while it is enabled.

One session (`app/native/sources/native-app/voice-test-session.swift`) owns the capture and the model session. The capture, the clock, the model session and the temporary folder are handed in. The attempt stops itself after 20 seconds, on a failed device and on a failed model session, and the host stops it when the card closes, the window closes, the step is skipped, a meeting starts or the app quits. Every way out stops the capture, cancels the model session and removes the temporary file. No sound and no text of the test is kept or pasted and nothing is added to dictations, Insights or dictionary counts. The test asks for no permission beyond the microphone the Microphone step allows.

The microphone menu lists Automatic and the present input devices and sets the dictation microphone. A long device name is cut in the middle in the menu and stands whole in its help and in VoiceOver. Below a narrow card width the menu drops under the sentence and the three buttons wrap under the hint.

Every language a supported model can be set to has its own sentence in `VoiceTestSentences` in `onboarding-setup-state.swift`. That covers the Parakeet languages, the Bodhan languages and the Whisper languages. Automatic detection and a system language read the English sentence. The English sentence is the drawn one with eight words.

The deciding numbers stand as named constants in `VoiceTestThresholds` in one place. They are starting values for a trial with real voices.

The session guards its attempts by generation. Every capture callback and model callback carries the generation of its attempt, so a late buffer, an old device failure or a cancelled model session cannot end or feed the next attempt. Each attempt writes in its own folder under the voice test folder and removes only that folder. A start sweeps folders that no running file work owns, so a crash leftover still goes at the next start. After the pause a live model gets a named finish time of two seconds. Words that arrive in that time are judged again and the checking line stands until then. A verdict that is not a match stands only after that time. A match that is also loud enough stops the capture at once and keeps the words and the checks. The elapsed time stands still at the end of the capture and a stopped attempt publishes nothing on the clock tick.

The test yields the microphone to its other owners. A meeting start, a dictation start, a computer use command and a Quil turn stop a running test through the controller. The card never starts an attempt while a meeting records, the practice dictation runs or an interactive audio owner holds the microphone. The card then names the owner and Skip still works. A standing match keeps its verdict while the model that gave it is still downloaded. The check ticks at Loud enough and at the match line are the plain line tick of the checklist done rows.

The practice dictation with the dictation key moved from step 3 into the Dictation key step, below the shortcut recorder. It keeps its present card, its live dot, timer, waveform, transcript, held key cap and discard notice. A successful practice shows its text and completes no step. The permission restart is now offered when the Dictation key step opens, because that step holds the practice.

Setup facts changed with the move. A passed voice test marks Try your voice done and its row reads Voice test passed. A stored done mark from an earlier practice still stands beside the facts.

The design system gained a paragraph on the page-local card in `app/design-system/README.md`. No shared part was added or changed. The feature catalog and the onboarding playbook describe the voice test and the moved practice. The wanted changelog and code skill text stand in the lane handover file for the main session to join.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Built in the layout-028 worktree on the shared lane, on top of the finished first start checklist. Lane run build-1 reached a clean build on its third try after two compile repairs, a factory type conversion and a width type in the new suite, and drew nine pictures. Build-2 drew the dictation key card at a taller size and the voice test at the drawing size. Build-3 drew the narrow card and the 1000 and 1920 point widths. The zoom150 and zoom200 runs drew the card at both zooms. Build-4 drew the final menu width. Every run printed RESULT: PASSED for its pictures. The lane runs in code-first mode, so phase runs build and draw only and the suites run once on the joined version. No test opened the real microphone, played sound, asked macOS for a permission, downloaded a model or called a service. Tests feed made up samples and texts through fakes. The installed app was never started, stopped or quit. The repair round then guarded the session by generation and per attempt folder, deferred a verdict that is not a match until the model had its finish time, stopped the capture at a match, yielded the microphone to the other owners and kept a standing match across a model change. The listed faults stand as tests with made up samples and fakes in the voice test suite. The suite compiles in the lane build and still runs only on the joined version.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| The practice with the key moves into the Dictation key step | The voice test takes step 3 and the practice keeps its key and its permissions |
| A model outside the live families and Apple Speech shows its reason | A hosted model must never take part in the test and a strict rule must not stop the person |
| The loud and match numbers stand as named constants in one place | They are starting values for a trial with real voices |
| Live words come from the buffered session and Apple Speech words come after the pause | The live session does not cover Apple Speech |
| One session owns the capture and stops it on every way out | A capture behind a closed card is the one fault this step must never have |
| The restart offer stands at the Dictation key step | The practice that needs Input Monitoring stands there now |
| The dictation key shots moved to a 1120 by 1400 window | The card with the practice section does not stand whole in a 900 point window and the row wrapper fades it there |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Lane build, build-1 | Build 3 exit 0 after two compile repairs in the held turn, RESULT: PASSED with nine pictures at 0 issues |
| Lane pictures, build-2 to build-4 and zoom150 and zoom200 | Each run printed RESULT: PASSED with every picture batch at 0 issues. The main state was drawn at 1120 by 660 at scale 100 beside the drawing and looked at in rounds 1 to 4 |
| Suite execution | Not run on phase runs. The lane reserves it for the joined version, so VoiceTest, OnboardingRedesign, SetupChecklist, OnboardingFlow, OnboardingProgress, the design system suites and PerformanceBudgetTests are compiled (build-tests) but not executed here |
| Performance before | runs/002/base/PerformanceBudgetTests.log: 0 instruction failures |
| Performance after | Not taken, reserved for the joined run with the suites |
| Convention checker (`python3 -I scripts/checks/convention_check.py app`) | violations=0 |
| Catalog anchors checker (`python3 -I scripts/checks/check_catalog_anchors.py --catalog app/feature-catalog --root app`) | violations=0 after repointing the lines the controller insertion shifted |
| Playbook scenarios checker (`python3 -I scripts/checks/check_playbook_scenarios.py --playbook app/manual-testing-playbook --catalog app/feature-catalog`) | violations=0 |
| Screenshot set checker (`python3 app/scripts/check_set.py app/assets/screenshots`) | The same 45 missing contact sheet images as the base tree and no new fault from this phase |
| Drawing pair (`onboarding-2`) | Drawn at 1120 by 660 at scale 100 in round 4 and looked at beside the approved drawing. The kept differences stand in the phase report. The independent reviewer and the operator answer stay open |
| Real microphone tries | Not run. Only a person with a real microphone can try the live level rule, the live words with each model family, Bluetooth start delays and a device taken by another app |

Paperwork pass on 2026-12-28 against the current tree and the joined runs joined-36 (10,046 tests at 24a7e1c93) and joined-34 (at d994873de).

- VoiceTestTests passed in joined-36 (tests-114.log rc=0), app/native/tests/transcriber-tests/voice-test-tests.swift:12.
- Budget boxes stay open. PerformanceBudgetTests stands in neither joined run.
- Boxes that need a person stay open. They name the operator try, the drawing review, a keyboard try, a VoiceOver pass or a real device, as the row says.
- Strict validation ran in this pass with the strict validate script. Its result stands in the phase commit.

<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The loud level of 0.35 and the match share of three quarters are starting values. A trial with real voices and microphones has to fix them.
2. The sentences for the less common languages are plain translations of the English one and still need a native check. A sentence nobody can read aloud fails its own test.
3. A model outside the live families and Apple Speech cannot run the test. The card names the live models to choose instead.
4. The practice with the key now stands under the shortcut recorder in one card. Whether the recorder and the practice monitor hear the same key press cleanly belongs to a try in the running app.
5. Permission prompts, a microphone route change while recording and VoiceOver belong to macOS and the running app. The operator tries them there.
<!-- /ANCHOR:limitations -->
