---
title: "Recipe: change words"
description: "Change a button, a title, an empty state, a hint or an error. The words of a page stand in one copy file."
trigger_phrases:
  - "change the words"
  - "change a button label"
  - "change copy"
importance_tier: "important"
contextType: "implementation"
version: 1.0.0.0
---

# Change words

For a button, a title, an empty state, a hint or an error.

The words of a page stand in one `<page>-copy.swift` file beside the page. Shared words that mean the same everywhere stand in `common-copy.swift`. Change the word there once.

## Find

1. Ask which page, and which words stand there now.
2. Search the exact words in `app/native/sources/native-app`. An example search finds `"Add word"` in `dictionary-view.swift`.
3. Look for a list named `<Page>...Copy` in that place. `DictionaryEmptyCopy` stands in `app/native/sources/native-app/dictionary-view.swift`. `DictionaryPageCopy` stands in `app/native/sources/native-app/dictionary-list-layout.swift`. If the words stand elsewhere, move them into the copy list. Use the constant in every place that means the same thing. A shared word joins `common-copy.swift` only where every place means the same. Search `"Cancel"` in `app/native/sources/native-app` to see the shared case.

## Change

4. Edit the text only. Keep `\(...)` parts as they are.
5. Follow the word rules. A button is a verb and a thing. Use sentence case. Use `…` and never three dots. An error carries no blame. An empty state names the next step.
6. Check three neighbours. The hint, the VoiceOver label and the action panel row must read the same constant, so they cannot drift apart.

## Look

7. Run `bash scripts/app.sh look <page>`.
8. Check the longest text at 150 percent. Nothing may be cut. One changed word changes one picture.

## Check

9. Run `bash scripts/app.sh check-design`.
10. A test that repeats the old words: point it at the constant. Never weaken what it proves.
11. Bring `app/design-system/` along: README, picture and lists. See [the folder rule](../references/swiftui/design-system-folder.md).

## Hand over

12. Show the before and after sheet and the old and new words in one table. Keep the changed pictures with `bash scripts/app.sh look <page> --keep` when the sheet shows only the change you meant.
13. Ask for a review if the words speak about privacy, deleting, recording, cost or a permission.
