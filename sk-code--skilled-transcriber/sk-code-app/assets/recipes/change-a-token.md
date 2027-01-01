---
title: "Recipe: change a token"
description: "Change one colour, space, corner or time for the whole app. Start from the Pick a token table in DESIGN.md."
trigger_phrases:
  - "change a token"
  - "change a colour"
  - "change spacing"
importance_tier: "important"
contextType: "implementation"
version: 1.0.0.0
---

# Change a token

## 1. OVERVIEW

For one colour, space, corner or time for the whole app.

## Find

1. Find the need in the Pick a token table in `app/design-system/DESIGN.md`. The table names the one token to pick.
2. Read the Colour ledger below that table in `app/design-system/DESIGN.md`. A hue needs a state. It never marks a plain control.
3. Search `TranscriberTokenCatalog` in `app/native/sources/native-app/design-system/tokens/token-catalog.swift`. The catalog entry gives the plain label and the meaning. The large sections have subsections in the style of `palette.swift`: a header in capitals, one short line on what the group is for, and each meaning on a line of its own. Put a new token in the subsection it belongs to, or add a subsection in the same style.
4. Open the value line. A colour stands in `app/native/sources/native-app/design-system/tokens/palette.swift`. A space or corner step stands in `app/native/sources/native-app/design-system/tokens/step.swift`.
5. Stand the role map beside it. Search `TranscriberModeStyleTests` in `app/design-system/styles/mapping.md`.
6. Search the token name in `app/native/sources/native-app`. Note how many places use it. `spacing16` stands in many files.

## Change

1. Change the value in the one place the catalog names. Change no call site.
2. A new meaning needs a new role. That is an engineer change. Stop and hand over.
3. Run the token export writer named in `DESIGN.md`. It rebuilds `app/design-system/tokens/tokens.json` and the token tables. Commit the rebuilt files beside the value change.
4. Keep the role map in `app/design-system/styles/mapping.md` equal to the theme.

## Look

1. Run `bash scripts/app.sh look <page>` for one page that uses the token.
2. Read the sheet. The sheet path stands last in the output.
3. A colour change moves many pictures. That is right when the value means it. A space change must not move words onto other lines. Look at the longest words.
4. Keep the before and after pictures with `bash scripts/app.sh look <page> --keep` only when the move is the change you meant.

## Check

1. Run `bash scripts/app.sh check-design`.
2. Read the lane first. A token value inside its catalog range is green. Outside the range is amber. A new token is amber.
3. Fix each line the check prints. Run the check again.
4. Bring `app/design-system/` along: README, picture and lists. See [the folder rule](../../references/swiftui/design-system-folder.md).

## Hand over

1. Show the sheet path, the lane and the old and new values.
2. Ask for a review when the lane is amber or red.
3. Ask for a review when the words of the change speak about privacy, deleting, recording, cost or a permission. A colour for a live or warning state needs a review too. Read the Colour ledger again before you hand over.
4. Stop at a red lane. An engineer takes over.
