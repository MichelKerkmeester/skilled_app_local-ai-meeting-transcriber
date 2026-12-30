---
title: "Feature Specification: Privacy notice and hand pointer in the meetings list"
description: "The list starts with the meetings, and every row that can be clicked shows the hand."
trigger_phrases:
  - "privacy notice and hand pointer in the meetings list spec"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Privacy notice and hand pointer in the meetings list

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 1 |
| **Priority** | P1, operator request of 30 December 2026 |
| **Status** | Done: closed on 2026-12-30 in the layout-list lane, the operator's look in the running app deferred |
| **Created** | 2026-12-30 |
| **Branch** | `layout-list` |
| **Parent** | `159-everyday-use` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### The operator's words
> btw remove this notice from meetings list ("Only meetings and their recordings are saved on this Mac.")
> no pointe rcursor shown when hover this ("Show 214 older meetings")

### Problem Statement
With Privacy on, the meetings list opens with a line that repeats what the switch beside the search field says. The row that shows older meetings reacts to a click but keeps the arrow pointer, and its tooltip repeats its own words.

### Purpose
The list starts with the meetings, and every row that can be clicked shows the hand.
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
- Take the notice out of the filled and the empty list
- Give the older meetings row the hand pointer at the cause
- Take off a tooltip that only repeats visible words

### Out of Scope
- The note on the activity page and in Settings, which stays
- The explanation on the Privacy switch, which stays

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/folders-page.swift` | Modify | The two places of the notice and the older row |
| `app/native/sources/native-app/design-system/molecules/list-row.swift` | Modify | The shared pointer, when the cause lies there |
| `app/native/tests/transcriber-tests/meetings-area-design-tests.swift` | Modify | What the list shows with Privacy on |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | With Privacy on, the list shows no notice, filled or empty, and starts at the same height as without Privacy | A test finds no notice, and the pictures with and without Privacy start alike |
| REQ-002 | The older meetings row shows the hand pointer | A pointer test fails on the old code and passes |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-003 | Every kind of row and every button of the list shows the hand where a click acts | A test walks the kinds: library, folder, unfiled, recent, meeting, older |
| REQ-004 | No tooltip repeats words that stand there uncut | The tooltip test of the older row |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Privacy still shows in the search row while it is on
- **SC-002**: No row of the list reacts to a click under the arrow pointer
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
