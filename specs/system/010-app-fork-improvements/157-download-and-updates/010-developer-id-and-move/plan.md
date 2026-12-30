---
title: "Implementation Plan: Developer ID, notarization and the move"
description: "The company's Developer ID build with hardened runtime, notarization in Apple's order, and the rehearsed move of free installs to the company identity"
trigger_phrases:
  - "download and updates developer id and move plan"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Developer ID, notarization and the move

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift, SwiftUI and AppKit sources under `app/`; shell and Python release tooling under `app/scripts/` and `scripts/`; macOS 14.2 or later.

### Overview

Enable company mode in the existing release command: company Developer ID signing with hardened runtime and timestamp, notarization and stapling in Apple's order, then the rehearsed move in which a free install receives the company build through the unchanged EdDSA key and notices at most one round of prompts.

### Owner in person

- Create the Developer ID certificate in the company team on the company-controlled Mac and store the notary profile in person.
- Approve test-venue rehearsals and the production publication yes.

### Worker

- Enable company mode through the phase 006 seam; run build, notarization, DMG and hosted verification in the existing order.
- Run the A-to-B move rehearsal and the manual way-back proof; quote every prompt and read-back.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

The [entry condition](spec.md#phase-context) holds.

### Definition of Done

`rehearsal.md` proves a free install updated to a notarized company build with its library intact, lists the one-time prompts verbatim, and proves the manual way back.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

Same DMG, feed, key and command; only the Apple identity, runtime and notarization change. The move is an ordinary update because the EdDSA key never changed.

### Key Components

See [Files to Change](spec.md#3-scope).

### Data Flow

Phase 009's team and custody feed company mode; the rehearsed build moves a test free install; phase 008's page wording is then updated from the move record.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: None. The rehearsal uses script environment overrides, not shared-part changes.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Owner creates the company certificate and notary profile; worker enables company mode.
2. Worker builds, notarizes, staples and DMGs in Apple's order and verifies the hosted draft.
3. Worker runs the move rehearsal and way-back proof; owner approves publication and page updates.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Test venues only: deep signature verification, notarized verifier gates, hosted hash read-back, the A-to-B update acceptance, prompt quotes, and library and credential read-backs before and after.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Phase 009's company answers and phase 008's published free build. Phase 006's command seam is the only machinery added to.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Keep the company release a draft, reinstall the last free DMG on test copies, and restore free mode as the command default; moved test libraries read back unchanged either way.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
