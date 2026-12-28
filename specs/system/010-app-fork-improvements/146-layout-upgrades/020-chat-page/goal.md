---
title: "Goal: Make Chat a page with scope, steps and numbered sources"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "chat page goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/020-chat-page"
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
# Goal: Make Chat a page with scope, steps and numbered sources

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person asks about a chosen set of meetings on a page, watches what the app reads and checks each statement against its quote and time.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `chat-1`, `chat-2`, `chat-3` are the model. A difference stands only with a reason and its source |
| D2 | What is sent to a model stays as it is, and no provider is added |
| D3 | A suggestion fills the field and never sends |
| D4 | A step shows only what the app really ran |
| D5 | The floating chat window stays. "Into a note" comes with phase 021 |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] The Chat row opens a page with chat list, conversation and sources, and `ChatPageLayoutTests` reports 0 issues Proof: ChatPageLayoutTests passed in joined-36 (tests-62.log rc=0), app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15.
- [x] Each limit of the scope is a chip with a cross and the meeting count follows, in `ChatPageLayoutTests` with 0 issues Proof: ChatPageLayoutTests passed in joined-36 (tests-62.log rc=0), app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15.
- [x] A finished answer has numbered marks, and its source opens the quote or plays from its time, in `ChatPageLayoutTests` with 0 issues Proof: ChatPageLayoutTests passed in joined-36 (tests-62.log rc=0), app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15.
- [x] Every function of the chat of today works on the page and in the floating window, and `ChatPopoverLayoutTests` reports 0 issues Proof: ChatPopoverLayoutTests passed in joined-36 (tests-65.log rc=0), app/native/tests/transcriber-tests/chat-popover-layout-tests.swift:38.
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 020` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 020` from the packet folder prints `RESULT: PASSED`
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
| Build | In Progress | Muse Ember max builds in branch `layout-020` since 2026-12-26 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
