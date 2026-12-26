---
title: "Research: speed and memory of the Skilled Transcriber app"
description: "Why the window lags while it is resized, what keeps memory and energy in use, and whether any part would gain from Rust. Read from the code and one saved sample, with no measurement of this tree."
---

# Research: speed and memory of the Skilled Transcriber app

## 1. METADATA

- **Date**: 24 December 2026
- **Tree read**: branch `op-perf-research` at `f36a68845`
- **Method**: 30 iterations by `mistral-5-flash` in three lineages, then a check of the cited lines by the lead
- **Paths**: `N/` stands for `app/native/sources/native-app/`, `C/` for `app/native/sources/transcriber-core/`
- **Marks**: LEAD-CHECKED means the lead read the cited lines. HYPOTHESIS means no measurement exists, and the text names the one that settles it

## 2. INVESTIGATION REPORT

The operator reports that the window is slow while it is resized, and asked for memory leaks to be found, for the best speed and for a view on Rust.

1. **Resizing.** The window writes its own size back into its state on every step, so the whole window is described twice per step. The pages then repeat work that does not depend on the width. This is proven from the code. How many milliseconds it costs is a HYPOTHESIS.
2. **Memory.** No leak is proven. The peak of 1.1 GB has two strong suspects: a whole recording read into memory at the end of a meeting, and speech models that stay loaded until the app quits.
3. **Background work.** Every app switch and every minute starts a full read of the browser windows, and one of its paths has no time limit.
4. **Rust.** No for every part. One part, the custom word matcher, was never measured, so its answer is no until a measurement shows otherwise.

## 3. EVIDENCE AND WHAT THE LOAD EXPLAINS

The saved sample of the installed app holds 2934 samples of the main thread, of which 1873 waited and 604 were in layout. Its memory footprint was 347 MB with a peak of 1.1 GB. The sample is of commit `198f21546`, older than this tree. It holds no live window resize: its 109 matches on "resiz" are the function `StackLayout.resize`. It shows which code runs, and it does not time a resize. [SOURCE: lane file `resize/live-1.txt:17-19`]

The Mac had a load of 217 at that time.

- **Load explains**: slow replies from other apps, long wall clock times such as the 7.7 s detection hold with 6.1 s in the browser read, and scans that stretch over many samples.
- **Load does not explain**: a missing time limit, a limit of zero between two reads, a page described twice per step or the memory footprint.

## 4. RANKED FINDINGS

The order is the expected effect for the operator. The ranking itself is a judgment, because none of these costs was measured on this tree.

### F1. The whole window is described twice for each step of a resize

- **What the operator notices**: lag on every page while dragging the window edge.
- **Cause**: the root view reads its size, publishes it as a preference, stores it in `@State` and hands it back through the environment. The guard only skips equal sizes, and during a drag every size is new. A state write runs the root body again, which builds new closures for the sidebar and the page. LEAD-CHECKED.
- **Lines**: [SOURCE: N/dashboard-root-view.swift:373] [SOURCE: N/dashboard-root-view.swift:430] [SOURCE: N/dashboard-root-view.swift:469] [SOURCE: N/dashboard-root-view.swift:486-488] [SOURCE: N/dashboard-root-view.swift:609] [SOURCE: N/dashboard-root-view.swift:632]
- **Repair**: hold the size in one small observable object that only its readers observe: the sheets and the floating chat panel. Give the settings width only to the Settings page (line 445).
- **Effort**: M. **Risk**: medium, sheets must still fit a small window.
- **Proof**: count root body runs per width step, from two to one, and compare `median_ms` per page in `WindowResizeTests` of branch `op-resize-speed` before and after. The gain is a HYPOTHESIS until then.

### F2. The Meetings page repeats work that does not depend on the width

