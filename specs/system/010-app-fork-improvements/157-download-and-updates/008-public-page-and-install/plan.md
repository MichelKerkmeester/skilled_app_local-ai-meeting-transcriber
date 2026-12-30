---
title: "Implementation Plan: The page for people"
description: "The public install page for the free build: download, Open Anyway rescue, checksum, uninstall that protects the library, and the one manual reinstall"
trigger_phrases:
  - "download and updates public page and install plan"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: The page for people

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift, SwiftUI and AppKit sources under `app/`; shell and Python release tooling under `app/scripts/` and `scripts/`; macOS 14.2 or later.

### Overview

Write the public page from proved sentences only: download, drag or offer, the observed Open Anyway rescue, checksum, automatic updates afterwards, uninstall that protects the library, and the one manual reinstall today’s empty-feed installs need.

### Owner in person

- Approve the final texts and turn the draft release public by hand.
- Create an own Homebrew tap only if that option is taken.

### Worker

- Draft README and release-page texts sentence by sentence from phase 007 rows.
- Prove the checksum command on a clean download and keep the committed appcast matching the served feed.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

The [entry condition](spec.md#phase-context) holds.

### Definition of Done

`page-record.md` traces every behavioural sentence to its proved row, the checksum command runs true, and the owner publishes.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

Print only what was observed, on the venue that observed it. Warnings before the download button.

### Key Components

See [Files to Change](spec.md#3-scope).

### Data Flow

Phase 007 rows and phase 003 paths become page sentences; the owner's yes publishes; phase 010 later replaces the rescue sentences only after its own proof.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: None.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Worker drafts the page from matrix rows; owner approves the warning order.
2. Worker proves the checksum command on a clean download.
3. Owner publishes; worker records the trace and the served-feed match.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Reader checks plus the executed checksum command. No app behaviour changes.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Phase 007's matrix. No purchase is involved.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Revert the README wording and return the release to draft; the served feed and installed apps are untouched until the owner republishes.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
