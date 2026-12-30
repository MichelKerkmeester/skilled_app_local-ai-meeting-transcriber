---
title: "Feature Specification: Counts beside the page names in the sidebar"
description: "The names carry their count, and the arrows stand on one line at the right edge."
trigger_phrases:
  - "counts beside the page names in the sidebar spec"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Counts beside the page names in the sidebar

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 1 |
| **Priority** | P1, operator request of 30 December 2026 |
| **Status** | Complete |
| **Created** | 2026-12-30 |
| **Branch** | `layout-side` |
| **Parent** | `159-everyday-use` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### The operator's words
> The count should be only placed on meetings not on subfolders.
> And place it directly next to meetings on right side so chevron can sit all the way on right
> same foir calendar, people, dicitonary, templates, place count direct next to word

### Problem Statement
Counts stand at the right edge of the sidebar on pages and on every folder. They push the arrows out of line and take room from folder names.

### Purpose
The names carry their count, and the arrows stand on one line at the right edge.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: nothing was timed for this spec. The operator saw the behaviour in the installed app (commit `0fbd20919`) on 2026-12-30, and the code was read on the same day.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Take the counts off the folders under Meetings
- Stand each page count directly after the page name, through one shared part
- Move the arrows to the right edge

### Out of Scope
- A count on a page that has none today
- The marks such as New and the key signs, which stay at the right

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/design-system/organisms/sidebar-view.swift` | Modify | Count, arrow and room of the name |
| `app/native/tests/transcriber-tests/sidebar-layout-tests.swift` | Modify | Places at each width |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | No folder under Meetings shows a count, at any depth | A test over folders with subfolders |
| REQ-002 | Calendar, Meetings, People, Dictionary, Templates and Dictations show an existing count directly after the name | A test measures the gap from the word to the count |
| REQ-003 | The arrows of Meetings and of folders end on one line at the right edge | A test compares their places |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-004 | A page name is never cut for its count: on a narrow sidebar the count goes first | A test at the narrowest width |
| REQ-005 | VoiceOver still says how many meetings a folder holds | A test reads the spoken label |
| REQ-006 | Nothing moves on hover, selection or a drag | The sidebar suites pass |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Design Check and other folder names use the room that came free
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | Another lane changes the same page | A merge conflict | Join this phase before the next change of the page |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 7. OPEN QUESTIONS

- None.
<!-- /ANCHOR:questions -->
