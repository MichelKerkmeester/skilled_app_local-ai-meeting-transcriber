---
title: "Feature Specification: Use the whole app through the command line"
description: "A bot can use and test every feature of the app as a person does, without a window on the screen."
trigger_phrases:
  - "cli app usage parent spec"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: phase-parent-spec | v2.3 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Use the whole app through the command line

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-30 |
| **Branch** | `layout-drive` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements |
| **Phase** | 158 |
| **Predecessor** | None |
| **Successor** | None |
| **Handoff Criteria** | Every phase is in the installed app, or the operator decided against it |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### The operator's words
> Also we need to upgrade cli so that it has proper APP USAGE, headless possibly so a bot can test all features like a human would with cursor

### Problem Statement
The command line reads and changes data, but it cannot open a page, move a pointer, click, drag, type or look. So only a person at the screen can test how the app feels, and faults such as a missing hand pointer are found by the operator.

Phase 001 found what already exists. A `transcriber-cli ui` group (packet 058) has the *running* app draw its own window into a PNG, print its accessibility tree and press keys or clicks — but it drives the operator's real app, brings it to the front and needs a key window, so it takes the operator's focus, and it has no hover, drag, scroll, typing, resize or zoom. The tests hold the rest: pages hosted in hidden windows over an invented library (`RenderedViewProbe`, `MeetingPageProbe`, `SampleLibrary`), a load-time guard that keeps test windows off the screen (`HeadlessPresentation.m`), registries that open the same menu trigger a click does (`TranscriberMenuTriggerRegistry`, `TranscriberSecondaryClickRegistry`), a Debug-only fact layer that reports the hand pointer and cut text (`interface-fact.swift`), screenshot renders, and a hidden speed walk that already runs the real app executable headless on an invented home with proven guards (`SpeedWalk`, packet 151). None of it is reachable by a bot outside the test bundle today.

### Purpose
A bot can use and test every feature of the app as a person does, without a window on the screen, without moving the operator's pointer or taking the keyboard, while the operator works on the same Mac — on a throwaway library with invented meetings by default.

### Measured Behavior

Planning packet; no app code was built or run for it. The research of phase 001 ran three proof scripts on 2026-12-30 in `L/live/drive/` (lane drive; `L` = the lane folder), none of which launches the app, opens a window or reads the real library:

```text
$ python3 proof-inventory.py     # what exists today, with file:line evidence
48 checks: 48 PASS, 0 FAIL, 0 UNKNOWN
$ python3 proof-approaches.py    # the four ways judged on the named behaviors
A headless app mode: YES=11 PARTIAL=6 | B driver process: YES=2 PARTIAL=3 NO=1
C accessibility against a copy: YES=2 PARTIAL=2 NO=8 | D events into the process: YES=1 NO=2 UNKNOWN=1
$ python3 proof-protocol.py      # the designed bot commands, run as a mock
All three examples ran end to end on the designed protocol. (exit 0)
```

Outputs are kept beside the scripts (`proof-inventory.out`, `proof-approaches.out`, `proof-protocol.out`). Every claim in phase 001's documents carries a file:line citation from these runs; what the scripts cannot settle is marked UNKNOWN with its settling check named.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- A bot session started by `transcriber-cli` that runs the app headless on a throwaway home with invented meetings, and stays open between calls.
- Reading a page as a compact text tree with roles, names, states, places and stable ids; acting on an id (click, double click, hover, right click, drag, scroll, type, keys, press); waiting; pictures; window width and zoom; menus, sheets, panels, floating windows and dialogs.
- A reply after every action that says what changed; errors that say what to do; exit codes; JSON envelopes.
- An audit walk over every page that lists each control without a name, without a hand pointer, or cut off.
- The safety design of phase 001 `safety.md`: throwaway library by default, the real library never without an explicit word per call, no recording, microphone, calendar write, mail, ClickUp or Notion, network or keys in this mode, stand-ins for them, no way for another program to drive the operator's real app, nothing that ships switched on, and the Do not share rule held.
- The coverage list in `coverage.md`: every page, dialog, menu, panel and floating window with the actions a person can do there, and the phase that makes it testable.

