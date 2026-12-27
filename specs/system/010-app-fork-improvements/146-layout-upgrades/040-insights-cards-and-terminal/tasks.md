---
title: "Tasks: Phase 40: insights cards panel and Terminal row"
description: "Ordered tasks of phase 40."
trigger_phrases:
  - "insights cards panel tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|---|---|
| `[ ]` | Pending |
| `[x]` | Completed |
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Implementation

- [x] T001 Add panel groups and filter and rows (`app/native/sources/native-app/insights-card-editing.swift`). Verify: a build through `lane.sh`.
- [x] T002 Host the panel over the page and draw card pictures (`app/native/sources/native-app/insights-view.swift`). Verify: pictures beside the drawings.
- [x] T003 Keep the Terminal row and draw its private face (`app/native/sources/native-app/agent-terminal-start-policy.swift`). Verify: policy tests in the joined run.
- [x] T004 Add tests for search and Undo after a switch and the row (`app/native/tests/transcriber-tests/insights-card-layout-tests.swift`). Verify: the build compiles them.
- [x] T005 Draw every state at 100 percent and the first at 150 percent and at the smallest window (`app/native/tests/transcriber-tests/insights-state-shots.swift`). Verify: opened pictures.
- [x] T006 Update catalog and playbook and write the summary (`app/feature-catalog/search-and-insights/insights.md`). Verify: `bash check.sh` without FAIL.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]`
<!-- /ANCHOR:completion -->
