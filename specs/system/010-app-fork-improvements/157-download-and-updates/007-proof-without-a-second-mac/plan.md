---
title: "Implementation Plan: Proof without a second Mac"
description: "A macOS VM guest as the clean machine where it is honest, host second account where it is not, and the full free-install and update matrix"
trigger_phrases:
  - "download and updates proof without a second mac plan"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Proof without a second Mac

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift, SwiftUI and AppKit sources under `app/`; shell and Python release tooling under `app/scripts/` and `scripts/`; macOS 14.2 or later.

### Overview

Run the full free-install and update matrix on the venues that exist: a fresh macOS VM guest for everything Gatekeeper, Sparkle, prompts and refusals, the host second account for microphone and speech, with each row naming its venue and quoting its words.

### Owner in person

- Operate the guest and the second account; perform prompts, rescue steps and the live-meeting guard case.
- Speak the short test meetings on the host account.

### Worker

- Execute each matrix case on its named venue and quote the observed words with read-backs.
- Return every defect to its owning phase and re-prove it here after the fix.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

The [entry condition](spec.md#phase-context) holds.

### Definition of Done

`matrix.md` carries a quoted, venue-labelled row per case and an honest UNKNOWN list; phase 008 copies only rows whose venue can carry them.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

Venue per case, reason per venue. A guest proves guest behaviour perfectly and hardware behaviour not at all.

### Key Components

See [Files to Change](spec.md#3-scope).

### Data Flow

Phase 006's published artifacts enter the guest and the second account; rows land in `matrix.md`; defects loop to phases 002 to 006; phase 008 prints only proved rows.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: None. Defects are fixed in their owning phases, never by editing expectations here first.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Worker enumerates guest capabilities (audio devices, capture, restorable versions) and records them before any case runs.
2. Guest rows: rescue, install, translocation, update, corruption, wrong signature, no-disk, offline.
3. Host rows: microphone, speech, system audio where available, and the live-meeting guard; defects loop to owners and are re-proved.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

The matrix itself is the test: quoted dialogs, hash-verified hosted artifacts, library read-backs before and after update, and refusal cases with the previous version proven intact.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Phase 006's rehearsed command and artifacts. The guest needs a macOS restore image for this Apple-silicon Mac; its availability is enumerated, not assumed.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Discard the guest and throwaway account rows and return defects to their phases; no production client, real library or host permission database was used as evidence.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
