---
title: "Feature Specification: Decisions and the free signature"
description: "Settle the free Stage A signature, bundle, licences, version and update key before any DMG is promised"
trigger_phrases:
  - "download and updates decisions and free signature spec"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Decisions and the free signature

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
| **Phase** | 1 of 10 |
| **Predecessor** | None
| **Successor** | 002-free-signing-and-dmg
| **Handoff Criteria** | A signed decision record, the signature comparison and the script disposition answer every question phases 002 to 008 need, or name it UNKNOWN with the check that settles it; the company questions are recorded for phase 009 and nothing is bought. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** Nothing. It can start tomorrow with no purchase and no account. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).

**Owner in person:** Confirm the settled fact of 2026-12-30 that no paid Apple membership is bought now, run the Sparkle key presence check in person, read only the Apple Development certificate's expiry year and whether its subject carries a name or mail address (never the values), search the display name for trademark conflicts, and answer the bundle, version, architecture and publisher questions. Sending the company question is not this phase's act; phase 009 owns it.

**Worker:** Read-only work only: licence and bundled-weight inventory, the disposition of every release script for free mode, the signature comparison from code and pinned Sparkle sources, and the decision record draft. No account, no payment, no certificate and no key material is touched.
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement

The owner does not pay for the Apple Developer Program now, and if a membership comes later it is the company's, not a personal one. The release scripts still assume a Developer ID certificate, a notary profile, a hardened-runtime gate and a Sparkle key that may or may not be ours. Choosing the wrong free signature would re-ask for microphone, screen and accessibility permission after every update, prompt for keychain access each time, or publish the owner's name or mail address inside every downloaded app; choosing a changing update key would make the later move to the company's identity expensive.

### Purpose

Record the Stage A decisions that phases 002 to 008 rely on: the free signing identity and why, hardened runtime off in Stage A, bundle ID and display name with a trademark check, licence notices and bundled weights, minimum macOS and architectures, the version scheme, who may publish, and the Sparkle EdDSA key with the rule that the same key serves Stage A and Stage B. The comparison and recommendation live in `signature-choice.md`; the answers live in `decisions.md`.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: planning only, so no runtime behaviour was timed. The facts below are reads, quoted wherever this packet states a number about today.

Read-only reads on 2026-12-30 at `89b71205e` (code) and on the pinned Sparkle 2.9.5 sources (`79bc9e8` in `app/native/Package.resolved`); nothing built, signed, installed or launched for this packet. The installed app is bundle `com.skilled.transcriber`, version `0.1.1.0`, one `arm64` slice, 556 MB, signed by an `Apple Development` certificate, signature flags `0x0` with no hardened runtime, `SUFeedURL` empty, `SUPublicEDKey` present. `scripts/app.sh:246` defaults local builds to the first Apple Development identity and `:267` to :272 builds them `TRANSCRIBER_SKIP_SIGN=1` with that identity and an empty feed. `app/scripts/build_native_app.sh:29` to :30 defaults the feed to this fork's GitHub Releases appcast and carries the public EdDSA key; `:36` to :39 resolves a Developer ID identity for a scripted team; the `SKIP_SIGN` branch (`:617` to :676) signs ad hoc by default, or with any `TRANSCRIBER_SIGN_IDENTITY`, with no hardened runtime, and its own comment (`:624` to :628) says ad-hoc signatures have no stable designated requirement so privacy grants must be re-approved after each rebuild, while a self-signed certificate keeps grants across rebuilds. `app/scripts/create_dmg.sh:185` to :189 requires a Developer ID identity and signs the DMG with runtime and timestamp; `app/scripts/verify_update_flow.sh:378` to :383 hard-requires the runtime flag. Pinned Sparkle 2.9.5: `SUUpdateValidator.m` accepts a bundle update when the EdDSA check against the old public key passes OR the new bundle satisfies the old designated requirement, and its basic policy refuses removal of an EdDSA key or of code signing, with the message that ad hoc signing can be used at minimum; `SUCodeSigningVerifier.m` returns no-requirement success for XPC connections when the host has no team identifier, and its tests note that ad-hoc matching does not succeed; `SUPlainInstaller.m:48` releases the new bundle from quarantine and runs a Gatekeeper scan on macOS 14.4 and later; `SPUBasicUpdateDriver.m:71` aborts updates on a read-only volume, naming translocation. `credential-vault.swift:121` to :143 trusts only the app and CLI paths by `SecTrustedApplicationCreateFromPath`, and background reads fail without a prompt (`:96` to :100). `post-install-checker.swift:74` to :93 offers the Applications copy only for a `/Volumes/` read-only mount. Whether a self-signed signature passes Sparkle's valid-alone check, and the exact first-open words on the current macOS, are UNKNOWN until phases 002 and 003 rehearse them; each phase names that rehearsal. 
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope

