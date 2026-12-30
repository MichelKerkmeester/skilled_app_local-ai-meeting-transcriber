---
title: "Feature Specification: Edit a coloured line in one pass"
description: "One more letter in a densely coloured paragraph can make the editor revisit every mark for every piece of text."
trigger_phrases:
  - "coloured text spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Edit a coloured line in one pass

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
| **Phase** | 7 of 10 |
| **Predecessor** | 006-chat-validation |
| **Successor** | 008-speaker-lookup |
| **Handoff Criteria** | Keep only with identical runs, saved text, selection and undo. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After 001, open only if span mapping costs ≥10% of committed edit time and dense lines miss 16.7 ms p95. Cancel if parsing or publication dominates instead. See the [common rules and sources](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
One more letter in a densely coloured paragraph can make the editor revisit every mark for every piece of text.

### Purpose
Keep exact inline styles with work proportional to the marked runs in the edited block.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** K:24–32 gives 712.9 and 778.3 M per open. The 140,000 characters in speed-walk.swift:348–357 are transcript text. Its notes have only a few lines. No edit latency has been measured.

```text
$ sed -n '2276p' app/native/sources/native-app/notes-block-document.swift
            for span in mappedSpans where span.contentRange.location < end && span.contentRange.location + span.contentRange.length > start {
```

**Proven.** notes-block-page.swift:594–610,633–647 preserves unchanged blocks. notes-block-document.swift:2216–2219,2235–2284 builds sorted boundaries and scans all mapped spans for each interval. For 512 contiguous alternating marked runs surviving an interior insertion, 512 × 512 gives 262,144 predicate visits by calculation. The ordered input comes from derivedSpans at 2296–2308. This loop predates the new palette.

**Estimate.** 2–6 ms per qualifying dense edit. Little expected on ordinary plain lines.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
The ordered, non-overlapping run reconstruction in NotesInlineContent only.

### Out of Scope
Leave 154/004 entry, scrolling and text layout alone. No undo policy, colour menu, CLI merge or transcript changes.

### Files to Change
notes-block-document.swift, new InlineCost tests and SpeedInlineEdit.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/notes-block-document.swift
app/native/sources/native-app/notes-block-page.swift
app/native/sources/native-app/notes-block-editor.swift
app/native/tests/transcriber-tests/notes-text-color-tests.swift
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | InlineCost.linear: Insert inside a run for 64, 256 and 512 contiguous marked runs. Allow at most four range examinations per input run plus two. No fallback on ordinary edits. |
| REQ-002 | InlineCost.gaps: Replace a range in 512 separated spans. Require zero global boundary sorts on the ordered path. Include an intentionally overlapping input. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | inline-edit: Require ≥15% lower committed edit to styled draw and publication p95 on the dense fixture. No later plain edit or undo. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. A linear fast path preserves every stored character, including unknown colour names.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Dropping unmarked gaps or coalescing equal adjacent styles can move anchors or change Markdown. See [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
Separate remapping from parsing, serialisation and layout.

### Security
Compare invented Markdown in memory. Report only mismatch counts.

### Reliability
Preserve marked-text composition, focus, selection, caret visibility and one undo group per existing action.
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

UTF-16 pairs, combining marks, bidirectional text, adjacent links, newlines, crossed runs, unknown colours, deletion to empty and replace-all.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Estimate 1 day, low risk with an exact oracle.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Use the current mapper on unexpected overlap. The original precedence rules are safer than guessing.
<!-- /ANCHOR:questions -->