- **What the operator notices**: Meetings drags worse than smaller pages, and more so with a larger library.
- **Cause**: the page sits in a size reader, and each step filters the meetings, builds columns, sections and a dictionary of all meetings. The Today state is built at two places in one pass. LEAD-CHECKED.
- **Lines**: [SOURCE: N/meetings-view.swift:1504] [SOURCE: N/meetings-view.swift:1553] [SOURCE: N/meetings-view.swift:1637-1643] [SOURCE: N/meetings-view.swift:3697] [SOURCE: N/meetings-view.swift:3727]
- **Repair**: build the page context outside the size reader and keep it until its inputs change. Pass the Today state along instead of building it twice.
- **Effort**: M to L. **Risk**: medium, a stale list if one input is missed.
- **Proof**: a counter on the context builds must stay at zero over ten width steps. PF-16 of packet 130 already names a split of this page for the arrow keys, so do both together.

### F3. An older selected meeting is read from the database on each width step

- **What the operator notices**: extra stutter when a meeting beyond the newest 200 is selected and the window is resized.
- **Cause**: the page falls back to `controller.meeting(id:)`, which reads the database on the main thread, from inside the page body. LEAD-CHECKED.
- **Lines**: [SOURCE: N/meetings-view.swift:1558] [SOURCE: N/controller.swift:1637-1645]
- **Repair**: load the record once on selection and drop it when the library changes.
- **Effort**: S. **Risk**: low.
- **Proof**: with 220 meetings and the oldest selected, the read counter must not move over ten width steps.

### F4. Other pages store the width on each step too

- **What the operator notices**: lag on an open meeting, the chat, Settings, Insights, People, Dictionary and Shortcuts.
- **Cause**: an open meeting stores its width and height above a change of half a point. The chat, Settings and Insights store the width with no threshold. People, Dictionary and Shortcuts lay out their full table per step. LEAD-CHECKED.
- **Lines**: [SOURCE: N/meeting-detail-view.swift:394-396] [SOURCE: N/meeting-detail-view.swift:565-570] [SOURCE: N/settings-view.swift:471-497] [SOURCE: N/insights-view.swift:782] [SOURCE: N/people-view.swift:458-470] [SOURCE: N/dictionary-view.swift:399-413] [SOURCE: N/meeting-chat-view.swift:334-335] [SOURCE: N/shortcuts-view.swift:127-131]
- **Repair**: store the answer of a rule, such as wide or narrow, instead of the width. Measure table texts once per data change.
- **Effort**: S to M per page. **Risk**: low to medium.
- **Proof**: the page's `median_ms` in `WindowResizeTests`. That suite has no People, Dictionary, Shortcuts or chat page yet.

### F5. The end of a meeting can read the whole recording into memory

- **What the operator notices**: a jump in memory, and a slow Mac just after a long meeting.
- **Cause**: the check on the system audio loads the full file as 32 bit samples. At 16 kHz that is 64 KB per second, about 230 MB per hour. It runs when the final transcript was not streamed, or when streaming left the system side empty and incomplete. A later fallback transcribes the whole file as well. The Cohere engine also keeps copies of its pieces, about 2.17 times the file. LEAD-CHECKED for the lines. That this caused the 1.1 GB peak is a HYPOTHESIS.
- **Lines**: [SOURCE: N/meeting-session.swift:1741-1747] [SOURCE: N/meeting-session.swift:2430] [SOURCE: N/meeting-session.swift:2507-2513] [SOURCE: N/cohere-transcribe-backend.swift:1145-1157] [SOURCE: N/cohere-transcribe-backend.swift:1310] [SOURCE: N/parakeet-unified-backend.swift:100]
- **Repair**: read in windows, as the recording transcriber already does. [SOURCE: N/meeting-recording-transcriber.swift:89-95]
- **Effort**: M. **Risk**: medium, speech at a window border must not be cut.
- **Proof**: `footprint` before, during and after the end of a one hour test recording. The rise must stop growing with the length.

### F6. One read of the browser has no time limit

