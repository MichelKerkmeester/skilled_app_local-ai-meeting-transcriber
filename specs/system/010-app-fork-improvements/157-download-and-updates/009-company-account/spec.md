---
title: "Feature Specification: The company account"
description: "What an organisation enrolment needs, who may sign for the company, who holds the Developer ID and update keys, what happens when a person leaves, and the question to send"
trigger_phrases:
  - "download and updates company account spec"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: The company account

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Planned |
| **Created** | 2026-12-30 |
| **Branch** | `layout-ship` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements/157-download-and-updates |
| **Phase** | 9 of 10 |
| **Predecessor** | 008-public-page-and-install
| **Successor** | 010-developer-id-and-move
| **Handoff Criteria** | The company enrolment needs, signatory question, key custody and leaver steps are inventoried from Apple's enrolment pages at run time, the sendable question is approved, and no enrolment exists until the company itself acts. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** The owner's go-ahead to ask the company. This phase may start before Stage A finishes only on that go-ahead; it buys nothing and enrols nobody by itself. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).

**Owner in person:** Send the approved question to the company, name the company's authorised signatory once the company answers, and confirm who at the company holds Account Holder and Admin roles. The owner personally enrols only if the company names the owner as its signatory.

**Worker:** Inventory the enrolment needs from Apple's pages at run time (reads only), draft the question and the custody and leaver steps, and record every fee and duration as read there. No worker enrols, pays or holds a company credential.
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement

If a membership comes later it is the company's: the company's name is what people see as the developer, the company pays, and the keys must survive individual people. An organisation enrolment needs a legal entity, a D-U-N-S number, a public website and domain mail, and a person legally authorised to bind the company, and Apple verifies the organisation before certificates issue. Until the company answers, the fee, the approval duration and the signatory are UNKNOWN and must not be invented in this packet.

### Purpose

Prepare the company enrolment as a checklist the company itself can execute: what Apple needs, who can sign, who holds the Developer ID and update keys, what happens when a person leaves, and the short question the owner can send.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: planning only, so no runtime behaviour was timed. The facts below are reads, quoted wherever this packet states a number about today.

Read-only reads on 2026-12-30 at `89b71205e` (code) and on the pinned Sparkle 2.9.5 sources (`79bc9e8` in `app/native/Package.resolved`); nothing built, signed, installed or launched for this packet. The installed app is bundle `com.skilled.transcriber`, version `0.1.1.0`, one `arm64` slice, 556 MB, signed by an `Apple Development` certificate, signature flags `0x0` with no hardened runtime, `SUFeedURL` empty, `SUPublicEDKey` present. `scripts/app.sh:246` defaults local builds to the first Apple Development identity and `:267` to :272 builds them `TRANSCRIBER_SKIP_SIGN=1` with that identity and an empty feed. `app/scripts/build_native_app.sh:29` to :30 defaults the feed to this fork's GitHub Releases appcast and carries the public EdDSA key; `:36` to :39 resolves a Developer ID identity for a scripted team; the `SKIP_SIGN` branch (`:617` to :676) signs ad hoc by default, or with any `TRANSCRIBER_SIGN_IDENTITY`, with no hardened runtime, and its own comment (`:624` to :628) says ad-hoc signatures have no stable designated requirement so privacy grants must be re-approved after each rebuild, while a self-signed certificate keeps grants across rebuilds. `app/scripts/create_dmg.sh:185` to :189 requires a Developer ID identity and signs the DMG with runtime and timestamp; `app/scripts/verify_update_flow.sh:378` to :383 hard-requires the runtime flag. Pinned Sparkle 2.9.5: `SUUpdateValidator.m` accepts a bundle update when the EdDSA check against the old public key passes OR the new bundle satisfies the old designated requirement, and its basic policy refuses removal of an EdDSA key or of code signing, with the message that ad hoc signing can be used at minimum; `SUCodeSigningVerifier.m` returns no-requirement success for XPC connections when the host has no team identifier, and its tests note that ad-hoc matching does not succeed; `SUPlainInstaller.m:48` releases the new bundle from quarantine and runs a Gatekeeper scan on macOS 14.4 and later; `SPUBasicUpdateDriver.m:71` aborts updates on a read-only volume, naming translocation. `credential-vault.swift:121` to :143 trusts only the app and CLI paths by `SecTrustedApplicationCreateFromPath`, and background reads fail without a prompt (`:96` to :100). `post-install-checker.swift:74` to :93 offers the Applications copy only for a `/Volumes/` read-only mount. Whether a self-signed signature passes Sparkle's valid-alone check, and the exact first-open words on the current macOS, are UNKNOWN until phases 002 and 003 rehearse them; each phase names that rehearsal. 
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope

