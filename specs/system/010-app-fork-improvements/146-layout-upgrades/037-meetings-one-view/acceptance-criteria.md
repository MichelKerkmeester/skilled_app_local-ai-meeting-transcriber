---
title: "Acceptance Criteria: Meetings has one view"
description: "The criteria that decide whether this phase may close."
trigger_phrases:
  - "meetings one view acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/037-meetings-one-view"
    last_updated_at: "2026-12-27T00:00:00Z"
    last_updated_by: "mtg-builder"
    recent_action: "Marked the picture criteria on the round 2 run"
    next_safe_action: "Build and draw"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-mtg"
      parent_session_id: null
    completion_pct: 90
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Meetings has one view

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/037-meetings-one-view`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-27
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given Meetings in the side nav, When it is clicked, Then the folders page opens unscoped with no back button and no All folders button | `MeetingsNavigationTests` compiles and the picture run shows state 1 | Met | - | - |
| AC-002 | REQ-002 | Given a first use, When the tree is built, Then folders stand by name with top folders open and children closed | `FoldersTreeTests` compiles | Met | - | - |
| AC-003 | REQ-003 | Given a folder in the side nav, When it is clicked, Then only its subfolders and meetings stand, with a way back | `FoldersTreeTests` compiles and picture state 4 stands | Met | - | - |
| AC-004 | REQ-005 | Given an empty week, When the page opens, Then the seven days stand with no blocks | `MeetingsWeekTests` compiles and the picture run | Met | - | - |
| AC-005 | REQ-006 | Given nothing left this week, When the page opens, Then the next busy week stands with its first busy day ringed, not filled | `MeetingsWeekTests` compiles and picture state 5 stands | Met | - | - |
| AC-006 | REQ-008 | Given the page at rest, When nothing is clicked, Then no panel stands. A click opens it and Esc closes it | The picture run for states 1 and 2 | Met | - | - |
| AC-007 | REQ-010 | Given a folder with meetings, When its panel opens, Then its facts stand from the data, and a line with no data is left out | `MeetingsWeekTests` compiles and picture state 3 stands | Met | - | - |
| AC-008 | REQ-012 | Given the app sources, When the removed names are searched, Then Desk, Cards and Timeline views find nothing | A search in `app/native/sources` prints no match for the removed view types | Met | - | - |
| AC-009 | REQ-013 | Given stored settings with a Desk pick, When they decode, Then the sort stands and the page is the new one | `MeetingsNavigationTests` compiles | Met | - | - |
| AC-010 | REQ-017 | Given the finished phase, When the checkers run, Then no FAIL stands and violations=0 | `bash check.sh . 6` | Met | - | - |
| AC-011 | REQ-018 | Given no meeting in the library, When the one page opens unscoped, Then the welcome stands under the week with Start meeting and Import audio and no search row or column heads stand. Given one meeting, Then the tree stands | `FoldersOnePageTreeTests`, `MeetingsAreaDesignTests`, the joined run and meetings-12 | Met | - | - |
| AC-012 | REQ-019 | Given no calendar access, When the week stands unfolded, Then one quiet line under it names the missing access with the Calendar page action. Given the access unknown, given or a folded week, Then no line stands | `MeetingsWeekTests`, `TodayBandCalendarTests`, `MeetingsAreaDesignTests`, the joined run and meetings-13 | Met | - | - |
| AC-013 | REQ-020 | Given a folder panel, When it opens, Then its next meeting reads the coming calendar events of the folder and its week bars stand as chart bars. Given a week block, When the pointer enters, Then its title keeps its length and Join stands beside the whole title where both fit. Given a chosen folder that can move, When the panel stands, Then Move stands in the bar | `FolderPanelFactsTests`, `CalendarPageModelTests`, `FolderMenuTests`, `MeetingsAreaDesignTests`, the joined run of the sixth round (49 suites, 837 tests) and meetings-1, meetings-2, meetings-3, meetings-5 and meetings-8 | Met | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

The drawing review by a reviewer who did not build it and the answer of the operator in the running app are open. The joined run of the fifth round ran on this branch (49 suites, 831 tests) and every suite of this page passed. Its 3 issues stand in `DesignSystemConventionTests` over free lengths in the two Templates files, which this phase did not change and the templates lane owns. The joined run of the sixth round ran on this branch (49 suites, 837 tests) and passed whole. Criteria that rest on tests ran in those joined runs, except the ones marked on picture and compilation evidence in the earlier rounds.
<!-- /ANCHOR:closure -->
