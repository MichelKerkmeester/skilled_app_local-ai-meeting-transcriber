---
title: "Acceptance Criteria: Measure Chat and page bars once"
description: "Evidence for chat and page bar measuring."
trigger_phrases:
  - "chat and page bar measuring acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Measure Chat and page bars once

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/154-less-work-per-click/003-chat-and-page-bar-measuring`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given matched proposals, when BarMeasure.pair sizes and places, then each child receives each distinct proposal once and wrapping stays exact. | BarMeasure.pair counters | Unmet | - | - |
| AC-002 | REQ-002 | Given one new count, when BarMeasure.counts publishes, then only its row updates with current help and VoiceOver text. | BarMeasure.counts counters | Unmet | - | - |
| AC-003 | REQ-003 | Given a missed Chat target, when paired readings finish, then its p95 falls ≥10% with no later controls, focus or counts. | run.sh comparison and readiness log | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
