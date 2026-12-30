---
title: "Feature Specification: Developer ID, notarization and the move"
description: "The company's Developer ID build with hardened runtime, notarization in Apple's order, and the rehearsed move of free installs to the company identity"
trigger_phrases:
  - "download and updates developer id and move spec"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Developer ID, notarization and the move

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
| **Phase** | 10 of 10 |
| **Predecessor** | 009-company-account
| **Successor** | None
| **Handoff Criteria** | The first company build is Developer ID signed, hardened, notarized and stapled; a free install takes it as a Sparkle update with the same EdDSA key, notices its one-time permission and keychain prompts, and keeps its library intact; the way back to the free build is proved manual. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** Phase 009's company team, signatory and custody answers, and phase 008's published free build to move from. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).

**Owner in person:** In the company team: create the Developer ID Application certificate on the company-controlled Mac and store it under the custody phase 009 drafted, store the notary profile in person, approve test-account rehearsals, and give the go-ahead before the production bundle ID is rebuilt under the company identity.

**Worker:** Enable company mode in the phase 006 command, run the notarization order and the A-to-B move rehearsal on test venues, and record exactly what a person notices. Certificate and notary secrets stay with their owners.
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement

Changing the Apple signing identity is the one step that can ask for permissions and keychain access again, because macOS grants hang on the designated requirement. Stage A was built so this move is cheap: same bundle ID, same support directory, same Sparkle EdDSA key. Pinned Sparkle accepts the identity change when the EdDSA check against the old public key passes and the new Developer ID signature is valid on its own, so installs should receive a company build as an ordinary update, notice one round of permission prompts and possibly one keychain Allow, and lose nothing.

### Purpose

Turn on everything Stage B adds and nothing it repeats: company Developer ID signing with hardened runtime and timestamp, notarization and stapling in Apple's order, the same DMG, feed, key and release command in company mode, and the rehearsed one-time move of existing free installs.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: planning only, so no runtime behaviour was timed. The facts below are reads, quoted wherever this packet states a number about today.

Read-only reads on 2026-12-30 at `89b71205e` (code) and on the pinned Sparkle 2.9.5 sources (`79bc9e8` in `app/native/Package.resolved`); nothing built, signed, installed or launched for this packet. The installed app is bundle `com.skilled.transcriber`, version `0.1.1.0`, one `arm64` slice, 556 MB, signed by an `Apple Development` certificate, signature flags `0x0` with no hardened runtime, `SUFeedURL` empty, `SUPublicEDKey` present. `scripts/app.sh:246` defaults local builds to the first Apple Development identity and `:267` to :272 builds them `TRANSCRIBER_SKIP_SIGN=1` with that identity and an empty feed. `app/scripts/build_native_app.sh:29` to :30 defaults the feed to this fork's GitHub Releases appcast and carries the public EdDSA key; `:36` to :39 resolves a Developer ID identity for a scripted team; the `SKIP_SIGN` branch (`:617` to :676) signs ad hoc by default, or with any `TRANSCRIBER_SIGN_IDENTITY`, with no hardened runtime, and its own comment (`:624` to :628) says ad-hoc signatures have no stable designated requirement so privacy grants must be re-approved after each rebuild, while a self-signed certificate keeps grants across rebuilds. `app/scripts/create_dmg.sh:185` to :189 requires a Developer ID identity and signs the DMG with runtime and timestamp; `app/scripts/verify_update_flow.sh:378` to :383 hard-requires the runtime flag. Pinned Sparkle 2.9.5: `SUUpdateValidator.m` accepts a bundle update when the EdDSA check against the old public key passes OR the new bundle satisfies the old designated requirement, and its basic policy refuses removal of an EdDSA key or of code signing, with the message that ad hoc signing can be used at minimum; `SUCodeSigningVerifier.m` returns no-requirement success for XPC connections when the host has no team identifier, and its tests note that ad-hoc matching does not succeed; `SUPlainInstaller.m:48` releases the new bundle from quarantine and runs a Gatekeeper scan on macOS 14.4 and later; `SPUBasicUpdateDriver.m:71` aborts updates on a read-only volume, naming translocation. `credential-vault.swift:121` to :143 trusts only the app and CLI paths by `SecTrustedApplicationCreateFromPath`, and background reads fail without a prompt (`:96` to :100). `post-install-checker.swift:74` to :93 offers the Applications copy only for a `/Volumes/` read-only mount. Whether a self-signed signature passes Sparkle's valid-alone check, and the exact first-open words on the current macOS, are UNKNOWN until phases 002 and 003 rehearse them; each phase names that rehearsal. 
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope

- A company Developer ID build: the phase 009 team's certificate, hardened runtime flag read back, secure timestamp, exact approved entitlements, local-only verifier passing, deep verification passing.
- Notarization and stapling of app then DMG in Apple's order, Gatekeeper and staple validation on the hosted artifact, measured sizes, hosted hash match.
- The A-to-B move rehearsal on a test venue: a free install receives the first company build through the served feed with no DMG reinstall and no Open Anyway step, because the EdDSA key is unchanged.
- The person-visible move recorded verbatim: each re-asked permission (microphone, screen recording, accessibility, input monitoring) with its in-context sentence, the keychain Allow prompt if it appears, and the library, settings, models and credentials read back intact.
- The way back proved: Sparkle refuses the downgrade, so the previous free DMG is reinstalled manually on the test copy and the library still opens; the page sentence for it is recorded for phase 008's successor wording.
- Company mode in the phase 006 command publishing the rehearsed build as a draft first, with the page updated afterwards: company name as developer, rescue steps removed only on this proof.

