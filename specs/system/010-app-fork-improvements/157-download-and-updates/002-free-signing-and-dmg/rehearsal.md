---
title: "Rehearsal: free signing, DMG, Gatekeeper and Sparkle tools"
description: "Real outputs of the 2026-12-30 worker rehearsal with a throwaway self-signed identity: keychain isolation, one free build, designated-requirement stability against the ad hoc contrast, a plain DMG, Gatekeeper reads without launching, and pinned Sparkle signing and feed checks"
trigger_phrases:
  - "download and updates rehearsal"
importance_tier: "important"
contextType: "implementation"
---

# Rehearsal: free signing and the DMG (worker run, 2026-12-30)

Evidence from one worker run on this Mac (macOS 27.2.1, build 26B131, arm64) at
commit `a6b36c715`. A throwaway self-signed certificate (name
`Skilled Transcriber Rehearsal`, 365 days) stood in for the owner's kept
certificate; it was made with openssl, imported into a new keychain file in the
cache, and removed at the end together with every key file. No rehearsal app
was started, installed or registered with Launch Services. Heavy work ran
through the lane pool as `free/test-free` (script tests, all cases pass),
`free/rehearsal` (stopped by the stale-index gate below before building) and
`free/rehearsal2` (the completed build and checks). Two light verification
supplements on the already-built copies fixed the requirement-string parsing
and proved the pinned Sparkle tool flow.

`scripts/app.sh build` stopped before building: its README-image checker
reported `stale: index Head is older than the newest UI commit` and
`RESULT: FAIL` (pre-existing on this branch, unrelated to signing). The build
then ran through `app/scripts/build_native_app.sh` directly with the same
environment `app.sh` passes in free mode. Repair for a later change: update
the `Head:` line in `app/assets/screenshots/screens/index.md` to a commit that
contains the newest `app/native/sources/native-app` commit.

## 1. Keychain isolation (order B2)

`security list-keychains` and `security default-keychain` were identical
before the import, after it, before cleanup and after cleanup
(`SEARCH LIST UNCHANGED`, `DEFAULT UNCHANGED` at every step). The new keychain
held `1 identities found`, `0 valid identities found` for code signing: a
self-signed certificate is not a trusted identity, so `codesign` was pointed
at the one keychain file with `--keychain` and presence was checked with
`security find-certificate`. That is sufficient; no login keychain, trust
setting or search-list change is needed. The throwaway keychain file and all
key files were deleted at the end (`cleanup done: keychain file exists? NO;
secret files left: 0`).

## 2. The free build (REQ-001)

Staged build signature read back:

```
Identifier=com.skilled.transcriber
CodeDirectory v=20400 size=487856 flags=0x0(none) hashes=15235+7 location=embedded
Authority=Skilled Transcriber Rehearsal
TeamIdentifier=not set
designated => identifier "com.skilled.transcriber" and certificate leaf = H"d329a3a507d80d143f21877b40c484e00e0fc128"
```

No timestamp line is printed, flags carry no hardened-runtime bit, and
`codesign --verify --deep --strict` returned 0. The build's own entitlements
check printed `Entitlements are local-only`. The app is 557M. Free mode is off
unless `TRANSCRIBER_FREE_SIGN=1`; the script tests prove the refusals without a
named identity and that the default mode still refuses without a Developer ID
identity (`ok    free signing mode cases all hold`).

## 3. Stable signature proof (REQ-002)

Two copies of the staged build, changed only in version (1.0.0 / 1.0.1),
bundle ID `com.skilled.transcriber.rehearsal`, one added resource file each
and their own support-folder name, signed inside out with the throwaway
identity:

```
V1 DR: identifier "com.skilled.transcriber.rehearsal" and certificate leaf = H"d329a3a507d80d143f21877b40c484e00e0fc128"
V2 DR: identifier "com.skilled.transcriber.rehearsal" and certificate leaf = H"d329a3a507d80d143f21877b40c484e00e0fc128"
CERT DR IDENTICAL
cert: v2 satisfies v1 requirement rc=0
cert: v1 satisfies v2 requirement rc=0
v1 valid alone rc=0
v2 valid alone rc=0
```

