---
title: "Goal: Transcript with rows, speaker choice and a player with lanes"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "meeting transcript player goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/005-meeting-transcript-player"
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
# Goal: Transcript with rows, speaker choice and a player with lanes

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person reads the lines, chooses a speaker and moves through the recording from a player at the foot that shows who speaks when.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `transcript-1`, `transcript-2`, `transcript-3` are the model. A difference stands only with a reason and its source |
| D2 | No schema change and no stored speaker segments |
| D3 | No highlight per word, since the app stores no word times |
| D4 | Skip silence starts off and lanes start closed. Both choices are remembered |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] Each turn is one row with play, time, face, name and words, and pressing play or the time starts there, and `TranscriptPlayFromLineTests` reports 0 issues
- [ ] The player stays at the foot with time, waveform or lanes, speed, "Skip silence" and "Show lanes", and `MeetingPlaybackModelTests` reports 0 issues
- [ ] With one speaker chosen only that speaker's rows and lane show and playback passes over the others, and `MeetingSpeakerLanesTests` reports 0 issues
- [ ] Edit transcript, split recording, speaker naming, Add to notes and skip back and forward still work, and `MeetingPageTests`, `MeetingDetailActionPanelTests` and `MeetingSplitServiceTests` report 0 issues
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 005` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 005` from the packet folder prints `RESULT: PASSED`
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
| Build | Built and drawn on `layout-005` | Lane runs round2 to round5. Round5 at `5540a9f5f` printed `RESULT PASSED` for the build and the pictures. Tests compiled and did not run, under the code-first instruction |
| Drawing review | Open | The pairs stand in the live round folder at `~/transcriber-recovery/lanes/d129/layout/live/005/round-1/` |

### Deviations and findings

| Item | Note |
|------|------|
| Lane label threshold | The spec measure of 760 stands on the player width in the plan reading. The app measures the player at 480 points, because the page column beside the rail caps the player and a window measure would hide the labels at every allowed width |
| Silence cache | Kept in the session. A file cache like the waveform cache is not built |
| Changelog shape checker | The checker the spec names is not in this tree. The wanted changelog text stands in the phase handover |
<!-- /ANCHOR:log -->
