---
title: "Implementation Plan: Screen text and word alerts in meetings"
description: "Word alerts first, on the matcher and the notice panel the app already has. Then screen text from the meeting window, stored in one small table, and last its use in the page, search and chat."
trigger_phrases:
  - "screen text and word alerts plan"
importance_tier: "normal"
contextType: "general"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Screen text and word alerts in meetings

<!-- SPECKIT_LEVEL: 1 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY
### Technical Context

| Aspect | Value |
|--------|-------|
| **Language/Stack** | Swift 6.3, SwiftUI, Vision, ScreenCaptureKit |
| **Framework** | The app in `app/native`, no new package and no new model |
| **Storage** | One new SQLite table for screen text. Word hits need none |
| **Testing** | Swift Testing suites, the speed group and the bot test app |

### Overview
Part A scans each fixed live line with `CustomWordMatcher.applyReporting`, which also reports a word that was heard exactly. Part B replaces the one-minute timer with reading the meeting window when its picture changes. Part C shows that text beside the transcript and adds it to search and chat.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES
### Definition of Ready
- [x] Problem statement clear and scope documented
- [x] Success criteria measurable
- [ ] The two open questions in `spec.md` answered by the owner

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
- **`LiveWordAlert`** (new, in `transcriber-core`): a pure rule. Words, one line, the speaker and the time go in, hits come out. It holds the 10 second rest for each word.
- **`MeetingNotificationController`** (exists): shows the notice. Its panel already takes no keyboard focus.
- **`MeetingScreenContextCollector`** (exists): finds the meeting window, compares pictures and reads text with Vision in Dutch and English.
- **`meeting_screen_text`** (new table): meeting, first and last time, text and its hash. A text that returns updates the last time.
- **`ScreenTextSummaryPolicy`** (new, one function): decides whether a summary service may see the screen text.

### Data Flow
**Part A.** A live line is saved, corrected by the dictionary and shown (`controller.swift:11543-11556`). Right after that, `LiveWordAlert` reads it. In a call it reads only the other side. In person it reads every line. A hit marks the line and opens the notice. After the meeting the page finds the hits again in the saved transcript with the same rule, so nothing extra is stored.

**Part B.** The collector takes a small picture of the meeting window at most once a second. An unchanged picture ends there. A changed one is read at most every two seconds, and a new text becomes one row. While the app records the screen itself, it uses those frames and starts no second stream. A meeting keeps at most 300 rows. The app context from Accessibility gets its own permission check, because today it also stops without Screen Recording.

**Part C.** The details pane lists word hits and screen text with their times, and a click jumps there. The meeting entry in the search index gets the screen text through a new version of its view, because an existing library keeps its old triggers otherwise. Chat gets one new source kind behind the same Do not share rule.

### What the research had wrong or left open
- It wanted the alert inside the app by default and the notice later. A person in a call does not look at our app, so the notice belongs in the first version.
- It called the table the whole migration. The search index also needs its version raised (`global-search-index.swift:618`).
- It gave no answer for your own voice. Your own lines in a call are skipped.
- It proposed a table for word hits later. Finding them again in the transcript is smaller.
<!-- /ANCHOR:architecture -->


---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY
Each rule has its own small test file with an injected clock and invented words. Screen reading is tested with two drawn slides, one Dutch and one English. The bot test app runs one invented meeting with both features on, and its memory and processor use are compared with a run with both off. Tests never read the real library or the real screen.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES
Parts A and B do not depend on each other. Part C needs part B. No new package, model, service or account.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN
Each part is its own commit. Revert that commit. The table may stay, because the older app does not read it.
<!-- /ANCHOR:rollback -->

---