The requirement keys on bundle identifier and certificate leaf, never on
content or version. Note for scripts: this `codesign` build rejects the
separate-argument form `-R <req>` as an invalid requirement specification;
the equals form `-R=<req>` above is the working syntax.

Ad hoc contrast, same inside-out signing with `--sign -`:

```
ADHOC V1 DR: cdhash H"fa76015d6a61af06fa6d4978a49d131e82772548"
ADHOC V2 DR: cdhash H"13f27f92b1577062c8643f12a8bc6a357755e7fc"
ADHOC V2 STRIPPED DR: cdhash H"048f09bf4970bff0587aaa9d8b34eb2722efa047"
adhoc: v2 satisfies v1 requirement rc=3
adhoc: stripped v2 satisfies v1 requirement rc=3
```

Ad hoc requirements differ between signings of the same copies, so permissions
would be re-asked after every ad hoc update. The kept-certificate route is
proved; the ad hoc fallback is not needed.

## 4. Personal data (order B3)

Counts only; no value is printed here. On the signed v2 rehearsal copy:
`Authority=Skilled Transcriber Rehearsal`, `TeamIdentifier=not set`, zero
occurrences of the team identifier in the codesign output or the main binary,
zero occurrences of the owner's home-folder path in the main binary or
`Info.plist`, and zero `/Users/` occurrences in `Info.plist`. The main binary
does contain `/Users/runner/.cargo/...` strings from a vendored Rust library
built upstream on a CI runner; that is not the owner's path. The staged build's
`Info.plist` carries an empty `SUFeedURL` and the tracked public EdDSA key.
Finding with repair: none for the owner's data. One build-hygiene finding sits
in section 6.

## 5. DMG (REQ-006, plain form)

`create_dmg.sh` free mode built a plain image (app plus Applications link, no
Finder window, no scripting), signed with the same throwaway identity, no
runtime flag. Size: 194M as a file (210M `du`), from a 557M app.
`hdiutil verify` reported the checksum VALID and `codesign --verify` on the
DMG returned 0. Mounted only with `hdiutil attach -nobrowse -readonly`: the
app inside passed `codesign --verify --deep --strict` (rc=0) with the same
designated requirement as section 3, then the image was detached.

What fills the app (KB): `Contents/MacOS` 507240 (main binary 244244,
`transcriber-cli` 257896, libraries the rest), `Contents/Resources` 56516
(DTLN AEC bundles 40636, Models 5052, app bundle 3796, metallib 2348),
`Contents/Frameworks` 6092. What could come out: the second full binary
(`transcriber-cli`, 258M) is a product feature, so removing it is a product
decision, not a cleanup; duplicated versioned library names are separate
copies (distinct inodes) worth about 2M together; there are no `.dSYM` files,
no `__pycache__`, no `.DS_Store`, and the 4K of README resources is noise. The
Finder layout with background and positioned icons, and its screenshot, stay
deferred: this run may not open a window, and the plain image is the recorded
substitute until phase 003.

## 6. Gatekeeper without launching (order B5)

