---
title: "Goal: Delete meeting audio after a set time and choose automatic summaries"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "audio cleanup and automatic summary goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/031-audio-cleanup-and-automatic-summary"
    last_updated_at: "2026-12-26T08:00:00Z"
    last_updated_by: "main-session"
    recent_action: "Authored the durable directive"
    next_safe_action: "Build after the items the loop names"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-upgrades"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
# Goal: Delete meeting audio after a set time and choose automatic summaries

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person frees disk space without losing a transcript and decides when a summary is written.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `settings-1` are the model. A difference stands only with a reason and its source |
| D2 | Audio clean up starts off and runs only for a time the person confirmed |
| D3 | Transcript, notes, speakers, dictation audio and screen recordings are never removed |
| D4 | Deleted audio does not come back, and the dialog says so |
| D5 | With automatic summaries off the title request stays, and the setting says that a short part is sent |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] The dialog counts meetings and space, and the first run removes nothing it did not count, and the `MeetingAudioCleanup` suite reports 0 issues Proof: MeetingAudioCleanupTests passed in joined-36 (tests-29.log rc=0), app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:43.
- [x] A file is removed only when every guard holds, tested by breaking one guard at a time in a temporary folder with 0 issues Proof: MeetingAudioCleanupTests passed in joined-36 (tests-29.log rc=0), app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:43.
- [x] With the summary switch off no stop and no import asks for a summary, and the `MeetingSummaryPolicy` suite reports 0 issues Proof: MeetingSummaryPolicyTests passed in joined-36 (tests-25.log rc=0), app/native/tests/transcriber-tests/meeting-summary-policy-tests.swift:10.
- [x] A meeting without its audio says when and why, and one marked "Keep this meeting's audio" keeps it, in tests with 0 issues Proof: MeetingAudioCleanupTests passed in joined-36 (tests-29.log rc=0), app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:43.
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 031` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 031` from the packet folder prints `RESULT: PASSED`
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:log -->
## 4. LOG

Everything below is VOLATILE. It is not part of the directive, it is not copied
into the objective, and it is expected to grow. Progress, evidence, deviations
and findings belong here.

### Progress

| Item | State | Evidence |
|------|-------|----------|
| Build | Pending | Starts when `verify.sh 023 build` pass |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
