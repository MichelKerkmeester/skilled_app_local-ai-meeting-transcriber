---
title: "Acceptance Criteria: Repair the Chat start page and its scope chooser"
description: "The criteria that decide whether this packet may close."
trigger_phrases:
  - "chat start page acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/041-chat-start-page"
    last_updated_at: "2026-12-27T14:00:00Z"
    last_updated_by: "main-session"
    recent_action: "Wrote the criteria"
    next_safe_action: "Draw the fault"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-upgrades"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Repair the Chat start page and its scope chooser

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/041-chat-start-page`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-27
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the old start page, When it is drawn with 300 meetings, 40 folders and 60 people at 100 and 150 percent narrow and wide with none, three and forty in scope, Then the fault stands in pictures and the report names the cause | The fault pictures stand in the live folder, were opened, and the cause stands in the report | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:96e704337eab |
| AC-002 | REQ-002 | Given a new chat, When the page opens, Then one centred column of at most 720 points holds the title, the field, the scope row, four suggestions and three last chats | The lane pictures `chat-1` to `chat-4` stand beside the drawings with no cut part | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:f8b962703ab5 |
| AC-003 | REQ-003 | Given forty chosen meetings, When the scope row draws, Then the chips stand on at most two lines and end in +N, and +N opens the chooser | `ChatPageLayoutTests` compiles with the chip plan cases and the picture shows +N | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:8bc8a99b2cbd |
| AC-004 | REQ-004 | Given the smallest window at 150 percent, When the chooser opens over 300 meetings, Then it stands inside the window, scrolls inside, and search, tabs, count and Clear stand whole | `ChatPageLayoutTests` compiles with the chooser height cases and the smallest window picture stands whole | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:4db6ae9860c2 |
| AC-005 | REQ-005 | Given no meetings, When the page opens, Then plain starters stand in place of meeting suggestions and no model is asked | `ChatPageLayoutTests` compiles with the no meetings cases and the picture stands in the report run | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:bf001401a246 |
| AC-006 | REQ-006 | Given every present chat function, When the start page is rebuilt, Then history, skills, settings, slash, @, model, attach and send stand as before | The report lists every present function with its place after the repair | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:220f4b8944b1 |
| AC-007 | REQ-007 | Given the panel beside a meeting, When the start page changes, Then its look stands unchanged and the folded composer focus repair works | The panel picture differs in no moved part and the speed cases stand in the code | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:1b7b96ae0662 |
| AC-008 | REQ-008 | Given the finished branch, When the lane checker runs, Then no FAIL stands and violations=0, and one lane build drew every drawn state | The check output and run result stand in the report | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:cb3672bb03ec |
| AC-009 | REQ-002 | Given a new chat at 1440 by 900 and at 1920 wide, When the page opens, Then the column stands centred in the page height, the page bar holds Chat history, Skills and Settings, and the chat list stands folded until Chat history opens it | The lane pictures at 1440 by 900 and at 1920 wide stand beside the drawings, and the history open picture shows the list with one New chat | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:aadc318c282b |
| AC-010 | REQ-002 | Given a conversation with turns, When the page opens, Then the chat list stands as the width rule held it before the second round | The finished chat picture at 1440 by 900 shows the list beside the conversation | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:a4b0cd79f373 |
| AC-011 | REQ-005 | Given four suggestions at 150 percent, When the page draws, Then each card question stands whole on its short words and the two cards of a row share one height | The 150 percent picture and the suggestion cases in `ChatPageLayoutTests` | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:de9e969bb919 |
| AC-012 | REQ-004 | Given the chooser at 150 percent in the smallest window, When it opens, Then rows stand at the drawn height on the search inset, counts stand plain, and checked boxes keep the shared check box look | The smallest window chooser picture and the hover picture stand in the lane folder | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:b1ade67c8083 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
12 of 12 criteria Met and 0 Superseded. Still Unmet: none. The operator try in the running app stays open in the tasks. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
