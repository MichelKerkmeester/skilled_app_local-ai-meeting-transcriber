---
title: "The safety design: throwaway library, stand-ins, no foreign driver"
description: "Throwaway library by default, the real library never without an explicit word per call, stand-ins for recording and network and keys, no foreign driver, hiddenness proven, Do not share held, nothing ships switched on."
trigger_phrases:
  - "research and the way safety"
  - "safety design throwaway stand-ins"
  - "safety rules do not share"
importance_tier: "normal"
contextType: "implementation"
---

# The safety design (phase 001, 2026-12-30, lane drive)

Safety is part of the design, not a phase bolted on at the end. Every build phase carries these
rules; phase 007 proves the refusal matrix with tests. Sources for each mechanism are cited from
`findings.md`.

## 1. Throwaway library by default

- `bot start` always creates a fresh home under the temporary folder and seeds it with invented
  meetings, folders, people and dictations (the `SampleLibrary` / `SpeedWalk` fixture pattern,
  `sample-library.swift:8`, `speed-walk.swift`).
- The app verifies before opening anything that its home, its support folder and its database all
  live inside that home (the `SpeedWalk` guards, `speed-walk.swift:259`), and refuses to start
  otherwise — exit 13 `safety_refused`.
- Caution found in the research: `containingAppBundle` accepts any `com.skilled.transcriber.*`
  bundle id (`paths.swift:47`), so a bot copy inside an .app bundle would count as "packaged" and
  reach for the real support folder. The home guard must redirect explicitly; it must not rely on
  `isPackagedProcess`.

## 2. The real library never without an explicit word per call

- No command touches the real library by default. If the operator ever allows it, every call that
  would touch it must carry the explicit word on the same call (`--library real
  --allow-real-library`); without the word the call is refused with exit 13 before anything is
  read. Phase 001's advice: keep real-library mode out of the first version entirely — the
  throwaway library covers testing, and the existing `ui` group already covers looking at the real
  app under its own gates.

## 3. No recording, microphone, calendar write, mail, ClickUp or Notion, network, keys

Each is refused in bot mode with exit 13 and a stand-in that answers instead:

| Attempt | Stand-in |
|---|---|
| Microphone or system-audio capture, screen recording | invented audio buffer; the recorder refuses; no capture session is ever started (test asserts) |
| Calendar write, guests, repeat | `CalendarWriter` stand-in refuses; calendar reads return invented events (the `SpeedWalk` stub pattern) |
| Mail, ClickUp, Notion, any export outside the home | refused; exports stay inside the throwaway home |
| Network of any kind (summary backends, model downloads, update checks, diagnostics) | a network gate fails every request with exit 13; on-device stand-ins answer |
| Keychain reads | in-memory credential vault (the `SpeedCredentialVault` pattern, `speed-walk.swift:49`) |
| Meeting hook, auto-export, iCloud sync, iPhone bridge | refused; config seeds them off (the `SpeedWalk` config pattern) |
| Launch at login, installing updates | refused (machine-global writes) |

## 4. No way for another program to drive the operator's real app

- The bot mode is a separate process on its own home. It never starts the running app's `ui`
  inspection server, and the running app never enters bot mode (the mode is read once at launch
  from env vars only the CLI sets for its child).
- Every request carries the session token and travels on a per-session notice name; a request
  without the token is dropped unanswered (test: a foreign poster gets no reply).
- The existing `ui` group is untouched by this packet: it keeps its own gate and its own rules
  over the running app. This packet adds no new door into it — and phase 007 tests that the bot
  session cannot be aimed at the running app.
- Debug-only: the bot mode compiles out of Release builds (`#if DEBUG`, the same mechanism as the
  interface facts and `SampleLibrary`), so what ships has no bot mode at all. The CLI's `bot`
  commands refuse with exit 9 when no bot session exists.

## 5. No visible window, no pointer move, no keyboard take

- Activation policy `.prohibited` (the `SpeedWalk` pattern, `speed-walk.swift:32`): the session
  app can never become the front app.
- Windows are hosted off screen or never ordered in; gesture-driven views get a transparent
  order-in (alpha 0, ignores mouse events, `HeadlessPresentation.m:160-161`) only while a gesture
  command runs.
- Input is posted inside the session process (`window.sendEvent` / `NSApp.postEvent`), never
  through the WindowServer: the operator's pointer never moves and the keyboard is never taken.
- Hiddenness is proven, not assumed: at start and after every action batch the session checks via
  `CGWindowList` that no own window is on screen with alpha above 0, that the app is not active or
  frontmost, and that the pointer did not move (the `hiddenSummary` pattern,
  `speed-walk.swift:892`). A failed check stops the session and says so.
- The owner works on the same Mac throughout; the tests run through the shared pool like every
  other suite.

## 6. The Do not share rule holds

- A library holding a meeting marked Do not share gets no tree, no picture and no driven input:
  exit 12 `do_not_share`, the same gate the `ui` group uses (`ui-inspection-server.swift:115`,
  packet 156's `MeetingSharing.decide`).
- The mark is never removed by a bot command; only the operator removes it, in the app.
- The throwaway library invents no marked meetings, but the gate is tested anyway: phase 007
  imports a marked meeting into a throwaway home and proves the refusal.
- Recap-style outputs over several meetings leave marked ones out and say how many (the library
  rule), and no bot output places meeting content in another tool.

## 7. Nothing ships switched on

- Bot mode is Debug-only and env-gated at launch; Release builds contain no bot code (build check
  in phase 007).
- The CLI `bot` commands ship inert: they refuse with exit 9 unless a session exists, and they
  never start one against the real home.
- No Settings toggle is added by this packet (a visible surface needs its own design phase; the
  open question packet 058 left stays open).
