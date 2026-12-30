---
title: "Implementation Plan: The company account"
description: "What an organisation enrolment needs, who may sign for the company, who holds the Developer ID and update keys, what happens when a person leaves, and the question to send"
trigger_phrases:
  - "download and updates company account plan"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: The company account

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift, SwiftUI and AppKit sources under `app/`; shell and Python release tooling under `app/scripts/` and `scripts/`; macOS 14.2 or later.

### Overview

Turn the company enrolment into a checklist the company can execute: entity, D-U-N-S, signatory, website and domain mail read from Apple's pages at run time; fee and duration recorded only as shown; key custody with escrow and at least two holders; leaver steps; and a three-sentence question the owner can send.

### Owner in person

- Send the approved question and record the company's answers as roles and facts, never credentials.
- Confirm the Account Holder, signatory and Admin roles once the company names them.

### Worker

- Read Apple's organisation enrolment pages at run time and inventory every need with its page and date.
- Draft custody, leaver steps and the sendable question in `company-account.md`.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

The [entry condition](spec.md#phase-context) holds.

### Definition of Done

A company reader can execute enrolment from `company-account.md` alone, and the owner can send its three-sentence question unchanged.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

Read at run time, record roles not secrets, and never let one person be a single point of key failure.

### Key Components

See [Files to Change](spec.md#3-scope).

### Data Flow

The owner's send goes to the company; answers land as roles in `company-account.md`; phase 010 consumes the team, signatory and custody answers. Stage A never waits for this flow.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: None.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Worker reads the enrolment pages and drafts the checklist, custody and leaver steps.
2. Owner approves and sends the three-sentence question.
3. Company answers are recorded as roles and facts; open items stay UNKNOWN with their settling step.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Documents only. Reader check: every enrolment need cites the page read and date, every fee or duration is as shown or UNKNOWN with its step, and no secret appears.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

The owner's go-ahead to ask. Phase 010 waits for this phase's answers; Stage A does not.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Delete this phase's documents and send nothing. No account was created and no company was contacted by a worker.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
