---
title: "speed: Hide a Release Build and Time Ten Actions"
description: "Build or take TranscriberSpeed.app, start it hidden in its own home with an invented library, walk ten marked actions 30 times and read footprint and leaks."
trigger_phrases:
  - "app speed script"
  - "hidden release speed walk"
  - "measure milliseconds and frames"
  - "OSSignposter speed marks"
version: 1.0.0.0
---

# speed: Hide a Release Build and Time Ten Actions

`app/scripts/speed/run.sh` measures the real app in a release build in milliseconds and display
frame intervals. It never opens the installed app, the real library, its settings, the front
window, the pointer or the active Space. It builds or takes `TranscriberSpeed.app` with bundle id
`com.skilled.transcriber.speed` and support folder `TranscriberSpeed`.

---

## 1. WHAT IT DRIVES

The release app runs with `TRANSCRIBER_SPEED_MODE=walk`. That path creates no `AppDelegate`, no
menu bar item and no window on a screen. It hosts `DashboardRootView` in an offscreen window at
`-100000, -100000`, sets the activation policy to prohibited, never orders the window in and
never activates. The result JSON records the hidden proof: visible windows of the process on
screen, window visibility, app active flag, frontmost bundle and pointer position before and after.

The ten actions match `SpeedAction` in `native/sources/native-app/speed-signposts.swift`:

| Action | Driver |
|---|---|
| go to Meetings | `controller.showMeetingsHome()` from the People page |
| back to the list | `controller.stepPage(forward: false)` from a meeting page over All meetings |
| open a folder | `controller.openFolderBrowser(.folder(id))` on an invented root folder |
| open a meeting | `controller.showMeetingDocument(id:)` for a middle meeting |
| open the longest meeting | `controller.showMeetingDocument(id:)` for the 140,000 character meeting |
| open Chat | `controller.showMeetingChatIndex()` from Meetings |
| open a long chat | `meetingChatCoordinator.selectChat(id:)` for the 40 turn chat |
| a letter in the list search | one letter inserted through the first responder text editor of the list search field |
| one step of dragging a panel edge | `TranscriberPanelWidthStore.live.setWidth` for the sidebar, alternating 180 and 300 points |
| one step of resizing the window | `window.setFrame(width:, display: false)` stepping down from 2160 points |

One action is not driven by a pointer gesture: the panel edge step writes the live panel width
store the page reads, the same path the held edge previews before release. A synthetic pointer
drag would need a key or visible window and Apple's event tap, so this script does not fake it.
The search letter goes through AppKit's field editor insertion, not a hardware key event, because
posting key events needs a key window. The other eight actions call the same controller entries
the page controls call. The script names this limit in the report too.

The invented library lives under the app's own home, made with `mktemp -d` and passed as `HOME`,
`CFFIXED_USER_HOME` and `TMPDIR`. It holds 320 invented meetings, 40 folders, 240 dictations,
200 short chats and one long chat with 40 turns. The first meeting has a 140,000 character
transcript and its page opens with its summary. The app checks that both `NSHomeDirectory()` and
the support folder resolve inside that home before it reads anything. The vault is in memory, so
the login Keychain is never touched. The home is removed when the run ends.

The measured zoom is 150 percent, the window is 2160 by 1269 points, the Meetings view is the
list and the Chat history starts open, matching the invented settings of the performance budget
test. The display refresh rate of the run is recorded and one frame is `1000 / display_hz`
milliseconds. Each repeat records input to the first rendered frame and input to ready. A frame
count is the elapsed duration rounded up in frame intervals, with a minimum of one.

---

## 2. MARKS AND TESTS

`native/sources/native-app/speed-signposts.swift` holds the one `OSSignposter` with subsystem
`com.skilled.transcriber.speed` and category `Actions`. Every action opens an interval named
`<action> to first frame` and one named `<action> to ready`. Names are fixed literals and hold no
meeting title, person name or typed text. `SpeedMarks.begin`, `firstFrame()` and `ready()` return
only the action label, two durations and two frame counts. A release build emits the intervals
and sample values through `OSSignposter`, which costs nothing measurable when nobody records.

`SpeedSignpostTests` checks the ten labels, both intervals and the numeric-only sample keys. The
suite runs in the gate filter and in the meetings shard.

---

## 3. BUILD

Build through `run.sh`, never with `swift` directly. Where several builds share one Mac, run it in
their queue:

```bash
bash app/scripts/speed/run.sh build --work "$HOME/Library/Caches/transcriber/speed-release"
```

`run.sh build` copies `app/` into the work folder (without `maintenance/` and keeping
`native/local-vqe/lib`), then calls `scripts/build_native_app.sh release` with its own app name
`Transcriber Speed`, bundle name `TranscriberSpeed.app`, executable `TranscriberSpeed`, support
folder `TranscriberSpeed`, bundle id `com.skilled.transcriber.speed`, ad hoc signing. It never installs into `/Applications`. `--scratch DIR` selects a SwiftPM release
scratch folder to reuse compiled dependencies. `walk --app PATH` takes an already built bundle
instead of building.

