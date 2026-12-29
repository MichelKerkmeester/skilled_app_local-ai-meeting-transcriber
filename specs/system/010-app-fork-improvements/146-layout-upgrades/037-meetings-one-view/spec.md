---
title: "Feature Specification: Phase 37: Meetings has one view"
description: "Meetings opens the folders page with a week timeline on top and a side panel, and Desk, Cards, Timeline and the by-date list go."
trigger_phrases:
  - "meetings one view"
  - "phase 37 meetings one view"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 37: Meetings has one view

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, approved drawing of the operator |
| **Status** | In Progress |
| **Created** | 2026-12-27 |
| **Branch** | `layout-mtg` |
| **Parent Spec** | ../spec.md |
| **Phase** | 37 |
| **Predecessor** | 008-folders-in-one-list, which built the Folders page |
| **Successor** | None |
| **Handoff Criteria** | The one page works in its five drawn states, every function of the old views has its place, and the old views and their parts are gone |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Scope Boundary**: The Meetings page only. The Calendar, People and Dictionary pages do not change. The neighbours sidebar-view.swift, dashboard-root-view.swift and people-view.swift take only the small call changes the new routes need.

**Dependencies**:
- Phase `008-folders-in-one-list` is built. It gives `folders-page.swift`, `folders-tree.swift`, the tree rows and the guarded tick
- Phase `001-shared-page-parts` is built. It gives the page bar, the detail pane and the tags
- Packet 144 gives the pane divider for the panel edge

**Deliverables**:
- The Meetings page as the folders page with a tools row and a week timeline
- A scoped form for a folder with a way back
- A side panel for a meeting and for a folder, closed at first
- One shared transparent close button
- The removal of Desk, Cards, Timeline and the by-date list with their parts
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The approved drawing shows one Meetings page. Folders open in place under a week timeline. A meeting or a folder opens a panel beside the list. The operator approved the drawing on 2026-12-27.

### Problem Statement

Today Meetings opens a browser with Desk, Cards and Timeline over a Today band, and the Folders page stands behind an All folders button. A person who wants folder facts, or the week at a glance, leaves the page. Three views draw the same meetings three ways.

### Purpose

One page draws the week and the library. The panel answers folder questions from the data already read. The old views go once every function of theirs stands somewhere on the page.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Meetings in the side nav opens the folders page. The back button and the All folders button go
- First use sorted by name with top folders open and children closed. Later state remembered
- A scoped form for one folder with a way back to all folders
- Every old way in lands on the right folder or meeting
- The week timeline always visible, seven days, "+N" to Calendar, week arrows, Today and a month picker
- Join, live recording, capture mode, model choice and fold kept from the day band
- The side panel closed at first, opened by a click, closed by cross and Esc, pulled to a remembered width
- Open meeting and Open folder at the top of the panel. Nothing pinned at the foot
- One shared transparent close button
- Folder panel facts from real data, omitted when there is none, read off the main thread once per folder
- Hover states on every transparent button, row, day, block and "+N"
- The removal of Desk, Cards, Timeline and the by-date list: views, layout, switch, shortcuts, tests, pictures, design entries, catalog and playbook lines

### What changes for the person
- The view switch and Control-Command-4, 5 and 6 go. The keys get no new use
- A stored Desk, Cards or Timeline pick reads as no pick. The stored sort stands. Nothing is reset
- The reading area beside the list becomes a panel that starts closed
- The day band becomes the week timeline. Its strip stops, hour axis and finished group go

