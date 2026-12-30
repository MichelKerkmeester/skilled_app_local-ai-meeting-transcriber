---
title: "Format choice: DMG against package"
description: "A few lines comparing a DMG with a .pkg installer for this app, with the recommendation and the deciding reason."
trigger_phrases:
  - "download and updates format choice"
importance_tier: "important"
contextType: "implementation"
---

# Format choice: DMG against package

Written during planning on 2026-12-30 for Stage A. The owner confirms or overturns the recommendation when phase 002 runs; until then the Answer line stays pending. The same choice serves Stage B in phase 010 unchanged.

## DMG

`app/scripts/create_dmg.sh` already builds it: background picture, positioned icons, an Applications link for the drag. In Stage A free mode phase 002 signs it with the owner's identity and no runtime flag; in Stage B phase 010 the same DMG gains runtime, timestamp and notarization. The app's own `post-install-checker.swift` offers the copy-to-Applications step when launched from the mounted DMG (phase 005 extends detection to translocated launches). Sparkle replaces the app in place afterwards, so the install form never gates updates in either stage.

## `.pkg`

A package would force one install location, ask for an administrator password, and need installer-script decisions (what happens to an existing install, where the CLI link goes) plus package signing and its own notarization. Its only gains here are uniformity, which the drag already gives, and volume deployment, which no user of this app has asked for.

## Recommendation

**DMG.** The deciding reason: every piece except the Apple answers already exists and is proved by the scripts' own checks, while a package adds an installer surface that buys nothing for a drag-installed app Sparkle updates in place.

**Answer:** Pending owner confirmation in phase 002.
