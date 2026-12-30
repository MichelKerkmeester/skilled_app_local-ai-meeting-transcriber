---
title: "Skilled Transcriber Release Checklist"
description: "Free-first release command, local verification, draft recovery and later company signing steps."
trigger_phrases:
  - "release checklist"
  - "free release verification"
  - "notarize and staple"
version: 1.0.0.0
---

# Skilled Transcriber Release Checklist

---

## 1. OVERVIEW

Run the command from the repository root with an explicit version:

```bash
bash app/scripts/release.sh X.Y.Z
```

Free signing is **off by default**. The free command is:

```bash
TRANSCRIBER_FREE_SIGN=1 TRANSCRIBER_FREE_SIGN_IDENTITY='<kept certificate name>' bash app/scripts/release.sh X.Y.Z
```

The identity must already be available to `codesign`. `TRANSCRIBER_SIGN_KEYCHAIN` may name one existing keychain file; this checklist does not create or import an identity.

Free mode refuses to run without a terminal. Before version lookup, a fetch, a push, a tag or a pull request, it asks for the typed word `yes`. Anything other than `yes` stops before those steps. Publication is the owner's decision, not a worker's.

Source of truth:
- GitHub Releases hosts the DMG and the `appcast.xml` feed the app reads.
- The release stays a draft through hosted artifact and feed verification.
- The free path has no official Homebrew cask and no company notarization step.
- The default path keeps its existing Developer ID, hardened-runtime, notarization and staple behavior. Company details are **Stage B, phase 010, later**.

---

## 2. BEFORE THE COMMAND

- [ ] The owner has settled the release test entry and version scheme. These remain open phase tasks; do not infer approval from this checklist.
- [ ] The tree is clean, the current branch is `main`, and `main` exactly matches `origin/main`.
- [ ] The version is explicit. Automatic increment expects a three-part version.
- [ ] Free mode only: the kept self-signed identity is already available, and no team, provisioning profile or notary profile is needed.
- [ ] Default mode only: its existing Developer ID identity and notary arrangements are available. Company changes belong to **Stage B, phase 010**.
- [ ] Run the licence layout check manually until its release-gate wiring is settled:

```bash
bash scripts/check_licenses.sh
```

- [ ] Run the local script rehearsals; they use stand-ins and make no network request:

```bash
bash app/scripts/test_free_release_mode.sh
bash app/scripts/test_update_feed_publication.sh
```

---

## 3. COMMAND GATES IN ORDER

| Step | Free mode | Default mode |
|---|---|---|
| 0 | Set the version in the build script | Same |
| 1 | Run `swift test` | Same |
| 2 | Build; strip build-machine CLI rpaths; sign with the kept identity, no team, runtime or timestamp | Build; strip the same rpaths; use the existing Developer ID and runtime path |
| 3 | Skip app notarization | Notarize the app |
| 4 | Skip app stapling | Staple the app |
| 5 | Create a plain free DMG with the same identity | Create the DMG with the existing layout and signature path |
| 6 | Skip DMG notarization | Notarize the DMG |
| 7 | Skip DMG stapling | Staple the DMG |
| Local verification | Deep-verify app and DMG signatures and check local-only entitlements | Also require Gatekeeper acceptance, staples and hardened runtime |
| 8 | Commit version metadata, then tag and push | Same |
| 9 | Create the draft release and upload the DMG | Same |
| 10 | Re-download the DMG, compare SHA-256, deep-verify signatures and check entitlements | Compare SHA-256 and require Gatekeeper acceptance and staples |
| 11 | Generate and merge the appcast; verify with `--free --sha256`; push its metadata branch and open a PR while draft | Verify with `--require-notarized`; keep the same draft-first metadata order |
| 12 | Upload the feed, read it back, then mark the release public | Same |
| 13 | Skip Homebrew | Run the existing Homebrew checks |

The first failed gate stops the command. A failure before step 9 creates no release; a failure after step 9 leaves the release a draft. No failure path marks it public.

---

## 4. SIGNING AND BUILD READ-BACK

### Free mode

- [ ] The app and DMG use the same kept self-signed identity.
- [ ] There is no team identifier, hardened runtime, timestamp, notary profile or provisioning profile.
- [ ] `codesign --verify --deep --strict` passes for the app, including nested code.
- [ ] Gatekeeper rejection is expected for an Apple-unnotarized free build; it is not replaced with a false acceptance claim.

### Build hygiene, every mode

The staged app is under `app/dist-release/install-root`, not `/Applications`:

```bash
APP='app/dist-release/install-root/Skilled Transcriber.app'
otool -l "$APP/Contents/MacOS/transcriber-cli"
"$APP/Contents/MacOS/transcriber-cli" --help
codesign --verify --deep --strict "$APP"
bash app/scripts/verify_local_only_entitlements.sh "$APP"
```

