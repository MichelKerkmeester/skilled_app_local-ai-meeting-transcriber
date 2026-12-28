---
title: "Goal: Meetings has one view"
description: "The durable directive this packet executes against."
trigger_phrases:
  - "meetings one view goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/037-meetings-one-view"
    last_updated_at: "2026-12-27T00:00:00Z"
    last_updated_by: "mtg-builder"
    recent_action: "Wrote the directive"
    next_safe_action: "Build the page, the week timeline and the panel"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-mtg"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
# Goal: Meetings has one view

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** Meetings in the side nav opens one page: a week timeline on top, the folders in one tree below, and a side panel that opens on a click. Desk, Cards, Timeline and the list of all meetings by date go, and no function of theirs is lost.

### Decisions

| ID | Decision |
|----|----------|
| D1 | The Folders page is the Meetings page. The back button and the All folders button go |
| D2 | First use sorts by name with the top folders open. Later opening, closing and sorting is remembered |
| D3 | A folder clicked in the side nav scopes the page to that folder, with a way back |
| D4 | The week timeline always stands, even on an empty day or week. A busy day ends in "+N" to Calendar |
| D5 | When the rest of this week holds no meeting, the strip opens on the next week that has one and rings its first busy day |
| D6 | The panel is closed at first, opens on a click, closes on the cross and Esc, and pulls to a remembered width |
| D7 | The close button is a shared transparent part with a hover plate |
| D8 | Every function of the old page keeps a place. A function with no place stays reachable through Filter or Actions |
| D9 | First use welcomes under the week with the shared empty state and Start meeting and Import audio, both bordered. The tree returns with the first meeting | Operator decision, 27 December 2026 |
| D10 | Without calendar access, one quiet line under the week carries the Calendar page words and action, never while the access is unknown or given, folded away with the week | Operator decision, 27 December 2026 |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] The five drawn states stand in the app at the size of the drawing, judged beside the drawings
- [x] State 1 and 3 also stand at 150 percent, and the page stands at the smallest window and at 1920 points Proof: app/assets/screenshots/screens/dark/meetings-1-150.png stands, with meetings-1-small.png and meetings-1-1920.png beside it.
- [x] `MeetingsWeekTests`, `FoldersTreeTests` and `MeetingsNavigationTests` hold one test per rule and compile Proof: MeetingsWeekTests, FoldersTreeTests and MeetingsNavigationTests passed in joined-36, app/native/tests/transcriber-tests/meetings-week-tests.swift:1 stands.
- [x] `bash check.sh . 6` prints no FAIL and violations=0 Proof: bash L/check.sh . 6 prints no FAIL and violations=0 (run 2026-12-28)
- [x] The design system, the catalog and the playbook describe the page as built Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28), app/design-system/pages/meetings/README.md stands.
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:log -->
## 4. LOG

### Progress

| Item | State | Evidence |
|------|-------|----------|
| Function inventory | Done | `live/mtg/functions.md` stands before any deletion |

### Deviations and findings

| Item | Note |
|------|------|
| Tests | Drafted and compiled. They do not run in this phase by the code first rule. The joined run decides |
<!-- /ANCHOR:log -->
