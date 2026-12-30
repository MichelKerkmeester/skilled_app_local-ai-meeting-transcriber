#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────
# COMPONENT: APP WRAPPER
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
# Builds and installs the Skilled Transcriber app. The folder app/ is the source of
# the app and is edited directly. The project it grew from is an ideas reference only and is
# not merged into this tree. The patch files were deleted and live in git history.
#
# Usage:
#   app.sh status                         Installed app, staged build, marker count
#   app.sh build                          Build and sign to the staging folder, then verify
#   app.sh previews                       Build the Debug SwiftUI previews with xcodebuild
#   app.sh look <page> [--keep]           Draw one page against its committed pictures in the cache
#   app.sh check-design                   Run the design checks and print the lane in plain words
#   app.sh install [--dry-run]            Replace /Applications/Skilled Transcriber.app with the staged
#                                         build, after dated backups. Skilled Transcriber and an earlier
#                                         build of it must be closed. A dry run checks and changes nothing
#
# Environment:
#   TRANSCRIBER_CACHE          Build cache and staging (default ~/Library/Caches/transcriber/<tree>)
#   TRANSCRIBER_BACKUP_DIR     App backups (default ~/Library/Application Support/Skilled Transcriber Backups)
#   TRANSCRIBER_APPLICATIONS_DIR  Folder the app is installed in (default /Applications)
#   TRANSCRIBER_NO_OPEN        Set to 1 to leave the app closed after an install
#   TRANSCRIBER_SIGN_IDENTITY  Signing identity (default: the first "Apple Development" identity)
#   TRANSCRIBER_FREE_SIGN       Set to 1 to sign with the kept self-signed identity instead (off by default)
#   TRANSCRIBER_FREE_SIGN_IDENTITY  That certificate's name (required when free signing)
#   TRANSCRIBER_SIGN_KEYCHAIN    Keychain codesign reads the free identity from (only when free signing)
#
# Exit Codes:
#   0 - Done
#   1 - A step failed: a failed check, test or build
#   2 - Refused before any change: bad usage, Skilled Transcriber running

set -euo pipefail

# ───────────────────────────────────────────────────────────────
# 1. CONFIGURATION
# ───────────────────────────────────────────────────────────────

SKILL_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly SKILL_ROOT
readonly APP_SRC="${SKILL_ROOT}/app"
# The maintenance records live inside the app tree; upstream ships no maintenance folder of its own.
readonly MAINTENANCE_DIR="${APP_SRC}/maintenance"
readonly SETTINGS_FILE="${MAINTENANCE_DIR}/settings.json"
# One literal per recorded feature, a literal only that change adds: a built app proves each feature is in it.
readonly MARKERS_FILE="${MAINTENANCE_DIR}/markers.json"
# Builds run from a copy in the cache: upstream's scripts write into their own
# tree (dist-native/, local-vqe/lib/), and app/ sits in a synced folder.
# Each source tree keeps its own cache, so alternating between checkouts never
# swaps one tree over another in the same build folder and forces a cold rebuild.
readonly TREE_ID="$(basename "${SKILL_ROOT}" | tr -cs 'A-Za-z0-9._-' '-')$(printf '%s' "${SKILL_ROOT}" | shasum -a 256 | cut -c1-12)"
readonly CACHE="${TRANSCRIBER_CACHE:-${HOME}/Library/Caches/transcriber/${TREE_ID}}"
readonly BUILD_SRC="${CACHE}/src"
readonly STAGE_DIR="${CACHE}/stage"
readonly STAGED_APP="${STAGE_DIR}/Skilled Transcriber.app"
readonly BACKUP_DIR="${TRANSCRIBER_BACKUP_DIR:-${HOME}/Library/Application Support/Skilled Transcriber Backups}"
readonly APPLICATIONS="${TRANSCRIBER_APPLICATIONS_DIR:-/Applications}"
readonly APP="${APPLICATIONS}/Skilled Transcriber.app"
readonly SUPPORT="${HOME}/Library/Application Support/Skilled Transcriber"
# An earlier build kept its library and its app under this name. The app copies that library at its
# first launch, so the installer only reads the earlier folder and never creates the current one.
readonly EARLIER_NAME="$(printf 'TXVlc2xp' | base64 -D)"
readonly EARLIER_SUPPORT="${HOME}/Library/Application Support/${EARLIER_NAME}"
readonly EARLIER_APP="${APPLICATIONS}/${EARLIER_NAME}.app"
readonly CONFIG="${SUPPORT}/config.json"
readonly BUNDLE_ID="com.skilled.transcriber"
readonly LSOF="/usr/sbin/lsof"
readonly LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Versions/Current/Frameworks/LaunchServices.framework/Versions/Current/Support/lsregister"