- **What the operator notices**: a meeting is noticed late when a browser is busy. This does not freeze the window, because it runs on a background actor.
- **Cause**: `axDocumentURLProbe` asks each browser window for its address without a messaging timeout, while the room check beside it uses 0.5 s. LEAD-CHECKED.
- **Lines**: [SOURCE: N/browser-meeting-activity-collector.swift:377-427] [SOURCE: N/browser-meeting-activity-collector.swift:270-277] [SOURCE: N/meeting-monitor.swift:1600]
- **Repair**: set the same timeout on the app and its windows, and cap the whole pass.
- **Effort**: S. **Risk**: low, a slow browser is asked again at the next pass.
- **Proof**: a test with a probe that never answers must end within the cap. That this path took the 6.1 s of 24 December is a HYPOTHESIS, settled by a timer per path.

### F7. Each app switch and each minute bypasses the pause between browser reads

- **What the operator notices**: battery use and small background load all day.
- **Cause**: the pause is set to zero for an app switch and for the calendar tick, and the tick comes every 60 s. The normal pause at rest is 120 s. The timer has no tolerance, so macOS cannot group its wake-ups. LEAD-CHECKED.
- **Lines**: [SOURCE: N/meeting-signal-refresh-policy.swift:336-351] [SOURCE: N/controller.swift:4885-4892]
- **Repair**: give both triggers a short pause of their own, pass the calendar trigger only when an event changed, and set a tolerance on the timer.
- **Effort**: S. **Risk**: low to medium, joining a browser meeting must still be noticed quickly.
- **Proof**: count full browser reads over ten minutes at rest and over twenty app switches. The energy gain is a HYPOTHESIS until measured with `powermetrics`.

### F8. Each return to the app scans all model files again

- **What the operator notices**: disk work and a page update right after switching back.
- **Cause**: the app-active observer forces the scan, which skips the check for a changed folder. The scan runs in the background, and its result lands on the main thread. LEAD-CHECKED.
- **Lines**: [SOURCE: N/controller.swift:2959-2969] [SOURCE: N/controller.swift:1990-2018]
- **Repair**: drop the force unless Settings or Models is visible, or the models folder has a new date.
- **Effort**: S to M. **Risk**: low, a model removed by hand shows up later.
- **Proof**: a counter on scans over ten app switches.

### F9. Speech models stay in memory until the app quits

- **What the operator notices**: hundreds of megabytes in use while nothing is recorded.
- **Cause**: the start loads the local engine, the clean-up model and the meeting helpers, and only quitting or deleting a model unloads them. This is a choice for a fast first dictation, not a leak. LEAD-CHECKED.
- **Lines**: [SOURCE: N/controller.swift:1395-1416] [SOURCE: N/transcription-runtime.swift:1772]
- **Repair**: unload the meeting helpers and the clean-up model after a long idle time, or when macOS reports memory pressure. Keep the dictation engine.
- **Effort**: M. **Risk**: medium, the first use after a pause is slower.
- **Proof**: `footprint` one minute after start and after the idle time, next to the delay of the next dictation. The size is a HYPOTHESIS.

### F10. The Widgets page draws its whole board again every second

- **What the operator notices**: battery use and a busier app while that page is open.
- **Cause**: a clock with a one second beat wraps all tiles, so tiles that show no time are described again too. The widget editor does the same. LEAD-CHECKED for the page.
- **Lines**: [SOURCE: N/widgets/widgets-page.swift:202-205] [SOURCE: N/widgets/widget-editor.swift:2504-2511]
- **Repair**: give the clock only to tiles that show a running time and let the others follow their data.
- **Effort**: M. **Risk**: low, a tile that needs the clock could be missed.
- **Proof**: count tile body runs over 60 s at rest. The cost per second is a HYPOTHESIS.

## 5. KNOWN ITEMS THIS RUN CONFIRMS

