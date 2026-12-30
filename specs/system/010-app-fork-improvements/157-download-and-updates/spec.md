---
title: "Feature Specification: Download and updates for everyone"
description: "A free downloadable DMG with automatic Sparkle updates first, then the company's Developer ID move, in ten phases"
trigger_phrases:
  - "download and updates phase parent spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: phase-parent-spec | v2.3 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Download and updates for everyone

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
| **Parent Packet** | system/010-app-fork-improvements |
| **Phase** | 157 |
| **Predecessor** | `116-identity-cleanup` for the identity-launch and library-copy precedent |
| **Successor** | None |
| **Handoff Criteria** | Stage A: a stranger can download the free DMG from GitHub Releases, rescue and install it, and receive later versions automatically. Stage B, when the company enrols: the same installs receive the company's notarized build as an ordinary update. Each claim is proved on its named venue in phases 002, 003 and 007 (Stage A) and 010 (Stage B). |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement

Today there is nothing to download. The README teaches building from source, the installed app is Apple Development signed with an empty update feed, and the upstream release scripts assume a Developer ID certificate, a notary profile and a hardened-runtime gate. The owner does not pay for the Apple Developer Program now, and if a membership comes later it is the company's. So the order is reversed from the obvious one: first a free DMG on GitHub Releases with automatic Sparkle updates, as far as macOS allows without paying Apple; then, as its own later phases, the company's Developer ID, notarization and the move of existing installs. Everything both stages share (DMG, feed, EdDSA key, in-app behaviour, release command, public page) is built once in Stage A and only re-pointed at the company identity in Stage B.

### For the owner, in plain words

Stage A costs nothing and can start tomorrow. You keep one self-signed signing certificate of your own making, with a neutral name on it and ten years of validity, and never show anyone your name or mail address in a signature. A worker builds the DMG with that certificate, with no hardened runtime, and lays out the honest first-open trouble: macOS blocks a downloaded app that Apple has not notarized, so each person opens System Settings, Privacy and Security, after the blocked try, presses Open Anyway, signs in, and opens again. That rescue is once per person, not once per update: Sparkle downloads later versions itself, clears their quarantine and pre-scans them, so updates arrive without another rescue. The catch of the free path is permission patience. macOS keeps microphone, screen and accessibility grants tied to the signing identity, called the designated requirement. Ad hoc signing changes that identity on every build, so grants are re-asked after every update; your kept certificate does not change, so grants and keychain sign-ins should survive updates. Phase 002 proves that on two builds before anything public promises it, and if the proof fails the fallback is ad hoc signing with its re-asking stated plainly, never the development certificate whose holder name or mail address every downloader could read. A person who runs the app from the DMG or from Downloads is running a moved copy Apple calls translocated; Sparkle refuses to update such a copy, and the app already offers to copy itself into Applications from a DMG. Phase 005 extends that offer to translocated launches so nobody is stranded without knowing why. Today's installs still need one manual reinstall because their update feed is empty; after that, updates flow. Stage B changes only the Apple identity: the company enrols as an organisation, pays, and holds the Developer ID key; the build gains hardened runtime and notarization; existing installs receive the company build through the same Sparkle feed and the same update key, notice one round of permission questions and possibly one keychain Allow prompt, and keep their library. Proof without a second Mac: a macOS virtual machine on this Mac is a real clean macOS for the blocked-open rescue, install, translocation, permission prompts and Sparkle refusals, but it has no honest microphone or system-audio capture, so speech rows run on a second account on this Mac instead.

### Purpose

Get the app to a place where repo users download a DMG, install it natively and receive automatic updates outside the Mac App Store, in ten phases: eight for the free stage that stands on its own, then the company account, then Developer ID, notarization and the move. Phase 001 settles the free signature before anything is built; phase 002 proves it; phases 003 to 008 take the free build to a public page without redoing anything for Stage B. Phases 009 and 010 come later and change only the Apple identity, the runtime and notarization gates, and the page's developer name and rescue steps.

