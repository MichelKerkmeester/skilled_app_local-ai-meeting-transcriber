---
title: "Feature Specification: Find speakers sooner after Stop"
description: "After Stop, a long conversation can spend time matching every turn against every speaker interval before the summary can start."
trigger_phrases:
  - "speaker lookup spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Find speakers sooner after Stop

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-29 |
| **Branch** | `layout-speed2` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements/155-faster-second-round |
| **Phase** | 8 of 10 |
| **Predecessor** | 007-coloured-text |
| **Successor** | 009-import-preview |
| **Handoff Criteria** | Keep only with byte-identical input and a faster local path to finished notes. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After 001, measure from Stop through saved notes. Open only when speaker matching takes ≥10% of local post-capture time in a multi-speaker case. See the [common rules and sources](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
After Stop, a long conversation can spend time matching every turn against every speaker interval before the summary can start.

### Purpose
Reduce local speaker lookup work while keeping exactly the same transcript and summary input.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** Memory §6 verified a 12-second fallback example using five-second windows and 0.4 s overlap. It did not time Stop. speaker-attribution.swift:45–84 scans each interval and can scan again for a gap. For 3,600 turns and 3,600 intervals one full pass per turn means 12,960,000 comparisons by calculation.

```text
$ sed -n '56p' app/native/sources/native-app/speaker-attribution.swift
        for diarSeg in diarizationSegments {
```

**Proven.** transcript-reconciler.swift:56–61,203–235 resolves mic turns and possible merges. transcript-formatter.swift:36–65,269–297 looks up speakers again. Single-voice shortcuts and missing diarization bypass work. meeting-session.swift:1615–1638 does this before title and summary (1641–1709). **Needs measurement** whether recognition, diarization or generation dominates.

**Estimate.** 25–125 ms less local work per qualifying long Stop. No prediction for model or service time.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
A short-lived interval lookup per route per pass. Compare conservative import attribution separately.

### Out of Scope
No model, chunk, bleed, capture, checkpoint or summary-policy changes. 154/007 owns callback persistence.

### Files to Change
speaker-attribution.swift, transcript-reconciler.swift, transcript-formatter.swift, new SpeedSpeakerLookup and SpeakerCost tests.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/speaker-attribution.swift
app/native/sources/native-app/transcript-reconciler.swift
app/native/sources/native-app/transcript-formatter.swift
app/native/sources/native-app/meeting-session.swift
app/native/sources/native-app/audio-file-import-controller.swift
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | SpeakerCost.sparse: For 3,600 consecutive two-second intervals and matching turns, alternating speakers, allow ≤50 range comparisons per query on average including index construction. |
| REQ-002 | SpeakerCost.imported: Apply the same sparse case to conservative import. Require ≤50 comparisons per query and exact mixed and unknown labels on boundary cases. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | stop-local: Require ≥10% and ≥20 ms lower local Stop-to-saved-summary p95. Keep import lookup separately only at ≥10% lower completed format p95. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. A changed speaker, boundary, word, timestamp or prompt disqualifies the change.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Rounding and addition order can change a tie. Nested intervals defeat a simple start-only search. See [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
Include construction time and peak memory. Discard lookup storage after the pass.

### Security
Generated segments, an in-memory summary substitute and an isolated store only.

### Reliability
Keep pauses, partial recovery, discard, retention, resume, manual edits and disabled summaries.
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

Out-of-order starts, equal overlaps, repeated speaker, long enclosing interval, two-second nearest tie, empty input, single speaker and tiny turns.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Estimate 2 days, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Choose a conservative candidate filter because speaker decisions affect saved words.
<!-- /ANCHOR:questions -->