- **Navigation**: opening a folder runs a full refresh with about ten database reads on the main thread. [SOURCE: N/controller.swift:2050-2107] [SOURCE: N/controller.swift:7276-7285] PF-16 of packet 130 holds the repair. New here: the statistics are read again at each such refresh, on a background queue, even when nothing changed. [SOURCE: N/controller.swift:1655-1675]
- **Start-up**: `start()` runs on the main thread before the first frame, with its parts timed. [SOURCE: N/controller.swift:1063] [SOURCE: N/app-delegate.swift:67-69] PF-14 asks for three measured starts before anything moves, and that order stays right.
- **Fluid scale**: it changes in steps of 2 percent with a margin of 8 points, so a drag over the full width range publishes it at most 11 times. [SOURCE: N/zoom.swift:46-49] [SOURCE: N/zoom.swift:62-88] It is a smaller cost than F1, which runs on every step.

**Also seen, not ranked**

- While monitoring runs, the app keeps `/usr/bin/log stream --level debug` open as a second process to see who uses the microphone. It is ended correctly. LEAD-CHECKED. [SOURCE: N/control-center-sensor-attribution-monitor.swift:44-58] Its energy cost is a HYPOTHESIS, settled by the processor time of `log` and `logd` over one hour.
- A detected meeting starts its recording and shows its prompt from the main thread. [SOURCE: N/controller.swift:13867-13891] [SOURCE: N/controller.swift:13921-13945] The cost is UNKNOWN. A signpost around both settles it. Leave it alone until then, because a recording must not miss its first words.

## 6. WHAT ANOTHER JOB ALREADY WROTE

Branch `op-resize-speed` holds these repairs, not compiled and not run when this was written: cached icon shapes, folder drag targets only during a drag, the fluid scale held until a drag ends, no saving of the window frame during a drag, a kept folder tree and the measuring suite `WindowResizeTests`. This report does not propose them again. That job calls the published window size inherent to a resize. F1 disagrees in part: the first layout is inherent, the second run of the root body is not.

## 7. MEMORY: PROVEN AND SUSPECTED

**Proven leaks**: none. The timers, observers, event monitors, audio taps and file handles that were read each have a line that ends them. This is a reading of the code and no leak tool was run.

**Suspected**

- F5, a high peak at the end of a meeting. It is a peak, not a leak.
- F9, models held on purpose.
- A panel's event monitors can outlive a closed parent window until the next input, at most one at a time. LEAD-CHECKED as bounded.
- An audio observation without a time limit could stay open if macOS never answers. [SOURCE: N/meeting-monitor.swift:1368-1428] HYPOTHESIS, settled by a test with an observer that never returns.

**The test that would find a leak**: `leaks` on a debug build after 50 rounds of opening and closing a meeting, with the budget of 20 MB growth that exists. [SOURCE: app/native/tests/transcriber-tests/performance-budget-tests.swift:124-125] That test never calls `start()`, so it does not cover the loaded models.

## 8. RUST, PART BY PART

| Part | Answer | Reason |
| --- | --- | --- |
| Database | No | The work is in SQLite, which is C. The cost is how often the app asks [SOURCE: C/dictation-store.swift:8081] |
| Search | No | The index and the match run inside SQLite FTS5 [SOURCE: C/global-search-index.swift:189] |
| Transcription and speakers | No | Core ML and MLX run on the Neural Engine and the graphics chip [SOURCE: N/mlx-speech-backend.swift:6-8] |
| Audio processing | No | The heavy steps call Accelerate already [SOURCE: N/med-asr-frontend.swift:70-74] |
| Meeting detection | No | The time is spent waiting for other apps |
| Interface | No | The lag is in how often SwiftUI is asked, and Rust cannot replace SwiftUI |
| Model scan | No | It is disk work, and the repair is to scan less |
| Custom word matcher | No for now | The only plain Swift computation found. Measure one long transcript with the full word list first [SOURCE: C/custom-word-matcher.swift:79-108] |

