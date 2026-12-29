---
title: "Where time still goes"
description: "Measured costs, counterexamples and new faults through 29 December 2026."
---

# Where time still goes

## Verdict

The folder and both meeting opens met their ready targets in the last paired Release report. Six list letters now need six projections and no row rebuild. Drag still cost 15.0 to 17.7 ms per median step against 8.33 ms, and neither drag nor resize proved a gain. Back missed 50 ms twice and global search still waits 200 ms before a typed query. Chat took the most instructions on entry even after long conversation selection got cheaper. Nobody has timed sustained scrolling, all first visits, a working day or Stop through saved summary on this version.

## What the numbers cover

[Source key](../spec.md#shared-gates). Files and lines are checked at `5c8ea36bc`, the newest joined version. Since `1e95377f3` no audio, search, index, import, Chat or speed driver file changed. The numbers come from older trees. `runs/speedtest59.log` was empty, so it is not used. B is performance-budget-tests.swift. M is millions of Debug process instructions through first flush. B uses 210 meetings and 11 folders, drops the first pass and takes the median of five. A warning needs more than 10% and 5 M extra, failure more than 20%. Width differences at B:411,428 subtract literal zero.

| Action | 57 → K in M | Stored M | K lines | Width §3 candidate ready p95 ms, runs 3 / 4 |
|---|---:|---:|---|---:|
| Meetings | 836.6 → 784.8 | 924 | 7–11 | 51.6 / 60.9 |
| Folder | 251.2 → 244.9 | 275 | 12–15 | 27.9 / 43.4 |
| Back | 974.1 → 933.1 | 1,125 | 20–23 | 64.3 / 66.0 |
| Middle meeting | 739.7 → 712.9 | 799 | 24–28 | 64.0 / 69.9 |
| Longest | 805.7 → 778.3 | 871 | 29–33 | 62.0 / 65.9 |
| List letter | 38.7 → 38.4 | 44 | 34–37 | 288.5 / 296.2 before Find |
| Chat | 1,477.5 → 1,317.0 | 1,460 | 61–63 | 74.2 / 63.9 |
| Long Chat | 373.8 → 296.6 | 320 | 68–70 | 72.9 / 91.5 |
| Divider | 352.6 → 357.1 | 443 | 93–96 | 17.8 / 25.6 |
| Meetings resize | 195.4 → 190.1 | 232 | 74–76 | 17.1 / 25.9 |

**Proven.** Different revisions, fixtures and stops prevent a conversion to milliseconds. The last two Debug actions are jumps (B:816–841). Width used 30 groups of 20 steps at 120 Hz. Drag p95 savings reversed from 21.2% to −24.3%. Resize missed 20% at 14.1%, then lost 51.5%. Base 3 had a build. All four loads were below eight. Find §4 reports load 40–60 and an aborted burst. The later count repair has no paired time.

## Costs left, with contrary evidence

**Likely: layout.** Width §2 reduced 772/760 row and 280 day content calls to zero per 40 changes. `runs/joined/joined-width-suites3/tests-0.log:57–58` still shows one page, context, timeline and header per step. folders-page.swift:718–740,1158–1268 passes width through the shell. meetings-week-view.swift:151–173,211–219,323–375 filters the week repeatedly, including from card height. Empty days now default hidden (meetings-view.swift:558). Only seven days are involved. Three ViewThatFits alternatives do not prove three layouts. Count actual proposals. The week picker in meetings-week-view.swift uses weak views and one plate-only press monitor removed on detach and dismantle (416–417,458–515). No leak shown.

**Proven calls, cost needs measurement.** In design-system, molecules/action-item-row.swift:473–475,506–514 asks each chip's ideal size three times. organisms/path-bar.swift:108–122 repeats the inner size. folders-page.swift:1451–1456 still builds menu sections that item-context-menu.swift:969–977 could build lazily. Long Chat lines 20–29 put 46.9 M of an earlier rise on menus. Those layers changed since. Count open and closed costs before adding caches.

**Likely: redraw scope.** Samples in `runs/marks/` show graph update and dirty counts of 110/80 (profile-letter-2:28872–78) and 100/72 (profile-back:63961–67), with reset included. app-state.swift:185–197,302–304 already uses Observation. Playback still publishes currentTime to its observers (meeting-playback-model.swift:13–24,199–224), and paused playback already skips equal values (K:59–60). Count active body runs before narrowing subscriptions.

**Needs measurement: long lists.** K:46–51,86–89 times separate 600-point jumps at 48.9 and 18.6 Debug ms. Neither gives a frame distribution. Keep the one-page List or NSTableView comparison and scroll-anchor tests in 154/006.

**Likely: text and media.** notes-block-document.swift:2254–2284 tests all spans per interval, 262,144 tests for 512 contiguous runs. app-fonts.swift:20–40,63–76 already caps its cache at 128. The Chat thumbnail cache holds 12 (meeting-chat-coordinator.swift:60–85). A cold hour at 16 kHz asks for 7,032 PCM buffers of 8,192 frames, and a superseded scan can hold the waveform actor despite a late-result guard (meeting-recording-player-view.swift:33–84,284–325,644–669). The walk has no audio (speed-walk.swift:358–359).

**Proven: search and writes.** global-search-panel.swift:138–151,178–209,791–808 sleeps for typed searches, including People. K:38–41 measures 3.1 M directly on the worker (B:580–594). That skips this wait. With the index installed, a folder-only move on main (controller.swift:9711–9743, core/dictation-store.swift:6620–6637) rebuilds the same transcript document for OLD and NEW even though folder is absent from the projection (core/global-search-index.swift:219–245,466–495). The meetings trigger has no column list, so every meetings update does the same: status, length, saved recording path, pauses, keep audio, and each save of typed notes, which runs on main (controller.swift:9277–9290, core/dictation-store.swift:4983). Unfiling a deleted folder's meetings rewrites each twice (6586). The triggers stay once global search has been used. MATCH already ranks in SQLite and reads bounded batches. Cancellation between batches cannot stop a sort in progress (391–449). Measure writes and undo, including WAL growth.

**Needs measurement: database and first opens.** core/dictation-store.swift:535–542,1293–1315,8323–8326 already has chronological indexes, bounded reads and WAL. Automatic checkpoint stalls and per-page statement totals remain unknown. controller.swift:1052–1110,1278,13521–13542 includes conditional migration work. Time first visits and read query plans before adding indexes.

**Proven work, duration unknown: streaming.** meeting-chat-coordinator.swift:91–122,301–309,1210–1225 can decode all turns twice around file validation even without files (core/meeting-chat-store.swift:96–99,240–242). Long Chat reports 291.4 M after selection changes and 26 matching pictures. This says little about output arriving. agent-terminal-view.swift:15–34,52–100 retains SwiftTerm. K:77–84 covers entry and list search, no byte stream (B:772–788).

**Needs measurement: memory and power.** Width §3 reports 72.9–74.2 MB at start and 112.3–114.7 after 50 visits with zero leaks. K:85 reports 2.2 MB warm growth. K:57–60 gives 0.2/0.3 M per second at rest. The recording row still schedules 1 Hz while paused, including simultaneous processing (design-system/organisms/sidebar-view.swift:432–446). Actual wake-ups remain unknown.

**Likely: long recordings.** streaming-vad-controller.swift:121–137 sets 3/5-second chunks with a three-second extension. Memory §6 checked overlapping fallback windows on 12 seconds only. Separate model load, reuse and unload (model-use-hub.swift:27–46, model-idle-keeper.swift:74–110) from drain, recognition and generation (meeting-session.swift:1372–1418,1615–1709). speaker-attribution.swift:45–84 scans intervals per turn, and long audio import has its own scan (transcript-formatter.swift:269–297). Measure through persistence (controller.swift:12530–12552,12638–12641).

**Needs measurement: system audio.** core-audio-system-recorder.swift:452–473 copies and queues buffers without an explicit pending limit (live/sound/report.md:7). Count outstanding bytes and the drain at Stop first. Never drop blocks.

## New faults since 28 December

**Proven from the code.** These sequences establish work or measurement errors. Their elapsed cost is unknown.

- `8de488d0c`, still in `5c8ea36bc`. **Recording: the code path is proven, how often it happens on a real Mac is unknown.** Order of events: (1) the worker of the default microphone recorder stops taking blocks, for example a slow write of its own track or a starved thread (streaming-mic-recorder.swift:363–384). (2) The tap keeps copying blocks into the pool until all 47 slots at 48 kHz are taken, about 4.0 s (146–148, buffered-microphone-capture.swift:91–97). (3) The next block overflows, admission closes and the recorder reports a failure (streaming-mic-recorder.swift:417–423). (4) The route recorder starts a replacement (meeting-mic-recording.swift:863–879). (5) The replacement's first block arrives while the old worker is still held. The replacement is promoted, the old child is closed and retired, and its own track file is deleted (894–924, 997–1004). (6) The old worker wakes and hands over its queued blocks. They are refused, because the old child is neither active nor draining (808–816, microphone-capture-audio.swift:198–205). The session pads the hole with silence (meeting-session.swift:2266–2267,2287–2295). Result: up to about 4.0 s of speech that was already captured becomes silence, plus the start time of the replacement. Before `8de488d0c` the same order lost at most 16 blocks, about 1.4 s. The audio-queue recorder for a chosen device has the same shape with 128 buffers of 512 frames, about 4.1 s (audio-queue-input-recorder.swift:29–34). If the old worker wakes before step 5, its blocks are still delivered. Stalls between 1.4 and 4 s now lose nothing, which is what the change bought. The test that runs this order (microphone-stall-tests.swift:80–129) uses 16 kHz, where the pool stays at 16 slots. It checks only the track length with the silence counted in, so it passes with the speech lost. It would fail if the old blocks were kept. The 48 kHz test (15–51) holds a worker without a replacement. No test checks samples through a 48 kHz handoff. This is shipped code: the production factory builds this recorder (meeting-mic-recording.swift:1011–1042). Repair outside this packet, before any recording speed step: keep the old child draining until its admitted blocks are delivered, in capture order, before the replacement's staged blocks. Their times cannot overlap, because admission closed at the overflow. Add a 48 kHz sample-by-sample test of this order.
- `5be0b275b`. At 150%, subtract one stored point twenty times. The request travels 30 drawn points and writes the store instead of previewing 20 (speed-walk.swift:635–674, dashboard-root-view.swift:58–66,216–230). Choose the twenty-step profile and it resets then calls step zero on every pass for both width paths (625–631,821–867). The count test divides by zoom (width-steps-tests.swift:40–55). Width §3 used a different driver.
- `5dabfb1e6`. Cancel during Granola extraction. The outer task ends its interest, the detached reader continues and can still query IDs on main before the cancellation check (import-meetings-view.swift:479–483,508–519,551–564, controller.swift:19610–19612). No write follows. Mixed previews also read the file snapshot on main (controller.swift:1620–1622). Text already checks between files (core/file-import-reader.swift:41–85,170–192).
- `5dabfb1e6`. Add 10,000 distinct supported file URLs to an empty selection. import-meetings-model.swift:38–47 scans the growing array on every add. That implies 49,995,000 earlier elements to check. Editing the last row also searches from the front and footer calculation scans all rows (88–118,236–243). Lazy rows at import-meetings-view.swift:201–221 cannot avoid this.
- `561a8a8b9`. Replace 2,000 uncoloured plain lines with 2,000 disjoint lines via CLI. Even without colour to carry over, pairing fills 4,000,000 and 4,004,001 Double cells, about 61 MiB of logical data (../transcriber-cli/cli.swift:764–767, notes-markup-merge.swift:12–51,144–172). This is separate from typing.
- `3a198ff0c`. Pause and hide. The new dot requests a periodic timeline for an unchanged accessibility value (meeting-recorder-view.swift:280–299,416–438, meeting-recording-readings.swift:25–45). The island already avoids it (recording-island.swift:256–266).

## Stop doing

- Stop comparing by checkout label. Both Width binaries report the same revision (app/scripts/speed/run.sh:219–220,312).
- Skip wholesale Observation, list and font replacements. Existing boundaries already save work.
- Avoid smaller audio buffers, longer chunks or forced unload. They risk words or warm latency.
- Avoid speculative whole-module, link-time optimisation and dead-strip changes. The speed build selects SwiftPM (run.sh:171–187). Xcode settings alone establish neither flags nor app size (app/scripts/build_native_app.sh:80,125–127,151). Record actual commands and bytes first.
