---
title: "Feature Specification: Past recorded meetings grey in the timeline"
description: "One look at the week tells what is done and what is still to come."
trigger_phrases:
  - "past recorded meetings grey in the timeline spec"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Past recorded meetings grey in the timeline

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
> meetings that have gone by and were recorded should be grayed out in timeline

### Problem Statement
In the week strip on Meetings, a meeting that is over and recorded looks the same as one that is still to come.

### Purpose
One look at the week tells what is done and what is still to come.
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
- Draw time, title and bar of a meeting quieter when it is over and recorded
- Keep the rule in one pure function that the Calendar page can use too

### Out of Scope
- A past meeting that was never recorded, which stays as it is, so that the gap is visible
- The meetings list under the strip

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/meetings-week-view.swift` | Modify | The strip draws the quieter state |
| `app/native/tests/transcriber-tests/meetings-area-design-tests.swift` | Modify | The rule and the drawn strip |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | A meeting whose end has passed and that has a recording or transcript is drawn grey with existing tokens | Unit cases: over and recorded, over and not recorded, running, recording, processing, coming |
| REQ-002 | The grey words keep a contrast of at least 4.5 to 1 | The contrast check of the tokens used |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-003 | A meeting turns grey by itself when it ends | A test moves the clock over the end |
| REQ-004 | Hover, focus, selection and click work as before | The existing strip suites pass |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Past recorded and coming meetings differ at one glance in the picture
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
