---
title: "Implementation Plan: Update channel and keys"
description: "The EdDSA key that serves both stages, the signed appcast, preprod and production feeds, and the bad-release withdrawal rehearsal"
trigger_phrases:
  - "download and updates update channel and keys plan"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Update channel and keys

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift, SwiftUI and AppKit sources under `app/`; shell and Python release tooling under `app/scripts/` and `scripts/`; macOS 14.2 or later.

### Overview

Fix one EdDSA pair for both stages, serve and verify a free-signed preprod update through it, and rehearse withdrawal, so phase 005 can build in-app behaviour on a channel that already works and phase 010 inherits the same key.

### Owner in person

- Confirm or generate the key pair in person and name the backup location.
- Approve the preprod assets on GitHub.

### Worker

- Wire preprod and production feed shapes for free-signed builds; run signature verification before any test install.
- Rehearse withdrawal on preprod and record the client-visible result.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

The [entry condition](spec.md#phase-context) holds.

### Definition of Done

`channel-record.md` proves a verified preprod update, the both-stages key rule, the full-only delta decision, and a rehearsed withdrawal.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

One key, one feed writer, drafts before publication. The feed is proved on preprod before any in-app copy promises it.

### Key Components

See [Files to Change](spec.md#3-scope).

### Data Flow

Phase 001's keep-or-generate answer and phase 002's free builds feed the preprod channel; phase 005 tests behaviour against it; phase 006 publishes production through the same writer.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: None.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Owner confirms or generates the pair; worker records home, backup and the both-stages rule.
2. Worker serves the preprod feed, updates a test build, and verifies the signature before install.
3. Worker rehearses withdrawal and records the client result.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Preprod channel only: signature verification output, updated-version readback, and the withdrawal client check. Production hosts nothing until phase 006.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Phases 001 and 002. The key act is the owner's; no purchase is involved.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Withdraw the preprod assets and return to the previous preprod build; the production feed was never published and the key pair stays with the owner.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
