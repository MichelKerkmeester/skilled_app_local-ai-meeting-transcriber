#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────
# COMPONENT: FREE RELEASE MODE TEST
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
# Local-only rehearsals for free release verification. Every external effect
# has a logged stand-in, all fixtures are synthetic, and no identity or key is
# created. The release cases use a throwaway repository and a local bare remote.
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPTS
VERIFY_FEED_URL="$(sed -n 's/^EXPECTED_FEED_URL="\(.*\)"/\1/p' "${SCRIPTS}/verify_update_flow.sh")"
VERIFY_DMG_URL="$(python3 - "${SCRIPTS}" <<'PY'
import sys
sys.path.insert(0, sys.argv[1])
from merge_appcast_item import canonical_enclosure_url
print(canonical_enclosure_url("1.2.3"))
PY
)"
WORK="$(mktemp -d)"
readonly WORK
trap 'rm -rf "${WORK}"' EXIT
BIN="${WORK}/bin"
mkdir -p "${BIN}"
CALLS="${WORK}/calls"
: > "${CALLS}"
failures=0

check() {
  local text="$1"
  shift
  if "$@"; then echo "ok    ${text}"; else echo "FAIL  ${text}"; failures=$((failures + 1)); fi
}
refuses() { ! "$@" >/dev/null 2>&1; }
reset_calls() { : > "${CALLS}"; }

cat > "${BIN}/codesign" <<'SH'
#!/usr/bin/env bash
printf 'codesign %s\n' "$*" >> "${REHEARSAL_CALLS}"
if [[ " $* " == *" -dvvv "* ]]; then
  if [[ "${STANDIN_RUNTIME:-0}" == "1" ]]; then
    echo 'flags=0x10000(runtime)'
  else
    echo 'flags=0x0(none)'
  fi
  exit 0
fi
if [[ " $* " == *" --verify "* ]]; then
  case "${FAIL_GATE:-}" in
    signature|deep|hosted-signature) exit 1 ;;
  esac
fi
exit 0
SH

cat > "${BIN}/swift" <<'SH'
#!/usr/bin/env bash
printf 'swift %s\n' "$*" >> "${REHEARSAL_CALLS}"
if [[ "${1:-}" == "test" && "${FAIL_GATE:-}" == "test" ]]; then
  exit 1
fi
if [[ "${1:-}" == "-e" ]]; then
  for last; do :; done
  printf '%s/Updater.app\n' "${last}"
  exit 0
fi
if [[ "${1:-}" == *transcriber-ed25519-verify* ]]; then
  [[ "${FAIL_GATE:-}" != "eddsa" ]] || exit 1
fi
exit 0
SH

cat > "${BIN}/hdiutil" <<'SH'
#!/usr/bin/env bash
printf 'hdiutil %s\n' "$*" >> "${REHEARSAL_CALLS}"
case "${1:-}" in
  attach)
    [[ "${FAIL_GATE:-}" != "mount" ]] || exit 1
    rm -rf "${STANDIN_MOUNT:?}"
    mkdir -p "${STANDIN_MOUNT}"
    if [[ -n "${STANDIN_VERIFY_APP:-}" ]]; then
      cp -R "${STANDIN_VERIFY_APP}" "${STANDIN_MOUNT}/"
    else
      mkdir -p "${STANDIN_MOUNT}/Skilled Transcriber.app"
    fi
    printf '/dev/disk-stand-in\t%s\n' "${STANDIN_MOUNT}"
    ;;
  detach)
    exit 0
    ;;
esac
exit 0
SH

cat > "${BIN}/spctl" <<'SH'
#!/usr/bin/env bash
printf 'spctl %s\n' "$*" >> "${REHEARSAL_CALLS}"
if [[ "${FAIL_GATE:-}" == "gatekeeper" ]]; then
  echo 'rejected'
  exit 1
fi
echo 'accepted'
SH

cat > "${BIN}/xcrun" <<'SH'
#!/usr/bin/env bash
printf 'xcrun %s\n' "$*" >> "${REHEARSAL_CALLS}"
case "${FAIL_GATE:-}" in
  notary|staple) exit 1 ;;
esac
if [[ " ${*} " == *" notarytool "* ]]; then
  echo 'status: Accepted'
elif [[ " ${*} " == *" stapler "* ]]; then
  echo 'The staple and validate action worked!'
fi
SH