# ───────────────────────────────────────────────────────────────
# 2. HELPERS
# ───────────────────────────────────────────────────────────────

die() {
  echo "app.sh: $*" >&2
  exit 1
}

refuse() {
  echo "app.sh: $*" >&2
  exit 2
}

sync_build_src() {
  mkdir -p "${BUILD_SRC}"
  # Protect the built LocalVQE runtime: it is not in the tree and takes minutes to rebuild.
  rsync -a --delete --filter='P native/local-vqe/lib/' --exclude=/maintenance/ "${APP_SRC}/" "${BUILD_SRC}/"
}

# The shared gate definition owns the package path and the rule that skips the speed group.
# shellcheck source=scripts/gate-config.sh
source "${SKILL_ROOT}/scripts/gate-config.sh"

run_checkers() {
  python3 -I "${SKILL_ROOT}/scripts/checks/check_readme_images.py" --root "${SKILL_ROOT}"
}

run_tests() {
  local pkg
  pkg="${GATE_PACKAGE_PATH#app/}"
  run_checkers
  sync_build_src
  echo "== tests: every suite but ${GATE_SPEED_SUITES}"
  # The MLX suites need the compiled metal library, as in app/scripts/run_ci_tests.sh.
  local metallib="${CACHE}/spm/test/out/Products/Debug/transcriber-test.metallib"
  [[ -f "${metallib}" ]] && export TRANSCRIBER_MLX_EVAL_METALLIB="${metallib}"
  swift test --package-path "${BUILD_SRC}/${pkg}" \
    --scratch-path "${CACHE}/spm/test" --skip "${GATE_SPEED_SUITES}"
}

# Any process that runs a program from inside either app bundle. An earlier build can sit at the
# current path under its former executable name, and a command started through a link shows the link
# as its name, so the running file itself is matched and not a name. A bundle that was replaced under
# its running app holds other files by now, so the path a program was started from counts as well.
transcriber_running() {
  local app folder pids paths
  [[ -x "${LSOF}" ]] || refuse "${LSOF} is missing, so a running app cannot be ruled out"
  paths="$(ps -axo comm=)" || refuse "the running programs cannot be listed, so a running app cannot be ruled out"
  for app in "${APP}" "${EARLIER_APP}"; do
    [[ $'\n'"${paths}" != *$'\n'"${app}/Contents/MacOS/"* ]] || return 0
    folder="$(cd -P "${app}/Contents/MacOS" 2>/dev/null && pwd -P)" || continue
    [[ $'\n'"${paths}" != *$'\n'"${folder}/"* ]] || return 0
    # lsof exits 1 when it finds nothing, so only its output counts.
    pids="$("${LSOF}" -w -a -d txt -t +D "${folder}" 2>/dev/null || true)"
    [[ -z "${pids}" ]] || return 0
  done
  return 1
}

