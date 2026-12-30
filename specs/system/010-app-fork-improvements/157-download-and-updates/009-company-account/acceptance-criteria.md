---
title: "Acceptance Criteria: The company account"
description: "Evidence for the company account."
trigger_phrases:
  - "download and updates company account acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: The company account

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/157-download-and-updates/009-company-account`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: The enrolment needs are inventoried from Apple's pages at run time: legal entity details, D-U-N-S number or its request path, authorised signatory requirement, company website and domain mail, and Account Holder Apple ID requirements, each with the page read and date. | Each enrolment need cites its page and read date in `company-account.md`. | Pending | - | - |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: The fee amount and the expected approval duration are recorded exactly as shown at run time, or UNKNOWN with the enrolment step that settles each; no number is carried from memory. | Fee and duration each show their source page or an UNKNOWN with the settling enrolment step. | Pending | - | - |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: Who may sign for the company is recorded as a role the company must name (a person with legal authority to bind the company), and the owner is recorded as signatory only if the company names the owner. | The signatory is recorded as a company-named role with legal authority, owner only if named. | Pending | - | - |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: Key custody is drafted: the Developer ID private key lives on a company-controlled Mac with Account Holder and at least one Admin access and an encrypted escrow copy held by at least two company holders, and the Sparkle EdDSA key's custody across the Stage B move is decided with the same key kept. | Custody names company-controlled storage, two-role access, escrow holders, and the kept EdDSA key decision. | Pending | - | - |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: Leaver steps are drafted: remove App Store Connect access the same day a person leaves, revoke and reissue the Developer ID certificate on the same team if that person could reach the private key, and rotate the EdDSA key only through a company-signed transition build if that person was a sole holder. | Leaver steps cover access removal, same-team certificate reissue and the EdDSA transition path. | Pending | - | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: The question to the company is written in two or three sentences the owner can send unchanged, asking for the entity details, signatory and key holders, and whether the app, its licence notices and bundled model terms fit under the company's name. | The question is two or three sentences, sendable unchanged, covering entity, signatory, holders and fit. | Pending | - | - |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: The payer and renewal owner are recorded (the company pays; the named renewal role watches the yearly renewal date), read at run time, not assumed. | Payer and renewal role are recorded as read at run time. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
