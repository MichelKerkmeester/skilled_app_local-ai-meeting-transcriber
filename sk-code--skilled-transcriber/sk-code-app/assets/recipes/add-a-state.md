---
title: "Recipe: add a state"
description: "Add a state to a shared part, such as loading on a button. The part page carries the state list."
trigger_phrases:
  - "add a state"
  - "add a loading state"
  - "shared part state"
importance_tier: "important"
contextType: "implementation"
version: 1.0.0.0
---

# Add a state

## 1. OVERVIEW

For a new state on a shared part, such as loading on a button.

## Find

1. Open the part file. For a button, search `TranscriberControlState` in `app/native/sources/native-app/design-system/atoms/button-style.swift`. That search finds the state list.
2. Search `TranscriberForcedInteractionState` in `app/native/sources/native-app/design-system/tokens/forced-state.swift`. The forced state helper draws states that a pointer cannot reach in a picture.
3. Open the part page beside the Swift file. The button page stands at `app/design-system/components/atoms/button/README.md`. Read its States part.
4. Search `"gallery"` in `app/design-system/components.json`. The manifest entry names the gallery picture of the part.
5. Search the part name in `app/assets/screenshots/manifest.tsv`. Note the picture names of the part.

## Change

1. Add the state to the part state list in the part file.
2. Draw the state in the part. Lengths and colours come from tokens. Words come from the page copy file or the part page. Read the change words recipe for the words.
3. Add the state to the forced state helper when a picture must show it.
4. Write the state in the States part of the part page. Say what changes and in which tokens.
5. Draw the gallery picture of the part with the new state. An engineer adds the picture row, the index row and the contact sheet line.

## Look

1. Run `bash scripts/app.sh look <part>` for the part.
2. Run `bash scripts/app.sh look <page>` for one page that uses the part.
3. Read the sheet. The new state must read as a state of the part. It must not read as a new part.

## Check

1. Run `bash scripts/app.sh check-design`.
2. Read the lane first. A shared part change is amber. A review follows with the sheet.
3. Fix each line the check prints. Run look and the check again after each fix.
4. Bring `app/design-system/` along: README, picture and lists. See [the folder rule](../../references/swiftui/design-system-folder.md).

## Hand over

1. Show the sheet path, the lane and the new state in one table.
2. Ask for a design engineer or the operator to review the sheet. You do not finish this change alone.
3. Ask for a review when the state speaks about privacy, deleting, recording, cost or a permission.
4. Stop at a red lane. An engineer takes over.
