---
title: "Implementation Plan: Names from the call app"
description: "First save the structure of one real call. Then read Google Meet, join names with voices after the meeting and suggest them. Teams and Zoom follow."
trigger_phrases:
  - "names from the call app plan"
importance_tier: "normal"
contextType: "general"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Names from the call app

<!-- SPECKIT_LEVEL: 1 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY
### Technical Context

| Aspect | Value |
|--------|-------|
| **Language/Stack** | Swift 6.3, SwiftUI, macOS Accessibility |
| **Framework** | The app in `app/native`, no new package and no new model |
| **Storage** | One small SQLite table with suggested names |
| **Testing** | Swift Testing with invented window structures |

### Overview
The call app is a second witness beside the voice. Alone it only suggests. Together with the same suggestion from the voice it may name.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES
### Definition of Ready
- [x] Problem statement clear and scope documented
- [x] Success criteria measurable
- [x] The owner asked for this phase on 2027-01-01

### Definition of Done
- [ ] All acceptance criteria met
- [ ] `full.sh` ends with `gate exit=0` for every part and the speed group passes
- [ ] Catalog entry, playbook scenario, changelog and README updated
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE
### Pattern
One reader, one small rule for each app, one join

### Key Components
- **Call window** (exists): phase 169 finds the window of the recorded call and reads nothing when it is not certain. This phase uses the same choice.
- **Reader** (new): every two seconds, at most 300 ms and 1,500 elements, and only the caption part of the window. Three empty reads slow it down and a strange structure stops it for that call.
- **Rule for each app** (new, pure): a saved structure goes in, names with their times come out, or nothing.
- **Join** (new, pure): one delay for the whole meeting, at least three seconds of clear overlap, and moments with two voices at once are left out.
- **Naming** (exists): `SpeakerStopNaming` and `SpeakerAssignmentService` keep their order. A person's choice stands above everything.

### Data Flow
While a call records, a caption that is new or grew says that this name spoke in the last two seconds. Only the name and the time are kept in memory. After Stop the join compares them with the separated voices of the call sound. A clear match is stored as a suggestion, and the page shows it where voice suggestions already show.

### What the research had wrong or left open
- It wanted a table with a JSON text, a separate card on the page and a sign in the recording window. The existing suggestions and one plain table are enough.
- It wanted a list of everyone in the call. That needs an open panel and knows only English labels, so it waits.
- Chrome only builds its structure after another program sets `AXEnhancedUserInterface`. Zoom must never get that, because it disturbs the size of its windows.
<!-- /ANCHOR:architecture -->


---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY
Window structures with invented names are data in the tests. Each rule is tested with a good, a changed and a cut off structure. The join is tested with late captions, two voices at once and one person on two voices. No test reads a real window.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES
The window choice of phase 169 and the Accessibility permission the app already asks for. Parts 2 and 3 each need one saved structure of a real call. This Mac has no Zoom and no Teams app.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN
Each part is its own commit. Revert that commit. The table may stay, because the older app does not read it.
<!-- /ANCHOR:rollback -->

---
