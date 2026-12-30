---
title: "Feature Specification: Keep width changes in the Meetings layout"
description: "A divider can trail the hand even when no meeting row changes."
trigger_phrases:
  - "meetings shell spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Keep width changes in the Meetings layout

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
| **Phase** | 3 of 10 |
| **Predecessor** | 002-global-search |
| **Successor** | 004-search-index-writes |
| **Handoff Criteria** | Keep each qualifying reduction separately. Report how far each path remains from one frame. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After 001, open only if corrected steps miss one interval and counters show repeated decisions. Cancel any part that does no measurable work. See the [common rules and sources](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
A divider can trail the hand even when no meeting row changes.

### Purpose
Spend each step placing the page. Keep unchanged library and week decisions outside geometry.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** Width §2 cut 772/760 unchanged row bodies and 280 day bodies per 40 steps to zero. Yet runs/joined/joined-width-suites3/tests-0.log:57–58 counts one page, context, timeline and header per step. Width §3 drag medians were 15.0/17.7 ms and p95 17.8/25.6 against 8.33 at 120 Hz. Resize p95 was 17.1/25.9. These precede 001.

```text
$ sed -n '728p' app/native/sources/native-app/folders-page.swift
        let context = makeFoldersContext(width: width)
```

**Proven.** folders-page.swift:718–740,1158–1268 constructs input even on a content hit. For another week it filters busyDays. Lines 1382–1396 pass exact width into equality. meetings-week-view.swift:151–173,211–219,323–375 filters days repeatedly and describes three header choices. **Likely** repeated decisions cost time. ViewThatFits can stop early. There is no proof it lays out three alternatives per step.

**Estimate.** 2–4 ms per slow step. That alone would leave a gap.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Width-independent Meetings page inputs, the week shell, fitting requests and picker lifetime.

### Out of Scope
Keep 154's prepared rows, search, day bodies, Chat and page bars intact. No Calendar page changes for 152.

### Files to Change
folders-page.swift through the week strip, meetings-week-view.swift, new SpeedMeetingsShell and ShellCost tests.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/folders-page.swift
app/native/sources/native-app/meetings-week-view.swift
app/native/sources/native-app/meetings-week.swift
app/native/tests/transcriber-tests/width-steps-tests.swift
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | ShellCost.width: Warm a past week. Over 40 stable steps per path require zero input builds, busy-day scans and unchanged header body calls. Verify 40 exact placements. |
| REQ-002 | ShellCost.days: For a new week with gaps require one visible-day projection per semantic change and zero per width change. Repeat with the picker open. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | meetings-shell: Require ≥15% lower ready p95 on the declared failing path. Test drag and resize separately. No worse missed intervals on the other. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. Original WidthSteps checks stay green. A quiet leaf count alone cannot pass.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Equality can retain stale action closures. Fluid zoom changes real text sizes. See [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
Split input equality, header body, proposed sizes, placement and flush.

### Security
Use invented cards. Never post events to the window server.

### Reliability
Preserve week choice, live Join and Stop, overlay order, focus, shortcuts and spoken hidden count.
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

All empty keeps seven days. Try one day, overflow only, a changed start of week, midnight, text contrast and an open preview.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Estimate 2 days, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Keep native fitting so localisation still decides which words fit.
<!-- /ANCHOR:questions -->
