---
title: "Feature Specification: Give each import preview one cancellable reader"
description: "Cancel can close Import while the Mac continues to unpack a large export. A new preview can compete with the old one."
trigger_phrases:
  - "import preview spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Give each import preview one cancellable reader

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
| **Phase** | 9 of 10 |
| **Predecessor** | 008-speaker-lookup |
| **Successor** | 010-paused-clocks |
| **Handoff Criteria** | Keep only with lower discarded work, an equally prompt preview and unchanged imports. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After 001, reproduce a cancelled read and count main-thread queries on a mixed preview. See the [common rules and sources](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Cancel can close Import while the Mac continues to unpack a large export. A new preview can compete with the old one.

### Purpose
Release abandoned work promptly and keep preview queries off the main thread.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** Granola has a 50 MiB limit, 10,000 meetings and 64 KiB extraction blocks (core/granola-import.swift:40–54,84–98). Cancel at import-meetings-view.swift:461–468,479–483 cancels the outer task. The read at 551–564 runs independently. Its first outer check is after the preview returns (515–519). **Needs measurement.** Neither 57 nor K times import.

```text
$ sed -n '556p' app/native/sources/native-app/import-meetings-view.swift
            result.granola = try await Task.detached(priority: .userInitiated) {
```

**Proven.** The worker can finish and query old IDs after dismissal. controller.swift:1620–1622,19610–19612 reads both ID sets on the main actor for mixed input (core/dictation-store.swift:8741–8769,9007–9023). Text already forwards cancellation between files (core/file-import-reader.swift:41–85,170–192). A single long cue file still parses in one call.

**Estimate.** 30–120 ms less main-thread work on a large preview. A cancellation early in a large ZIP may spare 0.1–0.5 s of wasted work.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Preview lifetime, read-only snapshot placement and cancellation during long inputs.

### Out of Scope
Leave storage, identities, file limits and warnings to 153. Audio import attribution belongs to 008. Leave selection counts alone unless a profile warrants separate work.

### Files to Change
import-meetings-view.swift, two preview methods in controller.swift, core/granola-import.swift, core/file-import-reader.swift, core/file-import.swift, new ImportPreviewReader and ImportCost tests.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/import-meetings-view.swift
app/native/sources/native-app/controller.swift
app/native/sources/transcriber-core/granola-import.swift
app/native/sources/transcriber-core/file-import-reader.swift
app/native/sources/transcriber-core/file-import.swift
app/native/sources/transcriber-core/dictation-store.swift
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | ImportCost.cancel: Cancel on first ZIP block or cue group. Allow ≤1 more block or group, zero new queries, publications, errors or writes. |
| REQ-002 | ImportCost.snapshot: Require zero preview SQL statements on main and exact skip sets for 10,000 prior identities. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | import-preview: Require ≥80% less post-cancel CPU for early ZIP cancellation. Keep query relocation at ≥20% and ≥10 ms lower main busy time p95. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. The next preview starts immediately and produces exactly the original result.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

A caught cancellation may become a corrupt-file warning. A stale completion can clear the new busy state. See [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
Bound bytes and keep one active job per preview. Count peak memory and open resources.

### Security
Generated archives, captions and identities. No path, cell, transcript or title in logs.

### Reliability
Preserve scope release, input order, corrupt-file handling, title and date edits, duplicate warnings and partial-success messages.
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

Multiline CSV with one huge field, invalid ZIP, paired files, encoding fallback, concurrent sync, cancellation during a system read and a second selection.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Estimate 2 days, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Choose cooperative cancellation. An in-progress system read can finish before the next check.
<!-- /ANCHOR:questions -->
