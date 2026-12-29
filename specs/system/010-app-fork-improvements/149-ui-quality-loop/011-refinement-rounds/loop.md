---
title: "Loop: refinement rounds until 05:00 on 30 December 2026"
description: "Five tracks that run side by side in rounds: interface, design system, speed, logic and tests, each round closed by one joined test and install."
trigger_phrases:
  - "refinement rounds"
  - "ui ux and design system loop"
  - "night loop"
importance_tier: "important"
contextType: "general"
---

# Loop: refinement rounds until 05:00 on 30 December 2026

The owner on 29 December 2026: "Update graph loop that we run iterarive ui ux refinement and design system refinement with somnet alongside speed work and back end logic and tests", "Until 05:00", "Continous unrill 05/00 without waiting on me to answer questions", "Must persist post in session handover st all costs". Later that evening: "we mus ensure perfect token usage, design system adjustability and using untitled ui react livrary as ui foundational reference".

The five tracks wait for nothing and run side by side in every round. A track that is ready early starts its next round at once. `join` takes what is ready and never waits for a slow track, whose work goes into the next round. No round starts after 04:00, and at 05:00 the workers stop on a commit.

| id | after | executor | mutates | evidence bar | verify |
|---|---|---|---|---|---|
| ui-ux |  | Sonnet 5.6 medium looks, another Sonnet 5.6 medium builds, the first one looks again | yes | Did a worker who did not build it look at the drawn pages at 100 and 150 percent, narrow and wide, and is every P0 and P1 it named repaired in the shared part with a test and a new picture it passed? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/011-refinement-rounds/scripts/round_proof.py ui-ux |
| design-system |  | Sonnet 5.6 medium | yes | Are tokens used for what they mean, does a changed token change every place that means it, is each touched part at least as good as its Untitled UI React counterpart and suited to this app, and does a check keep it so? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/011-refinement-rounds/scripts/round_proof.py design-system |
| speed |  | Opus 5.6 medium, the one approved for speed | yes | Is one step of packet 154 or 155 done with a measured before and after and equal results? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/011-refinement-rounds/scripts/round_proof.py speed |
| logic |  | Sonnet 5.6 medium | yes | Is a real fault in recording, transcription, the library, search, the calendar or an export repaired with a test that failed on the old code? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/011-refinement-rounds/scripts/round_proof.py logic |
| tests |  | Opus 5.6 medium, the one approved for tests | yes | Are the tests faster, fewer or steadier with times before and after, and is no protection lost? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/011-refinement-rounds/scripts/round_proof.py tests |
| join | ui-ux, design-system, speed, logic, tests | the main session joins, tests, installs and publishes | yes | Did the full test pass on one joined commit that holds the ready tracks, and does the release build of that commit stand? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/011-refinement-rounds/scripts/round_proof.py join |

A verify command reads the round from the latest open `started` row of `loop-state.jsonl`. A commit of a track carries the footer `Refine: <round>/<track>`, for example `Refine: round-2/logic`. The main session names the test runs of a round in `evidence/<round>.json`, and the proof reads the raw logs again.

repeat: ui-ux, design-system, speed, logic, tests, join over round-1, round-2, round-3, round-4, round-5, round-6
protected: specs/system/010-app-fork-improvements/149-ui-quality-loop/011-refinement-rounds/scripts/round_proof.py
failure cap: 3
