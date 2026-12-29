---
title: "Implementation Summary"
description: "The Cards panel and the Terminal row are built and drawn. Tests have not run."
trigger_phrases:
  - "insights cards panel implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/040-insights-cards-and-terminal"
    last_updated_at: "2026-12-28T07:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Drawing review and operator try stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-insights"
      parent_session_id: null
    completion_pct: 57
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- SPECKIT_LEVEL: 2 -->

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 040-insights-cards-and-terminal |
| **Completed** | Built and joined. The panel pictures, the drawing review and the operator try stay open |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The Cards panel from the right over the Insights page. The panel lists the real cards in groups with a picture and a switch per card. A search narrows the list. Undo and Redo and Reset stand in the header. The Actions panel keeps every row of `menuSections`.

The Terminal row always stands in the side nav. With Privacy on the Terminal page shows why no shell runs and offers Turn Privacy off through the setting path and Open Privacy settings.

The speed lane plan cache for the card flow layout and its layout report guard stand in this branch so the panel sits on them.

### Second round repairs

- The branch `join-1225` stands merged. Its joined dashboard shell carries the panel in the whole window.
- Group headings and card names share the 13 point semibold style. The heading draws in capitals and gray. VoiceOver reads the sentence case words.
- Title and search and headings and rows share one left edge at 20 points and one right edge at 20 points. The panel title takes the headline style.
- The shade behind the panel takes the shared panel scrim at 0.30. The page behind stays readable.
- A faced search field holds its clear button inside its face. The panel search draws a plain cross inside the box and the box keeps its width.
- A narrow column gives the panel the whole column when less than 120 points would stand beside it. No sliver of cut words remains.
- The line thumbnail keeps the inset of the other thumbnails. A shorter plot stands 6 points in from the top and bottom edges.
- The quiet link under Turn Privacy off is smaller and dimmer and stands close under the button. It is named Open Mistral settings after the group the person sees.
- Open Mistral settings lands on the Privacy mode row itself. The row carries its own anchor in the Mistral group of the Dictation pane.

### Choices taken where the spec left room

- Groups follow the nature of the real cards. Activity and Breakdowns and People and More.
- The header Reset word follows the drawing. The Actions panel keeps Reset layout.
- Open Mistral settings opens the Dictation settings pane at the Privacy mode row. The Privacy pane holds macOS permissions and no Privacy mode control.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Built on its own lane in two rounds. The pictures of the panel and Terminal face stand in `live/insights/round-2/` and the design system page. The joined run joined-36 holds the tests.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Build through `lane.sh` | Round 3 and round 4 print RESULT PASSED with build exit 0. Round 4 drew the repaired states |
| Swift tests | Not run. Code first. The joined version runs them once |
| Pictures | `live/insights/round-2/` holds insights-1 and insights-2 and insights-3 and terminal-1 and terminal-2 plus the 150 percent and smallest window pictures and the panel in the whole window and at 1920 wide and with a hovered header button and without a match. Each was opened beside its drawing and the differences named here were repaired |
| `convention_check.py app` | violations 0 |
| Catalog anchors and playbook scenarios | violations 0 |
| Design system scripts | component-pages check and readme shape print issues 0 |

Paperwork pass on 2026-12-28 against the current tree and the joined runs joined-36 (10,046 tests at 24a7e1c93) and joined-34 (at d994873de).

Proof round on 2026-12-28: the eight Cards panel pictures stand in app/design-system/pages/insights/screenshots, drawn by run insights/proof1 and opened. The close cross, Escape and beside-click tests passed in joined-insights-proof3.

- InsightsCardLayoutTests passed in joined-36 (tests-118.log rc=0), app/native/tests/transcriber-tests/insights-card-layout-tests.swift:14.
- Budget boxes stay open. PerformanceBudgetTests stands in neither joined run.
- Boxes that need a person stay open. They name the operator try, the drawing review, a keyboard try, a VoiceOver pass or a real device, as the row says.
- Strict validation ran in this pass with the strict validate script. Its result stands in the phase commit.

<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| The panel opens from the right over the page | The drawing shows a card panel with a shade and the page keeps its width |
| The Terminal row always stands in the side nav | The person finds Terminal and reads on its page why a shell is off |
| Open Mistral settings opens the Dictation settings pane | The Privacy pane holds macOS permissions and no Privacy mode control |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. Keyboard and VoiceOver use of the panel in the running app is not tried.
2. The operator answer and the running app try stay open.
<!-- /ANCHOR:limitations -->
