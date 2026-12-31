---
title: "Loop: finish and publish until 06:00 on 31 December 2026"
description: "A graph from the open calendar work and pictures over one full test to a published and installed app."
trigger_phrases:
  - "finish and publish loop"
  - "second night loop"
importance_tier: "important"
contextType: "general"
---

# Loop: finish and publish until 06:00 on 31 December 2026

The owner on 30 December 2026: "We must be able to continue autonomously persisted post in session handover dont wait for me to answer questions, continue as recommended always and push things back to do need human decisions untill i wake up at 06:00", "Save to state, goal, graph loop". Later that evening: "Can we add full calendar support? Also seeing your own apple calendar or other calendars? Even when no live meeting is attached, toggleable?", "Add to loop goal state", "Continue autonomously with cli vibe", "Wakeup every 15 min to check in", "Prevent over engineering, and slow test bloat along the way", "We want efficient architectures and setups", "Make sure this persist post in session handover and loop".

| id | after | executor | mutates | evidence bar | verify |
|---|---|---|---|---|---|
| calendar-feel |  | Mistral 5 Flash high builds, the main session reads and joins | yes | Are the five felt gaps of phase 152/015 joined, with passed calendar suites? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/012-finish-and-publish/scripts/finish_proof.py calendar-feel |
| calendar-pictures |  | Mistral 5 Flash high draws, the main session looks | yes | Do the Calendar pictures show named calendars and no empty panel section, joined with passed suites? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/012-finish-and-publish/scripts/finish_proof.py calendar-pictures |
| calendar-saving | calendar-feel | Mistral 5 Flash max builds, the main session reads and joins | yes | Is saving as in Notion Calendar joined behind the one commit gate, with passed suites? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/012-finish-and-publish/scripts/finish_proof.py calendar-saving |
| every-calendar | calendar-feel | Mistral 5 Flash max builds, DeepSeek Flash looks, the main session reads and joins | yes | Can every calendar of the Mac and the accounts be shown on the page, are events without a meeting hidden until a switch shows them, and do reminders and automatic recording not change? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/012-finish-and-publish/scripts/finish_proof.py every-calendar |
| full-test | calendar-pictures, calendar-saving, every-calendar | the main session | yes | Did the full test, the speed group and the release build pass on one joined commit with all of this work? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/012-finish-and-publish/scripts/finish_proof.py full-test |
| screenshots | full-test | the main session draws, looks and files | yes | Do the README pictures and lists belong to the tested app? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/012-finish-and-publish/scripts/finish_proof.py screenshots |
| publish | screenshots | the main session | yes | Do both remotes hold the tested app? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/012-finish-and-publish/scripts/finish_proof.py publish |
| install | full-test | the main session | yes | Is the tested build the installed app, with a whole library? | python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/012-finish-and-publish/scripts/finish_proof.py install |

The main session names the commits and run folders in `evidence.json`. The proof reads git and the raw logs itself.

protected: specs/system/010-app-fork-improvements/149-ui-quality-loop/012-finish-and-publish/scripts/finish_proof.py
baseline: skip calendar-pictures because its pictures were joined and named in evidence.json before the item was started, and the proof was seen to fail before that
baseline: skip calendar-saving because its proof was named in evidence.json before the runner took its first measurement, so that measurement already passed
baseline: skip screenshots because the pictures were stored before the item was started, and the check was seen to fail just before that with a stale picture list
baseline: skip install because the tested build was installed right after the full test, before the item was started
failure cap: 3
