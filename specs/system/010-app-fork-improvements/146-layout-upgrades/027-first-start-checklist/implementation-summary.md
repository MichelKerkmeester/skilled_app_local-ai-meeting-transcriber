---
title: "Implementation Summary"
description: "First start as one checklist page of seven steps, built and drawn. Tests run on the joined version by lane rule, and the operator answer stays open."
trigger_phrases:
  - "first start checklist implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/027-first-start-checklist"
    last_updated_at: "2026-12-28T07:00:00Z"
    last_updated_by: "builder-layout-027"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Operator try and drawing review stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-027"
      parent_session_id: null
    completion_pct: 74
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
| **Spec Folder** | 027-first-start-checklist |
| **Completed** | Built and joined. The operator try, the drawing review and the budget box stay open |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

One checklist page in the setup window (`app/native/sources/native-app/onboarding-view.swift`), in the drawing order Speech model, Microphone, Try your voice, Sound of the call, Dictation key, Write in other apps and Your calendar. A use that needs fewer steps lists fewer. Dictation alone lists five, meetings alone four and voice notes alone four.

The top bar holds the brand mark and Transcriber at the left and Finish setup later at the right, or Close once every step is done. Below it stand the title, the count of done steps with the privacy line or the change line at the right, and the progress bar. Name and use choice stand above the list behind a Change button that opens both.

A row opens its step in a card under the row. A done row has a check and its result. A skipped row says Skipped and is not counted. Every present screen content moved into its card without changing its permission code, download code, recorder or practice lifecycle. The microphone card asks once with Allow microphone and Skip microphone. The practice dictation stands in Try your voice and names the step that grants a missing permission, with a button that opens it. The permission restart is offered before the practice test once the required permissions stand.

Finish setup later and Close leave setup and open the app. The first run writes its settings once. Finish setup later keeps the progress file, so reopening shows the same done and skipped steps. A running model download continues after leaving. Setup opens again from Settings, General, under Set up again. A reopened setup writes only what changes in a step: the model step writes the speech model, the key step writes the dictation key, and the name, use and meeting start choice write their own setting.

The window opens at 800 by 560, resizes down to 520 points wide, and closes with its close button, Command-W or Escape for the open card. Tab moves through rows and buttons, Space opens a row and Return runs the main button of the open card. Cards open without movement under Reduce Motion.

Progress version 6 stores done and skipped checklist steps. A version 5 file still reads, with the steps a saved walk had passed marked done. A broken progress file starts setup fresh, as before.

The design system gained the checklist row in `app/native/sources/native-app/design-system/molecules/setup-steps.swift`, its gallery rows and its components screen sample. The feature catalog and both playbook scenarios describe the checklist page and its permission cards. The wanted changelog and code skill text stand in the lane handover file for the main session to join.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Built in the layout-027 worktree on the shared lane. Lane run-1 reached a clean build on its fourth try after three compile repairs. Joined-1 drew the first picture round and showed the tall cards falling below the 800 by 560 shot fold, so the setup shots moved to a 1120 by 900 window and the fixtures gained explicit permission snapshots. Joined-2, joined-3 and joined-4 redrew every setup state and printed RESULT: PASSED. The lane runs in code-first mode, so it builds and draws on phase runs and reserves suite execution for the joined version. No real macOS permission was requested in any test, and no installed app was started, stopped or quit.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Keep the permission code and move only its drawing | It is the part that is hard to test and easy to break |
| Reopen writes per step | The first run write would overwrite a user's own keys and models |
| Name and use choice stand above the list | They are not one of the seven steps and must stay |
| The first speech model stays the one the app picks today and its row names it | A layout phase does not change a default |
| A use that needs fewer steps lists fewer | A step that does not apply only adds noise |
| Set up again stands in Settings, General | General holds how the app starts |
| Phases 027 and 028 can land apart | Without 028 the practice of today stays in step 3 |
| Every write of the first run has one owner step | User name and use case above the list, speech model to step 1, dictation key to step 5, meeting start choice to step 4, the completion flag and tab to leaving setup |
| A passed step in a version 5 file counts as done | The resume contract of the phase, even where the old Set up later path also passed the access view |
| The setup rail types stay catalogued | The rail view is no longer drawn by the window, and its logic and gallery stay proven for the components screen |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Lane build, run-1 | Build 4 exit 0 after three compile repairs in the held turn |
| Lane pictures, joined-1 to joined-4 (`bash $L start 027 joined-2 - <shots>`, then wait) | RESULT: PASSED on joined-2, joined-3 and joined-4, each picture batch at 0 issues. Joined-1 printed BUILT AND DRAWN, NO TESTS by the code-first rule |
| Suite execution | Not run on phase runs. The lane reserves it for the joined version, so SetupChecklist, OnboardingProgress, OnboardingFlow, OnboardingRedesign, SettingsSectionList, the design system suites, PermissionRestartRecovery, AccessibilityPermissionGuide, WindowResize and PerformanceBudgetTests are compiled (build-tests) but not executed here |
| Performance before | runs/002/base/PerformanceBudgetTests.log: 0 instruction failures |
| Performance after | Not taken, reserved for the joined run with the suites |
| Convention checker (`python3 -I scripts/checks/convention_check.py app`) | violations=0 |
| Catalog anchors checker (`python3 -I scripts/checks/check_catalog_anchors.py --catalog app/feature-catalog --root app --features app/maintenance/features.tsv`) | violations=0 after repointing the lines my insertions shifted |
| Playbook scenarios checker (`python3 -I scripts/checks/check_playbook_scenarios.py --playbook app/manual-testing-playbook --catalog app/feature-catalog`) | violations=0 |
| Drawing pairs (`python3 specs/system/010-app-fork-improvements/146-layout-upgrades/scripts/drawing-check.py sheet 027 <round-1 folder>`, then check) | Round 1 sheets drawn and judged by the builder in drawing-check.json. Eight points per drawing stand as same or accepted with a reason and source. The independent reviewer and the operator answer stay open, so drawing-check prints RESULT: FAILED with those two faults only |
| Manual permission tries | Not run. No test requested a real macOS permission, and the installed app was never started |

Paperwork pass on 2026-12-28 against the current tree and the joined runs joined-36 (10,046 tests at 24a7e1c93) and joined-34 (at d994873de).

- SetupChecklistTests passed in joined-36 (tests-75.log rc=0), app/native/tests/transcriber-tests/setup-checklist-tests.swift:11.
- Budget boxes stay open. PerformanceBudgetTests stands in neither joined run.
- Boxes that need a person stay open. They name the operator try, the drawing review, a keyboard try, a VoiceOver pass or a real device, as the row says.
- Strict validation ran in this pass with the strict validate script. Its result stands in the phase commit.

<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The Command-K reopen action is not wired. Each page builds its own Command-K action list, so there is no central panel to add it to. The Settings entry works, and the shared action title stands in SetupChecklistLogic for the panel that takes it later.
2. A version 5 walk that skipped permissions with Set up later resumes with those steps marked done, because the old file cannot tell a passed gate from a skipped one.
3. Done facts under the list stand below the fold at the drawing height and need a scroll in a 660 point window.
4. Permission dialogs, the drag guides, keyboard use, VoiceOver and the restart belong to macOS and the running app. The operator tries them there.
<!-- /ANCHOR:limitations -->