verify_markers() {
  local app="$1" file="$2" name marker found path entries
  [[ -f "${file}" ]] || die "missing ${file}"
  # Parse into a variable first: a failing parser behind a process substitution would
  # end the loop with no entry and let the check print ok over nothing.
  entries="$(python3 -c '
import json, sys
for name, marker in json.load(open(sys.argv[1])).items():
    print(name + "\t" + marker)
' "${file}")" || die "cannot read the marker map ${file}"
  [[ -n "${entries}" ]] || die "the marker map ${file} holds no entry, so no recorded feature is proven"
  # The built app is the evidence for each recorded feature.
  while IFS=$'\t' read -r name marker; do
    # A short literal is in the app with or without the recorded feature, so it proves nothing.
    (( ${#marker} >= 16 )) || die "${name} has a marker under 16 bytes: ${marker}"
    found=0
    for path in "${app}/Contents/MacOS/"*; do
      [[ -f "${path}" ]] || continue
      # Read each file directly: piping strings into grep -q dies of SIGPIPE under pipefail.
      if grep -qaF -- "${marker}" "${path}"; then
        found=1
        break
      fi
    done
    (( found == 1 )) || die "recorded feature ${name} has a marker that is in no file of ${app}/Contents/MacOS/: ${marker}"
  done <<< "${entries}"
}

# The Shortcuts actions of the app, one intent type name per line, as Metadata.appintents keys them.
# A change that adds an intent adds its name here.
readonly SHORTCUT_ACTIONS=(
  StartDictationIntent
  StopDictationIntent
  StartMeetingIntent
  StopMeetingIntent
  GetLastDictationIntent
  GetLastMeetingIntent
)

verify_shortcuts() {
  local app="$1" folder data actions name
  folder="${app}/Contents/Resources/Metadata.appintents"
  data="${folder}/extract.actionsdata"
  [[ -d "${folder}" ]] || die "no ${folder}, so the Shortcuts app would list no Skilled Transcriber action"
  [[ -f "${data}" ]] || die "no ${data}, so the Shortcuts app would list no Skilled Transcriber action"
  # Parse into a variable first, so a failing parser cannot look like an app with no action to miss.
  actions="$(python3 -c '
import json, sys
actions = json.load(open(sys.argv[1]))["actions"]
if not isinstance(actions, dict):
    sys.exit("actions is not a map")
print("\n".join(actions))
' "${data}")" || die "cannot read the actions in ${data}"
  [[ -n "${actions}" ]] || die "${data} holds no action"
  for name in "${SHORTCUT_ACTIONS[@]}"; do
    grep -qxF -- "${name}" <<< "${actions}" || die "Shortcuts action ${name} is missing from ${data}"
  done
}

verify_app() {
  local app="$1" feed bundle key
  codesign --verify --deep --strict "${app}" || die "signature check failed: ${app}"
  bundle="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "${app}/Contents/Info.plist")"
  [[ "${bundle}" == "${BUNDLE_ID}" ]] || die "bundle ID is ${bundle}, expected ${BUNDLE_ID}"
  feed="$(/usr/libexec/PlistBuddy -c 'Print :SUFeedURL' "${app}/Contents/Info.plist" 2>/dev/null || true)"
  # An empty feed keeps Sparkle from starting, so no upstream release replaces the app.
  [[ -z "${feed}" ]] || die "SUFeedURL is set (${feed}); an upstream update would replace the app"
  # shellcheck source=/dev/null
  source "${BUILD_SRC}/scripts/localvqe_runtime.sh"
  transcriber_localvqe_runtime_is_complete "${app}/Contents/MacOS" || die "LocalVQE runtime incomplete in ${app}"
  # Each setting the maintenance records name must be known to the binary, or the built app would ignore it.
  while IFS= read -r key; do
    # Read the binary directly: piping strings into grep -q dies of SIGPIPE under pipefail.
    grep -qaF -- "${key}" "${app}/Contents/MacOS/Transcriber" || die "binary does not know setting ${key}"
  done < <(python3 -c 'import json,sys; print("\n".join(json.load(open(sys.argv[1]))))' "${SETTINGS_FILE}")
  [[ -s "${app}/Contents/Resources/mlx-swift_Cmlx.bundle/Contents/Resources/default.metallib" ]] \
    || die "the MLX shader library is missing in ${app}; the app would close when a model loads"
  verify_markers "${app}" "${MARKERS_FILE}"
  verify_shortcuts "${app}"
  echo "ok    ${app}: signature, ${BUNDLE_ID}, no update feed, LocalVQE, MLX shaders, maintenance settings, maintenance markers, Shortcuts metadata"
}

# ───────────────────────────────────────────────────────────────
# 3. COMMANDS
# ───────────────────────────────────────────────────────────────

cmd_status() {
  local version team kind markers
  # Count in an assignment: a failure inside the echo would print a blank count and exit 0.
  markers="$(python3 -c 'import json,sys; print(len(json.load(open(sys.argv[1]))))' "${MARKERS_FILE}" 2>/dev/null)" \
    || die "cannot read the marker map ${MARKERS_FILE}"
  echo "app       tree is the source, ${markers} maintenance marker(s)"
  echo "gate      every suite but ${GATE_SPEED_SUITES}, package ${GATE_PACKAGE_PATH}"
  if [[ -d "${APP}" ]]; then
    version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "${APP}/Contents/Info.plist")"
    team="$(codesign -dv "${APP}" 2>&1 | sed -n 's/^TeamIdentifier=//p')"
    kind="upstream"
    [[ -z "$(/usr/libexec/PlistBuddy -c 'Print :SUFeedURL' "${APP}/Contents/Info.plist" 2>/dev/null || true)" ]] && kind="local"
    echo "installed ${version}, ${kind} build, team ${team}"
  fi
  [[ -d "${STAGED_APP}" ]] && echo "staged    ${STAGED_APP}"
  return 0
}

cmd_build() {
  local identity libdir xcconfig
  [[ -d "${APP_SRC}" ]] || refuse "app/ is missing"
  echo "== check: README images"
  run_checkers
  sync_build_src
  libdir="${BUILD_SRC}/native/local-vqe/lib"
  # shellcheck source=/dev/null
  source "${BUILD_SRC}/scripts/localvqe_runtime.sh"
  if ! transcriber_localvqe_runtime_is_complete "${libdir}"; then
    echo "== LocalVQE runtime"
    LOCALVQE_REPO="${CACHE}/localvqe" TRANSCRIBER_LOCALVQE_LIB_DIR="${libdir}" "${BUILD_SRC}/scripts/build_localvqe.sh"
  fi
  if [[ "${TRANSCRIBER_FREE_SIGN:-0}" == "1" ]]; then
    # Free signing names its kept identity directly; no local certificate lookup runs.
    identity="${TRANSCRIBER_FREE_SIGN_IDENTITY:-${TRANSCRIBER_SIGN_IDENTITY:-}}"
    [[ -n "${identity}" ]] || refuse "free signing needs TRANSCRIBER_FREE_SIGN_IDENTITY naming the kept self-signed certificate"
  else
    identity="${TRANSCRIBER_SIGN_IDENTITY:-$(security find-identity -v -p codesigning | sed -n 's/.*"\(Apple Development: .*\)"$/\1/p' | head -1)}"
    [[ -n "${identity}" ]] || refuse "no Apple Development signing identity found; set TRANSCRIBER_SIGN_IDENTITY"
  fi
  mkdir -p "${STAGE_DIR}"
  # Two kinds of file can stop the Xcode build. Xcode would copy both READMEs of the app shell folder to
  # one Resources/README.md. The .metal files need the Metal Toolchain, which Xcode does not include.
  # Without them the app carries no MLX shader library, and MLX ends the app at the first model it loads.
  xcrun -sdk macosx metal --version >/dev/null 2>&1 \
    || refuse "the Metal Toolchain is missing, so the app would close by itself; run: xcodebuild -downloadComponent MetalToolchain"
  xcconfig="${CACHE}/xcodebuild.xcconfig"
  echo 'EXCLUDED_SOURCE_FILE_NAMES = */native-app-shell/*.md' > "${xcconfig}"
  echo "== build: release, signed locally, to ${STAGE_DIR}"
  # Local signing keeps a stable identity, so macOS permission grants survive rebuilds.
  # The xcodebuild path needs xcodegen and full Xcode. It is the only path that makes Metadata.appintents, which the Shortcuts app needs to find the actions.
  # SwiftTerm, the terminal of the Agent terminal, ships a build tool plugin that reads git state and writes
  # two generated Swift files. xcodebuild stops at a package plugin it was not told to trust, so this build trusts
  # the plugins of its packages. SwiftPM builds and the gate run that plugin without asking.
  TRANSCRIBER_TRUST_PACKAGE_PLUGINS=1 \
  TRANSCRIBER_INSTALL_DIR="${STAGE_DIR}" \
  TRANSCRIBER_USE_XCODE_BUILD=1 \
  TRANSCRIBER_XCODEBUILD_DERIVED_DATA="${CACHE}/xcodebuild/release" \
  XCODE_XCCONFIG_FILE="${xcconfig}" \
  TRANSCRIBER_SKIP_SIGN=1 \
  TRANSCRIBER_SIGN_IDENTITY="${identity}" \
  TRANSCRIBER_FREE_SIGN="${TRANSCRIBER_FREE_SIGN:-0}" \
  TRANSCRIBER_FREE_SIGN_IDENTITY="${TRANSCRIBER_FREE_SIGN_IDENTITY:-}" \
  TRANSCRIBER_SIGN_KEYCHAIN="${TRANSCRIBER_SIGN_KEYCHAIN:-}" \
  TRANSCRIBER_ENTITLEMENTS="${BUILD_SRC}/scripts/LocalOnly.entitlements" \
  TRANSCRIBER_LOCALVQE_LIB_DIR="${libdir}" \
  TRANSCRIBER_REQUIRE_LOCALVQE=1 \
  TRANSCRIBER_SPARKLE_FEED_URL="" \
  TRANSCRIBER_SWIFTPM_SCRATCH_PATH="${CACHE}/spm/release" \
    "${BUILD_SRC}/scripts/build_native_app.sh" release
  # Xcode registers its throwaway app with macOS, which then knows the same actions a second time.
  # An incremental build registers nothing, and unregistering an unknown app exits non-zero.
  "${LSREGISTER}" -u "${CACHE}/xcodebuild/release/Build/Products/Release/Transcriber.app" >/dev/null 2>&1 || true
  verify_app "${STAGED_APP}"
}

cmd_previews() {
  [[ -d "${APP_SRC}" ]] || refuse "app/ is missing"
  echo "== previews: Debug build of TranscriberAppCore to ${CACHE}/xcodebuild/previews"
  sync_build_src
  (
    cd "${BUILD_SRC}/native"
    xcodebuild -scheme TranscriberAppCore -configuration Debug \
      -destination 'platform=macOS,arch=arm64' \
      -skipPackagePluginValidation -skipMacroValidation \
      -derivedDataPath "${CACHE}/xcodebuild/previews" build
  )
}

# Draw one page against its committed pictures. The drawn pictures and the sheet stay in the
# cache, so the repository changes only when --keep files them.
cmd_look() {
  local key="" keep=0 arg matched only root home sheet log head_sha pkg rc=0
  for arg in "$@"; do
    case "${arg}" in
      --keep) keep=1 ;;
      --*) refuse "usage: app.sh look <page> [--keep]" ;;
      *[,\ @/]*) refuse "usage: app.sh look <page> [--keep]. Give a plain key without spaces or commas, such as dictionary." ;;
      *)
        [[ -z "${key}" ]] || refuse "usage: app.sh look <page> [--keep]. Give one page or part key."
        key="${arg}"
        ;;
    esac
  done
  [[ -n "${key}" ]] || refuse "usage: app.sh look <page> [--keep]. Give a page or part key, such as dictionary."
  [[ -d "${APP_SRC}" ]] || refuse "app/ is missing"
  local manifest="${APP_SRC}/assets/screenshots/manifest.tsv"
  [[ -f "${manifest}" ]] || die "missing ${manifest}, so no picture key can be matched"
  [[ -f "${SKILL_ROOT}/scripts/checks/look-sheet.py" ]] || die "missing scripts/checks/look-sheet.py"
  matched="$(python3 -I "${SKILL_ROOT}/scripts/checks/look-sheet.py" match --manifest "${manifest}" --key "${key}")" || return $?
  only="${matched//$'\n'/,}"
  sync_build_src
  mkdir -p "${CACHE}/look"
  root="$(mktemp -d "${CACHE}/look/root.XXXXXX")"
  # The render suite refuses a synthetic home inside the real home, and the cache sits inside
  # it, so the synthetic home stands in the system temp folder outside the real home.
  home="$(mktemp -d "${TMPDIR:-/tmp}/transcriber-look-home.XXXXXX")"
  sheet="$(mktemp -d "${CACHE}/look/sheet.XXXXXX")"
  log="${CACHE}/look/draw-$(basename "${root}").log"
  pkg="${GATE_PACKAGE_PATH#app/}"
  echo "Drawing the ${key} pictures in the cache copy. Nothing in the repository changes yet."
  # The pixel compare needs the image library in the user site, as the screenshot set check does,
  # so the sheet helper runs under plain python3 and falls back to a plain reader without it.
  if ! CFFIXED_USER_HOME="${home}" TRANSCRIBER_SCREENSHOT_RENDER=1 \
      TRANSCRIBER_SCREENSHOT_ROOT="${root}" TRANSCRIBER_SCREENSHOT_ONLY="${only}" \
      swift test --package-path "${BUILD_SRC}/${pkg}" \
      --scratch-path "${CACHE}/spm/test" --filter ScreenshotReferenceRenderTests > "${log}" 2>&1; then
    echo "Look could not draw the ${key} pictures."
    grep -E "error:|recorded an issue|Expectation failed|no picture is called|drew nothing" "${log}" | head -20 || true
    echo "Fix the first error above, then run look again."
    echo "Log: ${log}"
    rm -rf "${home}"
    return 1
  fi
  rm -rf "${home}"
  grep "SCREENSHOT-RENDER wrote" "${log}" || true
  head_sha="$(git -C "${SKILL_ROOT}" rev-parse HEAD 2>/dev/null || true)"
  if (( keep )); then
    python3 "${SKILL_ROOT}/scripts/checks/look-sheet.py" compare \
      --manifest "${manifest}" --key "${key}" --drawn-root "${root}" \
      --assets-root "${APP_SRC}/assets/screenshots" --sheet "${sheet}" \
      --keep --repo-root "${SKILL_ROOT}" --head "${head_sha}" || rc=$?
  else
    python3 "${SKILL_ROOT}/scripts/checks/look-sheet.py" compare \
      --manifest "${manifest}" --key "${key}" --drawn-root "${root}" \
      --assets-root "${APP_SRC}/assets/screenshots" --sheet "${sheet}" || rc=$?
  fi
  echo "Sheet: ${sheet}/index.html"
  return "${rc}"
}

