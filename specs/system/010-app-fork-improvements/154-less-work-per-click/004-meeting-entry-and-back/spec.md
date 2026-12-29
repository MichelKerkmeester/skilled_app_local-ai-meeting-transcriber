---
title: "Feature Specification: Open a meeting and return to the same place"
description: "Opening notes can stall. Back should return to the exact row the owner left."
trigger_phrases:
  - "meeting entry and back spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Open a meeting and return to the same place

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Planned |
| **Created** | 2026-12-28 |
| **Branch** | `layout-astra` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements/154-less-work-per-click |
| **Phase** | 4 of 8 |
| **Predecessor** | 003-chat-and-page-bar-measuring |
| **Successor** | 005-launch-and-refresh |
| **Handoff Criteria** | Record the decision and the evidence for every check. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After the parent timing gate and 002, open only for entry above 100 ms or Back above 50 ms p95 with matching work inside that action. Cancel passing paths. Can overlap 003 and 005. See [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Opening notes can stall. Back should return to the exact row the owner left.

### Purpose
Open a meeting and return to the same place.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** Marks, before repairs, in ms (median/p95/worst unless labelled). Meeting 82.2/112.8/139.5, longest 79.3/95.2/108.9, Back 92.5/136.8/143.0. Pace §1 counts three page bodies and 38 tree row bodies on Back. These are not mount counts.

```text
$ sed -n '14,17p' specs/system/010-app-fork-improvements/151-speed-and-memory/reports/speed.md
| back to the list | 50.0 | 92.5 | 136.8 | 143.0 | 14 | 20 | 21 | 136.7 | 86.8 |
| open a folder | 50.0 | 52.6 | 70.4 | 91.2 | 8 | 11 | 14 | 70.4 | 20.4 |
| open a meeting | 100.0 | 82.2 | 112.8 | 139.5 | 12 | 17 | 21 | 112.8 | 62.8 |
| open the longest meeting | 100.0 | 79.3 | 95.2 | 108.9 | 12 | 14 | 16 | 95.2 | 45.2 |
```

**Estimate.** 10–25% for entry and Back, 5–20% for longest. 20–32 hours, high risk.

**Source check at 7aeab0ac7.** meetings-view.swift:530–591 switches documents and browser. meeting-detail-view.swift:673 uses note length and folder count. Lines 5330–5395 read threads, names and voiceprints, parse speakers, derive chapters and sort siblings. controller.swift:9032–9038 already waits for attendees and runs related SQL off main. notes-block-editor.swift:1289–1293,2055–2067 requests whole-document layout. Marks §3 includes opening during Back reset. Actual Back cost needs separate timing.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Fail rail and frames. Count mounts separately from bodies. Move reads and replace length keys. Guard identical editor passes and verify undo. Attach one browser model and restore offsets.

### Out of Scope
Leave controller.swift to 005 and folder results to 006. Reuse the search owner.

### Files to Change
meeting-detail-view.swift, notes-block-editor.swift, new meeting-context-worker.swift and browser-presentation.swift, meetings-view.swift after 002 and new MeetingEntry tests.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meeting-detail-view.swift
app/native/sources/native-app/notes-block-editor.swift
app/native/sources/native-app/meetings-view.swift
app/scripts/speed/run.sh
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | MeetingEntry.rail — Open then replace notes with equal-length text and switch meetings during reads. Require zero synchronous rail store reads on main and zero stale chapters. |
| REQ-002 | MeetingEntry.frames — Request identical frames twice. Require one full pass and another after a width or font change. |
| REQ-003 | MeetingEntry.back — Repeat entry and Back from a scrolled folder. Require one browser mount per return and zero anchor drift or extra mounts on rail completion. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-004 | At least 12% lower p95 on each targeted entry or Back interval. End on usable editor and rail or restored interactive rows. Record editor, rail and restoration separately. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. Pass the count checks and the shared preservation checks. Apply REQ-004 outside baseline spread.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Stale rail, broken caret or jumping list. See [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
Use REQ-004 and record the worst sample as well as p95.

### Security
Use the isolated fixture in the parent.

### Reliability
Preserve the [shared guarantees](../spec.md#shared-gates) on every path.
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

Check citations, attendance, deleted targets, Chat return, unsaved edits, undo and selection after rapid navigation.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

20–32 hours, high risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Needs measurement. How much of the apparent return cost belongs to opening the document? The measured gate decides.
<!-- /ANCHOR:questions -->
