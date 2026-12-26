---
title: "Implementation Plan: Review one suggested word at a time with its sound and fix every match"
description: "To review shows one suggestion at a time with the sentence and sound it came from, a category and the choice to fix all matches."
trigger_phrases:
  - "dictionary review plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Review one suggested word at a time with its sound and fix every match

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | Two optional fields on a suggestion in `config.json` and text copies beside the database |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The present suggestion list feeds a review view. Evidence is found when a suggestion is opened. Near matches use the matcher that already runs. A fix uses the present checked transcript write.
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
- **Review view**: Queue and open suggestion
- **Evidence search**: Matches of a heard word in saved transcripts
- **Near match pass**: Lowered strength report after a meeting
- **Transcript fix**: Checked writes with copies and undo

### Data Flow
A dictation edit or a near match adds a suggestion to the config. Opening it searches transcripts. Add writes the word and, when ticked, the listed transcripts.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Floating card | Add and Ignore | unchanged | Its tests |
| Suggestion list | Top of the page | update | Review tests |
| Saved transcripts | Text of meetings | update through checked writes | Rewrite tests |
| Chat and search index | Read transcripts | unchanged code, follow the write | Existing suites |

Required inventories:
- Every caller of each changed type, found with `git grep` before the change.
- Every test that pins a changed column, text, key or field.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup records the starting figures. Implementation goes in this order. Verification follows. The ordered tasks and their state stand in `tasks.md`.

1. Build the evidence search and near match report.
2. Add suggestion source and Later.
3. Build the checked rewrite with copies and undo.
4. Wire accept, dismiss, later, the near match switch and its pass.
5. Build the review view.
6. Add the view switch, bar and keys.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Evidence, near matches, actions, rewrite | a new `dictionary-review-tests.swift`, `dictionary-suggestion-prompt-controller-tests.swift`, `dictionary-correction-detector-tests.swift` |
| View | States and keys | a new `dictionary-review-view-tests.swift` |
| Performance | Page open | `performance-budget-tests.swift` |
| Visual | States of the requirements | `screenshot-reference-render-tests.swift` |

Every test uses invented data and a store and support folder of its own.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Go-ahead of the operator | Internal | Open | Nothing starts |
| `013-dictionary-words` | Internal | Open | The phase waits |
| Saved transcripts and kept recordings | Internal | Open | The phase waits |

Order against the other phases: `001-shared-page-parts` comes first. Then `013-dictionary-words`. This phase comes after both.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a budget figure gets worse, or a present test fails for a reason of this phase.
- **Procedure**: Revert the commits. Added words stay. Transcript copies restore any fixed meeting by hand.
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

