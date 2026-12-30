---
title: "Implementation Plan: First launch on a clean machine"
description: "The stranger's first ten minutes with the free DMG: Open Anyway rescue, install to Applications, permissions in context, first model, offline words"
trigger_phrases:
  - "download and updates first launch clean machine plan"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: First launch on a clean machine

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift, SwiftUI and AppKit sources under `app/`; shell and Python release tooling under `app/scripts/` and `scripts/`; macOS 14.2 or later.

### Overview

Walk the stranger's path with the free DMG on a clean venue: rescue the blocked open, get the app into Applications, grant each permission when its feature first needs it, download a first model, record a short meeting where a microphone honestly exists, and write down the offline and declined-install words.

### Owner in person

- Provide or approve the clean venue and perform the rescue, drag, prompts and speech steps.
- Speak the short test meeting on the host account if the guest has no microphone.

### Worker

- Prepare the recording form per step so every sentence is quoted with venue and macOS version.
- List each wrong sentence against its owning phase; change nothing here to make the walkthrough pass.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

The [entry condition](spec.md#phase-context) holds.

### Definition of Done

`walkthrough.md` quotes the rescue, install, permission, model, offline and declined-install sentences with their venues, and phase 008 can copy only those rows.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

Observe and quote; defects return to their owning phases. A step a venue cannot honestly perform is labelled with the venue that carried it.

### Key Components

See [Files to Change](spec.md#3-scope).

### Data Flow

Phase 002's DMG and quoted rescue enter the clean venue; observations land in `walkthrough.md`; phases 005 and 008 consume the sentences and the translocation gap.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: None. Defects are fixed in their owning phases, never by editing expectations here first.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Owner rescues and installs the downloaded app; worker quotes each step.
2. Permissions are asked in context, denied paths recorded, then granted where the walkthrough needs them.
3. Model download, offline retry, short meeting and declined-install records are completed and summarised.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Manual walkthrough on the named venue with invented meetings only. No automated suite runs in this phase; the quotes are the evidence.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Phase 002's DMG. The venue is phase 007's judgement applied early: guest for Gatekeeper and prompts, host account for speech.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Discard the guest or throwaway account and its downloads. The host account, real library and production feed were never touched.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
