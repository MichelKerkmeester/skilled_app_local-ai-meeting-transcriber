---
title: "Goal: A voice test that shows words live"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "first start voice test goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/028-first-start-voice-test"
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
# Goal: A voice test that shows words live

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person says one sentence right after allowing the microphone and sees that the app hears them.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `onboarding-2` are the model. A difference stands only with a reason and its source |
| D2 | No sound and no text of the test is kept or pasted |
| D3 | The test needs the microphone and a model and asks for nothing else |
| D4 | No hosted model takes part |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] The words appear while or after the person speaks, and "That works" is enabled only when it was loud enough and matches, and the `VoiceTest` suite reports 0 issues Proof: VoiceTestTests passed in joined-36 (tests-114.log rc=0), app/native/tests/transcriber-tests/voice-test-tests.swift:12.
- [x] The microphone stops on close, on a starting meeting and after 20 seconds, and no file stays behind, in `VoiceTest` with 0 issues Proof: VoiceTestTests passed in joined-36 (tests-114.log rc=0), app/native/tests/transcriber-tests/voice-test-tests.swift:12.
- [x] Every language a model can be set to has its own sentence, in `VoiceTest` with 0 issues Proof: VoiceTestTests passed in joined-36 (tests-114.log rc=0), app/native/tests/transcriber-tests/voice-test-tests.swift:12.
- [x] Skip is there in every state, and a lost device or failed session offers Again, in `VoiceTest` with 0 issues Proof: VoiceTestTests passed in joined-36 (tests-114.log rc=0), app/native/tests/transcriber-tests/voice-test-tests.swift:12.
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 028` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 028` from the packet folder prints `RESULT: PASSED`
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
| Build | In Progress | Built and drawn in lane runs build-1 to build-4, zoom150 and zoom200 on branch `layout-028`. The joined suites, the drawing review, the operator answer and the real microphone try stay open |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
