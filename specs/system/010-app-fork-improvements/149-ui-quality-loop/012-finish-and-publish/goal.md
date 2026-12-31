---
title: "Goal: Finish, prove, publish and install the present work until 06:00 on 31 December 2026"
description: "The directive of the second night loop: the open work ends in one tested, published and installed app, without a question to the owner."
trigger_phrases:
  - "finish and publish goal"
  - "work until 06:00"
importance_tier: "important"
contextType: "planning"
---
# Goal: Finish, prove, publish and install the present work until 06:00 on 31 December 2026

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** Making and changing calendar events feels like Notion Calendar and is safe, every calendar can be seen, and one tested app with this work is published and installed when the owner wakes up.

### Decisions

| ID | Decision |
|----|----------|
| D1 | Loop: graph. Cap: 4 rounds. No-progress exit: an item that fails three times is left out, written in `open-questions.md`, and the rest goes on. |
| D2 | The loop runs until 06:00 on 31 December 2026. No new full test after 05:00. Then the main session writes one report. |
| D3 | The main session never waits for the owner. A choice with a recommendation takes the recommended, safe one. What needs a person is put aside in `open-questions.md`, and the work goes on with the next item. The next session claims the handover and goes on at once. |
| D4 | Never done without the owner: deleting something they made, removing a function, a new look or place of a page, buying, mail to a guest, a write to a real calendar, a sign-in or key, a force push, the upload of the speech models, a change of an account or a setting of the Mac, publishing a download. |
| D5 | Workers: Mistral 5 Flash through the Vibe CLI, high by default and max for complex work. DeepSeek V4.1 Flash, high or max, gives a second view on interface work before it is joined. No other model without asking. |
| D6 | Events are saved as in Notion Calendar: without guests by themselves, with guests only by a press on Send invite or Send update. Every write goes through the one commit gate. |
| D9 | Small and fast: the smallest change that does the work, one rule in one place, a table test in place of many page tests, no fixed sleeps. Each piece is read for this before it is joined, and the full test may not get slower without a reason. |
| D10 | Efficient architecture and setup: a value is worked out once and handed on, nothing unchanged is read again, heavy work stays off the main thread. After the publish two models look at the calendar code and the build and test setup, read only. Small sure gains are built, a larger rebuild waits for the owner with its measured gain. |
| D11 | The main session goes on at once when a worker, build or test ends, and checks every 15 minutes in case a signal was missed. A new session sets that check again. |
| D8 | The Calendar page can show every calendar of the Mac and the accounts. Events without a meeting are hidden until the person turns them on. What the page shows never changes reminders, prompts or automatic recording. |
| D7 | Nothing installs while a meeting records. A version is published only after the full test, the release build and the privacy scans are clean. A check that fails under load and passes three of three alone counts as passed and is named in the report. |
<!-- /ANCHOR:directive -->

<!-- ANCHOR:completion -->
## 2. COMPLETION CRITERIA

- [ ] `loop.cjs check` prints `ok: true` on this folder
- [ ] Every item of `loop.md` passes `finish_proof.py <item>`
- [ ] `open-questions.md` holds every choice made for the owner and every one left to them
- [ ] The report of 06:00 is written and sent
<!-- /ANCHOR:completion -->
