---
title: "Decision Record: Build the approved page layouts"
description: "Operator decisions of 27 and 28 December 2026 that apply to the whole layout packet."
trigger_phrases:
  - "layout upgrades operator decisions"
  - "layout upgrades decision record"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades"
    last_updated_at: "2026-12-28T10:30:00Z"
    last_updated_by: "papa-paperwork"
    recent_action: "Recorded the packet-wide operator answers of 27 and 28 December 2026"
    next_safe_action: "Read the record with the parent goal and the phase decision records"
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
# Decision Record: Build the approved page layouts

<!-- SPECKIT_TEMPLATE_SOURCE: decision-record | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:operator-decisions -->
## Operator Decisions

| ID | Decided | Why | Supersedes | Carried by |
|----|---------|-----|------------|------------|
| Q001 | 2026-12-27. Every page group got a follow-up phase: Meetings 037, Calendar 038, People and Dictionary 039, Insights and Terminal 040, Chat 041, Settings 042 and Templates 043 | Not stated. | - | 485ac96dd, 3f88f267f, 4a579fac8, c7283cfa1, f93be114e, ae163f6b8, 4684ac8b9 |
| Q002 | 2026-12-27. Stop recording automatically stands on by default with a 30 second countdown; the countdown default and its snapshots become 30 and Settings offers 30 as a choice | Not stated. | The earlier 10 second countdown default | 387801c70 |
| Q003 | 2026-12-28. No button rests on a white face anywhere; primary buttons use the dark surfaceSelected face with a borderStrong edge and textPrimary words, the sidebar update badge and chat, player, overlay, split, assign, citation and calendar controls follow, and accent marks stay for selection, check boxes, progress and played bars | Not stated. | The earlier filled white and accent primary faces | 4cfb4279b, 603b69aba, 01d8a0d64, 9bb550dcd |
| Q004 | 2026-12-27. Every change keeps its documents current in the same round: root README with screenshots, design system, skill, commands, feature catalog and changelog; parent goal D11 records the rule and the commands follow the command standard | Not stated. | - | 77d1d15b2, 73ce77151, 0b3136d4c |
| Q005 | 2026-12-28. Calendar follows Notion Calendar on the whole page 1:1 and design proposals are made with Sonnet 5.6 medium | Not stated. | - | decision-record.md |
| Q006 | 2026-12-28. The first version of making events does everything at once | Not stated. | - | decision-record.md |
| Q007 | 2026-12-28. The app asks each time before it mails guests | Not stated. | - | decision-record.md |
| Q008 | 2026-12-28. Calendar work starts after the fixes to the other requests have been made | Not stated. | - | decision-record.md |
<!-- /ANCHOR:operator-decisions -->

---

<!-- ANCHOR:operator-answers-verbatim -->
## Appendix: Verbatim Operator Answers

Each appendix item uses the same id as its operator decision. The options are included when the source gives them.

### Q001
<!-- source: answers.md:10 -->

Question:
```text
Which pages get a drawing first?
```

Options: none

Answer:
```text
For everything
```

### Q002
<!-- source: answers.md:20 -->

Question:
```text
What are the default and countdown of Stop recording automatically?
```

Options: none

Answer:
```text
Stop recording automatically is on by default with a countdown of 30 seconds.
```

### Q003
<!-- source: answers.md:26 -->

Question:
```text
Which buttons may be white at rest?
```

Options: none

Answer:
```text
No button is white at rest, anywhere.
```

### Q004
<!-- source: goal.md:172 -->

Question:
```text
What must stay current with every change?
```

Options: none

Answer:
```text
Add to loop, goal, state that we keepnroot readme, screenshots, design system, skill and related updated. Also commands need to slign with sk create command
```

### Q005
<!-- source: answers-2.md:3 -->

Question:
```text
How far should Calendar follow Notion Calendar?
```

Options: none

Answer:
```text
2. but make design proposals with sonnet medium (2 = the whole page 1:1)
```

### Q006
<!-- source: answers-2.md:4 -->

Question:
```text
First version of making events?
```

Options: none

Answer:
```text
Everything at once
```

### Q007
<!-- source: answers-2.md:5 -->

Question:
```text
Mail to guests?
```

Options: none

Answer:
```text
Ask each time (Recommended)
```

### Q008
<!-- source: answers-2.md:6 -->

Question:
```text
When?
```

Options: none

Answer:
```text
after the fixes to other requets been made
```
<!-- /ANCHOR:operator-answers-verbatim -->
