---
title: "Feature Specification: Notion-like create and edit"
description: "Close the felt gaps of making and changing events against Notion Calendar, per the lane's measured gaps.md."
trigger_phrases:
  - "notion like create and edit spec"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Notion-like create and edit

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 1 |
| **Priority** | P2, operator request of 30 December 2026 |
| **Status** | Complete — order 2 and all nine tasks carry their proof in `implementation-summary.md`; only the marks in `live/ncalgap/gaps.md` remain, and they are the ncalgap lane's to write |
| **Created** | 2026-12-30 |
| **Branch** | `layout-ncalui` |
| **Parent** | `152-calendar-like-notion` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### The operator's words
> creating and editing calendar events must mimic the UI and UX of Notion Calendar almost one to one

### Problem Statement
The lane's gaps.md (`live/ncalgap/gaps.md`, outside this repository) measures 32 steps of the create and edit flows against Notion Calendar's public help pages and the notes measured from its app. Most steps are already SAME, or DIFFERENT by an earlier decision of the owner. Five felt gaps remain: a double-click on free time can close the form instead of making an event (read in the code, not yet run), Escape discards a filled-in new draft without a word, the draft block is not drawn in the default calendar's colour, the keys N and B that Notion's guide documents are missing, and the length beside the times cannot be typed.

Order 2 then settled saving: a finished edit without guests saves itself once, while guests need an explicit Send invite or Send update choice. The same order requires one pure save rule, guarded destinations, floating guest suggestions and Google undo chains that stop at an outside change.

### Purpose
Close the felt gaps so creating and editing mimics Notion Calendar almost one to one, without copying its artwork, icons, name or texts, and without touching what the owner decided earlier.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: nothing was timed for this spec. Our side was read in the code at the worktree HEAD on 2026-12-30 and in the pictures of `live/dsfix/shots/`; Notion's side comes from the public pages fetched on 2026-12-30 and from `live/ncal/notion-notes.md` (measured from the app on 2026-12-28). Every source and every UNPROVEN mark stands in `live/ncalgap/gaps.md`.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- A double-click on free time starts a new draft, and a press on the draft block keeps the form open
- Escape or Cancel on a filled-in new draft asks before discarding; an empty draft still drops silently; an edit draft still returns to its event
- The draft block drawn in the hue of the default calendar, keeping the active mark
- The keys N and B (shift-N) to choose the next and previous block
- A typeable length beside the times, only on the owner's yes to question 4 of gaps.md
- Automatic saving without guests, and explicit send, quiet-save, keep-editing and discard choices with guests
- One pure save rule and one commit gate, with destinations held until a write lands and failures kept in the form
- Floating guest suggestions, readable narrow forms and Google ETag undo chains that stop at an outside change
- Tests first, pictures after, and the design-system folder in the same commit

### Out of Scope
- Everything the owner decided earlier and that stays: our colours, fonts, icons and parts, the quiet mark of today, the Folder field, the idle panel with the next meeting and open tasks, Meet with left out, no wider permission
- Bulk edit and shift-drag of several events (large; recorded gap)
- An RSVP note with an answer or a delete (waits for the provider facts)
- Automatic merging of the same event on two calendars (waits for a decision)
- Zoom conferencing (a new integration and permission)
- The event type row (waits for trial O8), rooms, the Birthday type, per-event colour, simple formatting in descriptions
- Any write to a real account or calendar in a test

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/calendar-screen-grid-view.swift` | Modify | The press on the draft block and the double-click on free time |
| `app/native/sources/native-app/calendar-screen-grid-model.swift` | Modify | The hue of the draft block |
| `app/native/sources/native-app/calendar-screen-event-form.swift` | Modify | The discard question and the typeable length |
| `app/native/sources/native-app/calendar-screen-form-model.swift` | Modify | Reading a typed length |
| `app/native/sources/native-app/calendar-screen-save-rule.swift`, `calendar-screen-seams.swift` | Modify | The one save state, pure decision and destination guard |
| `app/native/sources/native-app/calendar-commit-gate.swift`, `calendar-write-journal.swift` | Modify | The only write door and unbroken ETag undo chains |
| `app/native/sources/native-app/calendar-screen-guest-field.swift`, `calendar-screen-event-form.swift` | Modify | Floating suggestions and the narrow form foot |
| `app/native/sources/native-app/calendar-screen-keys.swift` | Modify | The keys N and B |
| `app/native/sources/native-app/calendar-screen-actions.swift` | Modify | Choosing the next and previous block |
| `app/native/sources/native-app/calendar-screen-copy.swift`, `calendar-screen-form-model.swift` (words), `calendar-screen-question-copy.swift` | Modify | The new words, in the copy files of their area |
| `app/native/tests/transcriber-tests/calendar-screen-reach-tests.swift` | Modify | The tests of the changed gestures and keys |
| `app/native/tests/transcriber-tests/calendar-screen-save-rule-tests.swift`, `calendar-screen-notion-tests.swift`, `calendar-write-tests.swift` | Modify | The invariant table, eight hosted saving tests and both ETag chains |
| `app/design-system/` (README, picture, lists of each changed part) | Modify | In the same commit, per the shared gates |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | A double-click on free time starts a new draft, and a press on the draft block keeps the form open | A test over the grid gesture fails on the old code and passes after; the suspected fault of gaps.md row 20 is either proven and repaired or refuted with proof |
| REQ-002 | Escape or Cancel on a filled-in new draft asks before discarding; an empty draft drops silently; an edit draft returns to its event | A test per state (empty new, filled new, edit) |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-003 | The draft block is drawn in the hue of the default calendar, keeping the active mark | A hosted picture and a test over the block's hue |
| REQ-004 | N chooses the next block and B (shift-N) the previous one | A test over the key logic, beside the existing choose-block keys |
| REQ-005 | On the owner's yes only: the length beside the times is typeable ("1h", "90m", "1:30") and moves the end | A test per accepted input and per refused input |
| REQ-006 | Nothing the owner decided earlier changes, and no Notion artwork, icon, name or text is copied | A review of the diff against the keep-apart list of gaps.md |
| REQ-007 | Saving follows order 2: automatic without guests, explicit with guests, one pure rule and gate, safe destinations, floating suggestions and unbroken-only ETag handoff | The 2304-row invariant table, eight hosted saving tests, both ETag-chain tests, named suites and looked-at pictures |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Every row of gaps.md that this phase takes is SAME after it, proven by a named suite and a looked-at picture
- **SC-002**: The four questions of taste in gaps.md are answered by the owner, and the phase does only what the answers allow
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | The double-click fault of row 20 is only read in the code, not run | The repair could target a behaviour that does not occur | Write the failing test first; if it passes on the old code, refute the finding with proof and change nothing |
| Dependency | The owner's answers to the four questions of taste and the order-2 saving decision | REQ-005, parts of REQ-001/002 and REQ-007 wait | All are answered; the phase follows those answers and order-2.md |
| Risk | A discard question adds a step to Escape | A person who wants out feels slowed | Ask only for a filled new draft; empty drafts and edit drafts keep today's behaviour |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 7. OPEN QUESTIONS

None. The owner answered the four questions of taste and decided saving in order-2.md. The phase does what those answers allow, and the external marks in `live/ncalgap/gaps.md` remain the ncalgap lane's to write.
<!-- /ANCHOR:questions -->
