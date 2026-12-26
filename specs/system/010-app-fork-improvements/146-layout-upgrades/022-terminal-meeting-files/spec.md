---
title: "Feature Specification: Put the meeting list beside the shell and let a drag insert it"
description: "Terminal becomes a page with a meeting list, Shell and Agent tabs and a drag that inserts a meeting number or title without running anything."
trigger_phrases:
  - "terminal meeting files"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Put the meeting list beside the shell and let a drag insert it

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 22 of 33 |
| **Predecessor** | 021-chat-beside-a-meeting |
| **Successor** | 023-settings-grouped-cards |
| **Handoff Criteria** | No inserted text can start a command |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 22** of the Build the approved page layouts specification.

**Scope Boundary**: The Terminal page. Chat is phase 020.

**Dependencies**:
- Phase 001-shared-page-parts
- Phase 020-chat-page decides how the floating window stays

**Deliverables**:
- A Terminal page with a meeting list and a shell
- Shell and Agent tabs and a new tab button
- A safe drag from a meeting into the shell
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator chose the split with meeting files for Terminal on 2026-12-25 and added no note. The drawing was not changed by a later answer.

### Problem Statement
Terminal is a face of the floating chat window. It shows one shell and no meetings, so a person looks up a meeting number elsewhere and types it by hand.

### Purpose
A person finds a meeting beside the shell and drops its number or title into a command they then run themselves.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root.

```text
$ git log -1 --format=%h
52b693e8a

$ grep -n 'onDrop\|onDrag\|draggable\|send(txt' app/native/sources/native-app/agent-terminal-*.swift || echo 'no match'
no match

$ grep -n 'static let shared' app/native/sources/native-app/agent-terminal-view.swift
23:    static let shared = AgentTerminalSession()

$ grep -n 'commandName: "meetings"' app/native/sources/transcriber-cli/cli.swift | grep -o 'subcommands: \[.*\]'
subcommands: [MeetingsListCommand.self, MeetingsGetCommand.self, MeetingsUpdateNotesCommand.self, MeetingsSearchCommand.self, MeetingsRepairTranscriptCommand.self, MeetingsSignalsCommand.self, MeetingsSplitCommand.self]

$ grep -n 'controller.showMeetingChatWindow(mode: mode)' app/native/sources/native-app/design-system/organisms/sidebar-view.swift
1659:            controller.showMeetingChatWindow(mode: mode)
1694:            controller.showMeetingChatWindow(mode: mode)
```

There is one shell session and no drag into it. The real command is `meetings get <id>`, which the drawing writes as `meetings show`. The drawn command output is sample text: the app shows what the real commands print. The sidebar Terminal row opens the floating window.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Draw Terminal as a page: the meeting list at the left and the terminal at the right.
- List: a "Find a meeting…" field, a month heading with its recording count, two line rows with title, date, time and number. At the foot stands the hint "Drag into the shell to insert an ID or text."
- Right head: the tabs "Shell" and "Agent" and a new tab button. Page bar: "New tab" with Command-T and "Actions".
- Drag a row into the terminal to insert its number. Option-drag inserts its title as one quoted word.

### Out of Scope
- Running anything for the person. No inserted text ends with a newline.
- New command line commands. The drawn `meetings show` stands for the real `meetings get <id>`.
- A highlighted chip inside the terminal. A terminal shows plain text, so the inserted words look like typed words.
- Changes to private mode, the permanent notice about agents and the start rule.

### What changes for the person
- The sidebar Terminal row opens a page in the main window instead of the floating window.
- The floating window keeps its Terminal. It shows the Agent shell, which moves to whichever view shows it.
- The list holds recorded meetings only.
- The setup of the agent folder moves under the Agent tab. A plain shell is new and stands under Shell.
- The meeting list takes part of the terminal width.

### Where every function of today lives

| Function today | Place in the new layout |
|---|---|
| Setup: choose agent folder, choose skill folder, prepare folder, Start shell | Agent tab |
| Permanent notice about where content goes | Above the terminal on both tabs |
| Exit bar with exit code and Restart | Under the terminal of its tab |
| Private mode face and "Show Privacy switch" | The whole page, list included |
| Terminal font follows zoom | Unchanged |
| Sidebar row hidden in private mode | Unchanged |

### Sizes

The drawing is a 1120 point frame. The build uses these roles and steps, never the drawn number.

