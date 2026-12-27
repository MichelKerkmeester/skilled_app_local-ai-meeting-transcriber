---
title: "Goal: Repair the Chat start page and its scope chooser"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "chat start page goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/041-chat-start-page"
    last_updated_at: "2026-12-27T14:00:00Z"
    last_updated_by: "main-session"
    recent_action: "Authored the durable directive"
    next_safe_action: "Reproduce the fault with pictures, then rebuild the start page"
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
# Goal: Repair the Chat start page and its scope chooser

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person opens Chat, sees one centred column, chooses meetings, folders or people in a chooser that stays inside the window, and starts from a recent meeting or a plain starter.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The drawing `chat.html` with pictures `chat-1` to `chat-4` is the model for the start page. A difference stands only with a reason and its source |
| D2 | The fault is drawn on the old code first, with 300 meetings, 40 folders and 60 people, at 100 and 150 percent, narrow and wide, with none, three and forty things in scope. The cause stands in the report before the repair |
| D3 | One centred column of at most 720 points holds the title, the message field with model and attach, the scope row, four suggestions and three last chats. Chosen things show as chips on at most two lines, then a +N chip that opens the chooser |
| D4 | The chooser stands inside the window at every size and scrolls inside its list. It has search, the tabs Meetings, Folders and People, a count and Clear |
| D5 | Suggestions come from the last meetings and never wait for a model. With no meetings the page shows plain starters. Chat history, skills, settings, slash and @ stay as they are |
| D6 | The chat panel beside a meeting shares the code and keeps its look, unless the same fault stands there. The speed lane change in the chat view keeps working |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] The fault pictures stand in the live folder and the report names the cause
- [x] The start page is one centred column of at most 720 points with title, field, scope row, four suggestions and three last chats
- [x] Chips wrap to two lines at most and end in +N, and +N opens the chooser
- [x] The chooser fits inside the window at every size, scrolls inside, and its list stays quick with 300 meetings
- [x] Suggestions come from the last meetings without a model, and plain starters stand with no meetings
- [x] Every present chat function still works and stands listed in the report
- [x] `bash check.sh . 6` in the lane folder prints no FAIL and violations=0
- [x] One lane build draws every drawn state at 100 percent, the first at 150 percent and at the smallest window, and each picture was opened beside its drawing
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
| Build | Built in the worktree | Lane runs fault-1 and build-4 to build-6, pictures in the live folder round-fault and round-1 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
