---
title: "Decision Record: Phase 37: meetings-one-view"
description: "Operator decisions of 27 December 2026 that shaped the one Meetings page."
trigger_phrases:
  - "meetings one view operator decisions"
  - "meetings one view decision record"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/037-meetings-one-view"
    last_updated_at: "2026-12-28T10:30:00Z"
    last_updated_by: "papa-paperwork"
    recent_action: "Recorded the operator answers of 27 December 2026"
    next_safe_action: "Read the record with the phase goal and spec"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-papa-decisions"
      parent_session_id: null
    completion_pct: 100
    open_questions: []
    answered_questions: []
---
# Decision Record: Phase 37: meetings-one-view

<!-- SPECKIT_TEMPLATE_SOURCE: decision-record | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:operator-decisions -->
## Operator Decisions

| ID | Decided | Why | Supersedes | Carried by |
|----|---------|-----|------------|------------|
| Q001 | 2026-12-27. The previous and next arrows on the Meetings week move the shown week by seven days each | Not stated. | - | 485ac96dd |
| Q002 | 2026-12-27. A folder clicked in the side nav shows only that folder, its subfolders and direct meetings, with a way back to all folders | Not stated. | - | 485ac96dd |
| Q003 | 2026-12-27. The Meetings right panel stands closed at first and opens after a click on a meeting or a folder | Not stated. | - | 485ac96dd |
| Q004 | 2026-12-27. Desk, Cards, Timeline and the list of all meetings by date are removed with their view switch and shortcuts; every function keeps a place on the one page | Not stated. | The earlier view picks of phases 002, 003 and 030, including the 2026-12-25 answer "B and C 2 view options (toggle)" | a93eebc36 |
| Q005 | 2026-12-27. Open meeting and Open folder stand at the top of the panel, all close buttons share one transparent close button with a hover plate, and transparent buttons have a hover state | Not stated. | - | 485ac96dd |
| Q006 | 2026-12-27. An empty Meetings library shows the shared welcome under the week with Start meeting and Import audio; the tree returns with the first meeting | Not stated. | - | e3f87910a, 92cf0d012 |
| Q007 | 2026-12-27. Without calendar access one quiet line under the week carries the Calendar page words and action; it hides while access is unknown or given and folds with the week | Not stated. | - | e3f87910a, 92cf0d012 |
| Q008 | 2026-12-27. The Meetings week blocks use the same folder colour lines as Calendar from the same shared event card part | Not stated. | - | 4c2632f39, 1872a3571 |
<!-- /ANCHOR:operator-decisions -->

---

<!-- ANCHOR:operator-answers-verbatim -->
## Appendix: Verbatim Operator Answers

Each appendix item uses the same id as its operator decision. The options are included when the source gives them.

### Q001
<!-- source: answers.md:3 -->

Question:
```text
How should the week on top of Meetings look ahead or back?
```

Options: none

Answer:
```text
Always one week
```

### Q002
<!-- source: answers.md:4 -->

Question:
```text
What does a click on a folder in the side nav show?
```

Options: none

Answer:
```text
Only that folder
```

### Q003
<!-- source: answers.md:5 -->

Question:
```text
When does the right panel of Meetings show?
```

Options: none

Answer:
```text
After a meeting or folder click
```

### Q004
<!-- source: answers.md:6 -->

Question:
```text
Desk, Cards and Timeline go, with the list of all meetings by date. Fine?
```

Options: none

Answer:
```text
Yes, it can go (Recommended)
```

### Q005
<!-- source: answers.md:11 -->

Question:
```text
Meetings drawing: which points change?
```

Options: none

Answer:
```text
2: Open meeting button is at bottom of panel, but should be near top ... As for all close buttons, make it a transparent button ... Do give transparent buttons a hover state
```

### Q006
<!-- source: answers.md:18 -->

Question:
```text
Empty Meetings page: welcome with Start meeting and Import audio back?
```

Options: none

Answer:
```text
Yes, bring it back (Recommended)
```

### Q007
<!-- source: answers.md:19 -->

Question:
```text
One line when the calendar has no access?
```

Options: none

Answer:
```text
Yes, one line (Recommended)
```

### Q008
<!-- source: answers.md:17 -->

Question:
```text
Which part draws the coloured lines of the Meetings week?
```

Options: none

Answer:
```text
the Meetings week uses the same coloured lines as Calendar, from the same parent part.
```
<!-- /ANCHOR:operator-answers-verbatim -->
