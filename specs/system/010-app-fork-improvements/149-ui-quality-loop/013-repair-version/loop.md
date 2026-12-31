---
title: "Loop: the repair version of 31 December 2026"
description: "A graph from the joined repairs over one full test and a try in the running app to an installed and published version."
trigger_phrases:
  - "repair version loop"
importance_tier: "important"
contextType: "general"
---

# Loop: the repair version of 31 December 2026

The owner on 31 December 2026: "cant close dialog either so app is stuck", "performance also bad", and by choice "Repairs and settings together".

| id | after | executor | mutates | evidence bar | verify |
|---|---|---|---|---|---|
| repairs |  | the main session | yes | Do the catalogue, the pictures and the design source agree with the repaired app? | python3 -I scripts/checks/check_catalog_anchors.py --catalog app/feature-catalog --root app && python3 -I scripts/checks/check_readme_images.py --root . |
| full-test | repairs | the main session | yes | Did every suite and the speed group pass on this commit? | bash app/scripts/run_ci_tests.sh |
| release | full-test | the main session | yes | Does the signed release build of this commit stand? | codesign --verify --deep --strict "/Volumes/ExternalSSD/caches/transcriber/repair-rel/stage/Skilled Transcriber.app" |
| try | release | the main session | no | Do the dialog, the calendar and the memory behave in the running app? | grep -q "^RESULT: PASS" specs/system/010-app-fork-improvements/149-ui-quality-loop/013-repair-version/try.md |
| install | try | the main session | yes | Is the tried build the installed app, with a whole library? | cmp "/Volumes/ExternalSSD/caches/transcriber/repair-rel/stage/Skilled Transcriber.app/Contents/MacOS/Transcriber" "/Applications/Skilled Transcriber.app/Contents/MacOS/Transcriber" |
| publish | install | the main session | yes | Do both remotes hold this commit? | git ls-remote origin main |

protected: app/scripts/run_ci_tests.sh
baseline: skip repairs because the repairs were joined before this loop was written
failure cap: 3
