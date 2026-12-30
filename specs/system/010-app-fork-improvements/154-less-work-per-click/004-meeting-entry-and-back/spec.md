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
| **Status** | In Progress |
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

After the combined gate, open entry only above 50 ms first layout or 100 ms ready, or Back above 50 ms p95, with matching work in that interval. Treat middle, longest, long notes and Back separately. May overlap 003 and 005. See [shared gates](../spec.md#shared-gates).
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

**29 December change.** Reuse the joined search and browser caches, preserve colour and undo, and separate scroll movement from duplicate frame work.

**Proven.** Width §3 candidate ready p95 was 64.0/69.9 ms for middle, 62.0/65.9 for longest and 64.3/66.0 for Back. K measured 712.9 and 778.3 M instructions per open and 933.1 M on Back. No transcript builds on those notes opens. This counter does not rule out rail parsing. Back reset opens a meeting (speed-walk.swift:540–544). Its profile cannot assign the editor to Back.

```text
$ sed -n '2107p' app/native/sources/native-app/notes-block-editor.swift
        manager.ensureLayout(for: manager.documentRange)
```

**Source at 5c8ea36bc.** meetings-view.swift:545–563,579–622 retains BrowserSearch and FoldersContentCacheBox, swaps document and browser and clears reading memory on entry. controller.swift:1638–1645,7567–7573 can read outside the loaded 200. meeting-detail-view.swift:674–675,5354–5419 keys by lengths or counts, reads thread, names and prints, derives chapters and siblings. It already rejects cancelled or wrong-ID completion. Related SQL already runs off main after attendance (controller.swift:8840–8846).

**Likely.** notes-block-editor.swift:2108–2147 walks every fragment. Lines 1295–1313 deliberately recompute visible coordinates after scrolling. The longest fixture has long transcript and short notes (speed-walk.swift:348–359). **Estimate** 5–20% on affected intervals, 20–32 hours, high risk.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Count mounts separately from bodies. Test rail reads, editor frames and offset restoration independently.

### Out of Scope
Leave controller.swift to 005 and any results container trial to 006. Serialize the anchor with 006 and 155 width work.

### Files to Change
meeting-detail-view.swift, notes-block-editor.swift, new meeting-context-worker.swift and browser-presentation.swift, meetings-view.swift and folders-page.swift for the anchor only and new MeetingEntry tests.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meeting-detail-view.swift
app/native/sources/native-app/notes-block-editor.swift
app/native/sources/native-app/meetings-view.swift
app/native/sources/native-app/folders-page.swift
app/scripts/speed/run.sh
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | MeetingEntry.rail: Open then replace notes with equal-length text and switch meetings during reads. Require zero synchronous rail store reads on main and zero stale chapters. |
| REQ-002 | MeetingEntry.frames: With unchanged text, origin and scroll, request identical frames twice. Require one full pass. Invalidate for changed width, font or block layout. Require correct moved frames on scroll. |
| REQ-003 | MeetingEntry.back: Return to a scrolled folder. Require at most one browser mount per return, no anchor drift and no extra mount on rail completion. Test explicit reveals separately. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-004 | At least 12% lower p95 on each targeted entry or Back interval. Check first layout, usable editor, current rail and restored interactive rows individually. Reject any later result. |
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
Record p95 and worst.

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

No owner decision. Use the measured gate.
<!-- /ANCHOR:questions -->
