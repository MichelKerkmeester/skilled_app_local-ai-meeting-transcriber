---
title: "Skilled Transcriber Speed Measurement"
description: "How an agent measures app speed and memory in the release build: the OSSignposter marks, the hidden speed walk on an invented library, the Mac state, compare and profile."
trigger_phrases:
  - "measure app speed"
  - "speed marks and hidden release walk"
  - "release build milliseconds and frames"
  - "footprint and leaks speed readings"
importance_tier: normal
contextType: implementation
version: 1.0.0.0
---

# Skilled Transcriber Speed Measurement

## 1. OVERVIEW

Open this before claiming an app change is faster, slower or within the interaction budget, and
before changing the speed marks or the hidden walk.

---

## 2. TWO MEASUREMENTS, TWO QUESTIONS

- `PerformanceBudgetTests` counts process-wide instructions in the debug build and checks the
  counters that prove an action did no extra work. It can fail a regression. It does not report
  real milliseconds or presented frames.
- `app/scripts/speed/run.sh` measures the release build in milliseconds and display frame
  intervals on an invented library in the app's own home. Use it for a real speed claim and for
  memory growth, never for a quick debug count.

A speed claim names the before and after JSON, the Mac state of both runs and the action and
metric that moved. A run with one-minute load above 8 is marked `busy` and does not prove a gain
on its own.

---

## 3. MARKS

`app/native/sources/native-app/speed-signposts.swift` is the one file for the thirteen action marks.
Ten original labels stand beside three widened probes, `searchBurst`, `dragPanelEdgeSteps` and
`resizeWindowSteps`, which `SpeedAction.widenedCases` lists.
It uses `OSSignposter` with subsystem `com.skilled.transcriber.speed` and category `Actions`.
Every action opens a fixed literal name for input to first frame and another for input to ready.
A mark carries the action label and numbers only. Never add a meeting title, a person name, a
search query, a path or typed text to an interval, a metadata value or a sample.

`SpeedMarks.begin(_:)`, `firstFrame()` and `ready()` record `SpeedSample`. The sample encodes only
`action`, `firstFrameMs`, `readyMs`, `framesToFirstFrame` and `framesToReady`. A new action is a
new case of `SpeedAction` with its literal interval names, not a dynamic string.

The frames of a sample are the duration rounded up in display frame intervals measured from the
run's `display_hz`, with a minimum of one. A first-frame goal and a ready goal stand on
`SpeedAction`. Page, folder and back actions use 50 ms, opening a meeting or Chat uses 100 ms
with a 50 ms visible response, a letter uses 33 ms and a drag or resize step uses one display
frame.

---

## 4. THE HIDDEN RELEASE WALK

`app/native/sources/native-app/speed-walk.swift` runs only when the app starts with
`TRANSCRIBER_SPEED_MODE` set. It sets the activation policy to prohibited, hosts
`DashboardRootView` in an offscreen window at `-100000, -100000`, never orders the window in and
never activates. It refuses to start unless `NSHomeDirectory()` and the support folder resolve
inside the home passed in `TRANSCRIBER_SPEED_HOME`. It uses an in-memory credential vault. The
walk creates the invented library of 320 meetings, 40 folders, 240 dictations, 200 short chats
and one 40 turn chat, then resets the page before each repeat and runs the thirteen actions.

A new action in the walk must call the same controller entry the page control calls. If it cannot
be driven hidden and true, name it in the README and the report instead of faking a pointer or key
event. The panel edge step writes the live panel width store because a pointer drag needs a
visible window. The search letter inserts through the first responder field editor because key
events need a key window.

Build through `pool.py` on the shared builder machine. Never call `swift` directly for the speed
app. The app is `TranscriberSpeed.app` with bundle id `com.skilled.transcriber.speed` and support
folder `TranscriberSpeed`. Never run `speed/run.sh` against `/Applications/Skilled Transcriber.app`
or the operator's home, library, preferences or Keychain.

---

## 5. COMMANDS AND OUTPUT

The script and its README live in `app/scripts/speed/`.

```bash
bash app/scripts/speed/run.sh build --work "$HOME/Library/Caches/transcriber/speed-release"
bash app/scripts/speed/run.sh walk \
  --app "$HOME/Library/Caches/transcriber/speed-release/stage/TranscriberSpeed.app" \
  --out "$HOME/Library/Caches/transcriber/speed-runs/before"
bash app/scripts/speed/run.sh compare before/speed.json after/speed.json
bash app/scripts/speed/run.sh profile --app PATH --out DIR --action "open the longest meeting"
```

Wrap each build and walk in `python3 .../pool.py run <name> --` on the shared builder machine so
speed runs alone and page builds queue behind it. The walk writes `speed.json` and `speed.md`
with the thirteen actions, median, p95 and worst milliseconds and frames, the first-frame figures,
the Mac state and the memory readings. It reads `footprint` and `leaks` at start, after the walk
and after 50 meetings opened and closed, and after ten idle minutes only when `--idle-minutes 10`
is given. Keep logs and leak files outside the tracked tree.

A comparison names the changed actions with their delta and both Mac states. A profile runs one
action in a tight loop and samples it with Apple's `sample`, so the report can name the functions
on top of the slowest actions. Do not repair a page in a measurement-only order.