| Part | Role or step |
|---|---|
| Meeting list, drawn 310 | `TranscriberFluidLength.sidePanel`, 284 to 344 |
| Find field and new tab button | Control height regular, 28 |
| Meeting rows | Two line row height, 44 |
| Row padding, gap between parts | `spacing8`, `spacing12` |
| Month heading, title, date and number | Group heading 12, callout 13, metadata 11 |
| Terminal text | The present terminal font and zoom rule |
| Row corner | Field 8 |

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/terminal-page-view.swift` | Create | Page with list, tabs and terminal |
| `app/native/sources/native-app/terminal-meeting-list.swift` | Create | The list, its search and its drag |
| `app/native/sources/native-app/terminal-drop-text.swift` | Create | Pure rule that turns a meeting into safe text |
| `app/native/sources/native-app/agent-terminal-view.swift` | Modify | One session per tab and a drop target on the terminal view |
| `app/native/sources/native-app/agent-terminal-screen.swift` | Modify | Faces drawn inside a tab |
| `app/native/sources/native-app/agent-terminal-start-policy.swift` | Modify | Page and tab rules of private mode |
| `app/native/sources/native-app/chat-window-controller.swift` | Modify | The window shows the same session without taking it from a visible page |
| `app/native/sources/native-app/dashboard-root-view.swift` | Modify | The Terminal page |
| `app/native/sources/native-app/design-system/organisms/sidebar-view.swift` | Modify | The row opens the page |
| `app/native/sources/native-app/app-state.swift` | Modify | A destination for the page |
| `app/native/tests/transcriber-tests/terminal-meeting-files-tests.swift` | Create | Quoting table, list, tabs and width cases |
| `app/native/tests/transcriber-tests/agent-terminal-guardrail-tests.swift` | Modify | Guardrails hold for every tab |
| `app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Modify | Pictures of the states |
| `app/native/tests/transcriber-tests/performance-budget-tests.swift` | Modify | Budget of the list search and scroll |
| `app/design-system/README.md` | Modify | The page |
| `app/changelog/v0.1.1.0.md` | Modify | Release note |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/agent-terminal-view.swift
app/native/sources/native-app/agent-terminal-screen.swift
app/native/sources/native-app/agent-terminal-start-policy.swift
app/native/sources/native-app/chat-window-controller.swift
app/native/sources/native-app/dashboard-root-view.swift
app/native/sources/native-app/design-system/organisms/sidebar-view.swift
app/native/sources/native-app/app-state.swift
app/native/tests/transcriber-tests/agent-terminal-guardrail-tests.swift
app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift
app/native/tests/transcriber-tests/performance-budget-tests.swift
app/design-system/README.md
app/changelog/v0.1.1.0.md
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables. A check that names a suite this phase creates runs once that suite exists.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | The sidebar Terminal row opens a page with the meeting list at the left and the terminal at the right. The page bar reads "Terminal" with "New tab" and "Actions". Opening the page starts no process. | swift test --package-path app/native --filter TerminalMeetingFilesTests and swift test --package-path app/native --filter AgentTerminal pass |
| REQ-002 | The list shows recorded meetings newest first under month headings with the count of the month, each row with a document glyph, title, date, time and "#" with its number. On hover the glyph becomes a drag handle. The hint stands at the foot. "Find a meeting…" narrows by title. | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the list cases |
| REQ-003 | A drag of a row onto the terminal inserts the meeting number in digits only, without "#". An Option-drag inserts the title between single quotes. Both work only while a process runs in that tab. | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the drag cases |
| REQ-004 | Inserted text never runs anything. Every control character is replaced by a space before insertion: newline, carriage return, tab, escape, delete and the C1 range. No newline is added. When the program in the terminal has turned bracketed paste on, the text is sent inside it. | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the control character table |
| REQ-005 | A title is one quoted word: it starts and ends with a single quote and each single quote inside becomes `'\''`. Double quotes, `$`, backticks, `;`, `&`, `\|`, `!`, `*` and `#` stay as they are inside the quotes. In zsh, bash and sh the shell reads exactly the title. In other shells the word may read differently, yet nothing runs because no Return is sent. | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the quoting table, which also feeds each result to `/bin/zsh` and `/bin/sh` through `printf %s` |
| REQ-006 | "Shell" and "Agent" are tabs. The Shell tab offers Start for a plain login shell in the home folder, with no folder setup. The Agent tab holds the setup of today and the shell in the agent folder where the chosen agent runs. Each tab keeps its own process when the other is shown. The permanent notice about where content goes stands on both. | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the tab cases |
| REQ-007 | Private mode ends every tab as it ends the one shell today and shows the disabled face in place of the whole page. | swift test --package-path app/native --filter AgentTerminal passes with several tabs |
| REQ-008 | The page follows the window width. It uses rem tokens, the size ladder and `TranscriberFluidLength.sidePanel` for the list and holds from the smallest window to 1920 points at 100, 150 and 200 percent. Below 704 unzoomed points of content the list folds into a "Meetings" button that opens it over the terminal, so the terminal keeps at least 420. | swift test --package-path app/native --filter TerminalMeetingFilesTests sweeps the widths and zoom steps |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-009 | "New tab", Command-T and the plus add a tab of the shown kind that starts no process by itself. A tab can be closed, and closing a running one asks first. | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the new tab cases |
| REQ-010 | A row can be inserted without a pointer: Return inserts the number and Option-Return the quoted title, by the same rule as a drag. The row menu names both. | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the insert cases |
| REQ-011 | No meetings shows its own words, no match shows another. A long title ends in an ellipsis with the full title as a tooltip. Ten thousand meetings scroll lazily. | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the empty and long cases |
| REQ-012 | Files dropped from Finder and other text drops behave as they do today. | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the foreign drop case |
| REQ-013 | Keyboard: Tab reaches the find field, the list, the tabs, the new tab button and the terminal. Arrow keys move in the list. Return and Option-Return insert. Keys typed in the terminal go to the shell. | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the keyboard cases |
| REQ-014 | VoiceOver: A row reads title, date, time, number and "Insert number" and "Insert title" as actions. Each tab reads its name and whether it runs. | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the accessibility cases |
| REQ-015 | Reduce Motion: the list opening over the terminal and the hover swap of the glyph do not animate. | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the Reduce Motion case |
| REQ-016 | No search, scroll or resize step on the Terminal page is slower than before. The numbers before and after stand in `implementation-summary.md`. | swift test --package-path app/native --filter PerformanceBudgetTests passes and prints the numbers |
| REQ-017 | The picture run draws these states: list and shell, agent setup, empty library, narrow window with the list folded, private mode. | TRANSCRIBER_SCREENSHOT_RENDER=1 TRANSCRIBER_SCREENSHOT_ROOT=<folder outside the tree> swift test --package-path app/native --filter ScreenshotReferenceRenderTests writes one picture per state |
| REQ-018 | Documents and changelog describe the Terminal page as built: the design system README, the command line feature catalog, its playbook and the changelog. | python3 scripts/checks/convention_check.py app prints `violations=0` and every named document is read against the app |
| REQ-019 | Blocks the phase: the built page matches its approved drawings `terminal-1` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 022` prints `RESULT: PASSED` |
| REQ-020 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A meeting number reaches a command without typing it.
- **SC-002**: No title, however written, can run a command by being dropped.
- **SC-003**: Every guardrail of the agent terminal holds on every tab.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A title with control characters or quotes runs a command | High | One pure rule, a table of hostile titles and a test that feeds two real shells |
| Risk | Several sessions weaken the private mode kill | High | The kill runs over a list of sessions and the guardrail suite covers each |
| Risk | One terminal view cannot stand in the page and the window at once | Medium | The visible view takes it and the other says where it is |
| Risk | The terminal library sends text differently than read here | Medium | Read the send and bracketed paste code of the pinned version 1.99.6 before the build |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Terminal output runs no body of the meeting list.
- **NFR-P02**: Searching the list reads titles already loaded.

### Security

- **NFR-S01**: Nothing from a meeting is sent until a person drags or presses. What an agent then sends goes to its own model provider, as the notice says.
- **NFR-S02**: The dropped text holds only the number or the title, never notes or transcript.

### Reliability

- **NFR-R01**: A process that ended ignores drops and shows the exit bar.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- An empty title inserts two single quotes.
- A title that starts with a dash is quoted and may still be read as an option by the command the person runs.
- A title with a backslash stays as written in zsh, bash and sh.
- Emoji and right to left text pass through unchanged.
- A drop while a full screen program runs types into that program and sends no Return.
- A meeting is deleted while the list is open: the row goes and nothing is inserted.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 17/25 | A page, a list, tabs and a drop rule |
| Risk | 19/25 | Shell input and process safety |
| Research | 9/20 | Terminal library and shell quoting |
| **Total** | **45/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None.

### Decisions of the planner

- Shell is a plain shell and Agent is the tab with the setup and the chosen agent, with the permanent notice on both. Reason: a person who wants a shell needs no agent setup and content can leave this Mac from either one.
- A drag inserts digits and Option inserts the quoted title. Reason: digits can never carry shell characters and "#" starts a comment in some shells.
- The list shows recorded meetings. Reason: the drawn heading counts recordings.
- The floating window keeps its Terminal. Reason: the drawing does not show its removal.
- The real command is `meetings get <id>` and the drawn `meetings show` is not added. Reason: the command line already returns a meeting that way.
<!-- /ANCHOR:questions -->

---