**Read in the code and the pinned Sparkle sources on 2026-12-30, not built or launched for this packet.** The installed app is `com.skilled.transcriber` `0.1.1.0`, one `arm64` slice, 556 MB, Apple Development signed, no hardened runtime, empty `SUFeedURL`, `SUPublicEDKey` present. Sparkle `2.9.5` is pinned (`79bc9e8`); its interface is complete and merely inert while the feed is empty. `app/scripts/build_native_app.sh:29` to `:30` defaults the feed to this fork's GitHub Releases appcast and carries the public EdDSA key, `:36` to `:39` resolves a Developer ID identity, and the `SKIP_SIGN` branch (`:617` to `:676`) signs ad hoc or with any named identity with no runtime, its comment (`:624` to `:628`) stating that ad hoc has no stable designated requirement while a self-signed certificate keeps grants across rebuilds. Pinned Sparkle `SUUpdateValidator.m` accepts a bundle update when the EdDSA check against the old public key passes **or** the new bundle satisfies the old designated requirement, refuses removal of the EdDSA key or of code signing (its message allows ad hoc at minimum), and `SUCodeSigningVerifier.m` lets XPC connections through with no requirement when the host has no team identifier; its tests note ad hoc matching does not succeed. `SUPlainInstaller.m:48` releases quarantine on the new bundle and pre-scans it; `SPUBasicUpdateDriver.m:71` refuses updates from a read-only or translocated copy. `credential-vault.swift:121` trusts the app by path-based trusted application, so a changed designated requirement means a new keychain prompt, which `identity-launch.swift:97` already anticipates. `post-install-checker.swift:74` offers the Applications copy only from `/Volumes/` mounts today. Facts nobody could check are UNKNOWN in the phases with the rehearsal that settles them; no number is invented anywhere in this packet.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope

Decisions for the free signature and everything it binds; a free-signed DMG with no hardened runtime and the two-build identity rehearsal; the first-open rescue on a current macOS, step by step, and whether Sparkle updates repeat it; translocation behaviour and the in-app move offer; first launch on clean venues including permissions, model download and the offline case; the EdDSA key and feeds used unchanged by both stages; in-app update behaviour with its recording guard and switch; one release command whose free mode ships Stage A and whose company mode phase 010 enables; proof where a VM guest is honest and where it is not; the public page for the free build; then the company organisation enrolment, custody and leaver steps, the company's Developer ID build with notarization, and the rehearsed move of free installs.

### Out of Scope

