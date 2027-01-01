---
title: "Implementation Plan: Screen text in meetings"
description: "Measure first. Then read the meeting window when its picture changes, store new text in one small table, and use it on the page, in search and in chat."
trigger_phrases:
  - "screen text in meetings plan"
importance_tier: "normal"
contextType: "general"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Screen text in meetings

<!-- SPECKIT_LEVEL: 1 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY
### Technical Context

| Aspect | Value |
|--------|-------|
| **Language/Stack** | Swift 6.3, SwiftUI, Vision, ScreenCaptureKit |
| **Framework** | The app in `app/native`, no new package and no new model |
| **Storage** | One new SQLite table for screen text. No pictures |
| **Testing** | Swift Testing suites, the speed group and the bot test app |

### Overview
Part 1 replaces the one-minute timer with reading the meeting window when its picture changes. Part 2 shows that text beside the transcript and adds it to search and chat.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES
### Definition of Ready
- [x] Problem statement clear and scope documented
- [x] Success criteria measurable
- [x] The owner said yes on 2027-01-01, without word alerts

### Definition of Done
- [ ] All acceptance criteria met
- [ ] `full.sh` ends with `gate exit=0` for every part and the speed group passes
- [ ] Catalog entry, playbook scenario, changelog and README updated for each part that ships
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE
### Pattern
Small rules, existing parts

### Key Components
- **`MeetingScreenTextReader`** (new): finds the window of the recorded call, compares pictures and reads text with Vision in Dutch and English. In a browser the shown tab must be the call, and the Zoom window must carry the title of a meeting.
- **`meeting_screen_text`** (new table): meeting, first and last time and the text. A text that returns updates the last time.
- **`ScreenTextSharing`** (new, one function): decides whether an AI service may see the screen text, for summaries and for chat.

### Data Flow
**Part 1.** Every two seconds the reader takes one picture of the call window with `SCScreenshotManager`. A small grey copy is compared with the last one, and an unchanged picture ends there. A changed one is read with Vision. A reading with the same words as a stored row only moves the last time of that row, and a slide that grows line by line replaces its shorter self. No stream stays open and no picture is kept. A meeting keeps at most 300 rows. The app context from Accessibility gets its own permission check, because today it also stops without Screen Recording.

**Part 2.** The details pane lists the screen text with its times, and a click jumps there. The meeting entry in the search index gets the screen text through a new version of its view, because an existing library keeps its old triggers otherwise. Chat gets one new source kind behind the same Do not share rule.

### What the research had wrong or left open
- It called the table the whole migration. The search index also needs its version raised (`global-search-index.swift:618`).
- It left open which window is the call. The app already knows the call and its address, so both are reused.
- It feared that a screen stream disturbs the sound recording. The app already does both at once when a person records the screen of a meeting (`screen-video-recorder.swift:58-75`). Only the older way of recording system sound, which is itself a screen stream, stays closed for screen text.
<!-- /ANCHOR:architecture -->


---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY
Each rule has its own small test file with an injected clock and invented words. Screen reading is tested with two drawn slides, one Dutch and one English. The bot test app runs one invented meeting with screen text on, and its memory and processor use are compared with a run with it off. Tests never read the real library or the real screen.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES
Part 2 needs part 1. No new package, model, service or account.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN
Each part is its own commit. Revert that commit. The table may stay, because the older app does not read it.
<!-- /ANCHOR:rollback -->

---