# Run the design checks and print the lane first. Every finding comes out as a plain sentence
# with what to do next, and the exit stays non-zero while a check fails or the lane is red.
cmd_check_design() {
  local helper="${SKILL_ROOT}/scripts/checks/check-design.py"
  local lane_output lane_word commit pkg logdir suite label existing all existing_csv missing_labels=""
  local ran_labels="" failed=0 rc=0
  [[ $# -eq 0 ]] || refuse "usage: app.sh check-design"
  [[ -d "${APP_SRC}" ]] || refuse "app/ is missing"
  [[ -f "${helper}" ]] || die "missing scripts/checks/check-design.py"
  lane_output="$(python3 -I "${helper}" lane --root "${SKILL_ROOT}")" || die "the lane check could not read the tree"
  sync_build_src
  printf '%s\n' "${lane_output}"
  lane_word="$(printf '%s\n' "${lane_output}" | sed -n 's/^Lane: \([a-z]*\)\..*/\1/p' | head -1)"
  [[ -n "${lane_word}" ]] || lane_word="amber"
  commit="$(git -C "${SKILL_ROOT}" rev-parse HEAD 2>/dev/null || echo "no commit")"
  echo "Checked ${SKILL_ROOT} at ${commit}."
  existing="$(python3 -I "${helper}" suites --root "${SKILL_ROOT}")" || die "the named design checks could not be listed"
  all="$(python3 -I "${helper}" suites --all --root "${SKILL_ROOT}")" || die "the named design checks could not be listed"
  mkdir -p "${CACHE}/check-design"
  logdir="$(mktemp -d "${CACHE}/check-design/run.XXXXXX")"
  pkg="${GATE_PACKAGE_PATH#app/}"
  while IFS= read -r suite; do
    [[ -n "${suite}" ]] || continue
    label="$(python3 -I "${helper}" label --suite "${suite}")"
    ran_labels="${ran_labels:+${ran_labels}, }${label}"
    if swift test --package-path "${BUILD_SRC}/${pkg}" \
        --scratch-path "${CACHE}/spm/test" --filter "${suite}" > "${logdir}/${suite}.log" 2>&1; then
      echo "${label} is fine (issues 0)."
    else
      failed=1
      echo "${label} is not right yet."
      python3 -I "${helper}" sentences --suite "${suite}" --input "${logdir}/${suite}.log" --root "${SKILL_ROOT}"
    fi
  done <<< "${existing}"
  existing_csv="$(printf '%s\n' "${existing}" | paste -sd, -)"
  while IFS= read -r suite; do
    [[ -n "${suite}" ]] || continue
    case ",${existing_csv}," in
      *",${suite},"*) ;;
      *)
        label="$(python3 -I "${helper}" label --suite "${suite}")"
        missing_labels="${missing_labels:+${missing_labels}, }${label}"
        ;;
    esac
  done <<< "${all}"
  [[ -z "${missing_labels}" ]] || echo "Not there yet: ${missing_labels}. Those checks did not run."
  if (( failed )); then
    echo "Fix the lines above, then run check-design again."
    rc=1
  elif [[ "${lane_word}" == "red" ]]; then
    echo "The checks passed, but the red lane needs an engineer. Hand the change over before it stays."
    rc=1
  elif [[ "${lane_word}" == "amber" ]]; then
    echo "The checks passed, but the amber lane needs a review with the sheet before this change stays."
  else
    echo "Everything that ran is fine: ${ran_labels}."
  fi
  return "${rc}"
}

