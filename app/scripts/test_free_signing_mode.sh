#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────
# COMPONENT: TEST FREE SIGNING MODE
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
# Free signing is off unless TRANSCRIBER_FREE_SIGN=1. These cases prove the
# refusals run before any build or DMG work, that the default mode still
# demands a Developer ID identity, and that a free DMG signed with a throwaway
# identity in its own keychain carries no hardened runtime. The keychain
# stands in a scratch folder and is deleted with it; the login keychain, the
# default keychain and the search list are compared before and after.
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPTS
WORK="$(mktemp -d)"
readonly WORK
KEYCHAIN="${WORK}/free-mode-test.keychain-db"
readonly KEYCHAIN
cleanup() {
  security delete-keychain "${KEYCHAIN}" >/dev/null 2>&1 || true
  rm -rf "${WORK}"
}
trap cleanup EXIT
failures=0

check() {
  local text="$1"
  shift
  if "$@"; then echo "ok    ${text}"; else echo "FAIL  ${text}"; failures=$((failures + 1)); fi
}
refuses() { ! "$@" >/dev/null 2>&1; }
# The clean environment is applied first and the case's own assignments
# second, so a case can set the free-mode variables it means to prove.
run_clean() {
  env -u TRANSCRIBER_SIGN_IDENTITY -u TRANSCRIBER_FREE_SIGN_IDENTITY \
    -u TRANSCRIBER_SIGN_KEYCHAIN -u TRANSCRIBER_FREE_SIGN \
    -u TRANSCRIBER_SIGN_TEAM_ID "$@"
}

SEARCH_LIST_BEFORE="$(security list-keychains)"
DEFAULT_BEFORE="$(security default-keychain)"

# A stand-in app the DMG scripts can read: a version and display name are all
# create_dmg.sh asks of the bundle.
make_app() {
  local app="$1"
  mkdir -p "${app}/Contents/MacOS"
  cp /usr/bin/true "${app}/Contents/MacOS/StandIn"
  /usr/libexec/PlistBuddy -c "Add :CFBundleIdentifier string com.skilled.transcriber.rehearsal" \
    -c "Add :CFBundleExecutable string StandIn" \
    -c "Add :CFBundleShortVersionString string 1.2.3" \
    -c "Add :CFBundleDisplayName string StandIn" "${app}/Contents/Info.plist" >/dev/null
}
FAKE_APP="${WORK}/StandIn.app"
make_app "${FAKE_APP}"

# Free mode without a named identity refuses before building anything.
check "free build without an identity is refused" refuses \
  run_clean env TRANSCRIBER_FREE_SIGN=1 "${SCRIPTS}/build_native_app.sh" release
check "free build refuses the ad-hoc name" refuses \
  run_clean env TRANSCRIBER_FREE_SIGN=1 TRANSCRIBER_FREE_SIGN_IDENTITY=- "${SCRIPTS}/build_native_app.sh" release

# Free DMG without an identity refuses and leaves no image behind.
OUT1="${WORK}/out1"
check "free DMG without an identity is refused" refuses \
  run_clean env TRANSCRIBER_FREE_SIGN=1 "${SCRIPTS}/create_dmg.sh" "${FAKE_APP}" "${OUT1}"
check "the refused free DMG left no image" test -z "$(find "${OUT1}" -name '*.dmg' 2>/dev/null)"

# Default mode still demands a Developer ID identity: the free identity alone
# does not sign a default DMG. Finder-facing tools are stubbed so the case
# never opens a window; the refusal at the signing step is the behaviour.
mkdir -p "${WORK}/bin"
printf '#!/bin/sh\nexit 0\n' > "${WORK}/bin/open"
printf '#!/bin/sh\nexit 0\n' > "${WORK}/bin/osascript"
chmod +x "${WORK}/bin/open" "${WORK}/bin/osascript"
OUT2="${WORK}/out2"
check "default DMG refuses without a Developer ID identity" refuses \
  run_clean env PATH="${WORK}/bin:${PATH}" TRANSCRIBER_SIGN_TEAM_ID=ZZZZTEAM00 \
  "${SCRIPTS}/create_dmg.sh" "${FAKE_APP}" "${OUT2}"

# A throwaway self-signed identity in its own keychain signs a free DMG.
KC_PASSWORD="$(openssl rand -base64 24)"
P12_PASSWORD="$(openssl rand -base64 24)"
openssl req -x509 -newkey rsa:2048 -keyout "${WORK}/key.pem" -out "${WORK}/cert.pem" \
  -days 365 -nodes -subj "/CN=Free Mode Test" \
  -addext "basicConstraints=critical,CA:false" \
  -addext "keyUsage=critical,digitalSignature" \
  -addext "extendedKeyUsage=critical,codeSigning" >/dev/null 2>&1
openssl pkcs12 -export -inkey "${WORK}/key.pem" -in "${WORK}/cert.pem" \
  -name "Free Mode Test" -out "${WORK}/cert.p12" -passout "pass:${P12_PASSWORD}" >/dev/null 2>&1
security create-keychain -p "${KC_PASSWORD}" "${KEYCHAIN}"
security unlock-keychain -p "${KC_PASSWORD}" "${KEYCHAIN}"
security set-keychain-settings -lut 21600 "${KEYCHAIN}"
security import "${WORK}/cert.p12" -k "${KEYCHAIN}" -P "${P12_PASSWORD}" -T /usr/bin/codesign >/dev/null
security set-key-partition-list -S apple-tool:,apple: -s -k "${KC_PASSWORD}" "${KEYCHAIN}" >/dev/null 2>&1

OUT3="${WORK}/out3"
check "free DMG signs with the named identity from its keychain" \
  run_clean env TRANSCRIBER_FREE_SIGN=1 TRANSCRIBER_FREE_SIGN_IDENTITY="Free Mode Test" \
  TRANSCRIBER_SIGN_KEYCHAIN="${KEYCHAIN}" \
  "${SCRIPTS}/create_dmg.sh" "${FAKE_APP}" "${OUT3}"
DMG="$(find "${OUT3}" -name '*.dmg' | head -1)"
check "the free DMG exists" test -n "${DMG}"
if [[ -n "${DMG}" ]]; then
  check "the free DMG signature verifies" codesign --verify "${DMG}"
  DMG_INFO="$(codesign -dvvv "${DMG}" 2>&1)"
  check "the free DMG carries no hardened runtime flag" \
    bash -c '! grep -E "flags=0x[0-9a-fA-F]*10000" <<< "$1"' _ "${DMG_INFO}"
  check "the free DMG shows the throwaway identity" \
    grep -q "Authority=Free Mode Test" <<< "${DMG_INFO}"
fi

security delete-keychain "${KEYCHAIN}"
check "the keychain search list is unchanged" \
  test "$(security list-keychains)" = "${SEARCH_LIST_BEFORE}"
check "the default keychain is unchanged" \
  test "$(security default-keychain)" = "${DEFAULT_BEFORE}"

if (( failures > 0 )); then
  echo "FAIL ${failures} case(s) failed"
  exit 1
fi
echo "ok    free signing mode cases all hold"
