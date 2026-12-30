---
title: "The four ways compared, with proofs and one recommendation"
description: "A headless app mode, a driver process, accessibility against a copy and events into the process, judged on hover, drag, menus, dialogs, text, focus and the hand pointer."
trigger_phrases:
  - "research and the way ways compared"
  - "four ways compared headless driver accessibility events"
  - "ways compared recommendation"
importance_tier: "normal"
contextType: "implementation"
---

# The four ways compared (phase 001, 2026-12-30, lane drive)

Verified by `L/live/drive/proof-approaches.py` (output in `proof-approaches.out`). Verdicts:
YES = the code proves it, PARTIAL = part proven with the gap named, NO = the code proves it
cannot, UNKNOWN = not settlable from the repository, with the settling check named. No proof
launches the app, opens a window, moves the pointer or reads the real library.

The behaviors judged are the ones the order names: hover, drag, menu, dialog, text input, focus
and the hand pointer — each "as for a person" — plus cost in code, speed and safety.

## A. A headless mode of the app itself, started by the CLI on a throwaway library

Generalizes `SpeedWalk` (hidden mode of the real app executable) and the `ui` inspection channel.

| Behavior | Verdict | Evidence |
|---|---|---|
| Launch mode exists | YES | `SpeedWalk.isRequested` checked first in `app-entry.swift:15`; mode body `speed-walk.swift:22` |
| Throwaway library by default | YES | invented fixture `speed-walk.swift` ("Invented meeting"); `SampleLibrary` DEBUG-only `sample-library.swift:8` |
| Never touches the real library | YES | own-home guards `speed-walk.swift:259`; unpackaged temp support `paths.swift:22` |
| No visible window | YES | window parked at -100000 `speed-walk.swift:431`; `CGWindowList` proof `speed-walk.swift:892` |
| No focus/pointer/keyboard take | YES | `.prohibited` `speed-walk.swift:32`; pointer check; in-process input only (`calendar-screen-drag-tests.swift:324`, `ui-inspection-server.swift:193`) |
| Hover | PARTIAL | gesture views need the window ordered in; transparent order-in = alpha 0 + ignoresMouseEvents (`HeadlessPresentation.m:160-161`) but the guard is test-bundle-only; hover itself UNKNOWN until rehearsed |
| Drag | PARTIAL | tests already drag via `window.sendEvent` after transparent order-in (`calendar-screen-drag-tests.swift:305,324`); in a bot session UNKNOWN until rehearsed |
| Menus | YES | `TranscriberMenuTriggerRegistry` (`menu-panel.swift:1315`) opens the same trigger a click does; menu panel is an in-process NSPanel (`menu-panel.swift:882`) |
| Right click | YES | `TranscriberSecondaryClickRegistry` (`item-context-menu.swift:116`) |
| Dialogs | PARTIAL | sheets/panels are in-process windows the tree reads; today's server replies before pressing so a modal alert cannot time out (`ui-inspection-server.swift`); a blocking alert needs a non-blocking answer path — design work |
| Text input | YES | field-editor `insertText` (`speed-walk.swift`); key events in-process (`ui-inspection-server.swift`) |
| Focus | PARTIAL | `UIInspector.focus` reads responder/ring, but `ringDrawn` requires `NSApp.isActive`; a `.prohibited` app is never active, so AppKit draws no ring — the bot reads the view-layer ring from the Debug facts instead |
| Hand pointer | PARTIAL | pointer facts record frame+kind+enabled (`interface-fact.swift:59`) but the layer is DEBUG-only (`interface-fact.swift:31`) — the bot mode must be a Debug build |
| Pictures | YES | `UIInspector.snapshot` via `cacheDisplay` (`ui-inspection-server.swift:320`) |
| Cost in code | PARTIAL | reuse: SpeedWalk guards+fixture, the `ui` channel (~650 lines), `HeadlessPresentation.m` (~200 lines ObjC to link for bot mode), registries; new: session token, per-session notice, input commands, stable ids, diffs — est. 2-4k lines over phases 002-007 |
| Speed | YES | all in-process; no WindowServer round trip except the transparent order-in |
| Safety | YES | own-home guards, `.prohibited`, Debug-only compile-out; caution: `containingAppBundle` accepts any `com.skilled.transcriber.*` id (`paths.swift:47`), so a bot copy inside an .app would count as packaged — the home guard must redirect, not rely on `isPackagedProcess` |

## B. A small driver process that hosts the real windows off screen

A new executable linking `TranscriberAppCore` (the whole app as a library, `Package.swift:19`).

