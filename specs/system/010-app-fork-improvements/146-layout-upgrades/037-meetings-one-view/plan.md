---
title: "Implementation Plan: Phase 37: Meetings has one view"
description: "The folders page becomes the Meetings page under a week timeline, with a side panel, after every old function has a named place."
trigger_phrases:
  - "meetings one view plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Phase 37: Meetings has one view

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app, rem tokens only |
| **Storage** | The stored folder sorts and the panel width, both of which exist |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The function inventory stands first. The preview width metrics move to a neutral file. Pure week rules and a week timeline view join the Folders page, which becomes the one Meetings page with a scoped form and a click-opened panel. Folder facts compute off the main thread once per folder. Only then do Desk, Cards, Timeline and the by-date browser go, with their switch, shortcuts, tests, pictures and design entries.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:steps -->
## 2. STEPS

1. Write the function inventory and the packet
2. Move the shared pane metrics to a neutral file
3. Add the week rules, the week timeline and its tests
4. Add the shared close button and its design system entry
5. Rebuild the Folders page as the one page with scope, first use and panel
6. Route every way in through the controller to the one page
7. Remove Desk, Cards, Timeline and the by-date list
8. Draw the five states and repair what differs
9. Update the design system, the catalog and the playbook. Run the checkers
<!-- /ANCHOR:steps -->

---

<!-- ANCHOR:risks -->
## 3. RISKS

| Risk | Mitigation |
|---|---|
| A function goes with the old views | The inventory names a place before anything is deleted |
| A shared part is deleted with Desk | The pane metrics and the reading marks move first |
| Stored settings fail to decode | The old view name is still read and ignored, and a test pins it |
| The panel facts block a click | They compute in a detached task, once per folder, and cache |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
The function inventory stands in `live/mtg/functions.md`. The packet names every shared part and file.

### Definition of Done
The phase is joined, its suites pass on the joined version and every drawn state is compared with the filed picture.
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One Meetings page under a week timeline with a click-opened side panel.

### Key Components
- Week rules and the week timeline in `meetings-week.swift`
- The one page with scope, first use and panel in `folders-page.swift` and `folders-tree.swift`
- Folder facts in `folders-panel.swift`, read once per folder off the main thread
- The shared close button in `design-system/molecules/close-button.swift`
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

The ordered steps stand in the existing steps section. The task list stands in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Week rules, first use, scope and panel state | `MeetingsWeekTests`, `FoldersTreeTests` and `MeetingsNavigationTests` |
| Visual | Five states plus narrow, wide and 150 percent | Picture runs and the design system page |
| Checkers | Catalog anchors, playbook, convention and design pages | `bash check.sh . 6` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Phase 001 shared page parts | Internal | Joined | The page bar and detail pane wait |
| Phase 008 folders in one list | Internal | Joined | The one page waits |
| Packet 144 pane divider | Internal | Joined | The panel width waits |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Restore the old Desk, Cards, Timeline and by-date views from the commits before the join. No meeting, recording or setting is deleted by the rollback.
<!-- /ANCHOR:rollback -->
