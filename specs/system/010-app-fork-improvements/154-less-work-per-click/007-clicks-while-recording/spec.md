---
title: "Feature Specification: Keep clicks responsive while recording"
description: "A click can coincide with incoming words. It must never cost a word or make a caption late."
trigger_phrases:
  - "clicks while recording spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Keep clicks responsive while recording

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-28 |
| **Branch** | `layout-astra` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements/154-less-work-per-click |
| **Phase** | 7 of 8 |
| **Predecessor** | 006-scrolling-and-long-chats |
| **Successor** | 008-work-at-rest |
| **Handoff Criteria** | Record the decision and the evidence for every check. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After the combined gate and 005 decision, compare all ten actions with and without synthetic callbacks. Open only when callback cost beyond spread causes a goal miss. Separate meter, sidebar and audio queue costs. May overlap 006. Finish before 008. See [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
A click can coincide with incoming words. It must never cost a word or make a caption late.

### Purpose
Keep clicks responsive while recording.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**29 December change.** Account for two producers, the larger audio reserves and the actual persistence and shutdown order. A microphone handoff after a long worker hold can turn up to about 4 s of captured speech into silence ([155 analysis](../../155-faster-second-round/reports/analysis.md#new-faults-since-28-december)). That repair comes first. Nothing here may lengthen a worker hold.

**Proven.** K has 0.3 M instructions per second on paused playback. It exercises no active capture. The Release fixture has no audio (speed-walk.swift:358–359).

```text
$ sed -n '11246p' app/native/sources/native-app/controller.swift
                            try self.dictationStore.appendLiveTranscriptCheckpoints(meetingID: meetingID, entries: entries)
```

**Source at 5c8ea36bc.** meeting-session.swift:1905–1919,2013–2032 calls back from separate tasks. controller.swift:11214–11259 checks generation, formats, appends synchronously and continues after logging a write error. Lines 11261–11325 handle speakers, pauses and ownership. ../transcriber-core/dictation-store.swift:4852–4906 opens and writes per nonempty batch. Verify before final persistence (controller.swift:12543–12552), cleanup (12625) and owner clearing (2590–2605).

**Needs measurement.** AudioQueue now allows 128 pending buffers (audio-queue-input-recorder.swift:32–34,424–443). The engine requests about four seconds (streaming-mic-recorder.swift:144–149). Neither proves delivery under every stall. Keep the five-second writer lead (meeting-recording-writer.swift:142). **Estimate** 10–30% on loaded misses only, 16–24 hours, high risk.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Move checkpoint writes off main. Check ordered intake, guarded publication, Stop, recovery and failures.

### Out of Scope
Leave refresh and calendar sections to 005 and 008. Do not change audio capture, transcription models, schema or recovery format.

### Files to Change
controller.swift callbacks and shutdown, meeting-session.swift delivery completion only, new live-transcript-worker.swift and new RecordingClicks tests.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/controller.swift
app/native/sources/native-app/meeting-session.swift
app/scripts/speed/run.sh
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | RecordingClicks.order: Feed 1,000 synthetic chunks. Require zero main-actor checkpoint writes. Assert exact expected nonblank segment, word, checkpoint and caption sequences with zero omissions, duplicates or cross-session lines. |
| REQ-002 | RecordingClicks.deadlines: Compare callback to committed read, word and caption per input against the paired reference. Require no late output, no new backlog on Stop, identical recovery prefixes and uninterrupted captions on write failure. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | At least 10% lower targeted loaded p95. Run all ten actions with chunks at the same boundaries and again unloaded. Any single missing, reordered or later output vetoes the change even if averages improve. Inconclusive timing also blocks acceptance. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. Pass the count checks and the shared preservation checks. Apply REQ-003 outside baseline spread.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Reentrancy, storage failure or shutdown races. See [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
Record p95 and worst.

### Security
Use the isolated fixture in the parent.

### Reliability
Preserve the [shared guarantees](../spec.md#shared-gates) on every path.
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

Inject out-of-order task arrival and cancellation at each await. Compare against the input oracle as well as the old path so an existing loss cannot pass.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

16–24 hours, high risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

No owner decision. Use the measured gate.
<!-- /ANCHOR:questions -->