These answers rest on where the work happens, not on a benchmark. A bridge would add a second build chain, copies of text at the border and a second place for crashes.

## 9. CORRECTIONS

The lead or a later iteration corrected these claims. The iteration files keep the first version.

1. Lineage 1, iteration 1 read byte offsets in the sample as counts of samples. Withdrawn in its iteration 2.
2. Lineage 3, iteration 1 said the sample holds no database work. It does.
3. Lineage 2 listed the speaker embedding as a load of a whole file. Its callers pass short pieces. [SOURCE: N/transcription-runtime.swift:1756]
4. Lineage 2 explained the step from 206 MB to 347 MB by loading models at start. That load happens before the first of these two readings, so the step stays unexplained.
5. Lineage 2 looked for `AudioConverter` in the app's core package. It belongs to the FluidAudio dependency.
6. Lineage 2 counted app icons kept in a cache as a cause of the peak. The list is bounded by the installed apps on show, so it is small.
7. Lineage 1, iteration 8 described the browser read as limited to 0.5 s. That holds for the room check only. See F6.
8. Lineage 1 proposed a threshold of half a point as the repair for stored widths. That skips almost nothing during a drag, where a step is at least half a point. Storing the rule's answer is the repair that helps. See F4.

## 10. TESTING

1. Join `op-resize-speed` and run `WindowResizeTests` for a base line.
2. Repair F3 and F1, then F2, and run the suite after each.
3. Add counters for root body runs, page context builds, browser reads and model scans.
4. Record one test meeting of an hour and read `footprint` at its end for F5.

## 11. RECOMMENDATIONS

Start with F3, F6 and F7. They are small and carry little risk. Then take F1 and F2, which should matter most for the reported lag. Take F5 next for memory. Measure before F9, F10 and the log reader. The repairs become tasks of packet `130-app-performance`, so this packet opens no follow-up phases.

## Eliminated Alternatives

| Approach | Reason Eliminated | Evidence | Iteration(s) |
| --- | --- | --- | --- |
| Rebuild parts in Rust | The heavy work already runs in C, Metal, Core ML or Accelerate, or waits for other apps | Section 8 | mistral-3 iteration 3 |
| Blame the main thread for the 6.1 s browser read | The read runs on a background actor | N/meeting-monitor.swift:1600 | mistral-3 iteration 2, mistral-1 iteration 8 |
| Blame the fluid scale for the lag in the installed app | That version has no fluid scale | `op-resize-speed` summary | mistral-1 iteration 6 |
| Blame double transcription of dictation | The final pass is serial by design and runs once | N/buffered-dictation-finalizer.swift:12-13 | mistral-3 iteration 9 |
| Blame timers and observers that never end | Each one read has an ending line | Section 7 | mistral-2 iterations 1, 3 and 5 |

## Divergence Map

- **Seeds**: six questions, two per lineage: resize and start-up, objects and buffers, detection and Rust.
- **Pivots**: from the fluid scale to the root size chain, from object lifetimes to whole audio files, and from detection to work per navigation.
- **Saturated**: timers and observers, the fluid scale, Rust for parts that call system libraries.
- **Pivot failures and overrides**: the lead steered lineages 1 and 3 through `steer.md` to correct wrong readings and set the order.
- **Remaining frontier**: section 12. No Council was used.

## Supported Claims

The merged registry gives all 150 findings the trust tier weak, so that tier sets no order. The order below is that of section 4. Lead-checked means the lead read the cited lines in this tree.

