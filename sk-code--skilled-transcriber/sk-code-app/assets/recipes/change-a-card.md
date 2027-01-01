---
title: "Recipe: change a card"
description: "Change the layout of one card or part on one page. An agent does the change and pictures judge it."
trigger_phrases:
  - "change a card"
  - "change the layout"
  - "preview one part"
importance_tier: "important"
contextType: "implementation"
version: 1.0.0.0
---

# Change a card

## 1. OVERVIEW

For the layout of one card or part on one page. A designer does not do this alone. An agent does it and pictures judge it.

## Find

1. Search `TranscriberCard` in `app/native/sources/native-app/design-system/organisms/card.swift`. A card takes values and small closures. It names no controller.
2. Open its page beside the Swift file at `app/design-system/components/organisms/card/README.md`. Read the Anatomy and States parts.
3. Search `TranscriberPageBar` in `app/native/sources/native-app`. The page bar stands once on a page, under the window title.
4. Search `struct TodayCard` in `app/native/sources/native-app/meetings-today-overview.swift` for a page card that stands in its page file.
5. Search `TranscriberDetailPane` in `app/native/sources/native-app` when the card stands beside a list.
6. Search the picture names of the part in `app/assets/screenshots/manifest.tsv`. The names tell you which pictures look will draw.

## Change

1. Change the part file only. Keep its inputs as values and closures. Name no controller and no store in the part.
2. Lengths come from tokens or the part Metrics. Words come from the page copy file. Read the change words recipe for the words.
3. Keep a padding that protects a focus ring. The comment beside it says so. Do not fix it away.
4. A new layout on the page itself is an agent change. The agent states the old and new layout in one table before it edits.

## Look

1. Run `bash scripts/app.sh look <page>` for the page of the card.
2. Run `bash scripts/app.sh look <part>` to preview one part in all its states.
3. Read the sheet. Compare parts, order, alignment, sizes, type and colour. Say each difference in one line.
4. Draw the page at 150 percent in your head from the sheet. Nothing may be cut and no control may overlap another.

## Check

1. Run `bash scripts/app.sh check-design`.
2. Read the lane first. A shared part change is amber. A review follows with the sheet.
3. Fix each line the check prints. Run look and the check again after each fix.
4. Bring `app/design-system/` along: README, picture and lists. See [the folder rule](../../references/swiftui/design-system-folder.md).

## Hand over

1. Show the sheet path, the lane and the table of the layout change.
2. Ask for a design engineer or the operator to review the sheet. You do not finish this change alone.
3. Ask for a review when the change touches privacy, deleting, recording, cost or a permission.
4. Stop at a red lane. An engineer takes over. Pulling, dragging and keys stay tries in the running app. A picture proves none of them.
