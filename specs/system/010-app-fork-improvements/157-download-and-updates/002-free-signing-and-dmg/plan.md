---
title: "Implementation Plan: Free signing and the DMG"
description: "Build and DMG the app with the free self-signed identity, no hardened runtime, and rehearse the first open and the Sparkle update"
trigger_phrases:
  - "download and updates free signing and dmg plan"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Free signing and the DMG

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift, SwiftUI and AppKit sources under `app/`; shell and Python release tooling under `app/scripts/` and `scripts/`; macOS 14.2 or later.

### Overview

Make the local-dev signing branch into a deliberate free release shape: one owner-kept identity everywhere, no hardened runtime, no timestamp, and a DMG built by the existing artwork path. Then rehearse the three things strangers depend on: identity stability across builds, the first-open rescue, and a Sparkle update that asks for nothing again.

### Owner in person

- Create the self-signed code-signing certificate in person (neutral role name, ten-year validity) and name where its encrypted backup lives.
- Approve the two-build and update rehearsals on a second account or in the VM, and perform any permission prompts a script cannot.
- If the Sparkle rehearsal fails, choose between the recorded fallbacks; the recommendation is ad hoc.

### Worker

- Add the free mode to `build_native_app.sh` and `create_dmg.sh` behind an explicit identity variable, with no team default lookup in free mode.
- Run the two-build designated-requirement readback and the preprod A-to-A update; record permissions, keychain and Gatekeeper outcomes or their absence.
- Record the first-open and translocation sequences verbatim with macOS version, and produce the DMG with sizes and screenshot.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

The [entry condition](spec.md#phase-context) holds.

### Definition of Done

A reader can prove from `rehearsal.md` whether the free identity is stable, quote the first-open rescue, and say whether an update asks for anything again; the DMG exists with measured sizes.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

One identity everywhere, proved by readback, not by intention. Anything the rehearsals cannot prove stays UNKNOWN with the fallback named in phase 001.

### Key Components

See [Files to Change](spec.md#3-scope).

### Data Flow

Owner-created certificate (keychain only) is read by the build scripts' free mode; rehearsal outputs land in `rehearsal.md`; phases 003 onwards consume the DMG and the quoted words, and phase 005 consumes the translocation gap.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: None. The translocation detection repair belongs to phase 005's `post-install-checker.swift` change.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Owner creates the certificate; worker adds free modes to the build and DMG scripts.
2. Worker runs the two-build readback, the DMG build and the A-to-A preprod update rehearsal; owner performs prompts.
3. Worker records first-open and translocation sequences verbatim, takes the DMG screenshot, and takes the fallback decision if a rehearsal failed.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Rehearsals on a second account or VM with fixture data only: `codesign -dvvv` requirement diffs, deep verification, the preprod update acceptance, and quoted dialog words. No production feed is touched and no real library is used.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Phase 001's signature decision and fallback. The certificate creation is the owner's, in person, and costs nothing.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Discard the free DMG and rehearsal builds, remove the free modes from the two scripts, and delete the owner's certificate only if the owner chooses; the preprod channel and the real library were never touched.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
