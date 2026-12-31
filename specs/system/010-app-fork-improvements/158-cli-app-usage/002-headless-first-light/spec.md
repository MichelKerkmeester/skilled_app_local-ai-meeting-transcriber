---
title: "Feature Specification: Phase 2: headless first light"
description: "A bot opens the app headless on a throwaway library, reads one page, clicks one control and takes a picture."
trigger_phrases:
  - "headless first light"
  - "phase 2 headless first light"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 2: headless first light

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Complete |
| **Created** | 2026-12-30 |
| **Branch** | `layout-drive` |
| **Parent Spec** | ../spec.md |
| **Phase** | 2 of 8 |
| **Predecessor** | 001-research-and-way (and the operator's way decision) |
| **Successor** | 003-person-input |
| **Handoff Criteria** | `bot start` opens the app headless on a throwaway home, `bot tree` reads one page, `bot click` acts on one id, `bot snapshot` writes a picture, and the proof test shows no window on screen and the pointer unmoved |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** the operator's way decision (parent open question 1) — **settled 2026-12-30**: way A,
the hidden bot mode in the app itself, Debug builds only; the bot works on made-up meetings only,
there is no option for the real library; no toggle in Settings; what the audit finds goes to the
existing interface finder. Recorded in `../spec.md` section 4 and `../001-research-and-way/spec.md`
section 7.

**Owner in person:** picks the way; builds the Debug dev build the CLI will launch; tries the
first session once it exists.

**Worker:** writes the mode, the guards, the fixture, the session channel and the four first
commands, with tests that fail before the code.
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Nothing lets a bot open the app without a window and look at one page. The pieces exist
(`SpeedWalk`'s guards and fixture, the `ui` channel and tree reader, `UIInspector.snapshot`) but
no command combines them.

### Purpose
First light: `transcriber-cli bot start` opens the app headless on a throwaway library with
invented meetings, `bot tree` reads one page as a compact text tree with stable ids, `bot click`
acts on one id and says what changed, `bot snapshot` takes a picture, `bot stop` ends the session
and removes the home.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Measured on 2026-12-30, lane drive, final build `runs/drive/bot16` (COMMIT `675e4f3b8`), full
transcript `L/live/drive/session-run9/session.log`, suites `runs/joined/joined-drive-6`:

```text
start rc=0   hidden: windows on screen 0, window visible false, app active false,
             frontmost is self false, pointer moved true (the operator's own hand,
             reported, not refused), frontmost unchanged true
external check during and after the clicks: windowsOnScreen=0
lsof -a -p <pid> -i: empty (no socket, no connection)
tree: 139 lines, ids #dashboard.sidebar.toggle, #dashboard.sidebar.startMeeting
click '#dashboard.sidebar.toggle': ok (accessibility press), diff lists the collapsed sidebar
click on the row by name: ok (accessibility press), diff lists the opened meeting page
navigate settings: rc=0, tree 75 lines with AXHeading "Settings / General"
snapshot: 2880x1800 PNG mode 600 inside the home; outside rc=13; second without --force rc=4
stop: home removed, process gone, later calls rc=9; stop --keep keeps the home, rc=9 after
refusals: --home /tmp rc=13, real home direct rc=13, marker token mismatch rc=13
idle (8 s, no command): process gone, home removed
suites: 10 named suites, 210 tests, rc=0 issues=0 in all four groups
```

The mechanisms this phase reuses were read on 2026-12-30 and are cited in
`001-research-and-way/findings.md`: own-home guards `speed-walk.swift:259`, `.prohibited`
`speed-walk.swift:32`, hiddenness proof `speed-walk.swift:892`, off-screen hosting
`speed-walk.swift:431`, channel `ui-inspection.swift:15,35` and `ui-inspection-server.swift:230`,
tree reader `ui-inspection-server.swift` (`AXReader`), snapshot `ui-inspection-server.swift:320`,
app entry check `app-entry.swift:15`.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- `bot start [--home <dir>] [--keep] [--json]`, `bot status`, `bot stop [--keep]`.
- The bot mode in the app entry, checked first beside `SpeedWalk` (`app-entry.swift:15`), Debug-only.
- Own-home verification before anything opens; refusal with exit 13 `safety_refused` when the home
  or support folder is the real one (including the `com.skilled.transcriber.*` bundle-id caution,
  `paths.swift:47`).
- Activation policy `.prohibited`; hiddenness proof at start (no own window on screen via
  `CGWindowList`, pointer unmoved, frontmost unchanged) printed in the start reply.
- Invented library by default (the `SampleLibrary`/`SpeedWalk` fixture pattern): invented meetings,
  folders, people; in-memory credential vault; stub calendars; config with hook, auto-export and
  iCloud off.
- Off-screen hosting of the real `DashboardRootView`, never ordered in (the SpeedWalk window
  pattern). **Corrected 2026-12-30 (CHK-040):** the off-screen ordering guard is *not* linked for
  bot mode — SwiftPM links targets unconditionally and its load-time constructor would swizzle
  every build including Release; the never-ordered-in pattern covers tree, click and snapshot
  headless (measured, `implementation-summary.md`), and the transparent order-in for
  gesture-driven input belongs to phase 003.
- The session channel: per-session notice name + session token required in every request;
  `reply.json` in a 0700 folder; no port; a foreign request without the token is dropped.
- `bot tree [--window] [--json]` — compact text tree: role, name, value, states, place in points
  from the window's top-left, stable id; `bot find <text>`.
- `bot click <id>` — accessibility press or in-process mouse events at the element's center, no
  `bringForward`; reply with the what-changed diff.
- `bot snapshot --out <path.png> [--force]` — `cacheDisplay` PNG, mode 0600, refuses an existing
  file or link without `--force`.
- `bot navigate <screen>` for the sidebar destinations (the `ui navigate` names).

### Out of Scope
- Hover, double click, right click, drag, scroll, type, key combos, focus, wait (phase 003).
- Windows list, resize, zoom, menus, sheets, panels, dialogs (phase 004).
- The uniform stable-id layer, tree shape, diffs and exit-code table across all commands (phase 005).
- Pictures beyond one window, the audit walk (phase 006); the refusal matrix (phase 007).

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/app-entry.swift` | Modify | Bot mode checked first, beside `SpeedWalk` |
| `app/native/sources/native-app/bot-mode.swift` | Create | Guards, invented fixture, off-screen hosting, session server |
| `app/native/sources/transcriber-core/bot-session.swift` | Create | Request, reply, tree node and diff types |
| `app/native/sources/transcriber-cli/bot-command.swift` | Create | `start`, `status`, `stop`, `tree`, `find`, `click`, `snapshot`, `navigate` |
| `app/native/Package.swift` | Not changed | T006 deviation: the guard is not linked (see the corrected scope bullet and `implementation-summary.md`) |
| `app/native/tests/transcriber-tests/bot-mode-tests.swift` | Create | Guards, fixture, hiddenness, channel, tree, click, snapshot |
| `app/native/tests/transcriber-tests/bot-cli-tests.swift` | Create | Command parsing, envelopes, exit codes |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | `bot start` launches the Debug dev build as a child process with `TRANSCRIBER_BOT_MODE=1`, `TRANSCRIBER_BOT_HOME`, `TRANSCRIBER_BOT_SESSION` and a per-session notice name; the app entry checks the mode first | AC-001: the start reply prints session id, home, invented library summary and the hiddenness proof; the app entry test shows the mode checked before `SpeedWalk` |
| REQ-002 | The app verifies home, support folder and database all live inside the throwaway home before opening anything, and refuses otherwise with exit 13 | AC-002: a test points the mode at the real home and at a `com.skilled.transcriber.*` bundle copy and both are refused before any file is read |
| REQ-003 | Activation policy `.prohibited`; hiddenness proven at start via `CGWindowList` (no own window on screen with alpha > 0), pointer unmoved, frontmost unchanged | AC-003: the proof test asserts all three after start and after a click; a planted visible window fails the test |
| REQ-004 | Invented library by default with in-memory vault, stub calendars and hook/export/iCloud off | AC-004: the start reply names only invented meetings; a test asserts no Keychain, calendar or config read of the real home occurs |
| REQ-005 | The session channel requires the session token on a per-session notice name; replies go to `reply.json` in a 0700 folder; no port | AC-005: a test posts a request without the token and gets no reply; a test asserts no listening socket exists |
| REQ-006 | `bot tree` reads one page as a compact text tree (role, name, value, states, place, stable id) and `bot find` locates ids by text | AC-006: the tree of the meetings page lists its rows with ids and places; `find` returns the row id for an invented title |
| REQ-007 | `bot click <id>` acts on one control (accessibility press or in-process mouse events, no `bringForward`) and replies with the what-changed diff | AC-007: clicking an invented row selects it and the reply diff shows the state change; the app never becomes active (test) |
| REQ-008 | `bot snapshot --out <path.png>` draws the window via `cacheDisplay` into a mode-0600 PNG, refusing an existing file without `--force` | AC-008: the PNG exists with mode 0600; a second call without `--force` exits 4; the picture shows the invented page |
| REQ-009 | `bot stop` ends the session and removes the throwaway home unless `--keep` | AC-009: after stop the home is gone (or kept with `--keep`) and further calls exit 9 |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-010 | `bot navigate <screen>` opens a sidebar destination with the `ui navigate` names | AC-010: navigating to meetings and settings changes the tree's page |
| REQ-011 | Every failure prints the envelope with code, message and fix; exit codes 0/3/4/9/13 as named in `001-research-and-way/commands.md` | AC-011: each refusal path has a test asserting code, exit status and fix text |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- SC-001: A bot script runs `start`, `navigate meetings`, `tree`, `click`, `snapshot`, `stop`
  against the Debug dev build and every step exits 0, with no window on screen at any point.
- SC-002: `BotModeTests` and `BotCLITests` pass in the gate; each behavior has a test that fails
  on the old code (no bot mode).
- SC-003: The hiddenness proof holds while another app is frontmost (the owner works on the same
  Mac); the test runs through the shared pool.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | A bot copy inside an .app bundle counts as packaged (`paths.swift:47`) and reaches for the real support folder | Real library touched | Explicit home guard, not `isPackagedProcess`; REQ-002 test |
| Risk | The off-screen guard swizzles window ordering in the app process | Other windows misbehave | Linked for bot mode only; the mode is a separate process; test asserts the running app is unaffected |
| Risk | First light claims hover/drag work | Wrong tests later | They are out of scope here and marked UNKNOWN in `ways-compared.md` until phases 003-004 rehearse them |
| Dependency | The operator's way decision | Phase waits | Parent open question 1 |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:not-covered -->
## 7. WHAT IS NOT COVERED

- Hover, double click, right click, drag, scroll, type, keys, focus, wait — phase 003.
- Windows list, resize, zoom, menu panels, context menus, sheets, floating panels, dialogs — phase 004.
- Uniform stable ids, tree shape, diffs, exit-code table, session file — phase 005.
- Element pictures, before/after pairs, the audit walk — phase 006.
- The refusal matrix (real library word, Do not share, stand-ins, foreign driver, Release compile-out) — phase 007.
- Docs, catalog entries, rehearsal script — phase 008.
<!-- /ANCHOR:not-covered -->

---

<!-- ANCHOR:questions -->
## 8. OPEN QUESTIONS

- None beyond the parent's way decision.
<!-- /ANCHOR:questions -->