### Out of Scope
- Driving the operator's real app or real library (the existing `ui` group keeps its own rules; this packet adds no door into it).
- Recording, microphone capture, calendar writes, mail, ClickUp or Notion placement, network calls, Keychain reads in bot mode — each refused with a stand-in, proven in phase 007.
- Any visible window, any move of the operator's pointer, any take of the keyboard.
- App code in this packet's planning phases; code lands only in the build phases after the operator picks the way.

### Files to Change
Per-phase detail lives in each phase folder. The shared surfaces the phases touch:

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/app-entry.swift` | Modify (002) | Bot mode checked first, beside `SpeedWalk` |
| `app/native/sources/native-app/bot-mode.swift` | Create (002-007) | Guards, invented fixture, off-screen hosting, session server |
| `app/native/sources/transcriber-cli/bot-command.swift` | Create (002-008) | The `bot` command group |
| `app/native/sources/transcriber-core/bot-session.swift` | Create (002, 005) | Request, reply, tree and diff types |
| `app/native/tests/headless-presentation-test-support/` | Reuse (002-003) | The off-screen guard, linked for bot mode only |
| `app/native/tests/transcriber-tests/bot-*-tests.swift` | Create (002-008) | One suite per phase |
| `app/feature-catalog/command-line/`, `app/manual-testing-playbook/` | Modify (008) | Catalog and playbook entries |
| `app/native/sources/transcriber-cli/README.md`, `sk-cli--skilled-transcriber/references/cli-capabilities.md` | Modify (008) | Docs follow the commands |
<!-- /ANCHOR:scope -->

<!-- ANCHOR:phase-map -->
## PHASE DOCUMENTATION MAP

| Phase | Folder | Focus | Status |
|---|---|---|---|
| 1 | 001-research-and-way/ | What exists, the four ways compared with proofs, the way recommended, the commands designed, the safety rules, the phases and coverage list written | Research done 2026-12-30; the operator chose way A, Debug-only, invented meetings only, on 2026-12-30 |
| 2 | 002-headless-first-light/ | A bot opens the app headless on a throwaway library, reads one page, clicks one control and takes a picture | Complete 2026-12-30: build bot15 PASSED, 10 named suites / 210 tests rc=0, real session session-run9 every leg as wanted, release search clean; gaps recorded (T006 guard link, row ids, pointer attribution). Order-3 repairs the same day (fail-closed redirects with exit 13, one guarded home remover, keep/reopen propagation, `--app` validation, token notice documented): build bot19, suite BotSafety 27 tests, session-run10/12 |
| 3 | 003-person-input/ | Hover, double click, right click, drag, scroll, type, key combos, focus and wait, all without a visible window | Planned |
| 4 | 004-windows-menus-dialogs/ | Windows, navigate, resize, zoom, menu panels, context menus, sheets, floating panels and dialogs answered through the session | Planned |
| 5 | 005-ids-tree-diffs/ | Stable ids for every control, the compact tree shape, what-changed diffs, errors with fixes, exit codes, JSON, the session between calls | Planned |
| 6 | 006-pictures-page-audit/ | Pictures (window, element, before/after) and the audit walk: every page, each control without a name, hand pointer or cut off | Planned |
| 7 | 007-safety-stand-ins/ | The refusal matrix proven with tests: real library word per call, Do not share, no recording/mic/calendar/mail/ClickUp/Notion/network/keys, stand-ins, no foreign driver, nothing ships on | Implemented 2026-12-30, brought forward before 003-006 (parent transition rule 5): build bot19 PASSED, 26 named suites / 507 tests rc=0 (runs/joined/joined-drive-10), real session session-run12 (Start meeting refused exit 13, link stand-in `would open https://invented.invalid/meeting`, terminal stand-in, nothing visible, no process, no home), release search release-search3 clean |
| 8 | 008-coverage-docs-rehearsal/ | The coverage list executed, catalog/playbook/README/user-guide entries, the operator's rehearsal script, packet validation | Planned |

