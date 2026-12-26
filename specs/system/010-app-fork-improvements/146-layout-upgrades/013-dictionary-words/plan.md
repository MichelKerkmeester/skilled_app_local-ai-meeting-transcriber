---
title: "Implementation Plan: Show every dictionary word with its category, what it was heard as and its corrections"
description: "The Dictionary lists one row per written word with category, heard forms and a correction count, and a pane shows sentences from meetings."
trigger_phrases:
  - "dictionary words plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Show every dictionary word with its category, what it was heard as and its corrections

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | `category` in `config.json` and one new local table in `transcriber.db` |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
Words stay entries in the config. The page groups entries by written form. A new local table counts replacements from now on and points to the line they happened on.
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
- **Grouped browser**: Groups, filters and sorts entries by written form
- **Correction record**: One row per replacement
- **Word pane**: Detail and edit of one group

### Data Flow
A transcription applies the matcher with its report, saves the text and records the report rows. The page reads grouped counts, and the pane reads the rows of one word and then the lines of those transcripts.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Dictionary page | One row per entry | update | Dictionary suites |
| Config, export, import, command line | Word fields | update for category | Config and CLI tests |
| Transcription paths | Apply words | update to report and record | Correction log tests |
| Matcher | Decides replacements | unchanged | Matcher suites |

Required inventories:
- Every caller of each changed type, found with `git grep` before the change.
- Every test that pins a changed column, text, key or field.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup records the starting figures. Implementation goes in this order. Verification follows. The ordered tasks and their state stand in `tasks.md`.

1. Add the optional category and keep it through config, import and export.
2. Add the correction record and its cleanup.
3. Record replacements from meetings, imports and dictations.
4. Group, filter and sort by written form.
5. Show the new columns and chips.
6. Build the pane with sentences and editing.
7. Move filters and sort into Actions.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Grouping, filters, category, record | `dictionary-browser-tests.swift`, `dictionary-table-tests.swift`, `dictionary-config-file-tests.swift`, a new `dictionary-correction-log-tests.swift` |
| CLI | Category kept | `dictionary-cli-write-tests.swift`, `dictionary-cli-read-tests.swift` |
| Performance | Matcher and budget | `custom-word-matcher-perf-tests.swift`, `performance-budget-tests.swift` |
| Visual | States of the requirements | `screenshot-reference-render-tests.swift` |

Every test uses invented data and a store and support folder of its own.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Go-ahead of the operator | Internal | Open | Nothing starts |
| `001-shared-page-parts` | Internal | Open | The phase waits |
| The dictionary in `config.json` and the matcher report | Internal | Open | The phase waits |

Order against the other phases: `001-shared-page-parts` comes first. This phase does not depend on the people phases. It comes before `014-dictionary-review`.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a budget figure gets worse, or a present test fails for a reason of this phase.
- **Procedure**: Revert the commits. The category key and the table are ignored by the older code. A config saved by the older code drops the category.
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

