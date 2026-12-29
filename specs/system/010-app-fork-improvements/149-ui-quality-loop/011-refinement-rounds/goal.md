---
title: "Goal: Refine the whole app in rounds until 05:00 on 30 December 2026"
description: "The directive of the night loop: five tracks side by side, no questions to the owner, every round joined, tested, installed and published."
trigger_phrases:
  - "refinement rounds goal"
  - "work until 05:00"
importance_tier: "important"
contextType: "planning"
---
# Goal: Refine the whole app in rounds until 05:00 on 30 December 2026

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** The interface, the design system, the speed, the logic and the tests of Skilled Transcriber get better in every round, and each round ends in an app that works.

### Decisions

| ID | Decision |
|----|----------|
| D1 | Loop: rotation. Cap: 6 rounds. No-progress exit: a round without one joined repair ends the loop with a report. |
| D2 | The loop runs without a break until 05:00 on 30 December 2026. No new round after 04:00. At 05:00 the workers stop on a commit and the main session writes one report. |
| D3 | The main session does not wait for the owner. Where a choice is open it takes the safest one that can be turned back, writes it down in `open-questions.md` and goes on. A session handover does not change this: the next session claims the note and goes on at once. |
| D4 | Never done without the owner, so left out and written in `open-questions.md`: deleting something the owner made, removing a function, a new look for a page, buying, mail to a guest, a write to a real calendar, a force push, the upload of the speech models, a change of an account or a setting of the Mac. |
| D5 | Workers: Sonnet 5.6 medium for the interface, the design system and the logic. Two Opus 5.6 medium at most, one for speed and one for tests. At most 12 workers in all. After 05:00 no new worker without asking. |
| D6 | A small change that repairs a broken rule goes in by itself. A change of look or place is drawn before and after and waits for the owner. |
| D7 | Nothing installs while a meeting records. The library is copied first, the app must still be open after a minute, and it is closed again when the owner had closed it. A round is published only after the full test, the release build and both privacy scans are clean. A check that fails under load and passes three of three alone counts as passed and goes to the tests track. |
| D8 | "pause" from the owner stops everything on the external disk at once. "resume" starts it again. |
<!-- /ANCHOR:directive -->

## 2. THE TRACKS

- **ui-ux.** One worker looks at the drawn pages as a person would, in this order: meetings and folders, meeting page, calendar, people and dictionary, chat and terminal, settings and templates, notch and recording, onboarding. It names faults against the seven rules and `DESIGN.md` with a weight. Another worker repairs P0 and P1. The first one looks again.
- **design-system.** The owner on 29 December: "we mus ensure perfect token usage, design system adjustability and using untitled ui react livrary as ui foundational reference". So in this order:
  1. *Tokens.* Every size, space, colour, type step, radius, line, shadow and duration on a page or in a part comes from a named token with a meaning. No raw number, no token used for something else, no unused token.
  2. *Adjustable.* Changing one token changes every place that means it, and nothing else. A test draws the parts with changed tokens and finds what did not follow.
  3. *Untitled UI React is the foundation, not the limit.* The owner: "regarding untitled dont be too rigid and do make it even better and suited for our app". Take the anatomy, sizes, states and keys that help, leave what does not fit a dense Mac app, and go further where our app needs more. Being different is no fault, being weaker is. Each component page says what it is based on and what was made for this app.
  4. Double parts, missing states, and documents or drawings that do not match the code.
- **speed.** Packets 155 and 154, one step after another.
- **logic.** Sound that gets lost, wrong speakers, damaged or slow library writes, search that misses, calendar writes, exports and hooks. Faults come from reading the code and are proven by a failing test.
- **tests.** Faster, fewer and steadier. No protection is lost.

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] `loop.cjs check` prints `ok: true` on this folder
- [ ] Each closed round passes `round_proof.py join <round>`
- [ ] The app of the last clean round is installed and published
- [ ] `open-questions.md` holds every choice made for the owner and every one left to them
- [ ] The report of 05:00 is written and sent
<!-- /ANCHOR:completion -->
