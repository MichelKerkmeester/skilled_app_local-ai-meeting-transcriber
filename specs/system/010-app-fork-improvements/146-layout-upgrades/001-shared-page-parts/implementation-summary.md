---
title: "Implementation Summary"
description: "The shared page parts are built. The tries with keyboard and VoiceOver are open."
trigger_phrases:
  - "shared page parts implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/001-shared-page-parts"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Operator tries keyboard and VoiceOver, a reviewer compares the parts with the drawings"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-001-shared-page-parts"
      parent_session_id: null
    completion_pct: 85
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
| **Spec Folder** | 001-shared-page-parts |
| **Completed** | Built. Open: the keyboard and VoiceOver try, the drawing comparison and the operator answer |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The design system has a page bar, a detail pane with its sections, facts at the end of a group heading and tabs that stand inside the bar. The selected row is a plain plate in every list. No page uses the new parts yet.

| File | Change |
|---|---|
| `molecules/page-bar.swift` | Created. Title, search and tabs form, one line or two. The tabs scroll sideways when the bar is too narrow for them |
| `organisms/detail-pane.swift` | Created. Head, sections, equal actions, empty state, stored or fluid width |
| `molecules/section-header.swift` | Facts at the trailing end |
| `molecules/underline-tabs.swift` | `barHeight` for tabs inside a bar |
| `molecules/list-row.swift` | No line along the top of the plate |
| `tokens/page-grid.swift` | `pageBarHeight` and `pageBarInset` |

<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The budget and five galleries were taken on the unchanged code first. The parts were then built, tested and drawn at 100, 150 and 200 percent.

Every caller of the plate changed with it: `activity-list-components.swift`, `list-row.swift`, `list-components.swift`, `action-panel.swift`, `meetings-folder-browser.swift`, `dictionary-view.swift`, `meetings-today-overview.swift`, `models-list-layout.swift`, `notes-block-editor.swift`, `people-table.swift` and `shortcuts-view.swift`. `editable-table.swift` uses its hover form only. The floating search panel keeps its own line.

<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Parts take slots, not page data | Each page phase keeps its own data and keys |
| No new row or control step | The ladder covers the drawn sizes |
| No page moves here | The phase can land without a change of behaviour |
| The page bar height is a named constant | No ladder step is 56 |
| One line rows keep the list step 36 and chips keep today's size | The drawings are a 1120 frame and the size ladder wins |
| Packet 144 builds the resize edge between panes | It owns limits, storage and cursor for every panel. This phase only leaves room |
| The bar draws each part once in one layout | A search field keeps its caret when the bar takes a second line |
| The pane draws its own buttons | They then share one width on every page |
| The Today drawing counts as approved | The operator wrote "Approved" on 2026-12-26 |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| 11 suites on commit `e65f87ef6`, run `runs/001/repair3` | 196 tests passed, 0 issues |
| `PerformanceBudgetTests` | 0 instruction failures before and after |
| Pictures at 90, 100, 150 and 200 percent | Looked at, nothing cut except the one line ellipsis |
| Tabs in the bar, `pageBarTabKeys` in `design-system-molecule-tests.swift` | The Right arrow opens the next tab and the bar draws one hairline at its foot |
| Selected row before and after, `01-meetings-list` and `31-models-dictation` | The list and the table lost the line along the top of the selected row. Beside it the pictures are the same |
| `convention_check.py`, `check_catalog_anchors.py`, `check_playbook_scenarios.py`, `check_notice_lines.py` | 0 violations |
| `check_readme_images.py` | Passed after the README pictures were drawn at `e65f87ef6` |

Paperwork pass, 2026-12-28, against the current tree and joined-36 (10,046 tests) with joined-34 as the second run: DesignSystemMoleculeTests passed in joined-36 tests-5.log, DesignSystemOrganismTests in tests-6.log, DesignSystemManifestTests in tests-4.log, DesignSystemCatalogTests in tests-1.log and SizeLadderTests in tests-90.log. PerformanceBudgetTests is not in joined-36. In joined-36-speed it failed on the Terminal page and list scroll steps. `drawing-check.py check 001 build` fails: the app changed after the run commit, the reviewer was asked something else, and CRITERION AC-005 and AC-010 were unmet in the last review. The operator has not answered.

The before pictures of the list and the table stand in git, `git show e65f87ef6:app/assets/screenshots/screens/dark/01-meetings-list.png` and the same for `31-models-dictation.png`.

The design system and the code skill changed with the parts: `app/design-system/README.md`, `components.json`, `design-system.html` and `components/page-bar/README.md`, and in `sk-code--skilled-transcriber/` the file `references/swiftui/components.md` with `changelog/v0.1.5.0.md`.

Instructions of each step in millions, before and after:

| Step | Before | After |
|---|---|---|
| go to Meetings | 1028.9 | 1035.1 |
| open a folder | 919.2 | 922.0 |
| open a subfolder | 1065.1 | 1068.9 |
| back to the list | 1028.5 | 1031.5 |
| open a middle meeting | 680.2 | 682.1 |
| open the longest meeting | 759.6 | 764.6 |
| letter in the list search | 90.5 | 90.6 |
| letter in global search | 3.3 | 3.5 |
| arrow key in the list | 186.6 | 186.7 |
| scroll the list by 600 points | 192.7 | 192.9 |
| unchanged refresh | 7.8 | 7.8 |
| list at rest, per second | 0.4 | 0.2 |
| paused recording at rest, per second | 1.5 | 1.3 |

Ten steps read slightly higher than before. Nine of them lie within 0.7 percent, and a letter in global search went from 3.3 to 3.5. This is the spread between runs. No page uses the bar or the pane yet, and four runs with the parts read 925.0, 930.9, 941.8 and 922.0 for opening a folder. No step passes its stored limit with the room the test gives.

<!-- /ANCHOR:verification -->

---

Strict validation, paperwork pass 2026-12-28: `validate.sh --strict --quiet` prints RESULT: PASSED after repair-derived.

<!-- ANCHOR:limitations -->
## Known Limitations

1. No page uses the bar or the pane yet, so the order of focus and what VoiceOver reads were not tried in the running app.
2. The app was not installed with this change.

<!-- /ANCHOR:limitations -->
