---
title: "Acceptance Criteria: Find speakers sooner after Stop"
description: "Evidence for speaker lookup."
trigger_phrases:
  - "speaker lookup acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Find speakers sooner after Stop

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/155-faster-second-round/008-speaker-lookup`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given two hours of synthetic speech times, when SpeakerCost.sparse runs, then the transcript and speaker sequence equal the reference. | Comparison trace and byte oracle | Unmet | - | - |
| AC-002 | REQ-002 | Given sparse and overlapping imported turns, when SpeakerCost.imported runs, then no words, offsets or labels change. | Import oracle and counters | Unmet | - | - |
| AC-003 | REQ-003 | Given a deterministic summary substitute, when stop-local runs, then every earlier milestone is on time. | run.sh stage log | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
