---
title: "Decision Record: Phase 40: insights-cards-and-terminal"
description: "Operator decisions of 27 and 28 December 2026 on the Cards panel, the Terminal row and two speed limits."
trigger_phrases:
  - "insights cards and terminal operator decisions"
  - "insights cards and terminal decision record"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/040-insights-cards-and-terminal"
    last_updated_at: "2026-12-28T10:30:00Z"
    last_updated_by: "papa-paperwork"
    recent_action: "Recorded the operator answers of 27 and 28 December 2026"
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
# Decision Record: Phase 40: insights-cards-and-terminal

<!-- SPECKIT_TEMPLATE_SOURCE: decision-record | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:operator-decisions -->
## Operator Decisions

| ID | Decided | Why | Supersedes | Carried by |
|----|---------|-----|------------|------------|
| Q001 | 2026-12-27. The Terminal row always stands in the side nav, also while Privacy is on | Not stated. | - | 4a550d0ad, ddbb6faa7 |
| Q002 | 2026-12-27. With Privacy on the Terminal page says why it is off and offers Turn Privacy off through the setting path and Open Privacy settings; no shell starts | Not stated. | - | 4a550d0ad, ddbb6faa7 |
| Q003 | 2026-12-27. The Cards side panel section headings are all caps captions through the shared heading; the saved words stay in copy and search and VoiceOver reads them | Not stated. | - | 41890666c, 4f47ecd80 |
| Q004 | 2026-12-28. The performance budget for opening the Terminal page is raised from 340 to 600 | Not stated. | The earlier limit of 340 in the budget suite | e88c904a5 |
| Q005 | 2026-12-28. The performance budget for scrolling the Meetings list by 600 points is raised from 189 to 320 | Not stated. | The earlier limit of 189 in the budget suite | e88c904a5 |
<!-- /ANCHOR:operator-decisions -->

---

<!-- ANCHOR:operator-answers-verbatim -->
## Appendix: Verbatim Operator Answers

Each appendix item uses the same id as its operator decision. The options are included when the source gives them.

### Q001
<!-- source: answers.md:8 -->

Question:
```text
Terminal in the side nav with Privacy on?
```

Options: none

Answer:
```text
Always show it (Recommended)
```

### Q002
<!-- source: answers.md:17 -->

Question:
```text
What did the operator say for Terminal's two choices?
```

Options: none

Answer:
```text
Terminal yes to both
```

### Q003
<!-- source: answers.md:15 -->

Question:
```text
Insights: how should the cards side panel section headers read?
```

Options: none

Answer:
```text
use all caps captions for the cards side panel section headers
```

### Q004
<!-- source: answers.md:21 -->

Question:
```text
Speed limit for opening Terminal?
```

Options: none

Answer:
```text
Yes, raise it to 600 (Recommended)
```

### Q005
<!-- source: answers.md:22 -->

Question:
```text
Speed limit for scrolling in Meetings?
```

Options: none

Answer:
```text
Raise it to 320 (Recommended)
```
<!-- /ANCHOR:operator-answers-verbatim -->
