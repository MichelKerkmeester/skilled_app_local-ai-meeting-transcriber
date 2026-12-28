---
title: "Goal: Templates page with a standing list, note blocks and a command line"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "templates list and command line goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/043-templates-list-and-command-line"
    last_updated_at: "2026-12-27T00:00:00Z"
    last_updated_by: "claude-session"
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
# Goal: Templates page with a standing list, note blocks and a command line

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** The Templates page always shows its list at the left and its blocks as a note, and an agent can make and change a template through the command line while the app shows it at once.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawing version A (`templates-b` states 1, 2 and 5) is the model for the blocks. States 3 and 4 are not chosen. The list of the earlier drawing stands, its blocks do not |
| D2 | The page opens on the default template. An unsaved draft is offered in the list and never opens by itself. Discard asks first |
| D3 | The stored text of a template stays the truth. Opening a template and saving it back without an edit changes no byte |
| D4 | Meeting and Daily are the owner's own templates. Nothing renames, rewrites or deletes one through this phase |
| D5 | The command line writes through the relay the settings command uses while the app runs, and refuses a template being edited in the app |
| D6 | There is no delete on the command line. Making a template the default needs an explicit flag |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] The list stands at the left with New template, the offered draft, Yours and Built in, its edge pulls, and the page opens on the default with a draft present Proof: TemplatesCommandTests passed in joined-36, app/design-system/pages/templates/screenshots/templates-b-1.png stands.
- [x] Blocks at rest have no plate and no code, the plus between blocks and Add a block open one menu of kinds, and drag, keyboard moves and undo stay Proof: TemplateBlockEditorTests passed in joined-36, app/design-system/pages/templates/screenshots/templates-b-2.png stands, with templates-b-5.png beside it.
- [x] `transcriber-cli templates list, get, check, create and update` work beside the settings command, with `--json`, a copy of the old version on update and no delete Proof: TemplatesCommandTests passed in joined-36 (tests-84.log rc=0), app/native/tests/transcriber-tests/templates-command-tests.swift:12.
- [x] A template the command line made shows Made with AI and its date, and an older build still reads the config Proof: app/design-system/pages/templates/screenshots/templates-made-with-ai.png stands.
- [x] Tests with their own library and config cover list order, opening on the default, the round trip, every fault of check, create, update with its copy, the refusal while edited and the live relay. The tests compile in the lane build and did not run on this commit Proof: TemplatesCommandTests and TemplatesRelayTests passed in joined-36, past the code first note in the row.
- [x] `bash L/check.sh . 6` shows no FAIL and `violations=0` Proof: bash L/check.sh . 6 prints no FAIL and violations=0 (run 2026-12-28)
- [x] One lane build draws the chosen states at 100 percent, the first at 150 percent and at the smallest window, each opened beside its drawing Proof: app/design-system/pages/templates/screenshots/templates-b-1.png stands, with templates-b-smallest.png beside it.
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
| Build | In Progress | Muse Ember builds in branch `layout-tpl` since 2026-12-27 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