Nothing was launched. On the v2 app and on the DMG, `spctl -a -vv` answered
`rejected` with `origin=Skilled Transcriber Rehearsal` (rc=3): macOS sees the
signature and the identity, and refuses it because Apple has not notarized it.
A quarantined copy (quarantine attribute set by hand) was likewise rejected.
`syspolicy_check distribution` on the DMG failed only `Notary Ticket Missing`
(rc=70), which is the expected free-build answer. On the app it also reported
a `Bad Load Command`: `transcriber-cli` carries the build machine's Metal
toolchain cryptex path as an rpath (the same rpaths are present in the
installed app's CLI, so this predates free signing; the main binary is clean).
Repair, for phase 006: strip the Xcode toolchain rpaths from the CLI link (or
clean them after linking) so the only load paths are `@executable_path`,
`@loader_path` and `/usr/lib/swift`; the first rpath already resolves the
bundled frameworks.

## 7. Sparkle with the pinned tools (order B6)

Pinned Sparkle 2.9.5 (`79bc9e87`). File-key format matters: the 64-byte
seed+public file was rejected (`Imported key must be 64 bytes or 96 bytes
(old format) decoded`), and `common_cli/Secret.swift` shows why: the accepted
new format is the 32-byte seed alone (old format: 96 bytes). With a fresh
throwaway seed in a file (never a keychain):

```
sparkle:edSignature="7J9+/QsycJ1ZNQonLtC5oN5ZyeFZ8IeZU1t1hXv7Iz3RITyPRJCdMDq51rk+iGzxtgO944pviS4T/eqI8WeHCw==" length="184136715"
[sign_update rc=0]
[sign_update verify rc=0]   (Signature Verified Successfully)
[openssl verify rc=0]
[generate_appcast rc=0]     (file:// enclosure, same signature)
[sign feed rc=0]  [verify feed rc=0]
```

The archive signed here was an ad hoc re-signed copy carrying the throwaway
public key, because the certificate keychain was already removed per order
B8; `sign_update` signs archive bytes identically for either code identity.
`generate_appcast` wrote the enclosure on a `file://` URL with
`minimumSystemVersion 14.2` and `arm64`. Throwaway seed files were removed
afterwards.

What Sparkle demands of the code signature (pinned sources, quoted):

- `Sparkle/SUUpdateValidator.m:299` comment: a bundle update must meet *old
  and new Ed(DSA) public keys are the same and valid*, **or** *old and new
  Code Signing identity are the same and valid*.
- `Sparkle/SUUpdateValidator.m:347`: the code-signing path is
  `codeSignatureIsValidAtBundleURL:andMatchesSignatureAtBundleURL:`.
- `Autoupdate/SUCodeSigningVerifier.m:48` copies the **old** bundle's
  designated requirement and `:77` checks the new bundle against it with
  `SecStaticCodeCheckValidityWithErrors`; the valid-alone check at `:168`
  passes a NULL requirement.
- `Sparkle/SUUpdateValidator.m:366` rejects only when the EdDSA check passed
  **and** the new signature fails both the match and the valid-alone check
  ("also signed with Code Signing, which is corrupted"); `:375` accepts when
  `passedDSACheck || passedCodeSigning`.
- Basic policy refuses removing the EdDSA key (`SUUpdateValidator.m:278`).

Section 3 proves both halves for one kept self-signed certificate: the new
bundle satisfies the old requirement (rc=0) and is valid on its own (rc=0), so
a same-certificate update passes Sparkle with or without the EdDSA check.
`Autoupdate/SUPlainInstaller.m:50` releases the new bundle from quarantine
during install, and `Sparkle/SPUBasicUpdateDriver.m:71` refuses updates from a
read-only volume ("can’t be updated because it was opened from a read-only or
a temporary location", `:80`) — the translocation refusal phase 005 must
handle; `post-install-checker.swift:65` today offers the Applications copy
only under `/Volumes/`.

`SUPublicEDKey` provenance: the tracked key is **not** upstream's. Commit
`b4958b981` replaced the upstream feed and key
(`ok9CQBJ3f0MJ2GXuGBubc6VyeWyb5exmqP2b9DceqH4=`, `muesli-hq.github.io`) with
this fork's feed and the present key
(`qzeP+ieopcASU1dNM8MRqMFtv0YHRJ6Hg3bTj7qa/cw=`) in
`app/scripts/build_native_app.sh:30`. Whether the matching private key exists
on this Mac stays UNKNOWN until the owner checks in person (phase 004); if it
does not, the owner generates an own pair there, and the public half lands in
the build script the way the present one did.

## 8. What only the owner can settle

No app was started, so these stay open by design and are scripted for the
owner in `L/live/free/with-the-owner.md` (ten steps, rehearsal app only):
the exact first-open and Open Anyway words on this macOS (REQ-004), whether
the microphone grant and a second launch survive the same-certificate update
without re-asking (REQ-003), and launch-from-DMG / translocation paths
(REQ-005, source evidence above). T001 (the owner's own ten-year certificate)
is likewise the owner's in-person step; this run proves the mode with a
throwaway 365-day certificate only. The Finder-layout DMG screenshot belongs
to the phase 003 clean-venue run.
