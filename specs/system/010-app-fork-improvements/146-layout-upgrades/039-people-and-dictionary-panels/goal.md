---
title: "Goal: People and Dictionary panels pull and read by row"
description: "The durable directive this packet executes against."
trigger_phrases:
  - "people and dictionary panels goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/039-people-and-dictionary-panels"
    last_updated_at: "2026-12-27T00:00:00Z"
    last_updated_by: "ppl-builder"
    recent_action: "Wrote the directive"
    next_safe_action: "Build the panels, the rows and the timeline"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-ppl"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
# Goal: People and Dictionary panels pull and read by row

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** The People panel and the Dictionary word panel pull to a width of their own that the app remembers, close on the cross and on Esc, and carry their main action at the head. Details and word rows read as one button over the panel width. The person Timeline stands in weeks with jumps that load their part at once. No function of either page is lost.

### Decisions

| ID | Decision |
|----|----------|
| D1 | Both panels pull with the shared pane divider and remember one width per page |
| D2 | The cross is the shared transparent close button with a quiet plate on hover |
| D3 | Edit stands at the head beside the cross. In edit mode Save and Cancel stand there. Nothing stands pinned at the foot |
| D4 | Each Details row and each word row is one button over the full panel width with a hover plate |
| D5 | Labels stay on one line at the least panel width and at 150 percent |
| D6 | A person's own fields are added and removed in the form. Each group ends with Add field. A filled field asks before removal and the removal can be undone |
| D7 | The Timeline stands in ISO weeks with their dates and counts, search with marked hits, This month, Last month, Last year and a month picker. A jump loads through the store in one read |
| D8 | The Dictionary opens with no panel. A click on a word opens it |
| D9 | The Add buttons and the change of person are measured on an invented library of 60 people and 300 meetings. The cause is repaired and a test guards it |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] The eight drawn states stand in the app at the size of the drawing, judged beside the drawings
- [x] People Details and Word details also stand at 150 percent and at the smallest window Proof: app/design-system/pages/people/screenshots/r1440-people-2-150.png, app/design-system/pages/people/screenshots/r520-people-2.png, app/design-system/pages/dictionary/screenshots/r1440-dictionary-2-150.png and app/design-system/pages/dictionary/screenshots/r520-dictionary-2.png stand, drawn by run insights/proof1 and opened on 2026-12-28.
- [x] `bash check.sh . 6` prints no FAIL and violations=0 Proof: bash L/check.sh . 6 prints no FAIL and violations=0 (run 2026-12-28)
- [x] The speed numbers stand in the report and a guard test stands with them Proof: PeoplePanelSpeedTests passed in joined-36, implementation-summary.md:52 stands.
- [x] The design system, the catalog and the playbook describe the pages as built Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28), app/design-system/pages/people/README.md stands.
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:log -->
## 4. LOG

### Progress

| Item | State | Evidence |
|------|-------|----------|
| Function inventory | Done | The table in spec.md section 3, read from the live code before any change |

### Deviations and findings

| Item | Note |
|------|------|
| Tests | Written and compiled. They do not run in this phase by the code-first rule. The joined run decides |
<!-- /ANCHOR:log -->
