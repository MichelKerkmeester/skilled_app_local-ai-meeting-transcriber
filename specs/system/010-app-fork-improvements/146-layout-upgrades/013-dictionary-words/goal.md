---
title: "Goal: Show every dictionary word with its category, what it was heard as and its corrections"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "dictionary words goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/013-dictionary-words"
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
# Goal: Show every dictionary word with its category, what it was heard as and its corrections

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person sees each word once, what the app mishears it as, how often it fixed it and in which sentences.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `dictionary-1` are the model. A difference stands only with a reason and its source |
| D2 | The person picks a category. No model does |
| D3 | How words are matched stays as it is |
| D4 | The log of corrections holds no sentence and records nothing in private mode |
| D5 | The review view belongs to phase 014 |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] Each written word is one row with category, heard forms and corrections, and the view switch, search and category chips narrow it, and `DictionaryWordsTests` and `DictionaryBrowserTests` report 0 issues
- [ ] The pane shows up to five sentences from meetings and a click opens the meeting at that line, and the log holds no sentence, and `DictionaryCorrectionLogTests` reports 0 issues
- [ ] The category is kept in `config.json`, export, import and the command line, and an old config opens unchanged, and `DictionaryConfigFileTests` reports 0 issues
- [ ] Add, edit, duplicate, delete, bulk actions, import, export and the command line still work and matching is as fast, and `DictionaryPageActionTests`, `DictionaryCLIReadTests`, `DictionaryCLIWriteTests` and `CustomWordMatcherPerfTests` report 0 issues
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 013` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 013` from the packet folder prints `RESULT: PASSED`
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
| Build | In Progress | Muse Ember max builds in branch `layout-013` since 2026-12-26 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