- Inventory, read at run time from Apple's enrolment pages: legal entity name and address, D-U-N-S number (and how a company without one requests it), authorised signatory with legal authority to bind the company, company website on its own domain, contact mail on that domain, and an Apple ID for the Account Holder with two-factor sign-in.
- Record the fee amount and approval duration exactly as the pages show them at run time, or UNKNOWN with the page and step that settles each; no figure from memory enters this packet.
- Draft the custody rules: Developer ID private key created and held on a company-controlled Mac, Account Holder plus at least one Admin, encrypted `.p12` escrow in the company's secret store with at least two holders, and the same custody question answered for the Sparkle EdDSA key (kept unchanged from Stage A).
- Draft the leaver steps: same-day removal of App Store Connect access, certificate revoke-and-reissue on the same team if the leaver could reach the private key, and the EdDSA rotation path if the leaver was a sole holder.
- Write the sendable question to the company (two or three sentences) including whether the app, its existing licence notices and bundled model terms fit under the company's name.
- Record the fit decision for the owner and the company: display name and bundle ID under the company, Apache-2.0 and MIT notices unchanged, model-weight terms rechecked for company redistribution.

### Out of Scope

No enrolment, payment, D-U-N-S request or portal action by a worker; no legal advice beyond recording the company's answer. Stage A continues without this phase's answers.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `specs/system/010-app-fork-improvements/157-download-and-updates/spec.md` | Modify (parent) | Open questions and phase map mirror the settled answers |
| `009-company-account/company-account.md` | Create | Enrolment needs read at run time, custody and leaver steps, and the sendable company question |

**Shared parts changed:** None.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | The enrolment needs are inventoried from Apple's pages at run time: legal entity details, D-U-N-S number or its request path, authorised signatory requirement, company website and domain mail, and Account Holder Apple ID requirements, each with the page read and date. |
| REQ-002 | The fee amount and the expected approval duration are recorded exactly as shown at run time, or UNKNOWN with the enrolment step that settles each; no number is carried from memory. |
| REQ-003 | Who may sign for the company is recorded as a role the company must name (a person with legal authority to bind the company), and the owner is recorded as signatory only if the company names the owner. |
| REQ-004 | Key custody is drafted: the Developer ID private key lives on a company-controlled Mac with Account Holder and at least one Admin access and an encrypted escrow copy held by at least two company holders, and the Sparkle EdDSA key's custody across the Stage B move is decided with the same key kept. |
| REQ-005 | Leaver steps are drafted: remove App Store Connect access the same day a person leaves, revoke and reissue the Developer ID certificate on the same team if that person could reach the private key, and rotate the EdDSA key only through a company-signed transition build if that person was a sole holder. |
| REQ-006 | The question to the company is written in two or three sentences the owner can send unchanged, asking for the entity details, signatory and key holders, and whether the app, its licence notices and bundled model terms fit under the company's name. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-007 | The payer and renewal owner are recorded (the company pays; the named renewal role watches the yearly renewal date), read at run time, not assumed. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. A company reader can execute the checklist without asking what Apple needs or who may sign.
SC-002. The sendable question fits in three sentences and asks everything phase 010 needs answered.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | The company has no D-U-N-S number, which can take weeks to obtain | Medium | The inventory names the request path and its UNKNOWN duration at run time; Stage A ships meanwhile and does not wait. |
| Risk | The only key holder leaves the company with the sole private-key copy | High | Custody requires an escrow copy and at least two holders from the first certificate; leaver steps are drafted before any certificate exists. |
| Risk | Enrolment is prepared under the owner's personal Apple ID by habit | High | Every artefact names the company as account and payer; the owner acts only in a company-named role if the company names one. |

Owner: sending the question and naming the roles once the company answers. Worker: checklist drafting from pages read at run time. Risk: high, because custody mistakes are discovered exactly when a person leaves. See the [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS
<!-- /ANCHOR:nfr -->

### Performance

No runtime behaviour changes. Documents only.

### Security

No company credential, D-U-N-S number, personal mail address or key material enters any tracked file; roles are recorded, never secrets.

### Reliability

Keep the [shared gates](../spec.md#shared-gates).

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty case: the company declines. Stage A remains the shipping path and this phase closes with the decline recorded; nothing in Stage A changes.
- Maximum case: the signatory must also hold the Account Holder role and cannot delegate enrolment. The custody draft names a second Admin so keys never sit with one person.
- Failure path: a leaver had sole key access before custody was fixed. The drafted steps revoke and reissue on the same team and rotate EdDSA only through a signed transition build.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Owner: one sendable question and role answers. Worker: page reads and drafting. Risk: high, because key custody outlives every individual.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- UNKNOWN until read at run time: the exact fee, the approval duration, and the D-U-N-S request duration. Each settling step is named in `company-account.md`; no figure is promised here.
- Owner decision: send the question? Recommendation: send the three-sentence text in `company-account.md` unchanged when the owner judges the moment right; Stage A does not wait for the answer.
- Owner and company decision: does the app, with its Apache-2.0 and MIT notices and bundled model terms, fit under the company's name and bundle ID? Recommendation: confirm in writing before phase 010 signs anything; the notices themselves do not change.
- UNKNOWN until the company answers: legal entity details, signatory, website and domain mail, and the named key holders. Settled by the company's reply recorded here.
<!-- /ANCHOR:questions -->
