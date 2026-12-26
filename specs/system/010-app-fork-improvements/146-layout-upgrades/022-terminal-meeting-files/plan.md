---
title: "Implementation Plan: Put the meeting list beside the shell and let a drag insert it"
description: "A page hosts the present terminal beside a meeting list and one pure rule makes dropped text safe."
trigger_phrases:
  - "terminal meeting files plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Put the meeting list beside the shell and let a drag insert it

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI and AppKit on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | None |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The drop rule is written and tested first. The session class then allows one instance per tab and the page hosts list and terminal.

### Steps
1. Write the drop text rule and its table of hostile titles.
2. Allow several sessions and extend the private mode kill to all.
3. Build the list with search and drag.
4. Build the page with tabs and the drop target.
5. Point the sidebar at the page and keep the window Terminal.
6. Pictures, budgets, documents and changelog.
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
- [ ] `swift test --package-path app/native --filter TerminalMeetingFilesTests` passes
- [ ] `swift test --package-path app/native --filter PerformanceBudgetTests` passes
- [ ] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Pure text rule, thin drop target

### Key Components
- **Drop text rule**: meeting and choice in, safe bytes out
- **Meeting list**: months, rows, search and drag
- **Tab holder**: the sessions of the page

### Reused Parts
- `AgentTerminalSession`, `AgentTerminalView`, `AgentTerminalLaunchPlan`, the start policy and the notice
- `AgentTerminalSetupView`, the exit bar and the disabled face
- Meeting reads of the store that the lists use
- `TranscriberSearchField` and the shared list rows

### Data Flow
A drag carries the meeting number inside the app. The drop target asks the rule for text and sends it to the process of the visible tab.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Sidebar row | Opens the window | Opens the page | Sidebar suites |
| Floating window | Hosts the one terminal | Shows the session when no page does | Window tests |
| Private mode | Ends one shell | Ends all | Guardrail suite |
| Command line | Read by agents | Unchanged | Not touched |

Required inventories:
- Every use of `AgentTerminalSession.shared`.
- Every place that names the Terminal face of the window.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup writes the drop rule and reads the terminal library. Implementation adds sessions, list and page. Verification runs the guardrails and draws the states. The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Quoting and control characters, list, tabs, widths | `TerminalMeetingFilesTests` |
| Safety | Start rule and private mode over several tabs | `AgentTerminal` suites |
| Performance | List search and scroll | `PerformanceBudgetTests` |
| Visual | Named states at three zoom steps | `ScreenshotReferenceRenderTests` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| 001-shared-page-parts | Internal | Not built | No page parts |
| 020-chat-page | Internal | Not built | Both phases touch the window |
| SwiftTerm 1.99.6 | External | Pinned | Send and paste calls to be read |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a drop can run a command, a shell survives private mode or a guardrail suite fails.
- **Procedure**: revert its commits. The sidebar row opens the window again.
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
| Verification | Implementation | Close of the terminal drawing |
<!-- /ANCHOR:phase-deps -->

---
