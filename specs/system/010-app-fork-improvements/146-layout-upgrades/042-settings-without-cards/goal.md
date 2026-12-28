---
title: "Goal: Settings without cards"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "settings without cards goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/042-settings-without-cards"
    last_updated_at: "2026-12-27T16:30:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the durable directive"
    next_safe_action: "Build the flat form, the shared heading and the hover plate"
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
# Goal: Settings without cards

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** Every settings page reads as one flat form as Shortcuts does. A heading names its group in capitals and gray in the same style as the row names under it. No setting, row, default or key changes.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings settings-1, settings-2 and settings-3 are the model. A token, the size ladder or a spec decision that differs from a drawing wins, and the difference stands in the record with its source |
| D2 | `SettingsGroup` keeps two styles. The flat `form` is the settings look. The card form leaves with its last user |
| D3 | Headings keep their words in copy, in search and in VoiceOver. The view alone draws the capitals |
| D4 | A heading takes the style of the row names under it. Settings rows take the body style. Shortcut rows take their list title size |
| D5 | Dependent rows stay indented and disabled under their switch. A row that opens something is one button over its full width with a hover plate |
| D6 | No setting, row, default or key is added, removed or renamed |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] Every settings page draws as a flat form. General, Meetings, Dictation, Models, Shortcuts, Notifications, Calendar, Privacy, Appearance, Experimental and About were checked, with the sheets and onboarding that use the same parts Proof: SettingsFormStyleTests and SettingsGroupedCardsTests passed in joined-36, implementation-summary.md stands with the surfaces table.
- [x] A section heading is gray capitals in exactly the style of a row name. The same heading stands on Shortcuts Proof: test headingStyleEqualsItemStyle (app/native/tests/transcriber-tests/settings-section-list-tests.swift:523) passed in joined-36 in SettingsFormStyleTests.
- [x] The heading tests fail on the code before this phase and pass after it. No card form style stands in the settings sources Proof: SettingsFormStyleTests passed in joined-36, and no SettingsGroupStyle.card stands in settings-view.swift, settings-page.swift or settings-section-list.swift (run 2026-12-28).
- [x] One picture run draws every drawn state at 100 percent, the first drawn state at 150 percent and the smallest window. Each picture was opened beside its drawing Proof: app/design-system/pages/settings/screenshots/23g-settings-page.png stands, and the picture rounds stand in implementation-summary.md.
- [x] The checkers of the app print no FAIL and violations=0 Proof: bash L/check.sh . 6 prints no FAIL and violations=0 (run 2026-12-28)
- [x] The operator answer and the try in the running app stay open and are named as open Proof: T013 stands open above and the closure statement names it open.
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
| Code | Built | The flat form, the shared heading and the hover plate stand in the sources |
| Pictures | Done | Lane runs r1, r150, rsmall and rds drew every state. The pictures stand in the live folder round 1 |
| Tests | Written, not run | The tests failed on the old code by their source pins. They run once on the joined version |

### Deviations and findings

| Item | Note |
|------|------|
| Drawing weight | The drawings set row names and headings at semibold. Both take the headline token, 14 points semibold, and Shortcuts the 13 point semibold at its row size |
| Models and sheets | Models rows and the People sheet keep their own cards. They are checked, not converted, because they are not settings groups. Calendar blocks and the About version block draw flat in Settings |
<!-- /ANCHOR:log -->