- Record in `decisions.md`: no paid membership now (owner fact, 2026-12-30); a company membership later only in phase 009; the free signature recommendation from `signature-choice.md`; hardened runtime off in Stage A and on in Stage B; bundle ID, display name and trademark result; minimum macOS and architectures; version scheme; who may publish; the Sparkle key's home, backup and loss consequence; and the rule that the EdDSA key and bundle ID never change between stages.
- Write `signature-choice.md` in this folder: ad hoc, the present Apple Development certificate, and a self-signed certificate kept by the owner judged on permission survival, keychain readability, Sparkle acceptance, duration, and personal data shown to downloaders, with file and line evidence and one recommendation.
- Write `script-disposition.md` in this folder: usable, needs change (what), or drop for every release script in free mode, including the empty-feed rule in `scripts/app.sh`, the Developer ID lookups in `create_dmg.sh` and `release.sh`, the runtime gate in `verify_update_flow.sh`, and the Homebrew cask step.
- Name every unchecked fact UNKNOWN with the exact settling check and its owner. No number is invented; any future fee is read on the enrolment pages in phase 009, never from this packet.

### Out of Scope

No purchase or enrolment preparation, no certificate creation, no key generation or export by a worker, no code change, no release, and no legal advice beyond recording the owner's own trademark search result and inventorying the licences already in the tree.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `specs/system/010-app-fork-improvements/157-download-and-updates/spec.md` | Modify (parent) | Open questions and phase map mirror the settled answers |
| `001-decisions-and-free-signature/decisions.md` | Create | The signed decision record phases 002 to 008 read |
| `001-decisions-and-free-signature/signature-choice.md` | Create | Ad hoc against Apple Development against self-signed, with one recommendation |
| `001-decisions-and-free-signature/script-disposition.md` | Create | Usable, needs change, or drop for every release script in free mode, with evidence |

**Shared parts changed:** None.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | The decision record states that Stage A is free with no paid membership bought now, that a later membership is the company's and is planned only in phase 009, and that no phase of Stage A waits for a purchase. |
| REQ-002 | The signature comparison judges ad hoc signing, the present Apple Development certificate, and a self-signed certificate kept by the owner on each of: microphone, screen recording, accessibility and input-monitoring permission survival across an update; keychain readability without a new prompt; whether pinned Sparkle 2.9.5 accepts same-identity updates; how long the identity lasts; and what personal data of the owner a downloader can read from the signature, and ends in one recommendation with its reason. |
| REQ-003 | The decision record reconciles the three licence layers (root Apache-2.0, `app/LICENSE` MIT, and `app/NOTICE` with bundled notices) and lists every model weight file shipped inside the app bundle with its terms, before any DMG is built. |
| REQ-004 | The decision record settles bundle ID (keep `com.skilled.transcriber` or change), display name and its trademark check with search date, minimum macOS (today 14.2 in `app/xcode/project.yml:13`), architectures (today `arm64` only, `app/scripts/build_native_app.sh:45`), the version scheme every script must agree on including how the first public version compares with the installed `0.1.1.0`, and who may publish. |
| REQ-005 | The decision record states whether a Sparkle EdDSA private key matching the tracked public key exists on this Mac, where it lives, where its backup lives, who may use it, the consequence of its loss, and the rule that this same key pair serves Stage A and the Stage B move. |
| REQ-006 | The decision record decides hardened runtime off in Stage A with its reasons from the build scripts and pinned Sparkle sources, and on in Stage B, so no later phase re-argues it. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-007 | Each decision carries a recommendation with its reason, so a delegated answer is one word from the owner. |
| REQ-008 | The script disposition gives a verdict and the concrete free-mode change for every script named in In Scope, including the empty-feed rule in `scripts/app.sh` and the runtime gate in `verify_update_flow.sh`. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. A reader can answer, from `decisions.md` and `signature-choice.md` alone, which free signature Stage A uses and why, what a downloader can learn about the owner from it, how long it lasts, who publishes, and where the update signing key lives.
SC-002. Every row of `script-disposition.md` ends in usable, needs change with the change named, or drop, and no row rests on a fact marked UNKNOWN without naming its settling check.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | The Sparkle private key is not on this Mac because only the public key was copied from upstream | High | Owner runs the presence check in person; if absent, the record decides a new key pair in phase 004 and the one manual reinstall today's installs then need, since today's builds carry an empty feed. |
| Risk | The present Apple Development certificate is treated as the free identity because local builds already use it | High | The comparison records its holder name or mail address exposure, its expiry, and its non-transfer to a company team; the recommendation in `signature-choice.md` is argued before any use. |
| Risk | A bundled model weight may not be redistributable inside a public DMG | High | The inventory lists weight files and terms before phase 002; a weight whose terms refuse redistribution is downloaded on first launch instead, decided here. |
| Dependency | Portal, keychain and trademark facts only the owner can read | Medium | Worker tasks stop at the recorded UNKNOWN and its check; the owner reports values only as categories (present or absent, expiry year, carries name or mail: yes or no), never the values themselves. |

