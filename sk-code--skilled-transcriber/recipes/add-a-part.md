---
title: "Recipe: add a part"
description: "Add a new small part and use it on a page. The manifest entry and the page beside the Swift file come first."
trigger_phrases:
  - "add a part"
  - "build a small badge part"
  - "new shared part"
importance_tier: "important"
contextType: "implementation"
version: 1.0.0.0
---

# Add a part

For a new small part that a page uses. A designer asks for this. An engineer builds it.

## Find

1. Search `"swiftType"` in `app/design-system/components.json`. The manifest holds one entry per shared part.
2. Open [the README template](../assets/templates/design-system-readme-template.md). Copy the Part form of section 3 for the new page.
3. Open a worked page beside its Swift file. The badge page stands at `app/design-system/components/atoms/badge/README.md`. Search `## Where it is used` in that file for the last block.
4. Pick the tier folder of the part. Atoms stand in `app/native/sources/native-app/design-system/atoms`. Molecules and organisms have their own folders beside it.
5. Search `GATE_TEST_FILTERS` in `scripts/gate-config.sh`. A new test suite stands there and in one shard under `app/scripts`.

## Change

1. Write the part file in its tier folder. It takes values and closures. It names no controller and no store.
2. Add the manifest entry in `app/design-system/components.json` with name, tier, swiftType, file and page.
3. Write the part page beside the Swift file from the README template. Run its three checks. Never edit inside a generated marker by hand.
4. Draw a gallery sample of the part for its picture. An engineer files the picture and its index rows.
5. Use the part on its page. Words stand in the page copy file. Lengths come from tokens or the part Metrics.
6. Add the suites of the part to `scripts/gate-config.sh` and to one shard in `app/scripts/run_ci_test_shard.sh` in the same change.
7. Add the feature catalog line and the changelog entry. An engineer confirms both.

## Look

1. Run `bash scripts/app.sh look <part>` for the new part.
2. Run `bash scripts/app.sh look <page>` for the page that uses it.
3. Read the sheet. The part must look at home on the page. Its states must read at a glance.

## Check

1. Run `bash scripts/app.sh check-design`.
2. Read the lane first. A new part is amber. A review follows with the sheet.
3. Fix each line the check prints. Run look and the check again after each fix.
4. Bring `app/design-system/` along: README, picture and lists. See [the folder rule](../references/swiftui/design-system-folder.md).

## Hand over

1. Show the sheet paths, the lane and the manifest entry.
2. Ask for a design engineer or the operator to review the sheets. You do not finish this change alone.
3. Ask for a review when the part speaks about privacy, deleting, recording, cost or a permission.
4. Stop at a red lane. An engineer takes over.
