---
title: "Decision Record: Phase 35: design-panel"
description: "Operator decisions of 28 December 2026 on the design panel's test app, value range and Save."
trigger_phrases:
  - "design panel operator decisions"
  - "design panel decision record"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/035-design-panel"
    last_updated_at: "2026-12-28T10:30:00Z"
    last_updated_by: "papa-paperwork"
    recent_action: "Recorded the operator answers of 28 December 2026"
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
# Decision Record: Phase 35: design-panel

<!-- SPECKIT_TEMPLATE_SOURCE: decision-record | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:operator-decisions -->
## Operator Decisions

| ID | Decided | Why | Supersedes | Carried by |
|----|---------|-----|------------|------------|
| Q001 | 2026-12-28. The Debug design launch runs as its own test app on a synthetic home with invented meetings, shares no data folder with the installed app and refuses the real library | Not stated. | - | d97027118, 3cb9cf2e6, 5f85bbdf8 |
| Q002 | 2026-12-28. Spaces, corners and text sizes move one neighbouring ladder step up or down from the catalog range; colours stay free with a contrast warning | Not stated. | - | d97027118, 3cb9cf2e6, 5f85bbdf8 |
| Q003 | 2026-12-28. Save writes the one Swift line that owns a shared value and tokens.json stays the generated export; moving parts around a page stays a request to an agent | Not stated. | - | d97027118, c4a2b3b7f |
<!-- /ANCHOR:operator-decisions -->

---

<!-- ANCHOR:operator-answers-verbatim -->
## Appendix: Verbatim Operator Answers

Each appendix item uses the same id as its operator decision. The options are included when the source gives them.

### Q001
<!-- source: answers.md:23 -->

Question:
```text
Design panel in its own test app?
```

Options: none

Answer:
```text
Yes, with invented meetings (Recommended)
```

### Q002
<!-- source: answers.md:24 -->

Question:
```text
How far may a value move in the panel?
```

Options: none

Answer:
```text
To the neighbouring steps (Recommended)
```

### Q003
<!-- source: answers.md:25 -->

Question:
```text
What does Save do?
```

Options: none

Answer:
```text
Shared values, saved in the code (Recommended)
```
<!-- /ANCHOR:operator-answers-verbatim -->
