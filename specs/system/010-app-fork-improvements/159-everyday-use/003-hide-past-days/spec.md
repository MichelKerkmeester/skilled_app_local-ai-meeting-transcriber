---
title: "Feature Specification: Hide past days in the timeline"
description: "A person can give the whole strip to today and the days ahead."
trigger_phrases:
  - "hide past days in the timeline spec"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Hide past days in the timeline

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
> also option to hide past days
> in meetings view timeline

### Problem Statement
Late in the week most of the strip shows days that are over, and the days that count are narrow.

### Purpose
A person can give the whole strip to today and the days ahead.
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
- Add Hide past days beside Hide empty days, in the same places
- Remember the choice after a restart, off at first

### Out of Scope
- The new Calendar page and the meetings list

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/meetings-week-view.swift` | Modify | The days the strip shows |
| `app/native/sources/native-app/meetings-copy.swift` | Modify | Hide past days and Show past days |
| `app/native/tests/transcriber-tests/meetings-area-design-tests.swift` | Modify | The rule for the days |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | With the option on, the current week starts at today | Unit cases: this week, week that starts on Sunday, midnight |
| REQ-002 | A week wholly past or ahead shows its days as before, and the strip is never empty | Unit cases: last week, next week, both options together |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-003 | The days that stay share the width, and arrows, Today, dragging and keys work | The strip suites pass and the pictures wide and narrow are looked at |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: On a Wednesday with the option on, the strip starts with Wednesday
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Dependency | Phase 002 changes the same file | A merge conflict | Same lane, one after the other |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 7. OPEN QUESTIONS

- None.
<!-- /ANCHOR:questions -->
