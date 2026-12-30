---
title: "What exists today: the CLI, the ui group and the headless test parts"
description: "What exists today and whether a bot can reach it outside the test bundle, with file and line evidence from the proof runs of 2026-12-30."
trigger_phrases:
  - "research and the way findings"
  - "what exists today cli ui headless"
  - "findings proof inventory"
importance_tier: "normal"
contextType: "implementation"
---

# What exists today (phase 001 findings, 2026-12-30, lane drive)

Every row was verified by `L/live/drive/proof-inventory.py` (48 checks, 48 PASS; output in
`proof-inventory.out`). Citations are file:line in this repository. "Outside the test bundle?"
answers whether a bot could reach it today without being a test.

## The command line and how it talks to the app

| What | What it can do today | Outside the test bundle? |
|---|---|---|
| `transcriber-cli` (`app/native/sources/transcriber-cli/`, executable target `Package.swift:248`) | Reads and changes the store, config and folders; JSON envelopes; exit codes 3-8 | Yes — it ships inside the app bundle |
| CLI-to-app channel (distributed notices + reply files in 0700 folders, e.g. `settings-command.swift:387`) | Asks the running app to apply a setting, re-read dictionary/speakers/folders | Yes — proven pattern this packet reuses |
| `--db-path` / `--support-dir` / env (`cli.swift:48`) | Points the CLI at another store | CLI only: the app itself honors none of these at launch (0 matches in `sources/native-app`) — a headless app mode needs its own home redirection |

## The existing `ui` group (packet 058)

| What | What it can do today | Outside the test bundle? |
|---|---|---|
| `ui snapshot/tree/focus/key/click/navigate/windows` (`ui-command.swift`) | Has the *running* app draw its own window to a PNG (`cacheDisplay`, `ui-inspection-server.swift:320`), print its accessibility tree with frames and states, read focus, post key and mouse events, open sidebar destinations | Yes — but only against the operator's real running app |
| Channel (`transcriber-core/ui-inspection.swift:15,35`; `ui-inspection-server.swift:230`) | One distributed notice, reply.json in a `transcriber-ui-` folder, exclusive rename so the first reply wins, reply-path check | Yes — the pattern phase 002 reuses with a per-session name and token |
| Gate (`ui-inspection-server.swift:61`) | `TRANSCRIBER_UI_INSPECTION` env or defaults key, read once at launch; off answers exit 10 | Yes |
| Input (`ui-inspection-server.swift:293,186,193`) | `bringForward` activates the app and makes the window key before posting; nothing is sent unless the window is key | Yes — and this is why it takes the operator's focus today |
| Do not share (`ui-inspection-server.swift:115`) | snapshot/tree/focus/key/click answer exit 12 while any meeting is marked | Yes |
| Missing today | no hover, double click, right click, drag, scroll, type, resize, zoom, session, diff, stable ids (verified: no such commands in `ui-command.swift`) | — |

## The headless parts of the tests

