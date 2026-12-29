---
title: "Feature Specification: Faster second round"
description: "Check busy Mac timings first. Test nine ways to save time or energy in Meetings, search, recordings, Chat, notes and import."
trigger_phrases:
  - "faster second round"
  - "hidden performance comparisons"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: phase-parent-spec | v2.3 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Faster second round

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Planned |
| **Created** | 2026-12-29 |
| **Branch** | `layout-speed2` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements |
| **Phase** | 155 |
| **Predecessor** | 154-less-work-per-click |
| **Successor** | None |
| **Handoff Criteria** | Show which actions became faster, which changes came out and which results remain unknown. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
The list now avoids much repeated work. One drag still exceeded a 120 Hz frame in both measured versions. Repeating the comparison reversed the sign. Global search still waits before starting. Long recordings, import and sustained use have large gaps in the evidence.

### Purpose
Use the [current evidence](reports/analysis.md) to choose smaller, reversible changes. Prove a difference above the variation on this Mac before keeping anything for speed. Every file and line here was checked at `5c8ea36bc`, the newest joined version. No time in this packet was measured on that tree.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
One hidden comparison method and nine independent candidates. Each starts with a failing count or a missed target. Verify actual use of the changed path.

### Out of Scope
No visible window, activation, real pointer, keyboard, service, network, installed app, preferences or library. No fixed wait for readiness, delayed result, new stack, removed feature, changed appearance, audio trade-off, model download or compiler switch. Leave the Calendar rebuild to 152. The recording fault in the [analysis](reports/analysis.md#new-faults-since-28-december) is a repair, not a speed step: up to about 4 s of captured speech can become silence in one order of a microphone handoff. Repair it first, in its own packet. No child here touches capture. Keep all eight [154 phases](../154-less-work-per-click/spec.md) there, including its quiet Release gate and one-page list trial.

### Files to Change
001 owns common probes and the runner. Later children each add a separate scenario file using its interface. Each child lists its source and test boundaries. Source paths start at `app/native/sources/native-app/`, `core/` at `app/native/sources/transcriber-core/`, tests at `app/native/tests/transcriber-tests/`. Use the deployment floor macOS 14.2 (`app/native/Package.swift:15`).
<!-- /ANCHOR:scope -->

<!-- ANCHOR:phase-map -->
## PHASE DOCUMENTATION MAP

| Phase | Folder | Focus | Status |
|---|---|---|---|
| 1 | 001-honest-timings/ | Prove a gain on a busy Mac | Planned |
| 2 | 002-global-search/ | Start transcript search with the first letter | Planned |
| 3 | 003-meetings-shell/ | Keep width changes in the Meetings layout | Planned |
| 4 | 004-search-index-writes/ | Index a changed meeting once, or not at all | Planned |
| 5 | 005-waveform-read/ | Read a long waveform without blocking the next one | Planned |
| 6 | 006-chat-validation/ | Validate Chat without decoding the conversation twice | Planned |
| 7 | 007-coloured-text/ | Edit a coloured line in one pass | Planned |
| 8 | 008-speaker-lookup/ | Find speakers sooner after Stop | Planned |
| 9 | 009-import-preview/ | Give each import preview one cancellable reader | Planned |
| 10 | 010-paused-clocks/ | Let paused recording clocks rest | Planned |

### Phase Transition Rules

Start with 001. The rest are ranked by time the owner might save per day of engineering. These are **estimates** for one hypothetical busy day. Multiply daily occasions by the midpoint of the saving per occasion, then divide by days to build. A step is one width change. Adjust the order if the measured opportunities differ. 004 is now level with 003, because every meetings write, typed notes included, rewrites the index twice. 003 stays ahead only because its delay falls inside a drag that a person watches. Delays can overlap. Do not add these figures.

| Phase | Daily occasions × saving | Days | ms/day per day of work | Difference from 154 |
|---|---:|---:|---:|---|
| 001 | No direct saving | 3 |: | Verify the binary, action geometry, noise and grouping before comparisons. |
| 002 | 10 × 150–200 ms | 2 | 875 | Start all-transcript search. 154/002 filters the current list. |
| 003 | 400 × 2–4 ms | 2 | 600 | Isolate the Meetings week shell left after 154/001. 154/003 retains page bars. |
| 004 | 20 writes × 10–35 ms + 40 note saves × 5–17 ms | 1.5 | 590 | Rewrite the index once, or not at all, on every meetings write. 154/005 handles page refresh reads. |
| 005 | 1 × 150–550 ms | 1.5 | 233 | Stop obsolete waveform reads. 154/006 covers scrolling. |
| 006 | 20 × 8–20 ms | 1.5 | 187 | Read history once for validation. 154/003 and 006 own layout and scrolling. |
| 007 | 40 × 2–6 ms | 1 | 160 | Map colour runs during editing. 154/004 covers entry and return. |
| 008 | 4 × 25–125 ms | 2 | 150 | Match speakers after Stop. 154/007 owns work during capture. |
| 009 | 1 × 30–120 ms | 2 | 38 | Free the main thread during file preview. No import work in 154. |
| 010 | 1–2 requests/s per clock | 1 | Energy only | Pause elapsed schedules. 154/008 handles background refresh. |

After 001, independent files can proceed together. Finish 002 before 004 in the index and 003 before 010 in Meetings. Sequence shared files with 154 as listed in each plan. Compare one change at a time. A cancelled path releases its files. Repeat all checks on the combined build.

### Shared gates

**Sources.** Width, Find, Memory and Long Chat mean `live/{width,find,mem,longchat}/report.md` respectively. Under `runs/joined/`, **57** is `joined-57-speed/PerformanceBudgetTests.log` at `5933e0f85` and **K** is `joined-longchat-keepid/PerformanceBudgetTests.log` at `562b3b1af` (see `runs/longchat/keepid/result.txt`). M means millions of Debug process instructions through first flush. Its 210 meetings and 11 folders differ from Release. `runs/speedtest57.log` is the newest finished budget run. `runs/speedtest59.log` was empty while this was written and is not used. See [151](../151-speed-and-memory/reports/speed.md) for the earlier Release series.

**Isolation.** First reproduce each named failure and capture the unchanged answer. All timings, traces, pictures and synthetic interactions go through `bash app/scripts/speed/run.sh`. Use a hidden Release app with prohibited activation and fresh isolated home per process. Reject changed frontmost app, pointer movement, a visible window, access outside the fixture or an unexpected side effect. Never post events. Keep only synthetic numbers and build data. Confirm the same harness on both versions, 150% zoom, 2160 × 1269 pt, list, open history, 320 meetings, 40 folders, 240 dictations and 201 chats. Add named stress cases separately.

**Proposed interface for 001.** A and B are independently identified speed bundles. OUT is a new output directory. `pair` must also run the same A against itself as a control. Keep `walk`, `compare` and `profile` available. Mark old results descriptive only. SCENARIO is a child measurement name or `walk`, `first-open`, `long-day`, `idle` or `stream`.

```bash
bash app/scripts/speed/run.sh pair --base "$A" --candidate "$B" --scenario "$SCENARIO" --iterations 30 --seed 155 --out "$OUT"
```

**Compare on a busy Mac.** Declare the target, direction, threshold and fixture before seeing B. Use fresh processes back to back. Interleave A/A and A/B in random order from the saved seed. Collect two independent groups of eight valid pairs of each kind. Balance four AB and four BA in each group and randomise the labels on controls. Replace a rejected pair with the same order. Stop after 64 attempted pairs in total. Missing groups mean insufficient evidence.

Match machine, OS, SDK, power mode, display, refresh, thermal state and build options. Log load, thermal state and competing builds before and after each process and at block boundaries outside actions. Require zero builds, nominal or fair thermal state and one-minute load within one point across a pair. Keep loads above eight in a separate series. Never combine that series with quiet pairs or use it to release 154. Record all rejections. Never trim a slow sample. Wrong answers and timeouts fail the run.

**Decide.** For repeated actions take the nearest-rank p95 of each process's 30 repeats. Keep all steps of each gesture in that process. For rates use totals divided by observation time. For each pair compute absolute saving A − B and percentage 100 × (A − B) / A. A zero denominator permits only an absolute comparison. Report both groups and the median paired effects. Resample whole pairs within group and order 10,000 times with the recorded seed. For each required effect the fifth percentile of the resampled medians must exceed both the child's minimum and the 95th percentile of absolute resampled A/A medians. Require both groups and both orders to agree on direction, no false control win and corroborating work counts. If there are multiple candidate paths, decide each separately on its declared metric.

Keep raw samples, median, p95, worst, CPU, instructions and missed intervals at the measured rate, 60 and 144 Hz. Missed intervals per sample equal `max(0, ceil(ms × Hz / 1000) − 1)`. The first layout flush and the final correct layout are separate. Neither proves presentation. Use 50 ms for first layout, 33 for typing and 16.7 for width. Ready goals are 50 for navigation, 100 for opens, 33 for typing and one display interval per width step. Reject any later result, worse responsiveness elsewhere or changed output. If noise obscures a regression, withhold the change. Remove inconclusive speed edits and repeat the original path. Preserve independently proven correctness repairs.

**Cover the gaps.**

- First open each `DashboardTab` (app-state.swift:11–24) in its own process with a preseeded store and a different initial tab. Split entry, controller, first layout and usable content. Check each expected heading, first control and populated row or empty state. Compare a repeat. Record median and maximum across fresh pairs. Leave unsafe destinations unmeasured. Use fake service inputs only. Normal launch stays with 154/005.
- Count SQL statements, rows, bytes, main time, locks and WAL growth per action on isolated copies. Include automatic checkpoint time. Log plans on matching fixture sizes outside timed intervals. Trace layout proposals, text measurements, body updates and image decodes in separate diagnostic runs. For streaming, replay generated Chat deltas and Terminal bytes without a process, server or shell. Time first text, each drawn update and final equality.
- For memory keep 151 checkpoints and the 20 MiB warm growth limit after 50 visits. Extend to 500 mixed opens, closes, edits, streams and releases. Sample footprint, retained objects and handles every 50. Compare peak and final growth against A. Reject new leaks, survivors or a rising post-warm slope above 1 MiB per 100 visits beyond control noise.
- For idle, observe ten minutes with external start and end readings, without the driver's one-second loop (speed-walk.swift:483–491). Measure process user and system CPU, interrupt and platform idle wake-ups via `proc_pid_rusage` where available. Keep an empty host control. Exclude checkpoint tools. Scheduled dates and CPU are proxies for energy.

### Phase Handoff Criteria

Compare hidden pictures, frames, accessibility trees and actions at narrow, threshold and wide sizes across zoom. Keep keyboard focus, selection, scroll anchor, VoiceOver order, undo, drafts, live events and recording safety. No word, sample, channel, timestamp, speaker, note or saved state may disappear. Use generated fixtures and completion signals. Do not trade safety for time. Record failures, paired evidence and decisions in each phase. Keep the existing PerformanceBudget and WindowResize checks. Update affected design system pictures, README and lists together. Require `issues 0` and catalog, playbook and convention checks at `violations=0`. Validate strictly.
<!-- /ANCHOR:phase-map -->

<!-- ANCHOR:questions -->
## 4. OPEN QUESTIONS

Only the owner can judge actual displayed motion, held drags, inertial scroll, hardware input, speech from VoiceOver, installed launch and real capture feel. Live model, device and service duration remain open. No choice from the owner blocks the hidden work.

## RELATED DOCUMENTS

[Parent map](../spec.md) · [Analysis](reports/analysis.md) · [Earlier work](../154-less-work-per-click/spec.md)
<!-- /ANCHOR:questions -->
