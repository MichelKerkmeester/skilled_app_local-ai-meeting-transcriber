---
title: "Implementation Plan: Decisions and the free signature"
description: "Settle the free Stage A signature, bundle, licences, version and update key before any DMG is promised"
trigger_phrases:
  - "download and updates decisions and free signature plan"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Decisions and the free signature

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift, SwiftUI and AppKit sources under `app/`; shell and Python release tooling under `app/scripts/` and `scripts/`; macOS 14.2 or later.

### Overview

Give every later phase one recorded set of owner decisions: free now and company later, the free signature with its evidence, bundle ID and name, licences and bundled weights, minimum macOS and architectures, version scheme, hardened runtime off in Stage A, who may publish, and where the Sparkle private key lives. Stage A can start tomorrow with this phase; nothing in it is bought.

### Owner in person

- Confirm the no-purchase fact and the company-later direction, and answer the signature recommendation or choose the recorded fallback.
- Run the Sparkle key presence check in person. Never paste, print or send key material; report only present or absent and where the backup will live.
- Read the Apple Development certificate only as categories: expiry year, and whether the subject carries a personal name or mail address. Report the categories, never the subject.
- Search the display name for trademark conflicts and record the date and result; answer architecture, macOS minimum, version and publisher questions.

### Worker

- Inventory licences from root `LICENSE`, `app/LICENSE`, `app/NOTICE`, `scripts/check_licenses.sh` and the licence files it names, plus a size listing of weight files inside the installed bundle, read-only.
- Read every release script end to end and write the free-mode disposition with line evidence.
- Write `signature-choice.md` from the build scripts and the pinned Sparkle 2.9.5 sources, and draft `decisions.md` with a recommendation per question.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

The [entry condition](spec.md#phase-context) holds.

### Definition of Done

A reader can answer which free signature Stage A uses and why, what a downloader can learn from it, whether hardened runtime is on, who publishes, and where the update key lives, from `decisions.md` and `signature-choice.md` alone.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

One decision record, one signature comparison, one script disposition. A fact nobody could check stays UNKNOWN with its settling check named; it never becomes a Yes from memory.

### Key Components

See [Files to Change](spec.md#3-scope).

### Data Flow

Owner-held facts (key presence, certificate categories, trademark result) and worker file reads land in `decisions.md`; phases 002 to 008 read that record and change nothing it settles without a new owner answer. Phase 009 reads only the recorded company-later direction.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: None.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Owner runs the key presence check and reads the certificate categories; owner records the name search.
2. Worker inventories licences and bundled weights and reads every release script.
3. Worker writes `signature-choice.md` and drafts `decisions.md`; the owner answers each recommendation and the record is signed off in the phase summary.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Documents only. The checks are reader checks: every script named in In Scope has a verdict row with a line reference, every licence file `scripts/check_licenses.sh` names is listed or marked UNKNOWN with its settling check, the signature table covers all five named criteria for all three identities, and no tracked file gains a secret. No test suite runs in this phase.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Nothing. It can start tomorrow without buying anything.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Delete the two new documents. Nothing was changed outside this folder and no account, certificate or key state was altered.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
