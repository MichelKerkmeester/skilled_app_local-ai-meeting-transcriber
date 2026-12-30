---
title: "Feature Specification: One dialog for every question and message"
description: "Every question and message looks and speaks the same, and says what happens."
trigger_phrases:
  - "one dialog for every question and message spec"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: One dialog for every question and message

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 1 |
| **Priority** | P1, operator request of 30 December 2026 |
| **Status** | Complete in lane `layout-modal` (merge `3406cd8ad` with join-1225); joined round joined-modal-3 passed; the installed app is the operator's step |
| **Created** | 2026-12-30 |
| **Branch** | `layout-modal` |
| **Parent** | `159-everyday-use` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### The operator's words
> Also improve modal dialog styling for all modals. ;dialogs and improve copywriting, use HVR

### Problem Statement
Some questions used the plain macOS alert with a folder picture, others an own card. Buttons, keys and words differed from one to the next.

### Purpose
Every question and message looks and speaks the same, and says what happens.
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
- Draw every question and message with one shared dialog
- Give each button the name of its action and one place
- Write the words by the Human Voice Rules

### Out of Scope
- The system panels for opening and saving a file and for permissions

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/design-system/organisms/dialog.swift` | Create | The shared dialog |
| `app/design-system/README.md` | Modify | The part, its picture and its rules |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | No plain alert is left without a written reason | A search over the sources finds none outside the listed ones |
| REQ-002 | Return never starts a delete | A test over every dialog with a red action |
| REQ-003 | A text says what happens in plain words, and only says final where it is final | The word list of the lane |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-004 | A failed delete offers Try again when it can be repeated | A test of the meeting delete |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: The operator saw the pictures before and after
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Dependency | The operator looks at the pictures | A look nobody asked for | Join after the operator has seen them |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 7. OPEN QUESTIONS

- None.
<!-- /ANCHOR:questions -->
