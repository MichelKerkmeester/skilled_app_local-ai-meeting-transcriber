---
title: "Implementation Plan: Let a person keep typed details about the people they meet"
description: "Each person can hold typed details such as job title, location and birthday, stored only on this Mac and never guessed by a model."
trigger_phrases:
  - "people personal details plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Let a person keep typed details about the people they meet

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI and SQLite on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | Two new tables in `transcriber.db`, local only |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
Details live in two new tables keyed by the person id. The store gains reads and writes and joins every path that merges, removes or lists a person. The panel gets a tab that reads and edits them.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] The operator said that work goes on

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The suites of the changed files print `issues 0`
- [ ] All checkers print `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Existing page extended

### Key Components
- **Person details store**: Tables, typed values, merge journal and removal use
- **Backup step**: SQLite backup call before the first creation
- **Details view**: Read and edit state
- **Privacy test**: Marker values through every outgoing path

### Data Flow
A selection reads the details of one id. Save writes one transaction and posts the present name change notice so the table and panel read again. Merge and undo move values inside their own transaction.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Migration | Creates the tables | update | Migration tests |
| Merge and undo | Own people | update | Merge tests |
| Typed name removal and `remove-person` | Delete unused people | update | Removal tests |
| Clear all meetings | Deletes people | update | Clear test |
| Chat SQL, summary prompt, export, command line, search, CloudKit | Send or show person data | unchanged, not a consumer | Privacy test |

Required inventories:
- Every caller of each changed type, found with `git grep` before the change.
- Every test that pins a changed column, text, key or field.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup records the starting figures. Implementation goes in this order. Verification follows. The ordered tasks and their state stand in `tasks.md`.

1. Add the backup step and the two tables.
2. Build the details store with value checks.
3. Join merge, undo, removal check and clearing.
4. List people with details and no voice.
5. Build the Details tab and edit state.
6. Add the note and the fourth tab.
7. Show job title and company in the table.
8. Show the storage line under the privacy line and write it in the schema guide, catalog page and changelog.
9. Write the privacy test.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Values, age, merge, removal, migration | a new `person-details-store-tests.swift`, `identity-migration-tests.swift`, `speaker-cli-remove-person-tests.swift` |
| Privacy | Marker values through outgoing paths | a new `person-details-privacy-tests.swift` |
| View | Tab, edit state, keys | a new `person-details-view-tests.swift` |
| Visual | States of the requirements | `screenshot-reference-render-tests.swift` |

Every test uses invented data and a store and support folder of its own.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Go-ahead of the operator | Internal | Open | Nothing starts |
| `011-people-table-and-panel` | Internal | Open | The phase waits |

Order against the other phases: `001-shared-page-parts` comes first. Then `011-people-table-and-panel`. This phase comes after both.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a budget figure gets worse, or a present test fails for a reason of this phase.
- **Procedure**: Revert the commits of this phase. The two tables stay unread in the database and do no harm. The backup copy restores the state from before.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | The go-ahead of the operator and the earlier phases | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---