# What the backups hold: version, team, signed requirement and entitlements of each app and its tools.
describe_app() {
  local app="$1" part
  [[ -d "${app}" ]] || return 0
  echo "== ${app}"
  /usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "${app}/Contents/Info.plist" 2>/dev/null || true
  for part in "${app}" "${app}/Contents/MacOS/transcriber-cli" "${app}/Contents/Library/Input Methods/"*.app; do
    [[ -e "${part}" ]] || continue
    echo "-- ${part##*/}"
    codesign -dv "${part}" 2>&1 | sed -n '/^Identifier=/p;/^TeamIdentifier=/p' || true
    codesign -d -r- "${part}" 2>/dev/null || true
    codesign -d --entitlements - --xml "${part}" 2>/dev/null || true
    echo
  done
}

# Add the maintenance settings where the config does not set them yet; never overwrite a choice.
seed_settings() {
  python3 - "${CONFIG}" "${SETTINGS_FILE}" <<'PY'
import json, re, sys
config_path, settings_path = sys.argv[1:3]
raw = open(config_path).read()
match = re.search(r'\n( +)"', raw)
config = json.loads(raw)
added = [k for k in json.load(open(settings_path)) if k not in config]
for key in added:
    config[key] = json.load(open(settings_path))[key]
if added:
    open(config_path, "w").write(json.dumps(config, indent=len(match.group(1)) if match else 2, ensure_ascii=False))
print("settings added: " + (", ".join(added) if added else "none, already set"))
PY
}

