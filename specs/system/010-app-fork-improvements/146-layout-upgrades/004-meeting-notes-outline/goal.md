---
title: "Goal: Meeting notes with an outline and the words behind a sentence"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "meeting notes outline goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/004-meeting-notes-outline"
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
# Goal: Meeting notes with an outline and the words behind a sentence

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person reads the note with an outline beside it and presses a time to see the lines behind a sentence without leaving the note.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `notes-1`, `notes-2` are the model. A difference stands only with a reason and its source |
| D2 | A time shows only where the note holds one. The app never guesses a time |
| D3 | A time lives in the note text as a link. There is no new store |
| D4 | Old notes are not summarised again |
| D5 | The transcript tab belongs to phase 005 |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] The finished notes page shows outline, note and details pane from left to right under one title row, and the outline scrolls to a pressed section, and `MeetingNotesOutlineTests` reports 0 issues
- [ ] A press on a time opens a pane with the speaker, the chosen line, two lines before and two after, and Escape closes it, in `MeetingNotesOutlineTests` with 0 issues
- [ ] A new summary keeps a time only when a transcript line starts there and drops a wrong one, and `MeetingSummaryClientTests` reports 0 issues
- [ ] Editing, undo, My notes, speaker naming, related meetings, screen recording and every Actions command stay reachable, and `MeetingPageTests`, `NotesBlockEditorTests` and `MeetingDetailActionPanelTests` report 0 issues
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 004` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 004` from the packet folder prints `RESULT: PASSED`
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
| Build | In Progress | Muse Ember max builds in branch `layout-004` since 2026-12-26 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
