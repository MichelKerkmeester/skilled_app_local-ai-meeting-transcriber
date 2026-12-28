---
title: "Goal: Change shortcuts in their own row"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "shortcuts in row goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/026-shortcuts-in-row"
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
# Goal: Change shortcuts in their own row

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person changes, clears or restores a key where they read it and sees at once when it clashes.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `shortcuts-1` are the model. A difference stands only with a reason and its source |
| D2 | No default key changes and no new shortcut is added |
| D3 | Menu keys and screen keys stay fixed |
| D4 | Reset all asks first and restores what it restores today |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] Each of the four global shortcuts is recorded, cleared and added back in its own row, and the `ShortcutsRows` suite reports 0 issues Proof: ShortcutsRowsTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:14.
- [x] A clash shows its sentence under the row and a count that jumps to it, in `ShortcutsRows` and `ShortcutsTable` with 0 issues Proof: ShortcutsRowsTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:14; ShortcutsTableTests passed in joined-36 (tests-81.log rc=0), app/native/tests/transcriber-tests/shortcuts-table-tests.swift:14.
- [x] The filters All, Changed and Free work together with the search, in `ShortcutsRows` with 0 issues Proof: ShortcutsRowsTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:14.
- [x] Reset all gives the same config as the reset of today, in a comparing test with 0 issues Proof: ShortcutsRowsTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:14.
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 026` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 026` from the packet folder prints `RESULT: PASSED`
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
| Build | Built and drawn | Lane r2 build exit 0 and RESULT PASSED for the draw. Tests run on the joined version. Reviewer and operator answer open |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
