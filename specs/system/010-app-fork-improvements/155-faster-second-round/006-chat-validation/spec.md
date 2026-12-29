---
title: "Feature Specification: Validate Chat without decoding the conversation twice"
description: "Opening a long conversation or showing its next progress update reads all its answers twice."
trigger_phrases:
  - "chat validation spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Validate Chat without decoding the conversation twice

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
| **Parent Packet** | system/010-app-fork-improvements/155-faster-second-round |
| **Phase** | 6 of 10 |
| **Predecessor** | 005-waveform-read |
| **Successor** | 007-coloured-text |
| **Handoff Criteria** | Keep only paths that improve and still suppress invalid answers immediately. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After 001, measure selection and streamed progress separately. Open each only if repeated decoding takes at least 10% of its usable interval. See the [common rules and sources](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Opening a long conversation or showing its next progress update reads all its answers twice.

### Purpose
Use one current read in each file-free operation. Preserve every source check.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** Long Chat went from 373.8 M in 57 to 291.4 M in Long Chat and 296.6 M in K:68 against 320 M. The earlier picture comparison covered 26 images. Selection already redraws only the changed row. The count through flush cannot isolate the later history read.

```text
$ sed -n '92p' app/native/sources/native-app/meeting-chat-coordinator.swift
        let turns = try store.turns(sessionID: sessionID)
```

**Proven.** meeting-chat-coordinator.swift:91–105,116–122,301–309 calls turns to find file sources, then calls it again for a surviving session or pending attempt. core/meeting-chat-store.swift:96–99 decodes every body in ordinal order. Forty file-free turns imply 80 full decodes per such call. Invalidation already skips empty sets (240–242). The source-version shortcut follows both reads. Lines 1210–1225 in the coordinator validate every progress summary and store the final answer separately.

**Estimate.** 8–20 ms per qualifying open. About half the full-turn decodes on file-free progress. Stream time needs measurement.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Worker history selection and progress validation for a single current operation.

### Out of Scope
Leave synchronous deletion reload, narrowing control sizes, count publication and scrolling untouched. The latter view work stays in 154/003,006.

### Files to Change
meeting-chat-coordinator.swift in MeetingChatWorker, new SpeedChatRead and ChatRead tests. Use test-only counting at the existing turn reader if needed.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meeting-chat-coordinator.swift
app/native/sources/transcriber-core/meeting-chat-store.swift
app/native/sources/transcriber-core/meeting-chat-models.swift
app/native/tests/transcriber-tests/chat-attachment-tests.swift
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | ChatRead.history: Select a saved 40-turn file-free session. Require one ordered read and 40 decoded turns. Switch selection before publication. |
| REQ-002 | ChatRead.progress: Send 20 progress updates for 40 total turns, last pending. Require at most 800 full decodes, 20 attempt checks and 20 source-version checks. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | chat-read: Require ≥10% lower preregistered p95 for selection to laid-out final turn or progress callback to drawn valid text. Judge each independently. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. No additional retained bodies after switching and no lost update or draft.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Reusing data across requests or before file invalidation can reveal a deleted answer. See [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
Count full decodes, bytes, statements and first to last update.

### Security
Keep private-mode routing and attachment validation. Inject progress without a backend.

### Reliability
Preserve selection, anchors, drafts, quote, undo, citations, tools and spoken status.
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

Legacy fileAttachments, empty dependencies, inherited files, changed bookmark, failed read, retry, source deletion and private-mode switch.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Estimate 1½ days, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Prefer a local variable over a cross-request cache. Every update needs fresh authority.
<!-- /ANCHOR:questions -->