The Mac App Store at any point; any personal paid membership; an Intel or universal build unless phase 001 decides otherwise; hosted delta updates in the first releases; a Homebrew cask in the official `homebrew/cask` (it tracks upstream, so a fork cask means the owner's own tap, decided in phases 001 and 008); any change to meeting content, the real library or permission purposes beyond recording them; publishing anything before phase 007's matrix passes for Stage A, or the company build before phase 010's move rehearsal passes.

### Files to Change

Each phase lists its new files, changed files, shared parts, what it waits for and its proof. The release surface lives in `app/scripts/` (`release.sh`, `release-preprod.sh`, `create_dmg.sh`, `verify_update_flow.sh`, the two appcast helpers and `RELEASE_CHECKLIST.md`), the feed copy it creates is `app/docs/appcast.xml`, the updater behaviour lives in `app/native/sources/native-app/`, and the public words live in the root `README.md`.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:phase-map -->
## PHASE DOCUMENTATION MAP

| Phase | Folder | Focus | Status |
|---|---|---|---|
| 1 | 001-decisions-and-free-signature/ | Settle free now and company later, the free signature from code and pinned Sparkle evidence in [signature choice](001-decisions-and-free-signature/signature-choice.md) with one recommendation, licences and bundled weights, bundle ID, name and trademark, minimum macOS, architectures, version scheme, publisher, hardened runtime off in Stage A, the Sparkle key by owner check, and the [script disposition](001-decisions-and-free-signature/script-disposition.md) for free mode. The result is [decisions](001-decisions-and-free-signature/decisions.md) | Planned |
| 2 | 002-free-signing-and-dmg/ | The owner-kept self-signed identity in a free signing mode (no team lookup, no runtime, no timestamp) on app, nested code, CLI and DMG; [format choice](002-free-signing-and-dmg/format-choice.md) reaffirmed; two-build designated-requirement readback, preprod A-to-A update, first-open rescue and translocation recorded verbatim in `rehearsal.md` | Planned |
| 3 | 003-first-launch-clean-machine/ | The stranger's first ten minutes on a clean venue: Open Anyway rescue executed, install offer or drag proved by bundle path, permissions in context, first model, offline words, declined-install path | Planned |
| 4 | 004-update-channel-and-keys/ | The EdDSA key pair with home, backup and the both-stages rule, signed appcast, production and preprod feed addresses shared by both stages, full-only deltas, bad-release withdrawal rehearsed | Planned |
| 5 | 005-updates-in-the-app/ | Automatic checks behind the person's switch, background download, never install during a recording or processing, install-on-quit in plain words, backup-and-migrate after update, and the Applications move offer extended to translocated and Downloads launches | Planned |
| 6 | 006-release-command-and-ci/ | One command with clean-tree, test, licence and entitlement gates and hosted verification; free mode ships Stage A, company mode is a seam phase 010 enables; CI unsigned and secret-free | Planned |
| 7 | 007-proof-without-a-second-mac/ | The VM-as-clean-machine judgement applied per case, clean install and rescue in the guest, A-to-A update with library read-back and the repeated-rescue question answered, broken download, wrong signature, no disk space, host-account rows for microphone and speech, each with quoted words | Planned |
| 8 | 008-public-page-and-install/ | README download-first install with the observed rescue steps, release page with proved checksum, uninstall that protects the library, the one manual reinstall for today's installs, Homebrew tap option recorded as later | Planned |
| 9 | 009-company-account/ | The organisation enrolment inventoried at run time: legal entity, D-U-N-S, authorised signatory, website and domain mail, fee and duration only as shown; key custody with escrow and leaver steps; the three-sentence question to the company in `company-account.md` | Planned |
| 10 | 010-developer-id-and-move/ | The company's Developer ID build with hardened runtime and timestamp, notarization and stapling in Apple's order, company mode in phase 006's command, and the rehearsed A-to-B move: free installs update through the unchanged EdDSA key, notice one-time prompts, keep library and credentials, with the manual way back proved | Planned |

### Phase Transition Rules

1. Packet number 156 belongs to another lane and is skipped here; this packet is 157 and nothing in it depends on 156.
2. 001 runs first and alone and can start tomorrow buying nothing. Its signature and key decisions bind 002 onward; changing one later is a new owner answer recorded in 001's folder.
3. 002 runs alone and proves or replaces the signature before 003 quotes a first launch with it. 003 starts only after the rehearsal record shows the free DMG exists, the identity question is answered or the fallback taken, and the rescue sequence is quoted.
4. 004 may prepare feeds beside 003, but its live update proof waits for 002's free-signed builds. 005 works against 004's preprod channel; no production feed exists until 006 publishes one.
5. 006 rehearses free mode on preprod, including a deliberate failure. The first production publication is the owner's yes inside that command, announced by 008. 007 runs alone on its venues; a defect there returns to its owning phase and is re-proved in 007 before 008 publishes a sentence.
6. Stage A ends at 008. Nothing in 009 or 010 is a precondition for the free download, and nothing built in Stage A is rebuilt in Stage B.
7. 009 may start early only on the owner's go-ahead to ask the company; it enrols nobody and buys nothing. 010 waits for 009's team and custody answers and for 008's published free build, and reuses 006's command in company mode.
8. 010 publishes the company build only after the move rehearsal passes, and the rescue steps leave the page only on that proof.

### Shared gates

1. The owner alone creates the self-signed certificate, confirms or generates the Sparkle key, runs the company question, grants real permissions, speaks test meetings, and says yes to pushes and publication. Worker tasks never hold key material, passwords, certificate subjects beyond the owner's chosen neutral name, or company credentials.
2. Rehearsals use the preprod bundle, a second macOS user account or a fresh VM guest, copied fixture libraries and invented meetings only. The owner's real library and everyday account stay untouched until a phase states its go-ahead gate.
3. Signing runs on the owner's Mac in both stages. CI (phase 006) holds no secret and never signs; notarization submissions in phase 010 use the company's stored profile.
4. The entitlements stay local-only: `verify_local_only_entitlements.sh` passes on every signed bundle in both stages, and no iCloud or CloudKit key arrives through a provisioning profile.
5. The EdDSA key pair, its public key in the bundle, the bundle ID and the feed addresses do not change between stages. Rotating any of them is a new decision with its own rehearsal, never a side effect of Stage B.
6. Every part a person can see that changes gets its README, picture and list entry under `app/design-system/` in the same commit, and its checks print `issues 0`.
7. Hold the seven interface rules: content sets the size, one edge and one height, one click and you see it, nothing without a meaning, show what is used, one row one text size, gray is for what may be skipped.
8. Comments say why, never which packet or task. Numbers about today quote the reads of 2026-12-30; anything else is UNKNOWN with its settling check.

### Phase Handoff Criteria

Each phase ends with its requirements Met or a recorded gap, an implementation summary and a strict validation that passes. Stage A is done when phase 008 publishes on phase 007's rows; Stage B is done when phase 010's move rehearsal passes and the page is updated from it.
<!-- /ANCHOR:phase-map -->

<!-- ANCHOR:questions -->
## 4. OPEN QUESTIONS

Every row is the owner's to answer; the recommendation is the advised default and phase 001 records the answer. Facts marked UNKNOWN here are repeated with their settling check in the phase that needs them, and no phase may turn one into a promise.

| Question | Recommendation | Settled by |
|---|---|---|
| Free signature: ad hoc, the present Apple Development certificate, or a self-signed certificate kept by the owner? Expiry year and subject type of the present certificate are UNKNOWN until the owner reads the categories in person. | Self-signed, neutral role name, ten-year validity, no hardened runtime; ad hoc as the recorded fallback; not the development certificate, whose holder name or mail address every downloader can read | Decided 2026-12-30 in phase 001 (`001-decisions-and-free-signature/decisions.md` row 2, certificate name Skilled Transcriber); proved or replaced in phase 002 |
| Does a Sparkle private key matching the tracked public key exist on this Mac, where does it live, and where is the backup? UNKNOWN until checked. | Owner runs the presence check in person; keep a present key, generate only if absent; the same key serves both stages | Phase 001 check, then phase 004 |
| Keep bundle ID `com.skilled.transcriber` and the name Skilled Transcriber? Trademark result UNKNOWN. | Keep both; bundle ID continuity is what makes the Stage B move cheap | Decided 2026-12-30 in phase 001 (bundle ID and name kept; trademark still UNKNOWN) |
| Minimum macOS 14.2 and Apple silicon only, or universal? Intel demand UNKNOWN. | Keep 14.2 and `arm64` only for the first release | macOS 14.2 decided 2026-12-30 in phase 001; Apple silicon only as recommendation, not refused |
| Version scheme: scripts assume three parts, the installed build is `0.1.1.0`. | Adopt `x.y.z` with build equal to short version; first public release compares greater than `0.1.1.0` | Phase 001, enforced in phase 006 |
| Who may publish? | The owner only, until phase 007 passes | Phase 001 |
| DMG or `.pkg`? | DMG: tooling and artwork exist, Sparkle replaces in place either way | Phase 002 records the few-line comparison |
| Host today's installs automatically from the first release, or one manual reinstall? Their feed is empty, so automatic is impossible for them. | Say so plainly in phase 008; manual once, automatic from then on | Phases 004 and 008 |
| Homebrew: own tap now, later, or never? The official cask tracks upstream, not this fork. | Later; DMG plus automatic updates serve strangers first | Phases 001 and 008 |
| Send the company question, and does the app fit under the company's name, notices and model terms? Fee and approval duration UNKNOWN until the enrolment pages are read at run time. | Send the three sentences in phase 009 when the owner judges the moment right; Stage A does not wait | Phase 009 |

**Still UNKNOWN until their phase runs:** whether the self-signed designated requirement is identical across builds and passes Sparkle's valid-alone check (phase 002's two-build rehearsal), each permission's and the keychain's survival across a free update (phase 002), the exact blocked-open and Open Anyway words on the current macOS and whether a Sparkle update ever repeats them (phases 002, 003 and 007), whether the VM guest enumerates a microphone, captures real screen content, or can restore older macOS versions (phase 007's enumeration), the company's fee, approval duration, D-U-N-S position and signatory (phase 009's run-time reads and the company's reply), Apple's notarization answer for the company build (phase 010), and the exact prompt sequence at the A-to-B move (phase 010). Each phase names the check that settles its UNKNOWN.
<!-- /ANCHOR:questions -->

## RELATED DOCUMENTS

[Parent map](../spec.md) · [Identity cleanup](../116-identity-cleanup/spec.md)
