---
title: "Decision Record: Phase 36: design-system-library"
description: "Operator decisions of 27 December 2026 on the logo, the design system folder and its READMEs."
trigger_phrases:
  - "design system library operator decisions"
  - "design system library decision record"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/036-design-system-library"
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
# Decision Record: Phase 36: design-system-library

<!-- SPECKIT_TEMPLATE_SOURCE: decision-record | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:operator-decisions -->
## Operator Decisions

| ID | Decided | Why | Supersedes | Carried by |
|----|---------|-----|------------|------------|
| Q001 | 2026-12-27. The logo is one wave of four bars in the app icon, menu bar mark, sidebar, setup pages, wordmarks and share pictures | Not stated. | - | f9d8cf457, 7eb18895c |
| Q002 | 2026-12-27. On the icon the wave stands a little left of centre and takes 72 percent of the square height | Not stated. | - | f9d8cf457 |
| Q003 | 2026-12-27. app/design-system/components/ returns with atoms, molecules, organisms and tokens folders, each with README, picture and code link | Not stated. | - | 29650e699, 210c4482e, 7eb18895c |
| Q004 | 2026-12-27. Relative links to page, code and picture let every part be checked without moving or copying a source file | Not stated. | - | 29650e699 |
| Q005 | 2026-12-27. app/design-system/pages/ holds a folder for each app page with screenshot, README and code link | Not stated. | - | 29650e699, d1412d311 |
| Q006 | 2026-12-27. Own Markdown files may stand in the design system folders where no source file holds that text | Not stated. | - | 210c4482e |
| Q007 | 2026-12-27. One README template and shape check give every part, page and guide short scannable sections, lists and tables | Not stated. | - | 29650e699, e8e1530f0, fe019fad3, 558804ebc, fb6a4fecb |
| Q008 | 2026-12-27. Phase 036 implementation lanes run on DeepSeek v1214 flash at high effort; parent goal D7 names the workers since 28 December as DeepSeek v1214 flash max builds and Sonnet 5.6 medium reviews design | Not stated. | - | 29650e699 |
| Q009 | 2026-12-27 morning. The first choice planned a copy of the README as a real file; replaced the same morning by Q010 and Q011 | Not stated. | - | spec.md |
| Q010 | 2026-12-27. Design system READMEs and pictures live as real files in app/design-system and related source pages and picture lists link to them | Not stated. | Q009 | 9879060ee, d1412d311 |
| Q011 | 2026-12-27. Only Swift code is a link in app/design-system; READMEs and screenshots stand as originals there and link from related source places | Not stated. | Q009 | 9879060ee, d1412d311 |
<!-- /ANCHOR:operator-decisions -->

---

<!-- ANCHOR:operator-answers-verbatim -->
## Appendix: Verbatim Operator Answers

Each appendix item uses the same id as its operator decision. The options are included when the source gives them.

### Q001
<!-- source: answers.md:2 -->

Question:
```text
Which wave is right for the logo?
```

Options: none

Answer:
```text
A: four bars
```

### Q002
<!-- source: answers.md:2 -->

Question:
```text
After that, where does the wave stand in the icon?
```

Options: none

Answer:
```text
After that: the wave a bit to the left and a bit larger in the icon.
```

### Q003
<!-- source: 036.spec:77 -->

Question:
```text
How shall the design system folder look?
```

Options: none

Answer:
```text
We moved out the components folder in design system in root folder i actually dont want that and want all atoms, molecules, tokens, components etc with screenshot , of code and readme per subfolder in root readme symlinked relatively like before
```

### Q004
<!-- source: 036.spec:78 -->

Question:
```text
How can every part be checked without moving source files?
```

Options: none

Answer:
```text
That way there is an easy way to check all without literally mocing source files
```

### Q005
<!-- source: 036.spec:79 -->

Question:
```text
What about a pages subfolder inside the design system root?
```

Options: none

Answer:
```text
Also pages subfolder inside design system root folder with screenshots, readme, code symlink etc
```

### Q006
<!-- source: 036.spec:80 -->

Question:
```text
What may the root readme hold in its subfolders?
```

Options: none

Answer:
```text
So that root readme can have more md's in its subfolders that source in app doesnt have
```

### Q007
<!-- source: 036.spec:81 -->

Question:
```text
How should the readmes be written?
```

Options: none

Answer:
```text
Also the readme's should be better written, create and markdown template in our sk code, for components, atom, molecule descriptions and write it more like sk create changelog's asset or reference template. Currently its a shit ton of text and long paragraphs but it should be better structured in sections, subsections, shorter paragraphs, bulleted lists, etc to make more easily scannable and readable
```

### Q008
<!-- source: 036.spec:82 -->

Question:
```text
Which model runs the phase implementation?
```

Options: none

Answer:
```text
When specced / plannen run the phase implementation with deepseek 1214 flash 'high'
```

### Q009
<!-- source: 036.spec:190 -->

Question:
```text
What was the earlier choice for README files that morning?
```

Options: none

Answer:
```text
README as real file (Recommended)
```

### Q010
<!-- source: 036.spec:83 -->

Question:
```text
What about screenshots that are broken on the GitHub remote?
```

Options: none

Answer:
```text
Btw a lot of screenshots etc are broken when viewing from github remote in design systems folder in app root. Maybe we should have original screenshots live there and not be symlinked from sources.
```

### Q011
<!-- source: 036.spec:83 -->

Question:
```text
Where should code, readmes and screenshots live or be linked?
```

Options: none

Answer:
```text
Maybe only code should be symlinked to app/design system. And the readme's screenshots etc get symlinked from app/ design system to related source locations
```
<!-- /ANCHOR:operator-answers-verbatim -->