### Out of Scope

No new DMG format, feed, EdDSA key, in-app behaviour or second release command; those were built once in Stage A. No personal-team certificate anywhere in this phase, and no publication before the move rehearsal passes.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `specs/system/010-app-fork-improvements/157-download-and-updates/spec.md` | Modify (parent) | Open questions and phase map mirror the settled answers |
| `app/scripts/release.sh` | Modify | Company mode enabled through the phase 006 seam; step order unchanged |
| `app/scripts/verify_update_flow.sh` | Modify | Only if company-mode gates need the phase 009 team defaults; otherwise unchanged and cited |
| `README.md` | Modify | Company developer name and removal of rescue steps, only after the move proof |
| `010-developer-id-and-move/rehearsal.md` | Create | Move record: update acceptance, prompts quoted, library and credential read-backs, way-back proof |

**Shared parts changed:** None. The rehearsal uses script environment overrides, not shared-part changes.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | The company build carries a Developer ID Application signature on the phase 009 team, `codesign -dvvv` shows the hardened-runtime flag and a timestamp, nested Sparkle helpers, frameworks and bundled libraries pass `codesign --verify --deep --strict`, and the entitlements are exactly the approved set with `verify_local_only_entitlements.sh` passing. |
| REQ-002 | `verify_update_flow.sh --require-notarized` passes on the company build: app notarized and stapled before DMG creation, DMG signed, notarized and stapled in that order, `spctl` accepts app and DMG, staples validate, and local and hosted SHA-256 hashes match after a draft re-download. |
| REQ-003 | A free install takes the first company build as a Sparkle update through the served feed with the EdDSA key unchanged: no DMG reinstall and no Open Anyway step, proved on a test venue with the previous free version's library present. |
| REQ-004 | What the person notices is recorded verbatim: each re-asked permission with its in-context sentence, the one keychain Allow prompt if it appears, and the clear statement of what survived, so phase 008's successor wording can be written from evidence. |
| REQ-005 | Library survival is read back on the test venue: meeting counts, a setting and a downloaded model identical before and after the move, and one vault credential readable after any Allow prompt, with the bundle ID unchanged throughout. |
| REQ-006 | The way back is proved manual: Sparkle refuses the downgrade to the free build, the last free DMG reinstalls over the moved library on the test copy and opens it with the same read-backs, and the refusal and reinstall words are quoted. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-007 | Unless a bundled library or helper fails under hardened runtime, in which case the smallest entitlement exception is named with the failing load as evidence, or the library is signed to the company team instead; no blanket exception. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. A free install becomes a company build through one ordinary update, notices one round of prompts at most, and keeps its library, settings, models and credentials.
SC-002. The public page can drop the rescue steps and name the company as developer only because this phase proved both.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | The EdDSA key was rotated during Stage A, so the identity-change update is refused | High | Phase 004's both-stages rule keeps the key; the rehearsal proves acceptance before publication, and a refusal stops the phase with its sentence quoted. |
| Risk | Hardened runtime blocks a bundled library or helper at load | Medium | The smallest named exception with failing-load evidence, or signing the library to the company team; the notarization log is the evidence either way. |
| Risk | A person expects the way back to be an automatic downgrade | Medium | Sparkle refuses downgrades; the manual free-DMG reinstall is proved here and worded on the page. |
| Dependency | The company team, certificate custody and notary profile from phase 009 | Medium | No company signing starts on a personal certificate; missing answers keep this phase at its entry gate. |

Owner: certificate and notary acts in the company team, in person. Worker: company mode, notarization order and move rehearsal. Risk: high, because this is the only phase that asks existing users for anything again. See the [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS
<!-- /ANCHOR:nfr -->

### Performance

Hardened runtime adds no user-visible cost; notarization wait time is recorded as observed, never promised.

### Security

The Developer ID private key stays under phase 009 custody on the company-controlled Mac; no certificate name beyond the company team, password or key material enters a tracked file.

### Reliability

Keep the [shared gates](../spec.md#shared-gates).

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty case: no prompt appears at the move because a grant was never given in Stage A. The record states which permissions were undecided and therefore asked fresh, not re-asked.
- Maximum case: every permission and the keychain prompt appear together. Each is recorded separately with its sentence so the page can list them honestly.
- Failure path: the update is refused. The free build keeps running with its library intact, the refusal is quoted, and nothing publishes.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Owner: company certificate and notary acts in person. Worker: mode enablement and the move rehearsal. Risk: high, because existing users notice this phase and no other.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- UNKNOWN until the rehearsal: the exact prompt sequence at the move on the named macOS, and whether the keychain prompt appears. Settled in `rehearsal.md` with words quoted.
- UNKNOWN until the notarization run: Apple's answer and wait for the company build. Settled by the submission record here, never promised in advance.
- Owner decision carried from phase 009: the EdDSA key's company holders. Recommendation: the same key, new named holders under company custody, no rotation at the move.
<!-- /ANCHOR:questions -->