- [ ] No `LC_RPATH` entry names the build machine's Xcode, Metal or other toolchain location.
- [ ] Only needed runtime paths remain: `@executable_path`, `@loader_path` and `/usr/lib/swift` forms. The bundled-frameworks path is required by the CLI.
- [ ] The CLI answers `--help` after rpath cleanup and signing.
- [ ] Entitlements remain local-only in the built app, the app inside the local DMG and the app inside the hosted DMG.

### Stage B — phase 010, later

- [ ] Company team, Developer ID identity, provisioning and notary-profile details are settled and recorded by their owner phase.
- [ ] Hardened runtime, timestamp, notarization and stapling are enabled and proved by phase 010, not by this free checklist.

---

## 5. VERIFY THE UPDATE FLOW

Set the artifact paths and calculate the local digest:

```bash
DMG='app/dist-release/SkilledTranscriber-X.Y.Z.dmg'
SHA=$(shasum -a 256 "$DMG" | awk '{print $1}')
```

Free mode:

```bash
bash app/scripts/verify_update_flow.sh --version X.Y.Z --appcast app/docs/appcast.xml --dmg "$DMG" --require-release-notes --free --sha256 "$SHA"
```

Default mode:

```bash
bash app/scripts/verify_update_flow.sh --version X.Y.Z --appcast app/docs/appcast.xml --dmg "$DMG" --require-release-notes --require-notarized
```

- [ ] Feed shape, bundle versions, feed URL, enclosure length and release notes match.
- [ ] The enclosure's EdDSA signature verifies against the app's public update key.
- [ ] The DMG length and explicit SHA-256 digest match.
- [ ] Deep code-signing validation and the DMG signature check pass.
- [ ] Free mode does not demand hardened runtime, Gatekeeper acceptance or staples.
- [ ] `--require-notarized` still demands hardened runtime, Gatekeeper acceptance and valid app and DMG staples.
- [ ] `--free` and `--require-notarized` are not combined.

For metadata-only CI fixtures, `--skip-dmg` avoids mounting and artifact checks. **T004, the secret-free CI workflow, remains open.**

---

## 6. DRAFT, PUBLICATION AND RESUME

- [ ] The DMG is uploaded to a draft, not a public release.
- [ ] The hosted DMG is re-downloaded and its SHA-256 equals the local artifact.
- [ ] The appcast metadata branch and pull request exist while the release is still draft.
- [ ] The feed is uploaded to the draft and read back byte-for-byte before publication.
- [ ] Only then does the command mark the release public.

If a gate fails, stop and keep the draft. Do not create a second tag, release, metadata branch or pull request.

Rerun the same command from `main` after an interruption. The resume path revalidates the hosted DMG and feed instead of recreating them. Free resume also compares the hosted DMG with the preserved local artifact:

```bash
TRANSCRIBER_FREE_SIGN=1 TRANSCRIBER_FREE_SIGN_IDENTITY='<kept certificate name>' bash app/scripts/release.sh X.Y.Z
```

- [ ] Keep `app/dist-release/SkilledTranscriber-X.Y.Z.dmg` available for free resume hash verification.
- [ ] If that exact local artifact is absent, stop and recover it; do not rebuild different bytes under the same version.
- [ ] A second run must not duplicate the release, tag, feed item or metadata pull request.

**T007, a real hosted draft rehearsal with hosted read-back, remains open and needs the owner's network and publication approval.**

---

## 7. APPCAST AND DOCUMENTATION

- [ ] Generate one new item without replacing appcast history.
- [ ] Keep the canonical enclosure URL, length, EdDSA signature, versions and release notes aligned with the verified DMG.
- [ ] Keep full updates only; do not add unhosted delta enclosures.
- [ ] Push only the versioned metadata branch and open its pull request while the release is draft.
- [ ] Merge that pull request only after reading back its feed and artifact evidence.
- [ ] Do not add upstream website files or an official Homebrew cask to this fork's free release.

Public download wording and first-open rescue instructions belong to their own proof phases. Do not copy unverified instructions into the release notes.

---

## 8. HOMEBREW — LATER

The free command skips Homebrew. Any owner-operated tap or cask decision is later and must name its own proof and owner. The default command's existing Homebrew checks remain unchanged; they are not evidence that this fork has an official cask.

---

## 9. OWNER-ONLY AND OPEN WORK

- [ ] **T001:** the owner confirms the release test entry and the licence-gate wiring.
- [ ] **T004:** secret-free, unsigned CI is implemented and run.
- [ ] **T007:** the owner approves and witnesses a real hosted draft rehearsal, including hosted DMG hash and feed read-back.
- [ ] **T008:** the remaining implementation-summary and strict-validation work is completed; no hosted claim is inferred from local stand-ins.
- [ ] Clean-venue install, first-open, permission and update proofs remain with their named owner phases.
- [ ] **Stage B, phase 010:** company identity, notarization, stapling and the free-to-company move are enabled and proved later.

No app launch, installation, key creation, keychain change, push, tag or publication is implied by this checklist.