Owner: the signature, key and name answers in person. Worker: half a day of reading. Risk: high, because a wrong signature or key answer poisons every later phase. See the [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS
<!-- /ANCHOR:nfr -->

### Performance

No runtime behaviour changes. The audit reads files only.

### Security

No secret is written down: no key material, no password, no certificate subject, no email address. The public key is referenced by its file and line, never copied.

### Reliability

Keep the [shared gates](../spec.md#shared-gates).

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty case: the private key check shows no key. The record decides new-key generation in phase 004 and a manual first reinstall for today's installs, which pin an empty feed.
- Maximum case: the recommended self-signed identity proves unacceptable in phase 002's Sparkle rehearsal. The fallback named in `signature-choice.md` (ad hoc, with its re-asked permissions stated) is recorded here as the pre-agreed alternative, so phase 002 does not improvise.
- Failure path: a bundled weight's terms refuse redistribution. The DMG plan changes to download-at-first-launch for that weight, decided here and built in phase 003.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Owner: key, certificate-category and name checks in person, no purchase. Worker: half a day of reading. Risk: high, because the signature and key answers bind every later phase and the Stage B move.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- Owner decision: confirm no paid Apple membership now and a company membership later only (settled fact, 2026-12-30). Recommendation: record it; phase 009 holds the company questions.
- Owner decision: the free signature. Recommendation: a self-signed code-signing certificate kept by the owner, with a neutral role name and a ten-year validity, gated by phase 002's rehearsals; ad hoc is the fallback; the present Apple Development certificate is not recommended because every downloader can read its holder's name or mail address from the signature. Certificate expiry year and subject type are UNKNOWN until the owner reads the categories in person.
- Owner decision: does a Sparkle private key matching the tracked public key exist on this Mac, where does it live, and where is the backup? Recommendation: the owner checks in person; keep a present key, generate only if absent; the same key serves Stage A and Stage B. UNKNOWN until that check.
- Owner decision: keep bundle ID `com.skilled.transcriber` and the name Skilled Transcriber? Recommendation: keep both, because bundle ID is what makes the Stage B move cheap. UNKNOWN: the trademark result, settled by the owner's search recorded with its date.
- Owner decision: Apple silicon only and minimum macOS 14.2, and the version scheme? Recommendation: keep both; adopt three-part `x.y.z` with build equal to short version, first public version greater than `0.1.1.0`. UNKNOWN: whether any reachable user owns an Intel Mac.
- Owner decision: who may publish? Recommendation: the owner only until phase 006's rehearsal and phase 007's proof pass.
<!-- /ANCHOR:questions -->
