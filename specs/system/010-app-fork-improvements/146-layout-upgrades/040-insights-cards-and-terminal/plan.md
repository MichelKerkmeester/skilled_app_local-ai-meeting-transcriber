---
title: "Implementation Plan: Phase 40: insights cards panel and Terminal row"
description: "Add the panel as a private part of Insights. Keep the Terminal page change small."
trigger_phrases:
  - "insights cards panel plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS |
| **Framework** | The design system of the app |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
`InsightsCardEditing` gains a pure grouping and filter rule and a panel view. `InsightsView` hosts the panel over its page and keeps the menu trigger for the Actions panel. The thumbnail views live in `insights-view.swift` beside the cards they picture. The Terminal policy returns true for the row in every mode. The Terminal page draws its private face with the shared empty state.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Reused parts
- `SettingsSectionHeading` for group headings
- `TranscriberSearchField` for the panel search
- `TranscriberSwitchStyle` through a toggle for the row switch
- `TranscriberOverlayDismissLayer` for shade clicks and Escape
- `TranscriberMenuIconLabel` for the transparent close button
- `TranscriberEmptyState` for no search match and for the Terminal private face
- `TranscriberSparkline` and the chart colours for card pictures

### Key Components
- **Panel groups**: a pure rule lists the real cards in groups and filters by the search text
- **Panel view**: header and search and scrolling groups in a fixed right column
- **Panel row**: thumbnail and two lines and a switch in one button
- **Terminal private face**: icon and title and line and two buttons
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Panel filter and Undo after a switch | `InsightsCardLayoutTests` |
| Unit | Row with Privacy on and no shell start | `AgentTerminalGuardrailTests` |
| Visual | Panel open and searched and Terminal private | Screenshot shots through `lane.sh` |

Tests do not run in a phase run. The joined version runs them once.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
The drawing stands and the packet names the files and reused parts.

### Definition of Done
The panel and Terminal face are joined, the tests pass on the joined version and the pictures match the drawings.
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Add the panel groups and filter, the panel view and card pictures
2. Keep the Terminal row and draw its private face
3. Add tests, draw the states and update the documents
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Design system heading, field, switch and empty state parts | Internal | Joined | The panel and private face wait |
| Joined dashboard shell | Internal | Joined | The panel host waits |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Revert the commits of the phase. No meeting, recording or setting is deleted by the rollback.
<!-- /ANCHOR:rollback -->
