---
title: "Feature Specification: Do not share: a meeting mark that every way out and every AI reads"
description: "A person marks a meeting Do not share. The app refuses or asks on every way out and every AI that reads it gets the rule with the text."
trigger_phrases:
  - "do not share mark"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Do not share: a meeting mark that every way out and every AI reads

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1, operator request of 30 December 2026 |
| **Status** | In Progress |
| **Created** | 2026-12-30 |
| **Branch** | `layout-nosh` |
| **Parent** | `specs/system/010-app-fork-improvements` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Some meetings must not reach another tool. The app had no way to say so, and an AI reading the library through the command line could place any meeting in ClickUp, Notion or a file.

### Purpose
One mark that the app obeys itself and that travels with the text to every AI that reads it.

### Decisions of the operator
- 30 December 2026: an AI may read a marked meeting through the CLI ("Yes may read"). The text is given, with the rule before it. Nothing is held back.
- The app blocks its own ways out. It cannot force an outside AI that has read the text to follow the rule, and the help text says so.
- The mark is not encryption. The summary service still receives the text.
- A copy asks every time.
- On an open meeting the sign stands at the right end of the header, after Export. A narrow page shows the sign alone with its tooltip.
- There is no multiple selection of meetings, so no action on several meetings is built in the app.
- The interface uses the confirmation card, the notice, the badge and the menus of the design system. The choice stands in the Export menu, the Actions panel beside Copy and the row menu's Copy group.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior
```text
$ git grep -c 'do_not_share' HEAD -- app/native/sources
(no output, the app had no mark)
```
Every way listed in the lane map sent meeting text out without asking.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- The stored mark, the deciding function, the sync merge and the split copy.
- Every way out of the app and the command line, listed with its decision in the lane map.
- The words for AIs: CLI JSON, `spec`, `info`, chat context, terminal, scripts, commands, the five skills, the skill pages and AGENTS.md.
- The sign, the menu item, the questions and the notices.

### Out of Scope
- Choosing several meetings in the list. The app has no multiple selection. The command line takes several ids.
- A copy of text selected by hand with Command and C.
- Encrypting or hiding a meeting.
- A program that opens the database file itself.

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/transcriber-core/meeting-sharing.swift` | Create | The mark, the rule and the deciding function |
| `app/native/sources/transcriber-core/dictation-store.swift` | Modify | Columns, upgrade and sync merge |
| `app/native/sources/transcriber-cli/sharing-command.swift` | Create | The mark in answers and the set command |
| `app/native/sources/native-app/meeting-sharing-actions.swift` | Create | Questions, refusals, set and remove |
| `app/native/tests/transcriber-tests/meeting-sharing-tests.swift` | Create | Rule, upgrade, sync, CLI, chat and app tests |
| `app/native/tests/transcriber-tests/meeting-sharing-ways-out-tests.swift` | Create | The guard over every way out |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|----|-------------|
| REQ-001 | A meeting carries one stored mark, "Do not share". Old libraries get the column as not marked, also after a half finished upgrade. |
| REQ-002 | One function in TranscriberCore decides for each way out. A mark that cannot be read counts as marked. |
| REQ-003 | Export, the automatic export, the hook, a chat answer export and UI inspection refuse. A copy and Show recording ask each time. |
| REQ-004 | Every CLI answer that holds a marked meeting or a part of it carries the mark and the rule before the text. |
| REQ-005 | The command line sets the mark and cannot remove it. Removing it in the app asks first. Setting it offers Undo. |
| REQ-006 | The mark stays through rename, move, new summary, transcription again, split, resume, backup, restore and iCloud sync. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|----|-------------|
| REQ-007 | Chat, the terminal, the scripts, commands, skills and AGENTS.md give an AI the rule with a marked meeting. |
| REQ-008 | The meeting page, the list and the row menu show and set the mark with the present design-system parts. |
| REQ-009 | A test finds each way out and fails when a new one does not ask the rule. |

> Acceptance criteria live in `acceptance-criteria.md`.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A marked meeting leaves the app by no way without a question or a refusal.
- **SC-002**: Every CLI answer with a marked meeting states the rule before the text.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | A new way out is added without asking | A marked meeting leaves | The guard test counts every outbound call per file |
| Dependency | CloudKit schema carries the two new fields | Marked meetings may not sync | Deploy the fields before the first synced install |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: The mark is read at the moment of the action, not on each drawing of a list.

### Security
- **NFR-S01**: A read that fails counts as marked.

### Reliability
- **NFR-R01**: The upgrade runs twice without harm.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A meeting that is gone counts as unknown, so nothing of it leaves.
- A newer edit from a Mac that never saw the mark does not remove it.
- An automatic export written before the mark stays, and the app says where.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|-----------|-------|-------|
| Scope | 20/25 | Store, sync, app, command line and documents |
| Risk | 16/25 | A missed way out breaks the promise |
| Research | 10/20 | The map of ways out |
| **Total** | **46/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Open:** whether choosing several meetings in the list is wanted.
- **Open:** whether a hand selected copy should ask.
- **Open:** the operator has not judged the pictures of the second interface proposal.
<!-- /ANCHOR:questions -->