1. The root size makes a round trip through state on each width step. [SOURCE: N/dashboard-root-view.swift:469-488] mistral-1 iterations 1 and 2. Lead-checked.
2. The page context and the Today state are built per width step. [SOURCE: N/meetings-view.swift:1637-1643] mistral-1 iteration 3. Lead-checked.
3. A selected meeting outside the loaded rows causes a database read in the page body. [SOURCE: N/meetings-view.swift:1558] mistral-1 iterations 3 and 8. Lead-checked.
4. The end of a meeting can load the whole system recording. [SOURCE: N/meeting-session.swift:2430] mistral-2 iterations 9 and 10. Lead-checked.
5. One browser path has no time limit. [SOURCE: N/browser-meeting-activity-collector.swift:377-427] mistral-3 iterations 1 and 2. Lead-checked.
6. App switches and the calendar tick skip the pause. [SOURCE: N/meeting-signal-refresh-policy.swift:342-343] mistral-3 iterations 4, 5 and 7. Lead-checked.
7. Each activation forces a model scan. [SOURCE: N/controller.swift:2969] mistral-3 iteration 10. Lead-checked.
8. Loaded models stay until the app quits. [SOURCE: N/transcription-runtime.swift:1772] mistral-2 iterations 2 and 8. Lead-checked.
9. People and Dictionary lay out all rows per width step. [SOURCE: N/people-view.swift:458-470] mistral-1 iteration 5. Lead-checked.
10. The Widgets page draws all tiles each second. [SOURCE: N/widgets/widgets-page.swift:202-205] mistral-1 iteration 9. Lead-checked.

## Non-Claims

- No number here measures this tree. The gain of every repair is a HYPOTHESIS.
- No leak being proven does not show that no leak exists.
- The 1.1 GB peak is not traced to a cause.
- The run stopped at its limit of iterations. That does not show that the subject is exhausted.

- The registry flags these five citations as unverified, because the quoted text was not found at the named place. No finding in section 4 rests on them alone:
   - `app/native/sources/native-app/design-system/atoms/avatar.swift:15-16` (mistral-1, iteration 1): quote not found
   - `app/native/sources/native-app/design-system/organisms/sidebar-view.swift:1768-1773` (mistral-1, iteration 1): quote not found
   - `app/native/sources/native-app/insights-view.swift:749-781` (mistral-1, iteration 5): quote not found
   - `app/native/sources/native-app/meeting-session.swift:2025-2029` (mistral-2, iteration 1): quote not found
   - `app/native/sources/native-app/meeting-monitor.swift:1137` (mistral-3, iteration 1): quote not found

## 12. OPEN QUESTIONS

- How long does one width step take per page, before and after F1 and F2?
- What does the footprint do at the end of a one hour meeting, and how much of it is models?
- Which path of the browser read took the 6.1 s?
- How long does the custom word matcher take on a long transcript?

## 13. CONSTRAINTS

Read only on app code. No build, test, sampling or reading of the running app's data. Apple's page on the messaging timeout could not be read, so the default timeout of macOS is UNKNOWN.

## 14. SECURITY AND PRIVACY

No meeting content, name or address was read or written. The web searches held public terms only.

## 15. MAINTENANCE

Line numbers belong to `f36a68845`. Search for the named function when they have moved.

## 16. ACKNOWLEDGEMENTS

The sample and the log summary come from the operator's session of 24 December.

## 17. REFERENCES

- `../../130-app-performance/slices.md` for PF-01 to PF-16
- `resource-map.md` beside this file, generated by the run
- `lineages/mistral-1` to `mistral-3`, kept on the machine and not tracked

## Convergence Report

- Stop reason: maxIterationsReached
- Total iterations: 30, 10 per lineage
- Questions answered: 10 / 12
- Remaining questions: what one calendar tick costs in calendar reads and main thread time, and what limit macOS sets on accessibility calls by default. The thread of the browser read, the other half of that question, was settled: a background actor
- Last 3 iteration summaries: mistral-1 run 8 navigation and scheduled work (0.9), run 9 the remaining pages (0.9), run 10 what a detected meeting starts (0.9)
- Convergence threshold: 0.05, never reached
- Divergence summary: no pivots recorded by the reducer, see the Divergence Map for the turns the lead set
