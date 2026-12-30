---
title: "Feature Specification: One release command and CI"
description: "One command publishes the free DMG and feed from a clean tree, with hosted re-verification; company mode joins in phase 010; CI stays secret-free"
trigger_phrases:
  - "download and updates release command and ci spec"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: One release command and CI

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
| **Phase** | 6 of 10 |
| **Predecessor** | 005-updates-in-the-app
| **Successor** | 007-proof-without-a-second-mac
| **Handoff Criteria** | One command runs every free-mode gate in order, stops at the first failure with the release still a draft, re-downloads and hash-verifies the hosted DMG and feed before publication, resumes after interruption, and CI builds unsigned with no secrets. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** Phases 004 and 005, so the command publishes a channel that already works. Phase 010 adds company mode to this same command; it does not rebuild it. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).

**Owner in person:** Give the yes for the first real tag, push and publication (the command pushes `main`, the tag and a metadata branch, and opens a pull request), and stay present for the run. Keys and the certificate never leave this Mac by the owner's choice recorded here.

**Worker:** Adapt the proven release shape into one command with a free mode now and a company mode seam for phase 010, plus the free-mode verifier gates. CI holds no secret and never signs.
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement

The upstream release command proves a good shape (clean tree, exact `main`, draft-first publication, hosted re-download and hash compare, feed gate, resume) but every step assumes Developer ID, notarization, a runtime flag and a notary profile. Stage A needs that same command with the sign, DMG and verify steps in free mode now, written so Stage B later flips one mode instead of forking a second command that drifts.

### Purpose

Publish Stage A through one honest command: tests and privacy gates, free signing, DMG, draft upload, hosted re-verification in free mode, feed publication, and only then a public release, with the owner's yes inside the command.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: planning only, so no runtime behaviour was timed. The facts below are reads, quoted wherever this packet states a number about today.

Read-only reads on 2026-12-30 at `89b71205e` (code) and on the pinned Sparkle 2.9.5 sources (`79bc9e8` in `app/native/Package.resolved`); nothing built, signed, installed or launched for this packet. The installed app is bundle `com.skilled.transcriber`, version `0.1.1.0`, one `arm64` slice, 556 MB, signed by an `Apple Development` certificate, signature flags `0x0` with no hardened runtime, `SUFeedURL` empty, `SUPublicEDKey` present. `scripts/app.sh:246` defaults local builds to the first Apple Development identity and `:267` to :272 builds them `TRANSCRIBER_SKIP_SIGN=1` with that identity and an empty feed. `app/scripts/build_native_app.sh:29` to :30 defaults the feed to this fork's GitHub Releases appcast and carries the public EdDSA key; `:36` to :39 resolves a Developer ID identity for a scripted team; the `SKIP_SIGN` branch (`:617` to :676) signs ad hoc by default, or with any `TRANSCRIBER_SIGN_IDENTITY`, with no hardened runtime, and its own comment (`:624` to :628) says ad-hoc signatures have no stable designated requirement so privacy grants must be re-approved after each rebuild, while a self-signed certificate keeps grants across rebuilds. `app/scripts/create_dmg.sh:185` to :189 requires a Developer ID identity and signs the DMG with runtime and timestamp; `app/scripts/verify_update_flow.sh:378` to :383 hard-requires the runtime flag. Pinned Sparkle 2.9.5: `SUUpdateValidator.m` accepts a bundle update when the EdDSA check against the old public key passes OR the new bundle satisfies the old designated requirement, and its basic policy refuses removal of an EdDSA key or of code signing, with the message that ad hoc signing can be used at minimum; `SUCodeSigningVerifier.m` returns no-requirement success for XPC connections when the host has no team identifier, and its tests note that ad-hoc matching does not succeed; `SUPlainInstaller.m:48` releases the new bundle from quarantine and runs a Gatekeeper scan on macOS 14.4 and later; `SPUBasicUpdateDriver.m:71` aborts updates on a read-only volume, naming translocation. `credential-vault.swift:121` to :143 trusts only the app and CLI paths by `SecTrustedApplicationCreateFromPath`, and background reads fail without a prompt (`:96` to :100). `post-install-checker.swift:74` to :93 offers the Applications copy only for a `/Volumes/` read-only mount. Whether a self-signed signature passes Sparkle's valid-alone check, and the exact first-open words on the current macOS, are UNKNOWN until phases 002 and 003 rehearse them; each phase names that rehearsal. 
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope

