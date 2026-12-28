---
title: "Goal: Show the meeting recorder on one line with more on hover"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "floating recorder goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/029-floating-recorder"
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
# Goal: Show the meeting recorder on one line with more on hover

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person sees how long the meeting runs and pauses or stops it in one press, and hovers to mark or note a moment without opening the app.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `floating-1` are the model. A difference stands only with a reason and its source |
| D2 | The recorder is one line. The wings stay as a choice, by the operator's word "Line, wings optional" |
| D3 | It stays at actual size and follows no zoom |
| D4 | How audio is captured, paused and stopped stays as it is |
| D5 | The ten places and the free drag stay |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] The line shows dot, time, sound bars, Pause and Stop, and one press pauses or stops, and `FloatingRecorderTests` reports 0 issues Proof: FloatingRecorderTests passed in joined-36 (tests-68.log rc=0), app/native/tests/transcriber-tests/floating-recorder-tests.swift:14.
- [x] Under the pointer the card adds Open, Mark and Note, with Pause and Stop at the same place on screen, in `FloatingRecorderTests` with 0 issues Proof: FloatingRecorderTests passed in joined-36 (tests-68.log rc=0), app/native/tests/transcriber-tests/floating-recorder-tests.swift:14.
- [x] Mark and Note write to My notes once and lose no text typed elsewhere, and `MeetingMarkMomentTests` reports 0 issues Proof: MeetingMarkMomentTests passed in joined-36 (tests-88.log rc=0), app/native/tests/transcriber-tests/meeting-mark-moment-tests.swift:10.
- [x] Every function of the recorder of today works, and `NotchIndicatorTests` reports 0 issues Proof: NotchIndicatorTests passed in joined-36 (tests-97.log rc=0), app/native/tests/transcriber-tests/notch-indicator-tests.swift:12.
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 029` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 029` from the packet folder prints `RESULT: PASSED`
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
| Build | In Progress | Muse Ember max builds in branch `layout-029` since 2026-12-26 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