---

## 4. WALK, MEMORY AND MAC STATE

```bash
bash app/scripts/speed/run.sh walk \
  --app "$HOME/Library/Caches/transcriber/speed-release/stage/TranscriberSpeed.app" \
  --out "$HOME/Library/Caches/transcriber/speed-walk-1" \
  --iterations 30
```

The script captures the state of the Mac before launch: one, five and fifteen minute load,
power source and the number of `swift-build`, `xcodebuild` and `swiftc` processes. A one-minute
load above 8 marks the result `busy`. It never stops or changes anything of another process.

Before each action the script resets the page and settles, then runs one marked repeat. Thirty
repeats per action give the median, p95 and worst duration in milliseconds and frame intervals,
and the first-frame figures beside them. The table is `speed.md` and the JSON is `speed.json`.

While the app waits at a checkpoint, the script runs Apple's `footprint -p <pid> -j` and
`leaks <pid>` and stores `footprint-<point>.json`, `leaks-<point>.txt` and
`memory-<point>.json`:

| Point | When |
|---|---|
| `start` | After the invented library is loaded and the hidden page settled, before the walk |
| `after_walk` | After all ten actions finished |
| `after_50_meetings` | After 50 invented meetings were opened and closed |
| `after_idle` | After ten idle minutes, only when `--idle-minutes 10` is given |

`--idle-minutes M` adds the idle wait in minutes; zero skips the fourth checkpoint.

---

## 5. COMPARE AND PROFILE

Compare a before and an after result:

```bash
bash app/scripts/speed/run.sh compare before/speed.json after/speed.json
bash app/scripts/speed/run.sh compare before/speed.json after/speed.json --out diff.md
```

The comparison prints the median, p95, worst and p95 frame changes per action plus the Mac state
and memory readings of both runs. `walk --compare PREVIOUS.json` compares right after a walk.

Profile one action with Apple's `sample`:

```bash
bash app/scripts/speed/run.sh profile \
  --app "$HOME/Library/Caches/transcriber/speed-release/stage/TranscriberSpeed.app" \
  --out "$HOME/Library/Caches/transcriber/speed-runs/profile-longest" \
  --action "open the longest meeting" --seconds 12
```

The app repeats the named action in a tight profile loop, writes `profile-ready`, and the script
samples the process for four seconds into `profile.sample.txt`. The output stays outside the
tracked tree. A run with load above 8 is marked busy in `speed.json` and `speed.md`, and the
report must carry that state beside the numbers.

---

## 6. PAIR: ONE STEP, TWO VERSIONS, ONE CONTROL

`pair` compares one step of the performance budget test between two built test bundles on a
busy Mac. A and B are lane caches, each with `src/native` and
`spm/test/out/Products/Debug/TranscriberTests.xctest`:

```bash
bash app/scripts/speed/run.sh pair --base "$A" --candidate "$B" \
  --step "go to the chat page" --out "$OUT"
```

Every round starts three fresh processes side by side, A, A and B, each in a home of its own, so
all three meet the same load. `--one-by-one` runs them after each other in an order drawn from
`--seed`, for a step that must be judged on time. `TRANSCRIBER_BUDGET_ONLY` makes each process skip the waits before the named step,
measure that step six times and end. A process reports the median of the last five repeats, in
millions of instructions and in milliseconds, with the work counts of the step beside them.

The two A runs of a round give the control gap. B costs more or less only when every round puts B
beyond the largest control gap, in the same direction. Otherwise the answer is "no difference
shown". A busy moment widens the gap, so noise can hide a difference but never make one. Three
rounds are the least: a version against itself then shows a difference about 1 time in 100 in a
replay of random noise, and a difference of four control deviations is found about 8 times in 10.
Instructions are the metric to decide on: at a load of 32 their control gaps stayed within 0.25%
on `go to Meetings`. Milliseconds stand beside them and follow the load, with gaps up to 17%. A
comparison alone took 55 s at a load of 19, about 16 to 21 s per round. Three comparisons at once
took about seven minutes each, so start one at a time. A base built before this command runs the
whole budget in each process, about four minutes, and still gives the same reading.

`pair.json` keeps every reading, the load before and after each process, the running builds and
the SHA-256 of both test executables. A bundle that changes during the run fails it, and so does
a process that fails, times out or does not reach the step. `run.sh pair replay DIR/pair.json`
decides again from the saved readings and fails when the verdict differs. `--plant N` adds N thousand loop turns
inside B's measured step, which proves the comparison finds a known slowdown. `--pool FILE` waits,
through the lanes' `pool.py quiet`, until no page build runs.

Results of `walk` and `compare` from before this command are descriptive only: they lack a
control and compare unmatched runs.