- One command (`bash app/scripts/release.sh <version>` from a clean exact `main`) in free mode by default: test gate, licence and local-only-entitlement gates, free-signed build, DMG, draft release, hosted re-download with hash compare, feed upload and read-back, then publication.
- A company mode seam: the same command and step order with Developer ID signing, hardened runtime, timestamp, notarization, stapling and the notarized verifier gates enabled by phase 010; free mode never silently picks up a company default.
- `verify_update_flow.sh` free mode: EdDSA signature, deep code-signing validity, feed shape, DMG hash and bundle versions required; the runtime flag and Gatekeeper/staple checks required only in company mode (`--require-notarized`).
- Secret-free CI: unsigned build, the repository's secret-free suites, and a fixture appcast validation in `--skip-dmg` mode; no certificate, notary password or Sparkle key in CI.
- A deliberate-failure rehearsal (dirty tree or failing gate refuses before publication, release still draft) and a resume rehearsal after an interrupted run.
- `RELEASE_CHECKLIST.md` rewritten to match: free mode factual now, company sections marked Stage B and owned by phase 010.

### Out of Scope

No second release command for Stage B, no signing or notarization in CI, no Homebrew cask publication, and no publication before phase 007's proof except the draft rehearsals this phase runs.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `specs/system/010-app-fork-improvements/157-download-and-updates/spec.md` | Modify (parent) | Open questions and phase map mirror the settled answers |
| `app/scripts/release.sh` | Modify | Free mode now, company mode seam for phase 010, same step order and gates |
| `app/scripts/verify_update_flow.sh` | Modify | Free-mode gates; runtime and notarized checks only in company mode |
| `app/scripts/RELEASE_CHECKLIST.md` | Modify | Free mode factual, company sections marked Stage B |
| `.github/workflows/` | Create | Secret-free CI: unsigned build, secret-free suites, fixture appcast check |

**Shared parts changed:** None.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | One command (`bash app/scripts/release.sh <version>` from a clean exact `main`) runs every free-mode gate in order and stops at the first failure with the GitHub release still a draft; the preprod command does the same for its channel. |
| REQ-002 | The test gate is the repository's CI entry or plain `swift test` as phase 001 decided, and the privacy gates (`check_licenses.sh`, local-only entitlements on bundle and in-DMG app) run before any upload. |
| REQ-003 | The hosted DMG is re-downloaded and hash-compared, the feed is uploaded and read back, and only then does the release turn public, reusing the publication gate's existing order checks. |
| REQ-004 | Free-mode verification requires the EdDSA signature, deep code-signing validity, feed shape and DMG hash, and does not require the hardened-runtime flag or Gatekeeper/staple acceptance; company mode (phase 010) requires both. |
| REQ-005 | CI holds no certificate, notary password or Sparkle key and never signs; its workflow builds unsigned, runs the secret-free suites, and validates a fixture appcast in `--skip-dmg` mode. |
| REQ-006 | A deliberate failure rehearsal (dirty tree or a failing gate) proves the command refuses before publication, and a rerun after success-in-progress resumes instead of duplicating the release. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-007 | `RELEASE_CHECKLIST.md` matches the adapted command section by section, with the upstream site steps and the official-cask step removed or retargeted exactly as decided, and company sections marked Stage B. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. A rehearsal run publishes a draft whose hosted DMG and feed re-verify, and a deliberate failure leaves nothing public.
SC-002. CI completes with no secret present and no signature produced.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Free mode silently inherits a Developer ID or notarized default from an environment variable | High | Mode is an explicit command choice with the identity resolved and printed before the build; a missing free identity stops the run instead of falling back. |
| Risk | The verifier's runtime gate rejects every free build or, worse, is deleted instead of mode-gated | Medium | The gate becomes mode-specific with both modes rehearsed: free passes without runtime, company (phase 010) still requires it. |
| Risk | Publication happens before hosted verification | High | Draft-first order is kept from the proven shape and re-proved by the failure rehearsal. |

Owner: the publication yes. Worker: command and CI. Risk: high, because this command is the only path to a public release. See the [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS
<!-- /ANCHOR:nfr -->

### Performance

The command runs the established test entry; no speed-group suites are pulled into the release gate.

### Security

No certificate, notary credential or Sparkle key enters CI, a workflow file or a log line; signing stays on the owner's Mac in both modes.

### Reliability

Keep the [shared gates](../spec.md#shared-gates).

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty case: the tree is dirty or a gate fails. The command stops, the draft stays a draft, and the refusal sentence is quoted.
- Maximum case: the run is interrupted after upload. A rerun resumes and re-verifies instead of duplicating the release or the feed item.
- Failure path: hosted hash differs from local. Publication stops and the mismatched artifact is named.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Owner: one publication yes per real release. Worker: command modes, verifier modes and CI. Risk: high, because every public artifact flows through here.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- UNKNOWN until the rehearsal: whether the interrupted-run resume works for a free-mode draft exactly as for the upstream shape. Settled by the resume rehearsal here.
- Owner decision: which test entry is the release gate, per phase 001. Recommendation: the repository CI entry CI already runs.
<!-- /ANCHOR:questions -->
