---
title: "Goal: Put the meeting list beside the shell and let a drag insert it"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "terminal meeting files goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/022-terminal-meeting-files"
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
# Goal: Put the meeting list beside the shell and let a drag insert it

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person finds a meeting beside the shell and drops its number or title into a command they then run themselves.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `terminal-1` are the model. A difference stands only with a reason and its source |
| D2 | Inserted text never runs. No Return is ever sent |
| D3 | Opening the page starts no process |
| D4 | There is no new command line command |
| D5 | Private mode ends every tab |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] A drag inserts the meeting number and an Option-drag the quoted title, and `TerminalMeetingFilesTests` reports 0 issues Proof: TerminalMeetingFilesTests passed in joined-36 (tests-60.log rc=0), app/native/tests/transcriber-tests/terminal-meeting-files-tests.swift:16.
- [x] Control characters become spaces and a title with quotes, `$` or backticks reaches the shell as one word, in the character and quoting tables of `TerminalMeetingFilesTests` with 0 issues Proof: TerminalMeetingFilesTests passed in joined-36 (tests-60.log rc=0), app/native/tests/transcriber-tests/terminal-meeting-files-tests.swift:16.
- [x] Shell and Agent are tabs that each keep their own process, and the `AgentTerminal` suites report 0 issues Proof: AgentTerminalFolderPreparerTests, AgentTerminalGuardrailTests and AgentTerminalLaunchPlanTests passed in joined-36.
- [x] The list folds behind a button before the terminal falls under 420 points, in a width test with 0 issues Proof: TerminalMeetingFilesTests passed in joined-36 (tests-60.log rc=0), app/native/tests/transcriber-tests/terminal-meeting-files-tests.swift:16.
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 022` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 022` from the packet folder prints `RESULT: PASSED`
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
| Build | In Progress | Muse Ember max builds in branch `layout-022` since 2026-12-26 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
