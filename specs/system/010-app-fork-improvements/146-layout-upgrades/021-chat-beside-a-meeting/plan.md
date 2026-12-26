---
title: "Implementation Plan: Dock chat beside a meeting with a suggestion that waits in the note"
description: "A column hosts the chat parts of phase 020 and a stored suggestion is shown in the notes until decided."
trigger_phrases:
  - "chat beside a meeting plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Dock chat beside a meeting with a suggestion that waits in the note

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI and AppKit on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | An optional suggestion field and an optional kind in the stored chat turn |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The column is a second host of the conversation and composer. The suggestion lives beside the answer it came from and only Keep touches the note.

### Steps
1. Start after phases 004 and 020 are built.
2. Add the suggestion to the chat turn and the query by meeting.
3. Build the card and Keep and Discard with the editor append.
4. Build the column and its width rules.
5. Route Ask and Command-J and leave the menu entry on the window.
6. Add "Into a note" to the answer actions of both surfaces.
7. Pictures, budgets, documents and changelog.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Phase 001-shared-page-parts is built
- [ ] Any item marked OPEN in `spec.md` is answered or its default is taken
- [ ] The budget numbers of today are written down

### Definition of Done
- [ ] All acceptance criteria met
- [ ] `swift test --package-path app/native --filter ChatBesideMeetingTests` passes
- [ ] `swift test --package-path app/native --filter PerformanceBudgetTests` passes
- [ ] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Stored proposal, explicit decision

### Key Components
- **Docked column**: a host for the conversation and composer
- **Suggestion record**: meeting, text, source time and state on a chat turn
- **Suggestion card**: draws below the note and owns Keep and Discard

### Reused Parts
- Message, composer and quote parts of phase 020
- `MeetingChatScope` with one meeting and `showMeetingChat(meetingID:)` for the conversation
- `manualNotesEditor.addMark` and `saveManualNotes` as the pattern for appending
- `MeetingChatQuote` for words asked about

### Data Flow
Into a note stores a pending suggestion on the turn. The meeting page asks the store for pending suggestions of its meeting. Keep appends to My notes, saves and marks the suggestion kept. Discard marks it discarded.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Meeting page | Floating panel | Column when it fits | Width tests |
| Lists | Floating panel | Unchanged | Pictures |
| Notes export and search | Read the note text | Unchanged, the card is outside it | Export test |
| Chat store | Turns as JSON | One optional field | Store tests |

Required inventories:
- Every caller that opens chat from a meeting page.
- Every writer of My notes.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup measures and reads the write paths of the notes. Implementation builds store, card, column and routes. Verification sweeps widths and draws the states. The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Widths, routes, suggestion states, append | `ChatBesideMeetingTests` |
| Regression | Meeting page, notes, chat store | `MeetingChatNotesActionTests`, meeting page suites |
| Performance | Meeting page open and resize step | `PerformanceBudgetTests` |
| Visual | Named states at three zoom steps | `ScreenshotReferenceRenderTests` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| 020-chat-page | Internal | Not built | No shared chat parts |
| 004-meeting-notes-outline | Internal | Not built | Two changes to one page |
| 001-shared-page-parts | Internal | Not built | No page parts |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a note loses or repeats text, a meeting page suite fails or a budget fails.
- **Procedure**: revert its commits. The floating panel returns and stored suggestions are ignored.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
001-shared-page-parts ──► Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | 004-meeting-notes-outline and 020-chat-page | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close of the chat drawing |
<!-- /ANCHOR:phase-deps -->

---
