---
title: "Feature Specification: Edit and cancel existing Google meetings"
description: "A person changes or cancels a Google meeting in the app and knows who hears about it before it happens."
trigger_phrases:
  - "edit and cancel existing google meetings spec"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Edit and cancel existing Google meetings

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 1 |
| **Priority** | P1, operator request of 30 December 2026 |
| **Status** | In Progress |
| **Created** | 2026-12-30 |
| **Branch** | `layout-calnew` |
| **Parent** | `152-calendar-like-notion` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### The operator's words
> We also need to be able to cancel / edit existing google meetings

### Problem Statement
The new Calendar page holds the code to change, move and delete an event and to ask before guests get mail. It was tested with a stand-in only, never with a real Google calendar, and the page is still switched off. The word on the button is Delete, while a person with guests thinks of cancelling a meeting.

### Purpose
A person changes or cancels a Google meeting in the app and knows who hears about it before it happens.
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
- Prove changing title, time, guests, place, video link, notes, calendar and repeat, from the page to the request
- Prove cancelling: a meeting of the person with guests, without guests, one of a series, this and following, all
- Offer Edit and Cancel meeting where a person looks for them: the event panel, the row menu and the Actions of the page
- Try it once on a real test event together with the operator

### Out of Scope
- Changing a meeting that someone else organises, where Google allows only the own answer: the app says so and offers to decline
- Any write to a real calendar without the operator beside it

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/calendar-screen-panel-view.swift` | Modify | Edit and Cancel meeting |
| `app/native/sources/native-app/calendar-screen-actions.swift` | Modify | The same actions by keys and in Actions |
| `app/native/sources/native-app/calendar-screen-question-copy.swift` | Modify | Plain words for cancelling with and without guests |
| `app/native/sources/native-app/calendar-write-google.swift` | Modify | Only when a proof finds a fault |
| `app/native/tests/transcriber-tests/calendar-screen-reach-tests.swift` | Modify | From the page to the request |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | Each change sends only what changed, and an error keeps what the person typed | A test per field with the stand-in client |
| REQ-002 | No guest gets mail before the person chose it, for a change and for cancelling | A test counts the calls before and after the answer |
| REQ-003 | For a repeating meeting the app asks which events, and acts on exactly those | A test for one, this and following, and all |
| REQ-004 | A real test event without guests is made, changed and cancelled once with the operator | The operator sees each step in Google Calendar |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-005 | Edit and Cancel meeting stand in the event panel, the row menu and Actions with the same words | A test over the three places |
| REQ-006 | A meeting of someone else shows what is possible: answer or decline | A test with a guest account |
| REQ-007 | Undo works where Google allows it, and says so where mail already went out | A test for both |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A person cancels a meeting in two clicks and sees who gets mail
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Dependency | Google gives write access once, by the operator | Nothing can be changed | Phase 013 shows the way to the consent page |
| Risk | A wrong choice mails guests | Embarrassing and not to be taken back | Ask every time, no remembered answer |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 7. OPEN QUESTIONS

- None.
<!-- /ANCHOR:questions -->
