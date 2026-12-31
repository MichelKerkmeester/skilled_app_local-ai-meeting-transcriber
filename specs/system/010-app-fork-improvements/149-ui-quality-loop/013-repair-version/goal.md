---
title: "Goal: One repair version, proven in the running app before it is installed"
description: "The faults the owner met on 31 December 2026 end in one tested, tried, installed and published version."
trigger_phrases:
  - "repair version goal"
  - "31 december repairs"
importance_tier: "important"
contextType: "planning"
---
# Goal: One repair version, proven in the running app before it is installed

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** The app never gets stuck on a question, uses no memory for a model nobody asked for, and shows the calendar and Settings as the owner asked. All of it lands in one version.

### Decisions

| ID | Decision |
|----|----------|
| D1 | Loop: graph. Cap: 4 rounds. No-progress exit: an item that fails three times goes to the owner. |
| D2 | Repairs and settings go together in one version. The owner chose this on 31 December 2026. |
| D3 | The main session tries the version in the running app, with its own test home, before it goes on the Mac. |
| D4 | Nothing installs while a meeting records or while the app is open. |
| D5 | A failure that looks like chance is proven so against the published version before it is set aside. |

### What was wrong

| Fault | Cause | Repair |
|-------|-------|--------|
| A question could not be closed and blocked the app | The sheet let go of its alert, so the buttons answered to nothing | The sheet holds the alert until it ends |
| About 4 GB of memory after every launch | The writing model of Computer Use was loaded at each launch and never released | It loads on first use, and freed memory goes back to macOS |
| Google sign-in stayed waiting | A closed browser page left the attempt open | A new click ends the old attempt |
| Events stood twice, names were cut | One event came from two calendars, and overlap used drawn heights | Both copies count as one, overlap uses real times, narrow blocks use small type |
| Settings had no clear order | Pages stood in the order they were built | General first, then A to Z, with the search heading over the whole page |
<!-- /ANCHOR:directive -->

<!-- ANCHOR:completion -->
## 2. COMPLETION CRITERIA

- [ ] `loop.cjs check` prints `ok: true` on this folder
- [ ] Every item of `loop.md` passes its command
- [ ] The dialog, the calendar and the memory were seen right in the running app
- [ ] The library holds as many meetings after the install as before
<!-- /ANCHOR:completion -->
