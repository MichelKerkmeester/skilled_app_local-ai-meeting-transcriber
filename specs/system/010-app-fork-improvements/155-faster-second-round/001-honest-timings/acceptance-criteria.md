---
title: "Acceptance Criteria: Prove a gain on a busy Mac"
description: "Evidence for honest timings."
trigger_phrases:
  - "honest timings acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Prove a gain on a busy Mac

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/155-faster-second-round/001-honest-timings`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a 360 pt sidebar, when SpeedProof.units runs, then it ends at 340 pt before release, within half a device pixel. | Geometry, write and step logs | Unmet | - | - |
| AC-002 | REQ-002 | Given stale IDs and a changed count, when SpeedProof.receipt runs, then no stale generation passes and no counter is constant. | Hidden fixture assertions | Unmet | - | - |
| AC-003 | REQ-003 | Given a fixed seed and a 10% gate, when SpeedProof.compare runs, then only the supported gain qualifies. | Saved replay inputs and decisions | Unmet | - | - |
| AC-004 | REQ-004 | Given two matched control series, when proof-control runs, then the harness rejects noise and stays within cost. | run.sh pair and compare | Unmet | - | - |
| AC-005 | Simpler method | Given one build as A and as B, when `run.sh pair` runs three rounds, then it shows no difference on instructions and milliseconds. | `L/live/spd1/aa-meet`, `L/live/spd1/aa-chat` | Met | - | 2026-12-29 |
| AC-006 | Simpler method | Given B with a planted slowdown, when `run.sh pair` runs three rounds, then every round finds B dearer than the largest control gap. | `L/live/spd1/plant-meet`, `L/live/spd1/plant20-meet` (5%) | Met | - | 2026-12-29 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 to AC-004 describe the thorough method, which is not built. The owner asked for less engineering in tests. AC-005 and AC-006 prove the simpler method that replaces it. See the [implementation summary](implementation-summary.md#left-out).
<!-- /ANCHOR:closure -->