### Out of Scope
- The Calendar, People and Dictionary pages
- Changes to how a meeting page, the sidebar tree or drag and drop work
- New folder kinds, colours or icons

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/meetings-week.swift` | Create | The week rules and the week timeline |
| `app/native/sources/native-app/meetings-pane-metrics.swift` | Create | The shared preview width metrics, moved from Desk |
| `app/native/sources/native-app/folders-page.swift` | Modify | The one page, the tools row, the panel and the scoped form |
| `app/native/sources/native-app/folders-tree.swift` | Modify | First use, scope and the panel state |
| `app/native/sources/native-app/folders-panel.swift` | Create | The folder panel facts |
| `app/native/sources/native-app/meetings-view.swift` | Modify | The browser and Desk, Cards and Timeline go. Shared helpers stay |
| `app/native/sources/native-app/meetings-desk-view.swift` | Delete | Desk view. Its metrics move first and its marks move to the reading view |
| `app/native/sources/native-app/meetings-cards-view.swift` | Delete | Cards view |
| `app/native/sources/native-app/meetings-timeline-view.swift` | Delete | Timeline view |
| `app/native/sources/native-app/meetings-timeline-layout.swift` | Delete | Timeline layout |
| `app/native/sources/native-app/controller.swift` | Modify | Every way in lands on the one page |
| `app/native/sources/native-app/app-state.swift` | Modify | The navigation state keeps the old cases and reads them as the one page |
| `app/native/sources/native-app/design-system/molecules/close-button.swift` | Create | The shared transparent close button |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### What the Drawing Shows
- A week strip with day names and numbers, today in a filled circle, busy days with blocks, a live block in coral, future blocks in sand and a join pill where a call can start
- A tools row with search, the meeting count and total length, Filter and New folder
- Column heads Name, Tasks, People, Date and time and Length
- Folder rows open in place. An open folder shows its folders, then its two newest meetings, then a row for the older ones
- The meeting panel with its facts, Open meeting at the top, faces, Summary, Decisions and Action items
- The folder panel with facts, Folders, Meetings per week, Most often there, Open tasks and Recent meetings
- The scoped form with a way back to Meetings and the folder name in the bar
- The month picker under the week label with the chosen week and its first busy day marked

### P0 - Blockers (MUST complete)

| ID | Requirement | Check |
|---|---|---|
| REQ-001 | Meetings in the side nav opens the folders page unscoped. The back button and the All folders button are gone | `MeetingsNavigationTests` |
| REQ-002 | First use sorts by name, opens the top folders and keeps child folders closed. Later opening, closing and sorting is remembered | `FoldersTreeTests` |
| REQ-003 | A folder in the side nav scopes the page to its subfolders and direct meetings, with a way back to all folders | `FoldersTreeTests` and `MeetingsNavigationTests` |
| REQ-004 | Search results, a person, a notification, a menu, a deep link and the command line land on the right folder or meeting | `MeetingsNavigationTests` |
| REQ-005 | The week timeline stands always, also on an empty day or week. A busy day ends in "+N" that opens the day in Calendar. Week arrows, Today and a month picker stand under the week label | `MeetingsWeekTests` and the picture run |
| REQ-006 | With nothing left in this week, the strip opens on the next week that has a meeting and rings its first busy day. Today keeps its filled circle. With no coming meeting it shows this week and says so in quiet words | `MeetingsWeekTests` |
| REQ-007 | Join, live recording with Stop, capture mode, model choice and fold stand on the week timeline | `MeetingsWeekTests` for the choices and the picture run |
| REQ-008 | The panel is closed at first. A click on a meeting or a folder opens it. Cross and Esc close it. Its width pulls with the pane divider and is remembered under the preview width | `FoldersTreeTests` and the picture run |
| REQ-009 | Open meeting and Open folder stand at the top of the panel. Nothing stands pinned at the foot. The cross is the shared transparent button with a hover plate | Picture run and `DesignSystemManifestTests` |
| REQ-010 | The folder panel shows total length and average, longest meeting, next planned meeting, folders, meetings per week for eight weeks, people most often there, open tasks with nearest dates and recent meetings. Each line reads real data and is left out when there is none, read off the main thread once per folder | `MeetingsWeekTests` for the numbers and the picture run |
| REQ-011 | Every transparent button, row, day, block and "+N" has a visible hover state | Picture run |
| REQ-012 | Desk, Cards, Timeline and the by-date list are gone with their switch and shortcuts. Shared parts moved to a neutral file first | The build and a search for the removed names find nothing in the app sources |
| REQ-013 | Stored settings of the old views decode without an error and lead to the new page. No meeting, recording or setting is deleted | `MeetingsNavigationTests` and `FoldersTreeTests` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check |
|---|---|---|
| REQ-014 | Sorting by date stays possible through the column heads | `FoldersTreeTests` |
| REQ-015 | Every function of the old page stands where `live/mtg/functions.md` names, or stays reachable through Filter or Actions | The inventory in the phase record |
| REQ-016 | The page matches its approved drawings in `meetings-1` to `meetings-5`, at 150 percent for states 1 and 3, at the smallest window and at 1920 points | The picture run and the open beside each drawing |
| REQ-017 | The design system, the catalog and the playbook describe the page as built. The checkers print violations=0 | `bash check.sh . 6` |
| REQ-018 | With no meeting in the library, the area under the week shows the shared empty state with Start meeting and Import audio, both bordered. The search row and the column heads do not stand. The tree returns with the first meeting. An empty folder and a search with no match keep their states | `FoldersOnePageTreeTests`, `MeetingsAreaDesignTests` and the picture run |
| REQ-019 | While the app may not read the calendar, one quiet line under the week names why coming meetings are missing, in the words and with the action of the Calendar page. It never stands while the access is unknown or given, and folding the week folds it away | `MeetingsWeekTests`, `TodayBandCalendarTests`, `MeetingsAreaDesignTests` and the picture run |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A person opens Meetings and sees the week and the folders in one place
- **SC-002**: Every row of the function inventory works on the one page
- **SC-003**: A stored Desk pick from yesterday opens the one page with its sort kept
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Risk | Mitigation |
|---|---|
| A function goes with the old views | The inventory names a place before anything is deleted |
| A shared part is deleted with Desk | The pane metrics and the reading marks move first |
| Stored settings fail to decode | The old view name is still read and ignored, and a test pins it |
| The panel facts block a click | They compute in one task, once per folder, and cache |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None. No question of this phase is open.
<!-- /ANCHOR:questions -->
