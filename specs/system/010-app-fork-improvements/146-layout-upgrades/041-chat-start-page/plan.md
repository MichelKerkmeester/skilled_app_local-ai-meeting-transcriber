---
title: "Implementation Plan: Repair the Chat start page and its scope chooser"
description: "Draw the fault on the old code, then rebuild the start column, the chips and the chooser, then draw every state again."
trigger_phrases:
  - "chat start page plan"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/041-chat-start-page"
    last_updated_at: "2026-12-27T14:00:00Z"
    last_updated_by: "main-session"
    recent_action: "Planned the fault pictures and the repair"
    next_safe_action: "Draw the fault"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-upgrades"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Repair the Chat start page and its scope chooser

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift, SwiftUI, the tokens and parts of the design system |
| **Framework** | The Chat page of phase 020 and the panel of phase 021 on one coordinator |
| **Storage** | No stored shape changes |
| **Testing** | `ChatPageLayoutTests` and the picture run of `ScreenshotReferenceRenderTests` |

### Overview
Four steps in one session. The fault pictures come first on the old code. The repair then builds the start column in the page branch of the shared chat view, the wrapped chips, and the in-window chooser beside the sheet picker. The final run draws the four drawn states.

### Sizes from the drawing

The column stands at most 720 points wide. The chips stand on at most two lines. The chooser takes the height the window leaves under the scope row, less a margin, and its list takes what its search, tabs and foot leave.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [x] Problem statement clear and scope documented
- [x] The drawings `chat-1` to `chat-4` stand approved in the lane folder
- [x] The speed lane change in the shared view is read

### Definition of Done
- [ ] All acceptance criteria met or marked with their evidence
- [ ] `bash check.sh . 6` prints no FAIL and violations=0
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One shared chat view, one page branch for the start state. The start branch draws the column and hosts the chooser. The panel beside a meeting and the window keep their branches and their sheet picker, whose list height now follows the window.

### Key Components
- `ChatStartScopeRow` in the shared chat view: the trigger, the wrapped chips and the +N chip
- `MeetingChatScopeChooser` in the scope picker file: search, tabs, list, count and Clear over the resolved meeting choice
- Pure rules in the chat page file: the visible chip plan, the chooser height, and the start suggestions from the last meetings

### Data Flow
The chooser reads the scope, the folders, the meeting choices and the people by meeting the app state already holds. A toggle resolves to a stored scope and writes it through the coordinator draft or setter the surface already uses.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

### Step 1: Draw the fault
Add picture states with 300 invented meetings over 40 folders, read them at 100 and 150 percent, narrow and wide, with none, three and forty in scope, and write the cause in the live report.

### Step 2: Rebuild the start column
Centre one column of at most 720 points in the page branch with no turns: title, field with model and attach, scope row, four suggestions from the last meetings, and three last chats.

### Step 3: Rebuild the chooser
Stand the chooser inside the window under the scope row with a height from the window rule, its own scroll, search, the three tabs, the count and Clear. Cap the sheet picker list by the window on the surfaces that keep the sheet.

### Step 4: Draw and judge
Draw each drawn state at 100 percent, the first at 150 percent and at the smallest window. Open each picture beside its drawing and repair what differs.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Layer | What proves it |
|---|---|
| Pure rules | `ChatPageLayoutTests` covers the chip plan, the chooser height inside a window, the sheet height rule and the start page without meetings |
| Pictures | The lane picture run draws the fault first and every drawn state after the repair, each opened beside its drawing |
| Checkers | `bash check.sh . 6` in the lane folder prints no FAIL and violations=0 |

The suites compile in the lane build and do not run there, as code first says. Their run is the joined run of the main session.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Need |
|---|---|
| Phase 020-chat-page | The Chat page, its composer, its scope chips and its stored scope |
| Phase 021-chat-beside-a-meeting | The panel beside a meeting on the same parts, whose look stands |
| The speed lane in `layout-speed` | Its folded composer focus repair in the shared chat view keeps working |

| Risk | Mitigation |
|---|---|
| The panel beside a meeting picks up the start column | The branch keys on the page surface with no turns and its picture stands beside the panel picture |
| A present function leaves with the scope cards | The report lists every present function and where it stands after the repair |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Revert the phase commits on the branch. No stored shape changes, so stored chats and scopes of today open on the code before the phase with no migration.
<!-- /ANCHOR:rollback -->
