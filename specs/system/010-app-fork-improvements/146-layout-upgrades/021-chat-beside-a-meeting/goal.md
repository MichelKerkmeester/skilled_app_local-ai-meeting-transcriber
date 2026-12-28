---
title: "Goal: Dock chat beside a meeting with a suggestion that waits in the note"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "chat beside a meeting goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/021-chat-beside-a-meeting"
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
# Goal: Dock chat beside a meeting with a suggestion that waits in the note

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person asks about the open meeting with the note in view and decides for each line from chat whether it enters the note.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `chat-4` are the model. A difference stands only with a reason and its source |
| D2 | Nothing enters a note before the person presses Keep |
| D3 | Keep writes to My notes and leaves the summary alone |
| D4 | During a live recording Ask works as today |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] Command-J opens the chat beside the note, which stays editable, and `ChatBesideMeetingTests` reports 0 issues Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15.
- [x] "Into a note" makes one pending card that survives a restart, Keep adds the line once and Discard changes no note, in `ChatBesideMeetingTests` with 0 issues Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15.
- [x] "Open in Chat" opens the same conversation with its draft on the Chat page, in `ChatBesideMeetingTests` with 0 issues Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15.
- [x] When the note would fall under 760 points the floating panel opens in its place, in a width test with 0 issues Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15.
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 021` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 021` from the packet folder prints `RESULT: PASSED`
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
| Build | Pending | Starts when `verify.sh 004 build` and `verify.sh 020 build` pass |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
