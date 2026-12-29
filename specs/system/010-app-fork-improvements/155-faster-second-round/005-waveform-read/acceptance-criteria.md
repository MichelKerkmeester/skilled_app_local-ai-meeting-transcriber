---
title: "Acceptance Criteria: Read a long waveform without blocking the next one"
description: "Evidence for waveform read."
trigger_phrases:
  - "waveform read acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Read a long waveform without blocking the next one

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/155-faster-second-round/005-waveform-read`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given mono and stereo files, when WaveRead.buffer runs, then the last impulse survives normalisation. | Allocation counter and peak oracle | Unmet | - | - |
| AC-002 | REQ-002 | Given a held block and waiting reader, when WaveRead.leave runs, then B finishes and every hold outlives its read. | Reader log and cache audit | Unmet | - | - |
| AC-003 | REQ-003 | Given a synthetic hour followed by a short file, when wave-switch runs, then the second player has controls, position and correct peaks. | run.sh paired path switches | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
