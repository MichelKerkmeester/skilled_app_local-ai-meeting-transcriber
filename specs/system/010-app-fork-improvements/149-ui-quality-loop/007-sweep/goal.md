---
title: "Goal: Sweep the whole app area by area until one round is clean"
description: "The durable directive of the sweep loop: its rotation, its areas, its executors and the criteria that decide when it is done."
trigger_phrases:
  - "ui sweep goal"
  - "whole app sweep loop"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/007-sweep"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the sweep goal and rotation from the approved plan"
    next_safe_action: "The main session pins the loop after parts-build and finder"
    blockers: []
    key_files:
      - "loop.md"
      - "scripts/sweep-proof.py"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-007"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
# Goal: Sweep the whole app area by area until one round is clean

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** The whole app passes one full sweep round with no P0 or P1 interface fault, measured by the finder and judged by Sonnet.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | Loop: rotation. Cap: at most 4 rotations. No-progress exit: a rotation that repairs nothing while P0 or P1 findings remain goes to the owner. |
| D2 | The rotation goes over nine areas: meetings-and-folders, meeting-page, people-and-dictionary, templates-and-settings, chat-insights-terminal, search-menus-side-nav, notch-notices-recording-menu-bar, onboarding-with-sheets, calendar-p0. The present Calendar gets only P0 repairs, because it is replaced. |
| D3 | Per area: find (the finder plus the look of Sonnet), refute (false finds go, findings with one cause are joined), repair (in the shared part, with a test that fails first), check (this area and its neighbours, speed inside its limits). Every step covers the seven rules, including rule 7 gray ink faults with the inks per kind and stored Markdown marks. |
| D4 | Areas are searched side by side. Repairs in shared parts are joined one at a time by the main session. The builder never judges its own area. |
| D5 | Executors: Sonnet 5.6 medium draws, builds and judges all design work, one at a time. DeepSeek flash high through opencode builds the logic. Muse Ember 1.1 max removes Quill and Cotypist. The main session joins, tests and installs. The owner on 28 December 2026: "Put all design work on sonnet 56 medium, use muse max for deprecation of cotypist and other one use deepseek flash high on logic work" |
| D6 | Where a page gets its own state because the measurements ask for it, the trial runs on Chat first and is kept only at a gain of 15 percent or more. |
| D7 | Done is one full round without a P0 or P1 finding. The finder then stays in the full test. |
| D8 | Every step is proven by `scripts/sweep-proof.py` from raw finder output, commit footers and test receipts, never from a typed verdict. The script, the receipt helper and the finder file are protected; the main session holds the hidden fault list and runs it itself. |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] `node .skilled/skills/system-deep-loop/deep-loop/scripts/loop.cjs check --packet specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep` prints `ok: true`
- [ ] Every area of every step stores its evidence under `evidence/<area>/` and passes `scripts/sweep-proof.py <step>`
- [ ] Every repaired finding has a commit with `Fixes: <id>` that changes an app source and a test, and a passing repair receipt
- [ ] `loop.cjs status` prints `"stop":"done"` after one full rotation with no P0 or P1 finding
- [ ] Every area covered rule 7 gray ink faults with the inks per kind and stored Markdown marks, and each repair moved its line to the token its kind names
- [ ] The neighbour test checks pass, speed stays inside its limits, the finder stays in the full test, and `validate.sh` prints `RESULT: PASSED`
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:log -->
## 4. LOG

Everything below is VOLATILE. It is not part of the directive, it is not copied into the objective, and it is expected to grow.

### Progress

| Item | State | Evidence |
|------|-------|----------|
| Loop files | Done | `goal.md`, `loop.md` and `scripts/sweep-proof.py` authored on 2026-12-28; `loop.cjs check` prints `ok: true` |
| Rotations | Pending | Starts after `parts-build` and `finder` |

### Deviations and findings

| Item | Note |
|------|------|
| Calendar area | It is its own area, `calendar-p0`, limited to P0 repairs because the present Calendar is replaced by the Calendar of packet 152 |
| Rule 7 | The sweep covers rule 7 gray ink faults in every area with the inks per kind: `textPrimary` white for names, tasks, values, working labels and chosen choices; `textRow` off white for running text, descriptions, messages, states, errors, consent and working icons; `textTertiary` gray only for captions, column heads, form labels, facts beside a thing, empty hints, disabled controls and pointing marks; `textLabel` only for unchosen tab or choice; `textSecondary` and `textReading` gone |
<!-- /ANCHOR:log -->