| Behavior | Verdict | Evidence |
|---|---|---|
| Can host the real windows | YES | library product exists; the executable shell is thin (`native-app-shell/main.swift` calls `TranscriberAppEntry.run()`); tests already host real controllers via `@testable import` |
| Throwaway library | PARTIAL | unpackaged processes get a temp support folder (`paths.swift:22`), but a driver inside an .app named `com.skilled.transcriber.*` counts as packaged (`paths.swift:47`) — same home-guard work as A |
| Input behaviors | PARTIAL | same in-process mechanisms as A; plus the driver must install its own off-screen guard (the test guard is test-bundle-only) |
| Cost in code | NO (highest) | `AppDelegate` wiring lives in the library (`app-delegate.swift`) and does real launch work; a driver either reuses it (then it is the app entry = way A) or replicates it and drifts out of sync with every app-entry change |
| Speed | YES | same in-process speed once hosted |
| Safety | PARTIAL | pro: the shipped binary carries zero bot code even in Debug; con: same home guards plus a second entry path to keep safe |

## C. The macOS accessibility interface against a separate copy

| Behavior | Verdict | Evidence |
|---|---|---|
| Hover | NO | AX has no hover action; hover needs mouse-moved events = CGEvent posting = the system cursor moves (doc-based; settling check: rehearsal on a scratch copy — the rules forbid touching the pointer here) |
| Drag | NO | same, via CGEvent (doc-based) |
| Menus | PARTIAL | the app reads its own tree in-process because SwiftUI nodes answer only the older attribute call (`ui-inspection-server.swift:535`); an external client sees what VoiceOver sees — press actions only, partial tree; custom panel rows UNKNOWN until rehearsed |
| Dialogs | PARTIAL | real alerts are AX windows, but they block the app's main thread; custom panels UNKNOWN |
| Text input | NO | typing needs key events, which go to the focused app — the owner's keyboard, unless the copy is focused, which takes the owner's focus (doc-based) |
| Focus | YES | `AXFocused` readable externally (doc-based) |
| Hand pointer | NO | the cursor is not exposed through AX at all (doc-based) |
| Pictures | NO | screen capture of another app needs Screen Recording for the helper and shows the window picker for an unsigned helper — the exact problem packet 058 was written to solve (`058-transcriber-cli-ui-inspection/spec.md`, problem statement) |
| Grants | NO | grants are tied to the signing identity; ad-hoc signing changes it, so a separate copy re-asks microphone/screen/accessibility (quoted in `157-download-and-updates/001-decisions-and-free-signature/spec.md`, measured behavior, `build_native_app.sh:624-628`) — a bot copy would need its own mic grant |
| Cost / speed / safety | NO / NO / NO | almost no app code but all friction; cross-process AX round trips per attribute; drives a real windowed copy with pointer and keyboard involvement — fails the order's core requirement |

## D. Events sent into the process

| Behavior | Verdict | Evidence |
|---|---|---|
| As shipped today against the real app (`ui key`/`click`) | NO | `bringForward` activates the app and makes the window key before posting (`ui-inspection-server.swift:293`); nothing is sent unless the window is key (line 186) — takes the owner's focus |
| In-process posting without bringForward (`window.sendEvent` to a specific window) | YES | tests already do exactly this (`calendar-screen-drag-tests.swift:324`); SpeedWalk never activates — this is the input layer INSIDE way A/B, not a separate architecture |
| CGEvent posting from outside into a process | UNKNOWN | not settlable from the repo; public behavior is that posted mouse events move the system cursor; settling check: a phase rehearsal on a scratch copy |
| Safety as an architecture | NO | any local process can post the `ui` request notice today when the gate is on — packet 058's own risk table says so; driving the operator's real app from outside is what the order forbids |

## Tally and recommendation

```text
A headless app mode:              YES=11  PARTIAL=6
B driver process:                 YES=2   PARTIAL=3  NO=1
C accessibility against a copy:   YES=2   PARTIAL=2  NO=8
D events into the process:        YES=1   NO=2       UNKNOWN=1
```

**Recommendation: way A** — a headless bot mode of the app itself, started by the CLI as a child
process on a throwaway home, Debug-only. It is the only way that keeps every named behavior
reachable (hover and drag via the transparent order-in, menus via the registries, pictures via
`cacheDisplay`, the hand pointer via the Debug facts), reuses proven guards instead of inventing
new ones, costs the least new code, and gives "nothing ships switched on" for free because the
Debug-only fact layer already compiles out of Release. Way B is the fallback if the operator wants
even Debug builds to carry no bot code, at the price of mirroring the app entry. Way C fails
hover, drag, typing, the hand pointer and pictures and needs its own permission grants. Way D
outside the process fails focus and safety; D inside the process is way A's input layer.

What the proofs cannot settle (each named UNKNOWN with its settling check in
`proof-approaches.out`): real hover state under posted mouse-moved events, the drag sequence in a
bot session, how custom panels expose themselves to an external AX client, CGEvent behavior from
outside, and AppKit focus-ring drawing in a never-active app. Phases 002-004 rehearse each on a
scratch build before any claim is made.
