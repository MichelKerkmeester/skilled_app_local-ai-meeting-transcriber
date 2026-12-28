---
title: "Implementation Summary"
description: "The Chat start page as one centred column with an in-window scope chooser."
trigger_phrases:
  - "chat start page implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/041-chat-start-page"
    last_updated_at: "2026-12-28T07:00:00Z"
    last_updated_by: "layout-chat-builder"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Operator try stays open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-chat-build"
      parent_session_id: null
    completion_pct: 100
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 041-chat-start-page |
| **Completed** | Built and joined. The operator try stays open |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

A new chat on the Chat page now stands as one column centred in the page, at most 720 points wide. The page bar holds Chat history, Skills and Settings. The chat list stands folded on the start page until Chat history opens it, and the choice is remembered across launches. A conversation keeps the width rules for the list. New chat stands once: in the bar while the list is folded and in the list while it stands open. The title reads "What would you like to know?". Under it stands the message field in its card, with a taller field row and the attach plus, the model in use, Shortcuts and Send in its tool row on one surface. Under the card stands the scope row: a trigger that reads "In scope" with "All meetings" and its count, or the selected count, and the chosen things as chips. The chips wrap on at most two lines and fold the rest into a +N chip. The trigger and the +N chip open the chooser.

The chooser stands inside the window under the scope row. Its height is what the window leaves under the row, less a margin, so its search field, its Meetings, Folders and People tabs with counts, its list, its selected count and Clear stand whole at every window size and zoom, and only the list scrolls. A checked meeting stands for itself. A checked folder or person stands for the meetings it holds, because the stored scope selects all meetings, one folder or chosen meetings. Toggles write at once, with no Apply step, and dates stand as they are.

Under the scope row stand four suggestions and the three last chats. A suggestion card shows a short question over the title of one of the last meetings in scope. A press fills the field with the full question naming that meeting. Cards in one row share one height. It never sends and never waits for a model. With no meetings the four plain prepared questions stand instead, and their press still prepares the question. With no saved chats the last chats section stands away.

Once a chat has turns, the page composer stands as it stood: scope chips over the field over the tool row with model, Attach and Shortcuts. The panel beside a meeting keeps its branch, its chips and its composer with "This meeting". The chat window keeps its header, its history sidebar and its plus menu.

Files changed, by area:

| Area | Files |
|---|---|
| Start column and scope row | `meeting-chat-view.swift` |
| Start rules and chooser rules | `chat-page-view.swift`, `chat-popover-metrics.swift`, `chat-copy.swift` |
| Chooser and sheet picker | `meeting-chat-scope-picker.swift` |
| Tests and pictures | `chat-page-layout-tests.swift`, `screenshot-reference-render-tests.swift` |
| Documents | `app/design-system/pages/chat/README.md`, `app/design-system/pages/chat/composer.md`, `app/feature-catalog/meeting-chat/chat-scope.md`, `app/feature-catalog/meeting-chat/chat-quick-actions.md` |

Two design-system parts changed in the second round. `TranscriberUnderlineTabs` gained a plain count style for the chooser tabs, and `TranscriberActionBarItem` gained an optional glyph for the page bar items. Their entries and pictures stand with the part. The start scope row, the chooser and the rest of the start column are parts of the Chat page alone, so they stand in the page files and not in the component library.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The fault came first. One lane run drew the start page of the old code with 300 invented meetings over 40 folders, at 100 and 150 percent, narrow and wide, with none, three and forty in scope. The pictures stand in the lane live folder under `round-fault`, and the cause stands in the lane report.

The repair builds only in the page branch with no turns. The panel beside a meeting, the floating panel and the separate window keep their branches. The sheet picker that those surfaces and the settings keep now measures its list height and width from the window, so its buttons stay inside a small window at 150 percent. The stored scope does not change shape, and stored chats of today open as they did.

Three build repairs came from the lane logs: a duplicated word name, a test width read as a double, and a picture name the beside-meeting picture already held. One picture run crashed on a C format string in the suggestion titles, which plain replacement now builds. The folded composer focus repair of the speed lane stands untouched in the same file, and its lines do not appear in this phase diff.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| A folder or a person in the chooser stands for its meetings | The stored scope selects all meetings, one folder or chosen meetings, and the drawing holds no stored shape for a mixed choice |
| The date range keeps its chip and its sheet picker | The drawing chooser has no date fields, and no function leaves the app while the sheet stands in settings and on the other surfaces |
| The default all-meetings chip stands away on the start row | The trigger already reads "All meetings" with its count, and the drawing shows chips only for chosen things |
| The conversation composer keeps its chips inside the card | The drawing shows the start page only, and the conversation state keeps the behaviour its suites pin |
| Send stands in the start tool row and Shortcuts stays beside it | The start card is one surface like the drawing. Shortcuts keeps the skills tagging menu in the composer, while Skills in the page bar opens the Manage skills sheet |
| The scope meeting cards leave the start column | The chooser lists the meetings in scope with the same words, and the drawing column holds last chats in their place |
| The chat list stands folded on the start page and opens with Chat history | The column then keeps the whole page, as the drawing shows. The choice is remembered, and a conversation keeps the width rules from before |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

Lane runs in `runs/041`, all on code first: fault-1, build-4, build-5 and build-6 print their build lines and RESULT PASSED. The second round ran round2-1, whose retry build passed on the wrapper repair, and round2-2 for the smallest window bar repair. The suites did not run in this lane, as code first says. The new and changed tests compile in those builds, and their run is the joined run of the main session.

Pictures, each opened beside its drawing: the fault pictures in `round-fault`, the first repair in `round-1`, and the second round in `round-2` at 1440 by 900, at 150 percent, in the smallest window, at 1920 wide and under a forced hover. The remaining differences stand in the lane report with their sources.

Checkers: `check.sh . 6` in the lane folder prints no FAIL and violations=0 in all three checkers. `component-pages.py --check` prints issues 0 and `check-readme-shape.py` prints issues 0.

Budgets: no list, search or page load path changed its data work. The chooser filters the choices it already holds once per keystroke or tab, as the sheet list did. No budget run belongs to this lane under code first, so no before and after numbers stand here.

Not verified by a reviewer: the drawing pairs have no second judge yet, and the operator answer on the live pairs is still open. Pulling, hovering, scrolling the chooser list and choosing with the keyboard were not tried by the builder in the running app. The operator try in the next installed version covers them, together with the folded composer focus repair of the speed lane.

Paperwork pass on 2026-12-28 against the current tree and the joined runs joined-36 (10,046 tests at 24a7e1c93) and joined-34 (at d994873de).

- ChatPageLayoutTests passed in joined-36 (tests-62.log rc=0), app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15.
- Budget boxes stay open. PerformanceBudgetTests stands in neither joined run.
- Boxes that need a person stay open. They name the operator try, the drawing review, a keyboard try, a VoiceOver pass or a real device, as the row says.
- Strict validation ran in this pass with the strict validate script. Its result stands in the phase commit.

<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The column centres in the page height with flexible room over and under it. A column taller than the page scrolls from the top.
2. The bar items draw at the action bar caption size with their key caps where room allows, where the drawing sets larger words without caps. The bar keeps the standing part, so its words follow the other page bars.
3. The code skill and the app changelog text stand in the lane handover for the main session to join. This branch does not edit them.
4. The operator answer and the tries in the running app stand open.
<!-- /ANCHOR:limitations -->
