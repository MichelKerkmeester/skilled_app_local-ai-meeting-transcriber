---
title: "Feature Specification: A visible way to make a new event"
description: "A person sees at once how to plan a meeting, and it stands in their Google Calendar after they confirm."
trigger_phrases:
  - "a visible way to make a new event spec"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: A visible way to make a new event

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
| **Branch** | `layout-calnew` |
| **Parent** | `152-calendar-like-notion` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### The operator's words
> also calendar is misisng option to add new meetings with google integration

### Problem Statement
The new Calendar page can make an event in Google Calendar, but only through Actions and the key C. The page itself is still behind a preference, so the operator sees the old page, which cannot make one.

### Purpose
A person sees at once how to plan a meeting, and it stands in their Google Calendar after they confirm.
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
- Add a New event button to the head of the page
- Prove the way from button to saved event with a stand-in client
- Say in the form what is needed when Google gave only read access

### Out of Scope
- Switching the new page on, which is phase 012 and the operator's word
- Any write to a real calendar in a test

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/calendar-screen-head.swift` | Modify | The button at each width |
| `app/native/sources/native-app/calendar-screen-event-form.swift` | Modify | The words without write access |
| `app/native/tests/transcriber-tests/calendar-screen-reach-tests.swift` | Modify | The button and the forms of the head |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | The head shows New event at every width, as a button with words or an icon with a tooltip | A test over the forms of the head |
| REQ-002 | Nothing is written and no guest gets mail before the person confirms | A test with the stand-in client counts the calls |
| REQ-003 | An error keeps everything the person typed | A test with a refusing client |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-004 | Without write access the form says what is needed and offers the way there | A test with a read-only account |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: From the page to a saved event takes one click and the form
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Dependency | Google gives write access once, by the operator | No event can be saved | The form leads to the consent page |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 7. OPEN QUESTIONS

- None.
<!-- /ANCHOR:questions -->
