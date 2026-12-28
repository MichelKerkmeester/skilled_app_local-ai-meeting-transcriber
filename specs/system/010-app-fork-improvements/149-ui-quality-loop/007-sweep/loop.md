---
title: "Loop: the sweep rotation over the areas of the app"
description: "The four steps of the sweep rotation, the areas they repeat over, and the command that proves each step."
trigger_phrases:
  - "ui sweep loop"
  - "whole app sweep rotation"
importance_tier: "important"
contextType: "general"
---

# Loop: the sweep rotation over the areas of the app

The rotation runs find, refute, repair and check over each of the nine areas in order, in at most four rotations. It measures the seven rules, including rule 7 gray ink faults with the inks per kind and stored Markdown marks shown to a person. A rotation that repairs nothing while a P0 or P1 finding remains stops the loop for the owner. The runner does not pass the area to a verify command, so `sweep-proof.py` reads the area of the latest open `started` row of `loop-state.jsonl`; a baseline run without a start exits 1.

Evidence for an area stands under `007-sweep/evidence/<area>/`: `find.json` from the finder, `refute.json` with the true finds and opened pictures, and `refind.json` after the repairs with no open P0 or P1. Each repaired finding has a commit footer `Fixes: <id>` that changes an app source and a test. The main session writes `receipt.py write sweep-<area>-repair <run>` and `receipt.py write sweep-<area>-check <run>` from its passed test logs.

| id | after | executor | mutates | evidence bar | verify |
|---|---|---|---|---|---|
| find |  | DeepSeek flash high through opencode builds, the finder measures and Sonnet 5.6 medium looks | no | Does the raw finder output for the area name every finding with page, element, rule (1 to 7, including rule 7 gray ink and stored Markdown marks), measured values, state, picture and weight? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep/scripts/sweep-proof.py find |
| refute | find | Sonnet 5.6 medium judges one area at a time | no | Are false finds gone, findings with one cause joined, every P1 picture opened, and at most one in ten P1 finds false? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep/scripts/sweep-proof.py refute |
| repair | refute | Sonnet 5.6 medium builds what a person sees, one at a time, and DeepSeek flash high through opencode builds the logic, in the shared part, the main session joins and tests | yes | Does every open finding have a commit with `Fixes: <id>` that changes an app source and a test, and a passing test receipt? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep/scripts/sweep-proof.py repair |
| check | repair | DeepSeek flash high through opencode builds, the main session tests the area and its neighbours | no | Does a new finder run on the area report no P0 or P1, and does the neighbour and speed test receipt pass? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep/scripts/sweep-proof.py check |

repeat: find, refute, repair, check over meetings-and-folders, meeting-page, people-and-dictionary, templates-and-settings, chat-insights-terminal, search-menus-side-nav, notch-notices-recording-menu-bar, onboarding-with-sheets, calendar-p0
protected: specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep/scripts/sweep-proof.py, specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/receipt.py, specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/finder-heldout.json
failure cap: 3
