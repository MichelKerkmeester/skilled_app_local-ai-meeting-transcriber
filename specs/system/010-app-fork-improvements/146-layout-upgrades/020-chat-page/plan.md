---
title: "Implementation Plan: Make Chat a page with scope, steps and numbered sources"
description: "A new page hosts the present conversation parts, a chat list and a source pane."
trigger_phrases:
  - "chat page plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Make Chat a page with scope, steps and numbered sources

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI and AppKit on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | Two optional fields in the stored chat turn and the scope used last in the settings |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The conversation, composer and history parts that the floating window draws today are split out and hosted by a new page. A source pane reads the citations a turn already holds.

### Steps
1. Split message, composer and history parts out of the large views with no change in behavior.
2. Build the page with its three parts and the fold rules.
3. Move scope, model, Attach and Shortcuts into the composer and settings into the tab. Start a new chat with the scope used last.
4. Build the source pane with times in the recording and playback.
5. Add the step list, the newest answer actions and the follow-ups.
6. Point the sidebar and Find at the page. Keep the window reachable.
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
- [ ] `swift test --package-path app/native --filter ChatPageLayoutTests` passes
- [ ] `swift test --package-path app/native --filter PerformanceBudgetTests` passes
- [ ] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One conversation, several hosts

### Key Components
- **Chat page**: list column, conversation column and right pane
- **Source pane**: cards grouped by meeting, the chosen quote and two buttons
- **Step list**: rows built from the retrieval coverage and tool activities of a turn

### Reused Parts
- `MeetingChatCoordinator` for sessions, drafts, scope and requests
- `ChatHistorySidebar`, `ChatIndexLogic`, `ChatComposerBar`, the composer editor and the "@" and "/" lists
- `MeetingChatScopePicker`, `ChatSettingsInspector`, `ChatModelCatalog`
- `MeetingChatSourceGroup`, `TranscriberTool`, `TranscriberSourcePassage`, `MeetingPlaybackModel`, `TranscriptPlayback.place`

### Data Flow
The page reads the coordinator. A send creates a turn, the coordinator publishes steps and text and stores the answer with citations and follow-ups. The pane groups the citations by meeting and reads each meeting for its recording and its time.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Sidebar Chat row and View menu | Open the window | Open the page | Sidebar suites |
| Floating window | Holds history and conversation | Unchanged in behavior | Chat popover suites |
| Composer panel on lists and meetings | Floating panel | Unchanged here, meetings change in 021 | Pictures |
| Command-F routing | Knows window and dashboard | The Chat page answers | Find owner tests |
| Answer format | Status, text and citations | One optional field | Client and harness tests |

Required inventories:
- Every caller of `showMeetingChatWindow` and `showMeetingChatIndex`.
- Every test that pins a chat length or title.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup measures and splits. Implementation builds the page, then the composer, the pane and the answering states. Verification sweeps widths, compares budgets and draws the states. The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Columns, fold rules, scope chips, source grouping, times, keys | `ChatPageLayoutTests` |
| Regression | Window, panel, coordinator, store | `ChatPopoverLayoutTests`, `MeetingChat` suites |
| Performance | List search, thread scroll, resize step | `PerformanceBudgetTests` |
| Visual | Named states at three zoom steps and two widths | `ScreenshotReferenceRenderTests` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| 001-shared-page-parts | Internal | Not built | No page bar to stand on |
| 021 for "Into a note" | Internal | Not built | The button waits |
| 144-resizable-panels | Internal | Planned | Widths stay fluid until then |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a chat suite fails for a reason of this phase, or a budget fails.
- **Procedure**: revert its commits. The sidebar row opens the window again and the optional turn fields are ignored.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
001-shared-page-parts ──► Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | 001-shared-page-parts | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | 021-chat-beside-a-meeting |
<!-- /ANCHOR:phase-deps -->

---