cmd_install() {
  local stamp app_backup config_backup earlier_backup record needed free dry=0 had_app=0 had_config=0 had_earlier=0
  [[ "${1:-}" == "--dry-run" ]] && dry=1
  [[ -d "${STAGED_APP}" ]] || refuse "no staged build at ${STAGED_APP}; run app.sh build"
  transcriber_running && refuse "Skilled Transcriber or an earlier build of it is running, maybe with a recording. Quit it first; when to quit is the operator's call."
  verify_app "${STAGED_APP}"
  needed=$(( $(du -sk "${STAGED_APP}" | cut -f1) * 3 + 512000 ))
  free="$(df -Pk "${HOME}" | awk 'NR == 2 { print $4 }')"
  (( free > needed )) || refuse "not enough free space: ${needed} KB needed, ${free} KB free"
  stamp="$(date +%Y-%m-%d-%H%M)"
  app_backup="${BACKUP_DIR}/Skilled Transcriber-${stamp}.app"
  config_backup="${BACKUP_DIR}/config-${stamp}.json"
  earlier_backup="${BACKUP_DIR}/earlier-config-${stamp}.json"
  record="${BACKUP_DIR}/install-${stamp}.txt"
  [[ -e "${app_backup}" || -e "${config_backup}" || -e "${earlier_backup}" ]] && refuse "a backup for ${stamp} exists; wait a minute and rerun"
  if [[ -d "${APP}" ]]; then
    had_app=1
    # An earlier build can have the current app name. Its bundle identifier tells it apart.
    [[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "${APP}/Contents/Info.plist" 2>/dev/null || true)" == "${BUNDLE_ID}" ]] || had_earlier=1
    echo "backup    ${app_backup}"
  fi
  if [[ -f "${CONFIG}" ]]; then had_config=1; echo "backup    ${config_backup}"; fi
  [[ -f "${EARLIER_SUPPORT}/config.json" ]] && echo "backup    ${earlier_backup}"
  if (( dry )); then
    echo "Dry run: every check passed and nothing was changed."
    print_rollback "${had_app}" "${app_backup}" "${had_config}" "${config_backup}" "${had_earlier}"
    return 0
  fi

  mkdir -p "${BACKUP_DIR}"
  { describe_app "${EARLIER_APP}"; describe_app "${APP}"; describe_app "${STAGED_APP}"; } > "${record}"
  # A clean Mac has no config. The app writes one itself, and a folder made here would look like a library.
  if [[ -f "${CONFIG}" ]]; then cp -p "${CONFIG}" "${config_backup}"; fi
  if [[ -f "${EARLIER_SUPPORT}/config.json" ]]; then cp -p "${EARLIER_SUPPORT}/config.json" "${earlier_backup}"; fi
  if [[ -d "${APP}" ]]; then
    ditto "${APP}" "${app_backup}"
  fi
  # The checks and backups took time. An app opened meanwhile must not lose its files.
  transcriber_running && refuse "Skilled Transcriber or an earlier build of it was opened during the install. Nothing was replaced. Quit it, then rerun; the backups made so far stay in ${BACKUP_DIR}."
  rm -rf "${APP}"
  ditto "${STAGED_APP}" "${APP}" || die "copy into ${APP} failed; restore ${app_backup}"
  codesign --verify --deep --strict "${APP}" || die "installed app fails its signature check; restore ${app_backup}"
  if [[ -f "${CONFIG}" ]]; then
    seed_settings
  else
    echo "settings: no config yet. The app makes it at its first launch, from the earlier library when there is one."
  fi
  [[ "${TRANSCRIBER_NO_OPEN:-0}" == 1 ]] || open -a "${APP}"
  echo "Installed. Record: ${record}"
  print_rollback "${had_app}" "${app_backup}" "${had_config}" "${config_backup}" "${had_earlier}"
}

print_rollback() {
  local had_app="$1" app_backup="$2" had_config="$3" config_backup="$4" had_earlier="$5"
  # Only a replaced app has a copy to restore. Without one the printed command would delete the app.
  if (( had_app )); then
    echo "To undo: quit Skilled Transcriber, then: rm -rf '${APP}' && ditto '${app_backup}' '${APP}'"
    # An earlier build reads its own folder, so the current config is not part of its way back.
    if (( had_config && ! had_earlier )); then echo "         and: cp -p '${config_backup}' '${CONFIG}'"; fi
  fi
  if [[ -d "${EARLIER_APP}" ]]; then
    echo "To go back to the earlier app: quit Skilled Transcriber, then: open -a '${EARLIER_APP}'"
  elif (( had_earlier )); then
    echo "         That puts the earlier app back in the same place. Then: open -a '${APP}'"
  fi
  if (( had_earlier )) || [[ -d "${EARLIER_APP}" ]]; then
    echo "         The earlier app opens its own library in '${EARLIER_SUPPORT}', which stays as it was. New work stays in '${SUPPORT}'."
    echo "         What you record in the earlier app after that stays in its own library. A later Skilled Transcriber tells you so and does not copy it."
  fi
  return 0
}

# ───────────────────────────────────────────────────────────────
# 4. MAIN
# ───────────────────────────────────────────────────────────────

main() {
  local command="${1:-}"
  shift || true
  case "${command}" in
    status) cmd_status ;;
    build) cmd_build ;;
    previews) cmd_previews ;;
    look) cmd_look "$@" ;;
    check-design) cmd_check_design "$@" ;;
    install) cmd_install "$@" ;;
    *) refuse "usage: app.sh status | build | previews | look <page> [--keep] | check-design | install [--dry-run]" ;;
  esac
}

# A test sources this file to call one function.
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then main "$@"; fi
