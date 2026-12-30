---
title: "Feature Specification: Undo after a delete"
description: "A person takes a delete back within about eight seconds."
trigger_phrases:
  - "undo after a delete spec"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Undo after a delete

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
| **Branch** | `layout-undo` |
| **Parent** | `159-everyday-use` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### The operator's words
> Yes, add Undo

### Problem Statement
A delete was final at once. A slip cost a meeting, a word or a chat.

### Purpose
A person takes a delete back within about eight seconds.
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
- Hide a deleted item at once and delete it for real after the wait
- Show a small notice with Undo that moves nothing on the page
- Answer Command-Z while the notice stands

### Out of Scope
- Clearing a whole history, discarding a recording, calendar events, models and keys: these say that they are final

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/pending-delete.swift` | Create | The waiting deletes |
| `app/native/sources/native-app/controller+pending-delete.swift` | Create | What each kind does on Undo and at the end |
| `app/native/tests/transcriber-tests/pending-delete-tests.swift` | Create | Every kind, quit, crash and the end of the wait |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | Nothing is deleted that the person did not delete or took back | Two independent reviews and the suite of waiting deletes |
| REQ-002 | After a crash the item is back, a normal quit deletes it, a meeting that records or processes is never touched | One test each |
| REQ-003 | Reads that decide something see a waiting item, only reads that show something leave it out | A calendar meeting made again during the wait gives no second meeting |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-004 | An open search preview of a deleted item empties | A test fails on the code before |
| REQ-005 | The mark Do not share stays after a delete and Undo | A test crosses both |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A deleted meeting comes back with everything it had
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | A shared read hides an item from a background job | A wrong decision that outlives the wait | The exclusion is off by default |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 7. OPEN QUESTIONS

- None.
<!-- /ANCHOR:questions -->
