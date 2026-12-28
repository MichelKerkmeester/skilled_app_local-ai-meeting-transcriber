---
title: "Implementation Summary"
description: "The Models page opens with the four job cards over the present list."
trigger_phrases:
  - "models jobs implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/024-models-jobs"
    last_updated_at: "2026-12-28T07:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Operator try and drawing review stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-024-models-jobs"
      parent_session_id: null
    completion_pct: 78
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
| **Spec Folder** | 024-models-jobs |
| **Completed** | Built and joined. The operator try, the drawing review, the VoiceOver pass and the budget box stay open |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The Models page opens on four job cards in the drawn order, Meetings open first. Each card names its stored model and holds a table of the choices for its job with Model, Speed, Accuracy and the job name as columns and In use, Use, Download, Connect, Update, a percent, Resume or Retry as the last column. The table shows at most four rows with the model in use among them and a more models row for the rest. Use changes the one job through its present stored choice. When live captions also write the final transcript, the Meetings card reads Same model as live captions and its Use buttons stand disabled. The details pane beside the cards keeps the present card with its variant, language and download machinery, adds the Model scores section and the effect line, and ends with the buttons of the job. All models in the page bar opens the present list unchanged, and a search typed on the job page opens it too. Cleanup, Quill and Cotypist models stay reachable there.

Speed comes only from real runs on this Mac. The transcription runtime times each finished run after preparation and stores its two durations per model in `model-speed-runs.json` beside the settings. A speed stands after five runs of at least three seconds with two minutes of audio together, over the last fifty such runs, and a bar is that speed against the fastest measured model. Accuracy bars come only from complete published records in the one reference test set of a language. No record is shipped yet, so every model shows no accuracy bar in the app and the pane says that no published figure is known. Where no visible row has a record the Accuracy column leaves the table. The picture shots hold invented runs and records of their own. The jobs list stands under the shared page bar with its hairline, the table head and rows on the card title edge, and the pane facts in two columns over the job buttons at its foot.

Status: In Progress. The tests did not run in this phase by the code-first rule. The independent reviewer judgment and the operator answer and tries in the running app stand open.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The job page reads the present list entries and calls the present actions, so downloads, deletes with their confirmations, updates, pauses and the hosted consent question run as before. `models-jobs.swift` holds the four jobs, their rows and the effect line as plain values. `model-speed-store.swift` and `model-accuracy-records.swift` hold the score rules. The full list, its pane cards and its keyboard handling are unchanged apart from the jobs switch and a hide-buttons form of the pane cards. The design system entry, the feature catalog and the playbook describe the page as built. The wanted changelog and code skill text stands in the lane handover note because the main session joins those files.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Keep the present list as All models | Nothing on the present page is lost |
| Measured speed and sourced accuracy | The operator chose it and an invented number would mislead |
| Five runs and two minutes of audio before a speed shows | One short run is mostly noise |
| Read and write the present keys | Settings, meeting menus and chat tools stay in step |
| Speed is measured on this Mac from real runs and accuracy is a published figure with its source named. A model without a source shows no bar. The operator chose this on 2026-12-26 as "Measured and sourced". | no number may be invented. |
| A speed shows after 5 runs of at least 3 seconds with 2 minutes of audio together. | fewer or shorter runs swing too much to compare. |
| Accuracy bars are drawn only within one reference test set per language. | figures from different test sets do not compare. |
| Cleanup, Quill and Cotypist stay under "All models" and open from there. | the drawing has four jobs and these three keep their present rows. |
| The Summaries card lists the summary services the app has, not "Apple Intelligence". | the app has no such service. |
| A hosted row says where the text or audio goes in place of a download size. | it has no size and a person needs to know what leaves the Mac. |
| The table shows at most four rows and the chosen one is always among them. | the card stays short and never hides what is in use. |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Code paths named in the packet | Read at `fe788acfc` |
| Commands under Measured Behavior | Run at `fe788acfc` |
| Strict validation of this packet | `RESULT: PASSED` |
| Build through the lane | Run r2 at `984549b85` prints RESULT: PASSED with build exit 0 and sixteen pictures drawn. Run r3 at `c86e82580` and run r4 at `483dad9cd` print RESULT: PASSED after the picture repairs. Repair round 1 run repair1 at `7cf15feb0` prints build exit 0 with COMMIT 7cf15feb0 and seventeen pictures drawn, each shots shard rc=0. No test ran in it by the code-first rule. |
| Tests | Not run in this phase by the code-first rule. The suites are written and compile with the build. The main session runs them on the joined version. |
| Document checkers | `convention_check.py app` prints violations=0. `check_catalog_anchors.py` prints violations=0 after the shifted line anchors were repaired. `check_playbook_scenarios.py` prints violations=0. |
| Pictures | Drawn in the lane run and looked at beside the approved drawing. See the phase report for the accepted differences. Repair round 1 drew models-1 at 1120, 1000, 1920 and 520 points, at 150 and 200 percent, every job state, and the no-accuracy state with speeds measured and no published figure. Frame tests for the page bar, the row line, the table edges and the pane foot stand in `models-jobs-tests.swift`, compiled with the build and not run. |
| Performance budget | Not run in this phase by the code-first rule. The before numbers stand in the base run of phase 002. |

Paperwork pass on 2026-12-28 against the current tree and the joined runs joined-36 (10,046 tests at 24a7e1c93) and joined-34 (at d994873de).

- ModelsJobsTests passed in joined-36 (tests-82.log rc=0), app/native/tests/transcriber-tests/models-jobs-tests.swift:16.
- Budget boxes stay open. PerformanceBudgetTests stands in neither joined run.
- Boxes that need a person stay open. They name the operator try, the drawing review, a keyboard try, a VoiceOver pass or a real device, as the row says.
- Strict validation ran in this pass with the strict validate script. Its result stands in the phase commit.

<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. No accuracy figure is collected yet. The build collects them and some models may have none.
2. The page cannot say how well a model will do on a voice. Phase 025 lets a person look for themselves.
<!-- /ANCHOR:limitations -->

---
