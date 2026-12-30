---
title: "Feature Specification: Phase 3: person input"
description: "Hover, double click, right click, drag, scroll, type, key combos, focus and wait — all without a visible window and without touching the operator's pointer or keyboard."
trigger_phrases:
  - "person input"
  - "phase 3 person input"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 3: person input

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Planned |
| **Created** | 2026-12-30 |
| **Branch** | `layout-drive` |
| **Parent Spec** | ../spec.md |
| **Phase** | 3 of 8 |
| **Predecessor** | 002-headless-first-light |
| **Successor** | 004-windows-menus-dialogs |
| **Handoff Criteria** | Every input command acts like a person's on the headless session and the hiddenness proof still holds after each batch |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 002 (the session, the tree, click, snapshot). **Owner:** tries the input commands on
the scratch build. **Worker:** writes the input layer and its tests.
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
First light can click once. A person hovers, double clicks, right clicks, drags, scrolls, types and
presses keys; the order names each, and the research marked hover, drag and focus-ring behavior
UNKNOWN until rehearsed (`001-research-and-way/ways-compared.md`).

### Purpose
The input commands of `001-research-and-way/commands.md`, each behaving as for a person on the
headless session: input is posted inside the session process, gesture-driven views get a
transparent order-in (alpha 0, ignores mouse events) only while a gesture command runs, and
hiddenness is re-proved after every batch.

### Measured Behavior

N/A: planning only. Precedents read on 2026-12-30: drags via `window.sendEvent` after transparent
order-in (`calendar-screen-drag-tests.swift:305,324`), transparent order-in alpha 0 +
ignoresMouseEvents (`HeadlessPresentation.m:160-161`), field-editor typing (`speed-walk.swift`
`insertText`), key combo parsing (`transcriber-core/ui-inspection.swift` `UIKeyCombo`), focus
reading (`ui-inspection-server.swift` `UIInspector.focus`).
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- `bot hover <id>` — in-process mouse-moved events; the reply names the hover state now shown and
  the pointer fact (hand or arrow) read from the Debug fact layer.
- `bot click <id> --double` and `--right` — double click and right click; right click opens the
  context menu through `TranscriberSecondaryClickRegistry` or a posted right-mouse event.
- `bot drag <id> --to <id|--point x,y>` — press, moved steps, release (the calendar drag test
  pattern); the reply carries the drop verdict (moved, refused with reason).
- `bot scroll <id> <dy>` — scroll inside the element.
- `bot type <id> <text>` — focus the field and type (field-editor `insertText` or key events).
- `bot key <combo>` — key combos via the existing `UIKeyCombo` parser, posted in-process.
- `bot press <id>` — the element's accessibility press action.
- Focus reading: `bot tree` states plus a focus reply (responder, field editor); the AppKit ring
  needs an active app, which a `.prohibited` session never is, so the ring is read from the
  view-layer Debug facts instead — recorded as a known difference from a person's screen.
- `bot wait [--settle <ms>] [--until 'tree contains "<text>"'] [--timeout <s>]` — idle detection
  and text conditions; exit 14 `timeout` with a fix naming `bot tree`.
- The transparent order-in, linked for bot mode only, used only while a gesture command runs;
  hiddenness re-proved after each batch (phase 002's proof extended).
- Rehearsal tests for the three UNKNOWNs: real hover state under posted mouse-moved events, the
  drag sequence in a bot session, focus-ring reading in a never-active app.

### Out of Scope
- Windows list, resize, zoom, menus as panels, sheets, floating panels, dialogs (phase 004).
- Uniform ids/diffs/exit codes across commands (phase 005); pictures and audit (006); refusals (007).

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/bot-mode.swift` | Modify | Input layer, transparent order-in, focus and wait |
| `app/native/sources/transcriber-cli/bot-command.swift` | Modify | `hover`, `click --double/--right`, `drag`, `scroll`, `type`, `key`, `press`, `wait` |
| `app/native/sources/transcriber-core/bot-session.swift` | Modify | Input request types and replies |
| `app/native/tests/transcriber-tests/bot-input-tests.swift` | Create | One test per input command plus the three rehearsals |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | `bot hover <id>` moves the in-process pointer over the element and the reply names the hover state and the pointer fact | AC-001: hovering an invented row shows its hover wash in the tree states and the reply says hand or arrow from the pointer facts |
| REQ-002 | `bot click <id> --double` and `--right` behave as a person's double and right click | AC-002: double click opens the invented title field; right click opens the row's context menu, readable in the tree |
| REQ-003 | `bot drag <id> --to <target>` presses, moves in steps and releases, with a drop verdict in the reply | AC-003: dragging an invented meeting onto an invented folder files it and the reply says so; a refused drop says why |
| REQ-004 | `bot scroll`, `bot type`, `bot key`, `bot press` act as a person's | AC-004: scrolling moves the list; typing enters text in the focused field; a key combo (return, esc, cmd+k) does what the app does for a person; press runs the element's action |
| REQ-005 | `bot wait` waits for idle or a text condition, exit 14 on timeout with a fix | AC-005: a condition that comes true exits 0; one that does not exits 14 naming `bot tree` |
| REQ-006 | Hiddenness is re-proved after every input batch | AC-006: the proof test asserts no own window on screen, pointer unmoved, frontmost unchanged after each command; the transparent order-in never leaves alpha above 0 |
| REQ-007 | The three research UNKNOWNs are rehearsed on the scratch build before any claim | AC-007: hover state, drag sequence and focus-ring reading each have a rehearsal test whose result is recorded in the phase's implementation summary |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-008 | Focus is readable (responder, field editor, view-layer ring from the Debug facts) | AC-008: the focus reply names what holds focus; the known difference from a person's AppKit ring is recorded |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- SC-001: `BotInputTests` passes in the gate; each command has a test that fails without it.
- SC-002: A bot script hovers, double clicks, right clicks, drags, scrolls, types and presses keys
  on the invented library with exit 0 throughout and the hiddenness proof holding.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | Posted mouse-moved events do not produce SwiftUI hover in a never-ordered window | Hover tests prove nothing | Transparent order-in while the command runs; rehearsal test REQ-007 records the truth |
| Risk | The transparent order-in leaves a window on screen (alpha 0) | A window exists on screen, invisible and pointer-transparent | Hiddenness proof counts alpha > 0 only; the order-in is released after the batch; test asserts |
| Risk | Focus-ring reading differs from a person's screen | A ring fault is missed or invented | View-layer facts; the difference is recorded, not hidden |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:not-covered -->
## 7. WHAT IS NOT COVERED

- Windows, resize, zoom, menus, sheets, panels, dialogs — phase 004.
- Uniform ids, tree shape, diffs, exit codes, session file — phase 005.
- Pictures beyond the window, audit walk — phase 006. Refusal matrix — phase 007. Docs — phase 008.
<!-- /ANCHOR:not-covered -->

---

<!-- ANCHOR:questions -->
## 8. OPEN QUESTIONS

- None beyond the parent's.
<!-- /ANCHOR:questions -->
