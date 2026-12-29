---
title: "Decision Record: Rebuild the shared parts on Untitled UI"
description: "Operator answers of 28 December 2026 on the Untitled UI drawings, main button, text sizes, radii, tabs, gray text and round two."
trigger_phrases:
  - "parts on untitled ui operator decisions"
  - "parts on untitled ui decision record"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/150-parts-on-untitled-ui"
    last_updated_at: "2026-12-28T17:30:00Z"
    last_updated_by: "papa-paperwork"
    recent_action: "Recorded the operator answers of 28 December 2026 and the joined state of groups 1 to 4"
    next_safe_action: "Read the record with the packet spec and the open checks"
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
# Decision Record: Rebuild the shared parts on Untitled UI

<!-- SPECKIT_TEMPLATE_SOURCE: decision-record | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:operator-decisions -->
## Operator Decisions

| ID | Decided | Why | Supersedes | Carried by |
|----|---------|-----|------------|------------|
| Q001 | 2026-12-28. First drawings on Untitled UI (tabs, buttons, button groups) mimic the border radiuses Untitled UI uses | Not stated. | - | REQ-003 |
| Q002 | 2026-12-28. The main button is option A, solid gray | Not stated. | - | REQ-002 |
| Q003 | 2026-12-28. Text sizes use option B, four sizes | Not stated. | - | REQ-004 |
| Q004 | 2026-12-28. A pressed tab has rounded corners | Not stated. | - | REQ-003 |
| Q005 | 2026-12-28. No dead gap stands between tabs: the gap is padding inside the tab, and the outer side of the first and last tab can go without it as a property | Not stated. | - | spec.md |
| Q006 | 2026-12-28. Gray text that makes no sense as gray becomes off white or white | Not stated. | - | spec.md |
| Q007 | 2026-12-28. Round two of buttons, tabs and text sizes is built | Not stated. | - | spec.md |
| Q008 | 2026-12-28. Timeline sits closer to meet where New folder ends, for transparent buttons | Not stated. | - | fd18eccdc |
| Q009 | 2026-12-28. Group 3 is built with a dark box and a white tick, dates in Filter and a drop area | Not stated. | - | spec.md |
| Q010 | 2026-12-28. Group 4 is built after design A is refined | Not stated. | - | spec.md |
| Q011 | 2026-12-28. The delete dialog is our own | Not stated. | - | spec.md |
| Q012 | 2026-12-28. Task counts keep their badge | Not stated. | - | spec.md |
<!-- /ANCHOR:operator-decisions -->

---

<!-- ANCHOR:operator-answers-verbatim -->
## Appendix: Verbatim Operator Answers

Each appendix item uses the same id as its operator decision. The options are included when the source gives them.

### Q001
<!-- source: answers-2.md:15 -->

Question:
```text
First drawings on Untitled UI (tabs, buttons, button groups): which border radiuses?
```

Options: none

Answer:
```text
regarding border radiuses of the components etc, let's mimic the radiuses untitled ui uses
```

### Q002
<!-- source: answers-2.md:15 -->

Question:
```text
Main button?
```

Options: none

Answer:
```text
A: solid gray (Recommended)
```

### Q003
<!-- source: answers-2.md:15 -->

Question:
```text
Text sizes?
```

Options: none

Answer:
```text
B: four sizes
```

### Q004
<!-- source: answers-2.md:16 -->

Question:
```text
What is the shape of a pressed tab?
```

Options: none

Answer:
```text
A pressed tab has rounded corners.
```

### Q005
<!-- source: answers-2.md:16 -->

Question:
```text
How do tabs sit beside each other?
```

Options: none

Answer:
```text
No dead gap between tabs: the gap is padding inside the tab, and the outer side of the first and last tab can go without it, as a property.
```

### Q006
<!-- source: answers-2.md:17 -->

Question:
```text
What about gray text usage?
```

Options: none

Answer:
```text
i see a lot of gray text usage where it makes no sense for it to be gray but should have been off white / white
```

### Q007
<!-- source: answers-2.md:18 -->

Question:
```text
Round two of buttons, tabs and text sizes: build it?
```

Options: none

Answer:
```text
Yes, build it (Recommended)
```

### Q008
<!-- source: answers-2.md:18 -->

Question:
```text
Round two of buttons, tabs and text sizes: which points change?
```

Options: none

Answer:
```text
"timeline should sit closer to meet where new folder ends", "for transparent buttons"
```

### Q009
<!-- source: working notes of the main session, 2026-12-28 -->

Question (in short, not the exact words):
```text
Group 3, fields, dates, switches and shortcuts: build it, which tick, dates in Filter, a drop area?
```

Options: not kept

Answer:
```text
"Yes, build it", "Dark with white tick", "Yes, add Pick dates", "Yes, add the drop area"
```

### Q010
<!-- source: working notes of the main session, 2026-12-28 -->

Question (in short, not the exact words):
```text
Group 4, tables, side panels, dialogs and empty pages: build it?
```

Options: not kept

Answer:
```text
Yes but refine / improve design a but more where possible
```

### Q011
<!-- source: working notes of the main session, 2026-12-28 -->

Question (in short, not the exact words):
```text
Group 4: which delete dialog?
```

Options: not kept

Answer:
```text
A: our own (Recommended)
```

### Q012
<!-- source: working notes of the main session, 2026-12-28 -->

Question (in short, not the exact words):
```text
Group 4: how do task counts look?
```

Options: not kept

Answer:
```text
B: badge, as today
```
<!-- /ANCHOR:operator-answers-verbatim -->