cat > "${BIN}/security" <<'SH'
#!/usr/bin/env bash
printf 'security %s\n' "$*" >> "${REHEARSAL_CALLS}"
[[ "${STANDIN_ALLOW_SECURITY:-0}" == "1" ]] || exit 99
if [[ " ${*} " == *" find-identity "* ]]; then
  printf '  1) STAND-IN "Developer ID Application: Release Stand-In (%s)"\n' \
    "${TRANSCRIBER_SIGN_TEAM_ID:-STANDIN}"
fi
SH

cat > "${BIN}/git" <<'SH'
#!/usr/bin/env bash
printf 'git %s\n' "$*" >> "${REHEARSAL_CALLS}"
for argument; do
  case "${argument}" in
    http://*|https://*|ssh://*|git@*)
      echo "non-local git remote refused: ${argument}" >&2
      exit 99
      ;;
  esac
done
exec /usr/bin/git "$@"
SH

cat > "${BIN}/curl" <<'SH'
#!/usr/bin/env bash
printf 'curl %s\n' "$*" >> "${REHEARSAL_CALLS}"
exit 99
SH
cp "${BIN}/curl" "${BIN}/ssh"
chmod +x "${BIN}"/*

TEST_PATH="${BIN}:/usr/bin:/bin"
VERIFY_WORK="${WORK}/verify"
VERIFY_APP="${VERIFY_WORK}/StandIn.app"
VERIFY_DMG="${VERIFY_WORK}/SkilledTranscriber-1.2.3.dmg"
VERIFY_APPCAST="${VERIFY_WORK}/appcast.xml"
VERIFY_MOUNT="${VERIFY_WORK}/Volumes/StandIn"
mkdir -p "${VERIFY_APP}/Contents/MacOS" \
  "${VERIFY_APP}/Contents/Frameworks/Sparkle.framework/Updater.app" \
  "${VERIFY_WORK}/Volumes"
cat > "${VERIFY_APP}/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0">
<dict>
  <key>CFBundleShortVersionString</key><string>1.2.3</string>
  <key>CFBundleVersion</key><string>1.2.3</string>
  <key>SUFeedURL</key><string>${VERIFY_FEED_URL}</string>
  <key>SUPublicEDKey</key><string>stand-in-public-key</string>
</dict>
</plist>
PLIST
printf 'synthetic update bytes\n' > "${VERIFY_DMG}"
VERIFY_LENGTH="$(stat -f '%z' "${VERIFY_DMG}")"
VERIFY_SHA="$(shasum -a 256 "${VERIFY_DMG}" | awk '{print $1}')"
VERIFY_SIGNATURE='AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=='
cat > "${VERIFY_APPCAST}" <<XML
<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
  <channel>
    <item>
      <description>Synthetic release notes long enough for the feed gate.</description>
      <sparkle:version>1.2.3</sparkle:version>
      <sparkle:shortVersionString>1.2.3</sparkle:shortVersionString>
      <enclosure url="${VERIFY_DMG_URL}" length="${VERIFY_LENGTH}" sparkle:edSignature="${VERIFY_SIGNATURE}"/>
    </item>
  </channel>
</rss>
XML

run_verify() {
  env \
    PATH="${TEST_PATH}" \
    REHEARSAL_CALLS="${CALLS}" \
    STANDIN_MOUNT="${VERIFY_MOUNT}" \
    STANDIN_VERIFY_APP="${VERIFY_APP}" \
    STANDIN_RUNTIME="${STANDIN_RUNTIME:-0}" \
    FAIL_GATE="${FAIL_GATE:-}" \
    "${SCRIPTS}/verify_update_flow.sh" \
      --version 1.2.3 \
      --appcast "${VERIFY_APPCAST}" \
      --dmg "${VERIFY_DMG}" \
      --require-release-notes \
      "$@"
}

reset_calls
check "free verification passes without runtime or staples" \
  run_verify --free --sha256 "${VERIFY_SHA}"
check "free verification checks deep signature and EdDSA" \
  bash -c 'grep -q -- "--deep --strict" "$1" && grep -q "^swift .*transcriber-ed25519-verify" "$1"' _ "${CALLS}"
FREE_VERIFY_OUTPUT="$(run_verify --free --sha256 "${VERIFY_SHA}")"
check "free verification checks the expected hash" grep -q 'DMG SHA256 OK' <<< "${FREE_VERIFY_OUTPUT}"
check "free verification never calls Gatekeeper or stapler" \
  bash -c '! grep -Eq "^(spctl|xcrun) " "$1"' _ "${CALLS}"

reset_calls
check "free mode refuses a missing digest" refuses run_verify --free
check "a missing digest stops before mounting" bash -c '! grep -q "^hdiutil " "$1"' _ "${CALLS}"
check "free mode refuses a wrong digest" \
  refuses run_verify --free --sha256 0000000000000000000000000000000000000000000000000000000000000000
check "a wrong digest stops before mounting" bash -c '! grep -q "^hdiutil " "$1"' _ "${CALLS}"
check "free and notarized modes cannot be combined" \
  refuses run_verify --free --require-notarized --sha256 "${VERIFY_SHA}"

reset_calls
FAIL_GATE=deep
check "deep signature failure is mandatory in free mode" \
  refuses run_verify --free --sha256 "${VERIFY_SHA}"
unset FAIL_GATE
reset_calls
FAIL_GATE=eddsa
check "EdDSA failure is mandatory in free mode" \
  refuses run_verify --free --sha256 "${VERIFY_SHA}"
unset FAIL_GATE

reset_calls
STANDIN_RUNTIME=0
check "notarized mode still refuses a runtime-less app" \
  refuses run_verify --require-notarized --sha256 "${VERIFY_SHA}"
check "the runtime refusal happens before Gatekeeper" \
  bash -c '! grep -q "^spctl " "$1"' _ "${CALLS}"
reset_calls
STANDIN_RUNTIME=1
check "notarized mode accepts runtime, Gatekeeper and staples" \
  run_verify --require-notarized --sha256 "${VERIFY_SHA}"
check "notarized mode still calls Gatekeeper and stapler" \
  bash -c 'grep -q "^spctl " "$1" && test "$(grep -c "stapler validate" "$1")" = 2' _ "${CALLS}"
unset STANDIN_RUNTIME

BAD_APPCAST="${VERIFY_WORK}/bad-appcast.xml"
sed 's/ sparkle:edSignature="[^"]*"//' "${VERIFY_APPCAST}" > "${BAD_APPCAST}"
reset_calls
check "feed shape still requires an EdDSA signature" \
  refuses env PATH="${TEST_PATH}" REHEARSAL_CALLS="${CALLS}" \
    STANDIN_MOUNT="${VERIFY_MOUNT}" STANDIN_VERIFY_APP="${VERIFY_APP}" \
    "${SCRIPTS}/verify_update_flow.sh" --version 1.2.3 --appcast "${BAD_APPCAST}" \
    --dmg "${VERIFY_DMG}" --free --sha256 "${VERIFY_SHA}"
check "bad feed shape stops before mounting" bash -c '! grep -q "^hdiutil " "$1"' _ "${CALLS}"

cat > "${BIN}/otool" <<'SH'
#!/usr/bin/env bash
printf 'otool %s\n' "$*" >> "${REHEARSAL_CALLS}"
while IFS= read -r rpath; do
  [[ -n "${rpath}" ]] || continue
  printf '        cmd LC_RPATH\n    cmdsize 32\n        path %s (offset 12)\n' "${rpath}"
done < "${STANDIN_RPATH_STATE:?}"
SH

cat > "${BIN}/install_name_tool" <<'SH'
#!/usr/bin/env bash
printf 'install_name_tool %s\n' "$*" >> "${REHEARSAL_CALLS}"
[[ "${FAIL_GATE:-}" != "rpath" ]] || exit 1
[[ "${1:-}" == "-delete_rpath" ]] || exit 2
rpath="${2:?}"
state="${STANDIN_RPATH_STATE:?}"
grep -Fvx -- "${rpath}" "${state}" > "${state}.new"
mv "${state}.new" "${state}"
SH
chmod +x "${BIN}/otool" "${BIN}/install_name_tool"

RPATH_WORK="${WORK}/rpath"
RPATH_STATE="${RPATH_WORK}/rpaths"
RPATH_BINARY="${RPATH_WORK}/transcriber-cli"
RPATH_FUNCTIONS="${RPATH_WORK}/functions.sh"
mkdir -p "${RPATH_WORK}"
: > "${RPATH_BINARY}"
cat > "${RPATH_STATE}" <<'EOF'
@executable_path/../Frameworks
@loader_path
/usr/lib/swift
/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/lib/swift/macosx
/var/run/com.apple.security.cryptexd/mnt/Metal.xctoolchain/usr/lib/swift/macosx
EOF
sed -n '/^macho_rpaths() {/,/^}/p; /^strip_build_machine_rpaths() {/,/^}/p' \
  "${SCRIPTS}/build_native_app.sh" > "${RPATH_FUNCTIONS}"
run_rpath_strip() {
  env \
    PATH="${TEST_PATH}" \
    REHEARSAL_CALLS="${CALLS}" \
    STANDIN_RPATH_STATE="${RPATH_STATE}" \
    FAIL_GATE="${FAIL_GATE:-}" \
    bash -c 'source "$1"; strip_build_machine_rpaths "$2"' _ \
      "${RPATH_FUNCTIONS}" "${RPATH_BINARY}"
}
reset_calls
check "rpath cleanup removes only build-machine paths" run_rpath_strip
check "rpath cleanup keeps the CLI's bundled runtime paths" \
  bash -c 'test "$(cat "$1")" = "$(printf "@executable_path/../Frameworks\n@loader_path\n/usr/lib/swift")"' _ "${RPATH_STATE}"
check "rpath cleanup deletes both absolute toolchain paths" \
  test "$(grep -c -- '-delete_rpath' "${CALLS}")" = 2
check "the build cleans rpaths before every signing branch" \
  awk '/^strip_build_machine_rpaths "\$APP_DIR/ { call=NR } /^# 13\. CODESIGN/ { sign=NR } END { exit !(call && sign && call < sign) }' \
    "${SCRIPTS}/build_native_app.sh"
printf '/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/lib/swift/macosx\n' >> "${RPATH_STATE}"
FAIL_GATE=rpath
check "a failed rpath removal stops the build function" refuses run_rpath_strip
unset FAIL_GATE

cat > "${BIN}/gh" <<'SH'
#!/usr/bin/env bash
printf 'gh %s\n' "$*" >> "${REHEARSAL_CALLS}"
state="${REHEARSAL_STATE:?}"
case "${1:-} ${2:-}" in
  "release list")
    exit 0
    ;;
  "release create")
    tag="${3:?}"
    [[ "${FAIL_GATE:-}" != "draft" ]] || exit 1
    release="${state}/releases/${tag}"
    if [[ -d "${release}" ]]; then
      echo 'duplicate release' >> "${state}/duplicates"
      exit 1
    fi
    mkdir -p "${release}"
    printf 'true\n' > "${release}/draft"
    for last; do :; done
    cp "${last}" "${release}/$(basename "${last}")"
    printf 'create\n' >> "${state}/release-creates"
    ;;
  "release view")
    tag="${3:?}"
    release="${state}/releases/${tag}"
    [[ -d "${release}" ]] || exit 1
    if [[ " $* " == *" isDraft "* ]]; then
      cat "${release}/draft"
    else
      printf 'local://release/%s\n' "${tag}"
    fi
    ;;
  "release download")
    tag="${3:?}"
    shift 3
    asset=""
    destination=""
    while [[ $# -gt 0 ]]; do
      case "$1" in
        -p) asset="${2:?}"; shift 2 ;;
        -D) destination="${2:?}"; shift 2 ;;
        *) shift ;;
      esac
    done
    [[ "${FAIL_GATE:-}" != "hosted-download" ]] || exit 1
    mkdir -p "${destination}"
    cp "${state}/releases/${tag}/${asset}" "${destination}/${asset}"
    case "${FAIL_GATE:-}" in
      hosted-hash)
        [[ "${asset}" != *.dmg ]] || printf 'tampered\n' >> "${destination}/${asset}"
        ;;
      feed-readback)
        [[ "${asset}" != "appcast.xml" ]] || printf 'tampered\n' >> "${destination}/${asset}"
        ;;
    esac
    ;;
  "release upload")
    tag="${3:?}"
    feed="${4:?}"
    [[ "${FAIL_GATE:-}" != "feed-upload" ]] || exit 1
    cp "${feed}" "${state}/releases/${tag}/$(basename "${feed}")"
    ;;
  "release edit")
    tag="${3:?}"
    [[ "${FAIL_GATE:-}" != "publish" ]] || exit 1
    if [[ " $* " == *" --draft=false "* ]]; then
      printf 'false\n' > "${state}/releases/${tag}/draft"
      printf 'publish\n' >> "${state}/publications"
    fi
    ;;
  "pr list")
    jq=""
    while [[ $# -gt 0 ]]; do
      if [[ "$1" == "--jq" ]]; then jq="${2:?}"; shift 2; else shift; fi
    done
    if [[ -f "${state}/pr" ]]; then count=1; else count=0; fi
    if [[ "${jq}" == "length" ]]; then
      printf '%s\n' "${count}"
    elif [[ "${count}" == "1" ]]; then
      echo 'local://pull/1'
    fi
    ;;
  "pr create")
    [[ "${FAIL_GATE:-}" != "metadata-pr" ]] || exit 1
    if [[ -f "${state}/pr" ]]; then
      echo 'duplicate pull request' >> "${state}/duplicates"
      exit 1
    fi
    : > "${state}/pr"
    printf 'create\n' >> "${state}/pr-creates"
    echo 'local://pull/1'
    ;;
  *)
    echo "unexpected gh stand-in call: $*" >&2
    exit 99
    ;;
esac
SH

cat > "${BIN}/build_native_app.sh" <<'SH'
#!/usr/bin/env bash
DEFAULT_APP_VERSION="0.0.0"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
printf 'build version=%s free=%s free_identity=%s sign_identity=%s team=%s profile=%s keychain=%s\n' \
  "${DEFAULT_APP_VERSION}" "${TRANSCRIBER_FREE_SIGN:-0}" \
  "${TRANSCRIBER_FREE_SIGN_IDENTITY:-}" "${TRANSCRIBER_SIGN_IDENTITY:-}" \
  "${TRANSCRIBER_SIGN_TEAM_ID:-}" "${TRANSCRIBER_PROVISIONING_PROFILE:-}" \
  "${TRANSCRIBER_SIGN_KEYCHAIN:-}" >> "${REHEARSAL_CALLS}"
[[ "${FAIL_GATE:-}" != "build" ]] || exit 1
VERSION="${DEFAULT_APP_VERSION}"
mkdir -p "${TRANSCRIBER_INSTALL_DIR}/Skilled Transcriber.app/Contents/MacOS" \
  "${ROOT}/dist-release" "${ROOT}/native/.build/artifacts/sparkle/Sparkle/bin"
printf '%s\n' "${VERSION}" > "${ROOT}/dist-release/version"
cat > "${TRANSCRIBER_INSTALL_DIR}/Skilled Transcriber.app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
  <key>CFBundleShortVersionString</key><string>${VERSION}</string>
  <key>CFBundleVersion</key><string>${VERSION}</string>
</dict></plist>
PLIST
cat > "${ROOT}/native/.build/artifacts/sparkle/Sparkle/bin/generate_appcast" <<'GENERATE'
#!/usr/bin/env bash
printf 'generate_appcast %s\n' "$*" >> "${REHEARSAL_CALLS}"
[[ "${FAIL_GATE:-}" != "appcast" ]] || exit 1
output=""
while [[ $# -gt 0 ]]; do
  if [[ "$1" == "-o" ]]; then output="${2:?}"; shift 2; else shift; fi
done
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../../../" && pwd)"
version="$(cat "${root}/dist-release/version")"
dmg="${root}/dist-release/SkilledTranscriber-${version}.dmg"
length="$(stat -f '%z' "${dmg}")"
signature='AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=='
cat > "${output}" <<XML
<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
  <channel>
    <title>Stand-In</title>
    <item>
      <title>${version}</title>
      <sparkle:version>${version}</sparkle:version>
      <sparkle:shortVersionString>${version}</sparkle:shortVersionString>
      <enclosure url="${REHEARSAL_DMG_URL}" length="${length}" sparkle:edSignature="${signature}"/>
    </item>
  </channel>
</rss>
XML
GENERATE
chmod +x "${ROOT}/native/.build/artifacts/sparkle/Sparkle/bin/generate_appcast"
SH

cat > "${BIN}/create_dmg.sh" <<'SH'
#!/usr/bin/env bash
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
printf 'create_dmg free=%s free_identity=%s sign_identity=%s team=%s keychain=%s\n' \
  "${TRANSCRIBER_FREE_SIGN:-0}" "${TRANSCRIBER_FREE_SIGN_IDENTITY:-}" \
  "${TRANSCRIBER_SIGN_IDENTITY:-}" "${TRANSCRIBER_SIGN_TEAM_ID:-}" \
  "${TRANSCRIBER_SIGN_KEYCHAIN:-}" >> "${REHEARSAL_CALLS}"
[[ "${FAIL_GATE:-}" != "dmg" ]] || exit 1
version="$(cat "${ROOT}/dist-release/version")"
mkdir -p "${2:?}"
printf 'synthetic release DMG %s\n' "${version}" > "${2}/SkilledTranscriber-${version}.dmg"
SH

cat > "${BIN}/verify_update_flow.sh" <<'SH'
#!/usr/bin/env bash
printf 'verify_update_flow %s\n' "$*" >> "${REHEARSAL_CALLS}"
case "${FAIL_GATE:-}" in
  verify|resume-verify) exit 1 ;;
esac
SH

cat > "${BIN}/verify_local_only_entitlements.sh" <<'SH'
#!/usr/bin/env bash
printf 'verify_entitlements %s\n' "$*" >> "${REHEARSAL_CALLS}"
[[ "${FAIL_GATE:-}" != "entitlements" ]] || exit 1
SH

for tool in ditto brew open osascript; do
  cat > "${BIN}/${tool}" <<'SH'
#!/usr/bin/env bash
printf '%s %s\n' "$(basename "$0")" "$*" >> "${REHEARSAL_CALLS}"
[[ "$(basename "$0")" != "open" && "$(basename "$0")" != "osascript" ]] || exit 99
SH
  chmod +x "${BIN}/${tool}"
done
chmod +x "${BIN}/gh" "${BIN}/build_native_app.sh" "${BIN}/create_dmg.sh" \
  "${BIN}/verify_update_flow.sh" "${BIN}/verify_local_only_entitlements.sh"

RELEASE_SOURCE="${RELEASE_SCRIPT_UNDER_TEST:-${SCRIPTS}/release.sh}"
VERSION='1.2.3'
TAG="v${VERSION}"
METADATA_BRANCH="codex/release-${VERSION}-appcast"

make_repo() {
  local name="$1"
  local base="${WORK}/${name}"
  REPO="${base}/repo"
  REMOTE="${base}/remote.git"
  STATE="${base}/state"
  OUT="${base}/release.out"
  mkdir -p "${REPO}/app/scripts" "${REPO}/app/native" "${REPO}/app/docs" "${STATE}"
  cp "${RELEASE_SOURCE}" "${REPO}/app/scripts/release.sh"
  for script in spm_cache.sh release_publication_gate.sh update_appcast_release_notes.py merge_appcast_item.py; do
    cp "${SCRIPTS}/${script}" "${REPO}/app/scripts/${script}"
  done
  for script in build_native_app.sh create_dmg.sh verify_update_flow.sh verify_local_only_entitlements.sh; do
    cp "${BIN}/${script}" "${REPO}/app/scripts/${script}"
  done
  cat > "${REPO}/.gitignore" <<'EOF'
app/dist-release/
app/native/.build/
EOF
  /usr/bin/git init -q -b main "${REPO}"
  /usr/bin/git -C "${REPO}" config core.hooksPath /dev/null
  /usr/bin/git -C "${REPO}" add .
  /usr/bin/git -C "${REPO}" -c user.name=stand-in -c user.email=invalid commit -qm initial
  /usr/bin/git init -q --bare "${REMOTE}"
  /usr/bin/git -C "${REPO}" remote add origin "${REMOTE}"
  /usr/bin/git -C "${REPO}" push -q -u origin main
}

release_environment() {
  env \
    PATH="${TEST_PATH}" \
    REHEARSAL_CALLS="${CALLS}" \
    REHEARSAL_STATE="${STATE}" \
    REHEARSAL_DMG_URL="${VERIFY_DMG_URL}" \
    STANDIN_MOUNT="${WORK}/mount/Volumes/StandIn" \
    STANDIN_RUNTIME="${STANDIN_RUNTIME:-0}" \
    STANDIN_ALLOW_SECURITY="${STANDIN_ALLOW_SECURITY:-0}" \
    FAIL_GATE="${FAIL_GATE:-}" \
    TRANSCRIBER_DISABLE_SWIFTPM_SCRATCH_PATH=1 \
    TRANSCRIBER_SIGN_TEAM_ID=STANDIN \
    TRANSCRIBER_NOTARY_PROFILE=stand-in-profile \
    GIT_AUTHOR_NAME=stand-in \
    GIT_AUTHOR_EMAIL=invalid \
    GIT_COMMITTER_NAME=stand-in \
    GIT_COMMITTER_EMAIL=invalid \
    "$@"
}

run_free_release() {
  local answer="${1:-yes}"
  release_environment \
    TRANSCRIBER_FREE_SIGN=1 \
    TRANSCRIBER_FREE_SIGN_IDENTITY='Free Release Stand-In' \
    python3 - "${answer}" "${REPO}/app/scripts/release.sh" "${VERSION}" \
    > "${OUT}" 2>&1 <<'PY'
import os
import pty
import sys

answer, script, version = sys.argv[1:]
pid, fd = pty.fork()
if pid == 0:
    os.execv("/bin/bash", ["bash", script, version])

prompt = b"Type yes to allow"
received = b""
sent = False
while True:
    try:
        chunk = os.read(fd, 4096)
    except OSError:
        break
    if not chunk:
        break
    sys.stdout.buffer.write(chunk)
    sys.stdout.buffer.flush()
    received += chunk
    if not sent and prompt in received:
        os.write(fd, answer.encode() + b"\n")
        sent = True

_, status = os.waitpid(pid, 0)
if not sent:
    raise SystemExit(90)
if os.WIFEXITED(status):
    raise SystemExit(os.WEXITSTATUS(status))
if os.WIFSIGNALED(status):
    raise SystemExit(128 + os.WTERMSIG(status))
raise SystemExit(91)
PY
}

run_default_release() {
  release_environment \
    TRANSCRIBER_FREE_SIGN=0 \
    STANDIN_ALLOW_SECURITY=1 \
    STANDIN_RUNTIME=1 \
    bash "${REPO}/app/scripts/release.sh" "${VERSION}" \
    > "${OUT}" 2>&1
}

run_free_without_terminal() {
  release_environment \
    TRANSCRIBER_FREE_SIGN=1 \
    TRANSCRIBER_FREE_SIGN_IDENTITY='Free Release Stand-In' \
    bash "${REPO}/app/scripts/release.sh" "${VERSION}" \
    </dev/null > "${OUT}" 2>&1
}

assert_unpublished() {
  local draft="${STATE}/releases/${TAG}/draft"
  [[ ! -f "${draft}" || "$(cat "${draft}")" == "true" ]]
}

assert_call_order() {
  python3 - "${CALLS}" <<'PY'
import re
import sys
text = open(sys.argv[1], encoding="utf-8").read()
patterns = [
    r"^swift test",
    r"^build ",
    r"^create_dmg ",
    r"^gh release create",
    r"^gh release download",
    r"^verify_update_flow ",
    r"^gh pr create",
    r"^gh release upload",
    r"^gh release edit .*--draft=false",
]
position = 0
for pattern in patterns:
    match = re.search(pattern, text[position:], re.MULTILINE)
    if not match:
        raise SystemExit(f"missing or out-of-order call: {pattern}")
    position += match.end()
PY
}

make_repo no-terminal
reset_calls
check "free mode refuses to run without a terminal" refuses run_free_without_terminal
check "the terminal refusal happens before any release command" \
  bash -c '! grep -Eq "^(git|gh|swift|build|security) " "$1"' _ "${CALLS}"

make_repo wrong-answer
reset_calls
check "free mode refuses any answer except the typed word yes" refuses run_free_release no
check "the wrong answer happens before any release command" \
  bash -c '! grep -Eq "^(git|gh|swift|build|security) " "$1"' _ "${CALLS}"

make_repo success
reset_calls
check "the local free release rehearsal completes" run_free_release yes
check "the typed confirmation is shown" grep -q 'Type yes to allow' "${OUT}"
check "release gates run in order" assert_call_order
check "free mode never touches identity, notary, Gatekeeper or network tools" \
  bash -c '! grep -Eq "^(security|xcrun|spctl|brew|curl|ssh|open|osascript) " "$1"' _ "${CALLS}"
check "the build receives only the free identity" \
  bash -c 'grep -Eq "^build .*free=1 .*sign_identity= team= profile= keychain=$" "$1"' _ "${CALLS}"
check "the DMG receives only the free identity" \
  bash -c 'grep -Eq "^create_dmg free=1 .*sign_identity= team= keychain=$" "$1"' _ "${CALLS}"
check "the release verifier receives free mode and the local digest" \
  bash -c 'grep -q -- "--free --sha256" "$1"' _ "${CALLS}"
check "the rehearsal published its local stand-in release" \
  test "$(cat "${STATE}/releases/${TAG}/draft")" = "false"
check "one release and one metadata pull request were created" \
  bash -c 'test "$(wc -l < "$1" | tr -d " ")" = 1 && test "$(wc -l < "$2" | tr -d " ")" = 1' \
    _ "${STATE}/release-creates" "${STATE}/pr-creates"

/usr/bin/git -C "${REPO}" switch -q main
reset_calls
check "a second run resumes without rebuilding" run_free_release yes
check "the second run creates no release, tag, build or pull request" \
  bash -c '! grep -Eq "^(build |swift test|git tag -a|gh release create|gh pr create)" "$1"' _ "${CALLS}"
check "the second run leaves one release and one pull request" \
  bash -c 'test "$(wc -l < "$1" | tr -d " ")" = 1 && test "$(wc -l < "$2" | tr -d " ")" = 1 && test ! -e "$3"' \
    _ "${STATE}/release-creates" "${STATE}/pr-creates" "${STATE}/duplicates"
check "the second run leaves one remote tag" \
  test "$(/usr/bin/git --git-dir="${REMOTE}" tag -l "${TAG}" | wc -l | tr -d ' ')" = 1
check "the resumed feed still has one item" \
  test "$(/usr/bin/git -C "${REPO}" show "origin/${METADATA_BRANCH}:./app/docs/appcast.xml" | grep -c '<sparkle:version>')" = 1

make_repo interrupted
reset_calls
FAIL_GATE=publish
check "an interrupted publication leaves the release draft" refuses run_free_release yes
check "the interrupted release is still draft" assert_unpublished
/usr/bin/git -C "${REPO}" switch -q main
reset_calls
unset FAIL_GATE
check "the interrupted run resumes and publishes locally" run_free_release yes
check "resume does not duplicate the release, build, tag or pull request" \
  bash -c '! grep -Eq "^(build |swift test|git tag -a|gh release create|gh pr create)" "$1"' _ "${CALLS}"
check "resume leaves one release and one pull request" \
  bash -c 'test "$(wc -l < "$1" | tr -d " ")" = 1 && test "$(wc -l < "$2" | tr -d " ")" = 1 && test ! -e "$3"' \
    _ "${STATE}/release-creates" "${STATE}/pr-creates" "${STATE}/duplicates"
check "resume leaves one feed item" \
  test "$(/usr/bin/git -C "${REPO}" show "origin/${METADATA_BRANCH}:./app/docs/appcast.xml" | grep -c '<sparkle:version>')" = 1
check "resume publishes the stand-in draft" \
  test "$(cat "${STATE}/releases/${TAG}/draft")" = "false"

for gate in test build dmg signature entitlements draft hosted-download hosted-hash appcast verify metadata-pr feed-upload feed-readback publish; do
  make_repo "failure-${gate}"
  reset_calls
  FAIL_GATE="${gate}"
  check "${gate} failure stops the release" refuses run_free_release yes
  check "${gate} failure leaves nothing public" assert_unpublished
  case "${gate}" in
    test) forbidden='^build ' ;;
    build) forbidden='^create_dmg ' ;;
    dmg|signature|entitlements) forbidden='^gh release create' ;;
    draft) forbidden='^gh release download' ;;
    hosted-download|hosted-hash) forbidden='^verify_update_flow |^gh pr create' ;;
    appcast|verify) forbidden='^gh pr create|^gh release upload' ;;
    metadata-pr) forbidden='^gh release upload|^gh release edit' ;;
    feed-upload|feed-readback) forbidden='^gh release edit' ;;
    publish) forbidden='^brew ' ;;
  esac
  check "${gate} failure prevents later gates" \
    bash -c '! grep -Eq "$1" "$2"' _ "${forbidden}" "${CALLS}"
  unset FAIL_GATE
done

make_repo default-mode
reset_calls
check "the default mode still completes without the free confirmation" run_default_release
check "the default mode does not show the free prompt" bash -c '! grep -q "Type yes to allow" "$1"' _ "${OUT}"
check "the default mode still resolves its Developer ID identity" \
  grep -q '^security find-identity' "${CALLS}"
check "the default mode still notarizes app and DMG" \
  test "$(grep -c 'notarytool submit' "${CALLS}")" = 2
check "the default mode still staples app and DMG" \
  test "$(grep -c 'stapler staple' "${CALLS}")" = 2
check "the default mode still checks Gatekeeper" grep -q '^spctl ' "${CALLS}"
check "the default mode still requires notarized verification" \
  bash -c 'grep -q -- "--require-notarized" "$1" && ! grep -q -- "--free" "$1"' _ "${CALLS}"
check "the default mode still checks Homebrew" \
  bash -c 'grep -q "^brew livecheck" "$1" && grep -q "^brew bump" "$1"' _ "${CALLS}"

if (( failures > 0 )); then
  echo "FAIL ${failures} case(s) failed"
  for output in "${WORK}"/*/release.out; do
    [[ -f "${output}" ]] || continue
    echo "--- ${output}"
    tail -40 "${output}"
  done
  exit 1
fi
echo "ok    free update verification cases all hold"
echo "ok    free release rehearsal cases all hold"