| What | What it can do today | Outside the test bundle? |
|---|---|---|
| `HeadlessPresentation.m` (`tests/headless-presentation-test-support/`) | Load-time guard in the test bundle: window orders are recorded, nothing reaches the WindowServer; `OrderInTransparent` orders a window in with `alphaValue = 0` and `ignoresMouseEvents = YES` (lines 160-161) so gesture-driven views still hear the mouse | No — linked into `TranscriberTests` only (`Package.swift`, target `HeadlessPresentationTestSupport`; README: "the running app never links this target"). The sources are a standalone ObjC target and can be linked for bot mode |
| `TestHostIsolation.m` | Temp home and temp folder per host, kernel seal on the real library/Keychain/preferences, own pasteboard, no sound | No — test host only; its ideas (own home, sealed paths) are copied into the bot mode guards |
| `RenderedViewProbe`, `MeetingPageProbe` (`tests/transcriber-tests/`) | Host real SwiftUI pages in hidden windows over `SampleLibrary`, read the accessibility tree, press buttons, snapshot | No — they `import Testing` and `@testable import TranscriberApp`. The in-app equivalents already exist: `UIInspector`/`AXReader` |
| `SampleLibrary` (`sources/native-app/sample-library.swift:8`) | Invented library (meetings, folders, people, dictations) on a temp store with an in-memory vault | In app sources but `#if DEBUG` — compiles out of Release; the fixture pattern for bot mode |
| `TranscriberMenuTriggerRegistry` (`menu-panel.swift:1315`) | Opens the same pull-down trigger a click does, by stable item id per window | Yes — app sources, compiled into the app |
| `TranscriberSecondaryClickRegistry` (`item-context-menu.swift:116`) | Right-click regions with frames and press closures | Yes — app sources |
| `interfaceFact` / `interfacePointerReport` / cut records (`interface-fact.swift:31,59,70`) | Debug-only facts: role, needed/given width, frame, clipped, focused; pointer frame+kind+enabled; cut words and sizes | Only in Debug builds — Release compiles the records out. A bot mode that checks the hand pointer must be a Debug build |
| Screenshot renders (`screenshot-reference-render-tests.swift`) | Draw every page/panel from invented data into PNGs, env-gated, refuses the real home | No — test suite. The one-window equivalent exists in the app: `UIInspector.snapshot` |
| Performance budget walks (`performance-budget-tests.swift`) | Child process with its own HOME walks steps on an invented library, counts work | No — test bundle |
| `SpeedWalk` (`sources/native-app/speed-walk.swift`, packet 151) | Hidden mode of the real app executable: `TRANSCRIBER_SPEED_MODE` + `TRANSCRIBER_SPEED_HOME`; activation `.prohibited` (line 32); guards that home and support folder are its own (line 259); invented fixture (320 meetings); in-memory vault; stub calendars; hook/export/iCloud off; hosts the real `DashboardRootView` in a window parked at (-100000,-100000) (line 431); drives via controller calls and field-editor `insertText`; `hiddenSummary()` proves via `CGWindowList` that no own window is on screen, the app is not active or frontmost and the pointer did not move (line 892) | Yes — ships in the app executable, inert without the env vars. Checked first in the app entry (`app-entry.swift:15`). The strongest precedent for way A |
| Redraw/shots scripts (`L/redraw.py`, `L/draw.sh`, `scripts/app.sh look`) | Run the screenshot suite inside the built test bundle and compare PNGs | No — test-bundle bound |

## Earlier packets that touch CLI control or UI tests

| Packet | What it settled |
|---|---|
| 058-transcriber-cli-ui-inspection | Built the `ui` group; its risk table admits any local process can post the request notice when the gate is on; left open whether a Settings toggle should replace the defaults key |
| 117-operator-navigation-and-pages | Navigation fixes; the inspection env fallback |
| 127-focus-rings-and-test-flakes | Focus ring rules and rendered behavior tests |
| 139-cli-meeting-folders, 147-cli-settings | CLI write commands with dry-run, backups and notices |
| 140-drag-hand-cursor | The hand pointer over drag handles (`TranscriberPointerKind`) |
| 149-ui-quality-loop | The interface finder: opens every page in a hidden window with invented data, measures the seven rules with the Debug facts, writes P0/P1/P2 findings — the audit walk of phase 006 productizes this |
| 151-speed-and-memory | `SpeedWalk`, the hidden headless walk of the real app |
| 156-do-not-share | `MeetingSharing.decide` gates every way out, including `.uiInspection` (exit 12) |

## What this means for the design

1. The channel, the tree reader, the snapshot, the registries, the invented fixture and the
   hiddenness proof all exist in app sources or as portable test targets. Way A (phase 001
   `ways-compared.md`) generalizes them; it does not invent them.
2. The two hard gaps are input without focus (today's `ui` input brings the app forward) and
   gesture-driven hover/drag (needs the transparent order-in, today test-only).
3. The hand-pointer and cut-text checks live in a Debug-only fact layer, so the bot mode must be
   a Debug build — which also gives "nothing ships switched on" for free.