### Phase Transition Rules
1. 001 runs alone and writes the phases after it, small ones that each give something usable. Its research, comparison, command design, safety design and coverage list are done (2026-12-30, lane drive); the way decision is the operator's.
2. The operator decided the way on 2026-12-30 (open questions below): way A, the hidden bot mode in the app itself, Debug builds only, invented meetings only with no real-library option, no Settings toggle, audit findings to the existing interface finder. 001 had recommended way A.
3. 002 runs first and alone: a bot opens the app without a window, reads one page, clicks and takes a picture. Nothing later starts before 002's proof test passes.
4. 003 and 004 build input and surfaces on 002's session; 005 makes ids, tree, diffs and errors uniform across everything 002-004 built; 006 adds pictures and the audit walk on top.
5. 007 was planned to run after the commands exist, because its refusal matrix tests the commands of 002-006. **The operator brought it forward to run second, directly after 002 and before 003-006** (order of 2026-12-30, lane drive): after 002 first light, nothing yet stopped a click from reaching the real world, so the stand-ins and refusals had to exist before any further input phase widened what a click can reach. Each earlier phase still carries its own safety requirements (throwaway default, hiddenness proof, no foreign driver).
6. 008 runs last: it executes the coverage list, writes the docs and the rehearsal script, and validates the packet.
7. Every phase keeps the shared gates below; a phase that cannot keep one stops and reports instead of shipping around it.

### Phase Handoff Criteria
A phase is done when its requirements are met with proof, it is joined, the joined round is clean and the installed app shows it.

### Shared Gates
1. Throwaway library with invented meetings by default; the real library never without an explicit word on the same call, and phase 001 advises keeping real-library mode out of the first version entirely.
2. No recording, no microphone, no calendar write, no mail, no ClickUp or Notion, no network, no keys in bot mode; each has a stand-in that refuses with exit 13 and says why.
3. No way for another program to drive the operator's real app: the bot mode is a separate process on its own home with a per-session notice name and token; the running app's `ui` inspection server is untouched by this packet.
4. Nothing ships switched on: the bot mode compiles out of Release builds (Debug-only, like the interface facts and `SampleLibrary`), and the CLI's `bot` commands refuse when no bot session exists.
5. No visible window, no pointer move, no keyboard take: every session proves hiddenness at start and after action batches (no own window on screen, pointer unmoved, frontmost app unchanged), while the operator works on the same Mac.
6. The Do not share rule holds: a library holding a marked meeting gets no tree, picture or driven input (exit 12), and no bot command removes a mark.
7. Every part a person can see that changes gets its `app/design-system/` entry in the same commit; the bot mode itself is invisible, so no design-system change is expected.
<!-- /ANCHOR:phase-map -->

<!-- ANCHOR:questions -->
## 4. OPEN QUESTIONS

All five were settled by the operator on 30 December 2026, in person, before any code of phase 002 was written.

| Question | Recommendation (phase 001) | Decision (operator, 2026-12-30) |
|---|---|---|
| Which way: the app itself headless (A), a driver process beside it (B), accessibility against a copy (C), or events into the process (D)? | A — a Debug-only headless bot mode of the app itself, started by the CLI on a throwaway home; it reuses the proven `SpeedWalk` guards and the `ui` channel, and C and D fail the named behaviors (see 001 `ways-compared.md`) | **Way A**: the hidden bot mode in the app itself, in Debug builds only |
| May a bot ever use the real library? | Not in the first version. If ever: an explicit word on every call that touches it, and Do not share still blocks marked meetings | **Made-up meetings only.** The bot works on invented meetings; there is no option for the real library, in this packet or later |
| Should the bot mode be Debug-only (compiles out of Release) or a separate driver binary that even Debug builds lack? | Debug-only in the app: zero bot code in what ships, no entry-point drift; B is the fallback if the operator wants even Debug builds clean, at the cost of mirroring the app entry | **Debug-only in the app**, as recommended |
| Should a Settings toggle replace the env-var launch gate (the open question packet 058 left)? | Keep the env var for bot mode; a Settings toggle is a visible surface and needs its own design phase | **No toggle in Settings.** The env-var launch gate stays; no visible surface is added |
| What happens to audit findings (controls without a name, hand pointer or cut text)? | The audit lists them and exits 1; repairing them stays with the interface-finder loop of packet 149, not this packet | **The existing interface finder** (packet 149's loop) receives what the audit finds; this packet only lists |
<!-- /ANCHOR:questions -->
