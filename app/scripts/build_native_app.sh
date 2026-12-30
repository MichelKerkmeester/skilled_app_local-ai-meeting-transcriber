#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────
# COMPONENT: BUILD NATIVE APP
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail

# 1. CONFIGURATION
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/scripts/spm_cache.sh"
source "$ROOT/scripts/localvqe_runtime.sh"
PACKAGE_DIR="$ROOT/native"
DIST_DIR="$ROOT/dist-native"
INSTALL_DIR="${TRANSCRIBER_INSTALL_DIR:-/Applications}"
BUILD_CONFIG="${1:-release}"
APP_BINARY="TranscriberApp"
CLI_BINARY="transcriber-cli"
APP_NAME="${TRANSCRIBER_APP_NAME:-Skilled Transcriber}"
DEFAULT_APP_DISPLAY_NAME="$APP_NAME"
APP_DISPLAY_NAME="${TRANSCRIBER_DISPLAY_NAME:-$DEFAULT_APP_DISPLAY_NAME}"
APP_BUNDLE_NAME="${TRANSCRIBER_APP_BUNDLE_NAME:-$APP_NAME.app}"
APP_EXECUTABLE_NAME="${TRANSCRIBER_EXECUTABLE_NAME:-Transcriber}"
APP_SUPPORT_DIR_NAME="${TRANSCRIBER_SUPPORT_DIR_NAME:-Skilled Transcriber}"
BUNDLE_ID="${TRANSCRIBER_BUNDLE_ID:-com.skilled.transcriber}"
DEFAULT_APP_VERSION="0.1.1.0"
APP_VERSION="${TRANSCRIBER_BUILD_VERSION:-$DEFAULT_APP_VERSION}"
APP_BUNDLE_VERSION="${TRANSCRIBER_BUNDLE_VERSION:-$APP_VERSION}"
APP_SHORT_VERSION="${TRANSCRIBER_SHORT_VERSION:-$APP_VERSION}"
SPARKLE_FEED_URL="${TRANSCRIBER_SPARKLE_FEED_URL-https://github.com/MichelKerkmeester/skilled_meeting-transcriber-app/releases/latest/download/appcast.xml}"
SPARKLE_EDKEY="${TRANSCRIBER_SPARKLE_EDKEY-qzeP+ieopcASU1dNM8MRqMFtv0YHRJ6Hg3bTj7qa/cw=}"
STAGED_APP_DIR="$DIST_DIR/$APP_BUNDLE_NAME"
APP_DIR="$INSTALL_DIR/$APP_BUNDLE_NAME"
# Free signing (off unless TRANSCRIBER_FREE_SIGN=1): one kept self-signed
# identity signs every nested binary inside out, with no team lookup, no
# hardened runtime and no timestamp. The certificate name is never tracked;
# the caller names it through TRANSCRIBER_FREE_SIGN_IDENTITY (or
# TRANSCRIBER_SIGN_IDENTITY). TRANSCRIBER_SIGN_KEYCHAIN may name the one
# keychain codesign reads the identity from, so signing this way never needs
# the login keychain or a changed keychain search list.
FREE_SIGN="${TRANSCRIBER_FREE_SIGN:-0}"
FREE_SIGN_IDENTITY="${TRANSCRIBER_FREE_SIGN_IDENTITY:-${TRANSCRIBER_SIGN_IDENTITY:-}}"
SIGN_KEYCHAIN="${TRANSCRIBER_SIGN_KEYCHAIN:-}"
CODESIGN_KEYCHAIN_ARGS=()
if [[ -n "$SIGN_KEYCHAIN" ]]; then
  CODESIGN_KEYCHAIN_ARGS=(--keychain "$SIGN_KEYCHAIN")
fi
# The signing default resolves a team identity at run time, so no personal
# certificate name is tracked and a machine without the team certificate stops
# with a fix instead of falling back to another team's identity. Free mode
# never resolves it: its identity is the one the caller named.
SIGN_TEAM_ID="${TRANSCRIBER_SIGN_TEAM_ID:-PYJLSWYJ2N}"
DEFAULT_SIGN_IDENTITY=""
if [[ "$FREE_SIGN" != "1" ]]; then
  DEFAULT_SIGN_IDENTITY="$(security find-identity -v -p codesigning | sed -n "s/.*\"\(Developer ID Application: .* (${SIGN_TEAM_ID})\)\"$/\\1/p")"
  DEFAULT_SIGN_IDENTITY="${DEFAULT_SIGN_IDENTITY%%$'\n'*}"
fi
SIGN_IDENTITY="${TRANSCRIBER_SIGN_IDENTITY:-$DEFAULT_SIGN_IDENTITY}"
SKIP_SIGN="${TRANSCRIBER_SKIP_SIGN:-0}"
# Free mode fails before any build work when its identity cannot be named or
# found. A self-signed certificate is not a trusted identity, so the valid-only
# form of find-identity lists none for it; certificate presence in the named
# keychain is the pre-build check, and codesign itself proves the private key
# is usable when it signs.
if [[ "$FREE_SIGN" == "1" ]]; then
  if [[ -z "$FREE_SIGN_IDENTITY" || "$FREE_SIGN_IDENTITY" == "-" ]]; then
    echo "TRANSCRIBER_FREE_SIGN=1 needs TRANSCRIBER_FREE_SIGN_IDENTITY naming the kept self-signed certificate (never '-')." >&2
    exit 1
  fi
  if [[ -n "$SIGN_KEYCHAIN" ]]; then
    if [[ ! -f "$SIGN_KEYCHAIN" ]]; then
      echo "Signing keychain not found: $SIGN_KEYCHAIN" >&2
      exit 1
    fi
    if ! security find-certificate -a -c "$FREE_SIGN_IDENTITY" "$SIGN_KEYCHAIN" >/dev/null 2>&1; then
      echo "Certificate $FREE_SIGN_IDENTITY not found in $SIGN_KEYCHAIN" >&2
      exit 1
    fi
  elif ! security find-certificate -a -c "$FREE_SIGN_IDENTITY" >/dev/null 2>&1; then
    echo "Certificate $FREE_SIGN_IDENTITY not found in the keychain search list; set TRANSCRIBER_SIGN_KEYCHAIN or keep the certificate in the login keychain." >&2
    exit 1
  fi
fi
PROVISIONING_PROFILE="${TRANSCRIBER_PROVISIONING_PROFILE:-}"
CODESIGN_TIMESTAMP="${TRANSCRIBER_CODESIGN_TIMESTAMP:---timestamp}"
if [[ "$CODESIGN_TIMESTAMP" == "none" ]]; then
  CODESIGN_TIMESTAMP="--timestamp=none"
fi
BUNDLE_THIN_ARCH="${TRANSCRIBER_BUNDLE_THIN_ARCH:-arm64}"
# Compile path switch: xcodebuild against xcode (1) vs plain
# `swift build` (0). Only the xcodebuild path generates
# Contents/Resources/Metadata.appintents (App Intents metadata extraction
# runs for real Xcode Application targets, not SwiftPM executables), so all
# shipped builds — release.sh, release-preprod.sh, release-alpha.sh — pin
# this to 1, and dev-test.sh defaults to 1. The script-level default stays 0
# so bare contributor invocations don't require xcodegen; set
# TRANSCRIBER_USE_XCODE_BUILD=1 explicitly when testing Shortcuts by hand.
USE_XCODE_BUILD="${TRANSCRIBER_USE_XCODE_BUILD:-0}"
XCODE_PROJECT_DIR="$ROOT/xcode"
XCODE_PRODUCT_NAME="Transcriber"

# 2. ARCH THINNING HELPER
thin_macho_to_bundle_arch() {
  local binary="$1"
  [[ -n "$BUNDLE_THIN_ARCH" ]] || return 0
  [[ -f "$binary" ]] || return 0

  local info
  info="$(lipo -info "$binary" 2>/dev/null || true)"
  [[ "$info" == *"Architectures in the fat file"* ]] || return 0
  [[ "$info" == *" $BUNDLE_THIN_ARCH"* ]] || {
    echo "Warning: $binary does not contain $BUNDLE_THIN_ARCH; leaving universal binary unchanged." >&2
    return 0
  }

  local tmp="${binary}.thin"
  lipo "$binary" -thin "$BUNDLE_THIN_ARCH" -output "$tmp"
  chmod +x "$tmp"
  mv "$tmp" "$binary"
}

macho_rpaths() {
  otool -l "$1" | awk '
    $1 == "cmd" && $2 == "LC_RPATH" {
      getline
      getline
      if ($1 == "path") {
        sub(/^[[:space:]]*path[[:space:]]+/, "")
        sub(/[[:space:]]+\(offset [0-9]+\)$/, "")
        print
      }
    }
  '
}

strip_build_machine_rpaths() {
  local binary="$1"
  local rpath
  local rpath_list
  [[ -f "$binary" ]] || return 0

  rpath_list="$(macho_rpaths "$binary")"
  while IFS= read -r rpath; do
    [[ -n "$rpath" ]] || continue
    case "$rpath" in
      @executable_path|@executable_path/*|@loader_path|@loader_path/*|/usr/lib/swift|/usr/lib/swift/*)
        echo "Keeping runtime rpath in $(basename "$binary"): $rpath"
        ;;
      *)
        echo "Stripping build-machine rpath from $(basename "$binary"): $rpath"
        install_name_tool -delete_rpath "$rpath" "$binary"
        ;;
    esac
  done <<< "$rpath_list"

  rpath_list="$(macho_rpaths "$binary")"
  while IFS= read -r rpath; do
    [[ -n "$rpath" ]] || continue
    case "$rpath" in
      @executable_path|@executable_path/*|@loader_path|@loader_path/*|/usr/lib/swift|/usr/lib/swift/*)
        ;;
      *)
        echo "ERROR: build-machine rpath remains in $binary: $rpath" >&2
        return 1
        ;;
    esac
  done <<< "$rpath_list"
}

# 4. SWIFTPM SCRATCH PATH
SWIFT_BUILD_ARGS=(--package-path "$PACKAGE_DIR" -c "$BUILD_CONFIG")
if ! transcriber_spm_scratch_disabled; then
  DEFAULT_SCRATCH_CHANNEL="release"
  if [[ "$BUILD_CONFIG" == "debug" ]]; then
    DEFAULT_SCRATCH_CHANNEL="$(transcriber_worktree_spm_scratch_channel dev "$ROOT")"
  fi
  SWIFTPM_SCRATCH_PATH="$(transcriber_resolve_spm_scratch_path "$DEFAULT_SCRATCH_CHANNEL")"
  mkdir -p "$SWIFTPM_SCRATCH_PATH"
  SWIFT_BUILD_ARGS+=(--scratch-path "$SWIFTPM_SCRATCH_PATH")
  echo "Using SwiftPM scratch path: $SWIFTPM_SCRATCH_PATH"
fi

mkdir -p "$DIST_DIR"

# 5. APP BUILD
XCODE_APP_DIR=""
if [[ "$USE_XCODE_BUILD" == "1" ]]; then
  if ! command -v xcodegen >/dev/null 2>&1; then
    echo "TRANSCRIBER_USE_XCODE_BUILD=1 requires xcodegen. Install with: brew install xcodegen" >&2
    exit 1
  fi

  XCODE_CONFIG="Debug"
  [[ "$BUILD_CONFIG" == "release" ]] && XCODE_CONFIG="Release"

  # Scope DerivedData like the SwiftPM scratch path: per-worktree for debug
  # builds and per-app-name so concurrent dev lanes (TranscriberDevA/B/C) and the
  # production build never share an xcodebuild cache directory.
  if [[ "$BUILD_CONFIG" == "release" ]]; then
    XCODE_SCRATCH_CHANNEL="release"
  else
    XCODE_SCRATCH_CHANNEL="$(transcriber_worktree_spm_scratch_channel dev "$ROOT")"
  fi
  XCODE_DERIVED_DATA="${TRANSCRIBER_XCODEBUILD_DERIVED_DATA:-$(transcriber_default_spm_cache_root)/$XCODE_SCRATCH_CHANNEL/xcodebuild/$APP_NAME-$BUILD_CONFIG}"
  mkdir -p "$XCODE_DERIVED_DATA"

  echo "Generating Xcode project (xcodegen)..."
  (cd "$XCODE_PROJECT_DIR" && xcodegen generate)

  echo "Building app target via xcodebuild ($XCODE_CONFIG)..."
  set +e
  plugin_validation_args=()
  if [[ "${TRANSCRIBER_TRUST_PACKAGE_PLUGINS:-0}" == "1" ]]; then
    plugin_validation_args=(-skipPackagePluginValidation)
  fi
  performance_args=()
  if [[ "${TRANSCRIBER_PROFILE_OPTIMIZED:-0}" == "1" ]]; then
    performance_args=(SWIFT_OPTIMIZATION_LEVEL=-O GCC_OPTIMIZATION_LEVEL=3)
  fi
  xcodebuild build ${plugin_validation_args[@]+"${plugin_validation_args[@]}"} ${performance_args[@]+"${performance_args[@]}"} \
    -project "$XCODE_PROJECT_DIR/TranscriberXcode.xcodeproj" \
    -scheme Transcriber \
    -configuration "$XCODE_CONFIG" \
    -destination 'platform=macOS' \
    -skipMacroValidation \
    -derivedDataPath "$XCODE_DERIVED_DATA"
  status=$?
  set -e

  if [[ $status -ne 0 ]]; then
    echo "xcodebuild failed." >&2
    exit $status
  fi

  XCODE_APP_DIR="$XCODE_DERIVED_DATA/Build/Products/$XCODE_CONFIG/$XCODE_PRODUCT_NAME.app"
  if [[ ! -d "$XCODE_APP_DIR" ]]; then
    echo "xcodebuild reported success but $XCODE_APP_DIR is missing." >&2
    exit 1
  fi
else
  set +e
  swift build "${SWIFT_BUILD_ARGS[@]}" --product "$APP_BINARY"
  status=$?
  set -e

  if [[ $status -ne 0 ]]; then
    echo "Swift build failed." >&2
    exit $status
  fi
fi

# 6. CLI BUILD
set +e
swift build "${SWIFT_BUILD_ARGS[@]}" --product "$CLI_BINARY"
status=$?
set -e

if [[ $status -ne 0 ]]; then
  echo "Swift CLI build failed." >&2
  exit $status
fi

# 7. STAGE APP BUNDLE
BIN_DIR="$(swift build "${SWIFT_BUILD_ARGS[@]}" --show-bin-path)"
CLI_BIN="$BIN_DIR/$CLI_BINARY"
if [[ "$USE_XCODE_BUILD" == "1" ]]; then
  APP_BIN="$XCODE_APP_DIR/Contents/MacOS/$XCODE_PRODUCT_NAME"
else
  APP_BIN="$BIN_DIR/$APP_BINARY"
fi

rm -rf "$STAGED_APP_DIR"
mkdir -p "$STAGED_APP_DIR/Contents/MacOS" "$STAGED_APP_DIR/Contents/Resources" "$STAGED_APP_DIR/Contents/Frameworks"

cp "$APP_BIN" "$STAGED_APP_DIR/Contents/MacOS/$APP_EXECUTABLE_NAME"
chmod +x "$STAGED_APP_DIR/Contents/MacOS/$APP_EXECUTABLE_NAME"
cp "$CLI_BIN" "$STAGED_APP_DIR/Contents/MacOS/$CLI_BINARY"
chmod +x "$STAGED_APP_DIR/Contents/MacOS/$CLI_BINARY"

# 8. EMBED FRAMEWORKS AND RESOURCE BUNDLES
# In xcodebuild mode, frameworks/dylibs come from $XCODE_APP_DIR/Contents/Frameworks
# below instead — $BIN_DIR is SwiftPM's shared scratch path and may hold stale
# artifacts from an earlier non-xcodebuild build, which would otherwise get
# duplicated alongside the fresh xcodebuild output.
if [[ "$USE_XCODE_BUILD" != "1" ]]; then
  # Bundle SwiftPM-linked frameworks (rpath is @loader_path, so they go next to the binary)
  for framework in "$BIN_DIR"/*.framework; do
    [[ -d "$framework" ]] || continue
    ditto "$framework" "$STAGED_APP_DIR/Contents/MacOS/$(basename "$framework")"
  done

  # Bundle SwiftPM-linked loose dynamic libraries, including binary targets that
  # ship as dylibs instead of frameworks.
  for dylib in "$BIN_DIR"/*.dylib; do
    [[ -f "$dylib" ]] || continue
    [[ "$(basename "$dylib")" == libCLiteRTLM_mac.dylib ]] && continue
    target="$STAGED_APP_DIR/Contents/MacOS/$(basename "$dylib")"
    cp -RL "$dylib" "$target"
    thin_macho_to_bundle_arch "$target"
  done
fi

# Bundle SPM resource bundles (CoreML models, privacy manifests, etc.). In
# xcodebuild mode these come from $XCODE_APP_DIR below instead, for the same
# staleness reason as the frameworks/dylibs above.
if [[ "$USE_XCODE_BUILD" != "1" ]]; then
  for bundle in "$BIN_DIR"/*.bundle; do
    [[ -d "$bundle" ]] || continue
    ditto "$bundle" "$STAGED_APP_DIR/Contents/Resources/$(basename "$bundle")"
  done
fi

if [[ "$USE_XCODE_BUILD" == "1" ]]; then
  # xcodebuild embeds package-product frameworks/dylibs in Contents/Frameworks
  # (not the SwiftPM-style loose Contents/MacOS layout above); project.yml
  # sets LD_RUNPATH_SEARCH_PATHS to include both locations so the binary
  # finds them either way.
  if [[ -d "$XCODE_APP_DIR/Contents/Frameworks" ]]; then
    ditto "$XCODE_APP_DIR/Contents/Frameworks" "$STAGED_APP_DIR/Contents/Frameworks"
    while IFS= read -r -d '' binary; do
      thin_macho_to_bundle_arch "$binary"
    done < <(find "$STAGED_APP_DIR/Contents/Frameworks" -type f -print0)
  fi
  for bundle in "$XCODE_APP_DIR/Contents/Resources"/*.bundle; do
    [[ -d "$bundle" ]] || continue
    ditto "$bundle" "$STAGED_APP_DIR/Contents/Resources/$(basename "$bundle")"
  done
  # App Intents metadata: what makes the app's Shortcuts/Siri/Spotlight
  # actions discoverable. Only produced by a real Xcode Application target.
  if [[ -d "$XCODE_APP_DIR/Contents/Resources/Metadata.appintents" ]]; then
    ditto "$XCODE_APP_DIR/Contents/Resources/Metadata.appintents" "$STAGED_APP_DIR/Contents/Resources/Metadata.appintents"
  else
    echo "xcodebuild succeeded but Metadata.appintents was not produced." >&2
    exit 1
  fi
fi

# 9. LOCALVQE RUNTIME
# Bundle LocalVQE runtime (default meeting AEC). The .gguf model is committed;
# the shared libraries under local-vqe/lib/ are gitignored and produced by
# scripts/build_localvqe.sh. Without them the app silently falls back to DTLN.
LOCALVQE_LIB_DIR="${TRANSCRIBER_LOCALVQE_LIB_DIR:-$ROOT/native/local-vqe/lib}"
ALLOW_MISSING_LOCALVQE="${TRANSCRIBER_ALLOW_MISSING_LOCALVQE:-0}"
REQUIRE_LOCALVQE="${TRANSCRIBER_REQUIRE_LOCALVQE:-0}"
BUILD_LOCALVQE="${TRANSCRIBER_BUILD_LOCALVQE:-0}"

# Reject partial LocalVQE installs (e.g. liblocalvqe present but libggml-base
# missing). Otherwise packaging would "succeed" and the app would still fall
# back to DTLN at runtime when dlopen fails.
refresh_localvqe_runtime_files() {
  local collected=""
  LOCALVQE_RUNTIME_FILES=()
  if ! collected="$(transcriber_collect_localvqe_runtime "$LOCALVQE_LIB_DIR")"; then
    echo "Unable to inspect LocalVQE runtime in $LOCALVQE_LIB_DIR" >&2
    return 1
  fi
  while IFS= read -r dylib; do
    [[ -n "$dylib" ]] || continue
    LOCALVQE_RUNTIME_FILES+=("$dylib")
  done <<< "$collected"

  if [[ ${#LOCALVQE_RUNTIME_FILES[@]} -gt 0 ]] && ! transcriber_localvqe_runtime_is_complete "$LOCALVQE_LIB_DIR"; then
    echo "Ignoring incomplete LocalVQE runtime in $LOCALVQE_LIB_DIR" >&2
    LOCALVQE_RUNTIME_FILES=()
  fi
}

refresh_localvqe_runtime_files

if [[ ${#LOCALVQE_RUNTIME_FILES[@]} -eq 0 && "$BUILD_LOCALVQE" == "1" ]]; then
  echo "LocalVQE runtime missing/incomplete; building via scripts/build_localvqe.sh (TRANSCRIBER_BUILD_LOCALVQE=1)..."
  "$ROOT/scripts/build_localvqe.sh"
  refresh_localvqe_runtime_files
fi

if [[ ${#LOCALVQE_RUNTIME_FILES[@]} -eq 0 ]]; then
  cat >&2 <<EOF
WARNING: Complete LocalVQE runtime not found in $LOCALVQE_LIB_DIR
         Meeting echo cancellation will fall back to DTLN instead of the
         documented LocalVQE default. A usable runtime needs liblocalvqe
         plus its libggml* companions (especially libggml-base).

  Build the runtime once with:
    ./scripts/build_localvqe.sh

  Or re-run this build with:
    TRANSCRIBER_BUILD_LOCALVQE=1 $0 $*
EOF
  if [[ "$ALLOW_MISSING_LOCALVQE" == "1" && ( "$SKIP_SIGN" == "1" || "$FREE_SIGN" == "1" ) && "$REQUIRE_LOCALVQE" != "1" ]]; then
    echo "Continuing without LocalVQE (TRANSCRIBER_ALLOW_MISSING_LOCALVQE=1, unsigned packaging)." >&2
  elif [[ "$ALLOW_MISSING_LOCALVQE" == "1" ]]; then
    echo "ERROR: TRANSCRIBER_ALLOW_MISSING_LOCALVQE=1 cannot override signed packaging or TRANSCRIBER_REQUIRE_LOCALVQE=1." >&2
    exit 1
  elif [[ "$REQUIRE_LOCALVQE" == "1" || "$SKIP_SIGN" != "1" ]]; then
    # Intentionally keyed on signing, not BUILD_CONFIG: signed packaging
    # (release scripts and maintainer ./scripts/dev-test.sh without
    # TRANSCRIBER_SKIP_SIGN=1) must not silently ship a DTLN-only bundle.
    echo "ERROR: refusing to package without a complete LocalVQE runtime. Set TRANSCRIBER_ALLOW_MISSING_LOCALVQE=1 with TRANSCRIBER_SKIP_SIGN=1 to override for unsigned builds." >&2
    exit 1
  else
    echo "Continuing without LocalVQE for unsigned packaging (TRANSCRIBER_SKIP_SIGN=1). Set TRANSCRIBER_REQUIRE_LOCALVQE=1 to fail instead." >&2
  fi
else
  for dylib in "${LOCALVQE_RUNTIME_FILES[@]}"; do
    target="$STAGED_APP_DIR/Contents/MacOS/$(basename "$dylib")"
    cp -RL "$dylib" "$target"
    thin_macho_to_bundle_arch "$target"
  done
  echo "Bundled LocalVQE runtime (${#LOCALVQE_RUNTIME_FILES[@]} files) from $LOCALVQE_LIB_DIR"
fi
LOCALVQE_MODEL_PATH="${TRANSCRIBER_LOCALVQE_MODEL_PATH:-$ROOT/native/local-vqe/models/localvqe-v1.2-1.3M-f32.gguf}"
if [[ -f "$LOCALVQE_MODEL_PATH" ]]; then
  mkdir -p "$STAGED_APP_DIR/Contents/Resources/Models/localvqe"
  cp "$LOCALVQE_MODEL_PATH" "$STAGED_APP_DIR/Contents/Resources/Models/localvqe/localvqe-v1.2-1.3M-f32.gguf"
fi

# 10. BUNDLE ASSETS
# Bundle assets
cp "$ROOT/assets/menu_m_template.png" "$STAGED_APP_DIR/Contents/Resources/menu_m_template.png"
cp "$ROOT/assets/app.icns" "$STAGED_APP_DIR/Contents/Resources/app.icns"
cp "$ROOT/assets/zoom-app.png" "$STAGED_APP_DIR/Contents/Resources/zoom-app.png"
cp "$ROOT/assets/Google_Meet_icon_(2020).svg.png" "$STAGED_APP_DIR/Contents/Resources/google-meet.png"
cp "$ROOT/assets/Microsoft_Office_Teams_(2025–present).svg.png" "$STAGED_APP_DIR/Contents/Resources/teams.png"
cp "$ROOT/assets/Slack_icon_2019.svg.png" "$STAGED_APP_DIR/Contents/Resources/slack.png"
cp "$ROOT/assets/Nvidia_logo.svg.png" "$STAGED_APP_DIR/Contents/Resources/nvidia-logo.png"
cp "$ROOT/assets/OpenAI_Logo.svg.png" "$STAGED_APP_DIR/Contents/Resources/openai-logo.png"
cp "$ROOT/assets/cohere.png" "$STAGED_APP_DIR/Contents/Resources/cohere-logo.png"
cp "$ROOT/assets/Qwen_logo.svg.png" "$STAGED_APP_DIR/Contents/Resources/qwen-logo.png"
cp "$ROOT/assets/superwhisper-logo.png" "$STAGED_APP_DIR/Contents/Resources/superwhisper-logo.png"
cp "$ROOT/assets/bodhan-logo.png" "$STAGED_APP_DIR/Contents/Resources/bodhan-logo.png"
cp "$ROOT/assets/fermion-logo.svg" "$STAGED_APP_DIR/Contents/Resources/fermion-logo.svg"
cp "$ROOT/assets/google-logo.svg" "$STAGED_APP_DIR/Contents/Resources/google-logo.svg"
cp "$ROOT/assets/x-logo.png" "$STAGED_APP_DIR/Contents/Resources/x-logo.png"
cp "$ROOT/assets/linkedin-logo.png" "$STAGED_APP_DIR/Contents/Resources/linkedin-logo.png"
cp "$ROOT/assets/insights-share-background.png" "$STAGED_APP_DIR/Contents/Resources/insights-share-background.png"
cp "$ROOT/assets/app_icon.png" "$STAGED_APP_DIR/Contents/Resources/app_icon.png"
# App typography ships in the TranscriberApp SwiftPM resource bundle. Do not
# also ship the retired Inter assets; no native surface loads them anymore.
if [[ -d "$ROOT/assets/audio" ]]; then
  ditto "$ROOT/assets/audio" "$STAGED_APP_DIR/Contents/Resources/audio"
fi

rm -f "$STAGED_APP_DIR/Contents/Frameworks/libCLiteRTLM_mac.dylib" "$STAGED_APP_DIR/Contents/MacOS/libCLiteRTLM_mac.dylib"

# 11. INFO PLIST
cat > "$STAGED_APP_DIR/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key>
  <string>$APP_DISPLAY_NAME</string>
  <key>CFBundleDisplayName</key>
  <string>$APP_DISPLAY_NAME</string>
  <key>CFBundleIdentifier</key>
  <string>$BUNDLE_ID</string>
  <key>CFBundleVersion</key>
  <string>$APP_BUNDLE_VERSION</string>
  <key>CFBundleShortVersionString</key>
  <string>$APP_SHORT_VERSION</string>
  <key>CFBundleExecutable</key>
  <string>$APP_EXECUTABLE_NAME</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>UTExportedTypeDeclarations</key>
  <array>
    <dict>
      <key>UTTypeIdentifier</key>
      <string>com.skilled.transcriber.sidebar-tab</string>
      <key>UTTypeConformsTo</key>
      <array><string>public.data</string></array>
      <key>UTTypeDescription</key>
      <string>Skilled Transcriber sidebar navigation item</string>
    </dict>
    <dict>
      <key>UTTypeIdentifier</key>
      <string>com.skilled.transcriber.sidebar-section</string>
      <key>UTTypeConformsTo</key>
      <array><string>public.data</string></array>
      <key>UTTypeDescription</key>
      <string>Skilled Transcriber sidebar section</string>
    </dict>
    <dict>
      <key>UTTypeIdentifier</key>
      <string>app.transcriber.local-filing</string>
      <key>UTTypeConformsTo</key>
      <array><string>public.data</string></array>
      <key>UTTypeDescription</key>
      <string>Meeting or folder being filed</string>
    </dict>
    <dict>
      <key>UTTypeIdentifier</key>
      <string>com.skilled.transcriber.terminal-meeting</string>
      <key>UTTypeConformsTo</key>
      <array><string>public.data</string></array>
      <key>UTTypeDescription</key>
      <string>Meeting dropped into a terminal tab</string>
    </dict>
  </array>
  <key>CFBundleIconFile</key>
  <string>app.icns</string>
  <key>TranscriberSupportDirectoryName</key>
  <string>$APP_SUPPORT_DIR_NAME</string>
  <key>LSUIElement</key>
  <true/>
  <key>LSMinimumSystemVersion</key>
  <string>14.2</string>
  <key>NSMicrophoneUsageDescription</key>
  <string>$APP_DISPLAY_NAME records microphone audio for dictation and meetings.</string>
  <key>NSAppleEventsUsageDescription</key>
  <string>$APP_DISPLAY_NAME checks your browser's active tab to identify meeting links.</string>
  <key>NSInputMonitoringUsageDescription</key>
  <string>$APP_DISPLAY_NAME monitors keyboard events to trigger push-to-talk dictation.</string>
  <key>NSAudioCaptureUsageDescription</key>
  <string>$APP_DISPLAY_NAME captures system audio from other applications during meeting recordings.</string>
  <key>NSScreenCaptureUsageDescription</key>
  <string>$APP_DISPLAY_NAME captures screen content for meeting screen recording and on-screen context.</string>
  <key>NSCalendarsFullAccessUsageDescription</key>
  <string>$APP_DISPLAY_NAME reads and changes calendar events to help with meeting recordings.</string>
  <key>NSContactsUsageDescription</key>
  <string>$APP_DISPLAY_NAME lets you add people from Contacts to meeting notes.</string>
  <key>SUFeedURL</key>
  <string>$SPARKLE_FEED_URL</string>
  <key>SUPublicEDKey</key>
  <string>$SPARKLE_EDKEY</string>
  <key>SUEnableAutomaticChecks</key>
  <true/>
</dict>
</plist>
PLIST
# Gemma's reference-tested FP32 encoder policy is process-wide in MLX. Bodhan
# uses FP16 activations; retain its regression checks when updating this policy.
/usr/libexec/PlistBuddy -c 'Add :LSEnvironment dict' "$STAGED_APP_DIR/Contents/Info.plist"
/usr/libexec/PlistBuddy -c 'Add :LSEnvironment:MLX_ENABLE_TF32 string 0' "$STAGED_APP_DIR/Contents/Info.plist"
if [[ "$BUNDLE_ID" == com.skilled.transcriber.dev* ]]; then
  # Legacy name is still read by Gemma4LiteRTLogging for saved diagnostic tooling.
  /usr/bin/plutil -insert LSEnvironment.TRANSCRIBER_GEMMA4_LITERT_PROFILE_PATH -string "$HOME/Library/Application Support/$APP_SUPPORT_DIR_NAME/gemma-native-audio-profile.log" "$STAGED_APP_DIR/Contents/Info.plist"
fi
# Gemma MTP defaults on in the shared Swift policy; no lane-specific activation flags.

bash "$ROOT/scripts/verify_no_litert.sh" "$STAGED_APP_DIR" "$APP_EXECUTABLE_NAME"

# 12. INSTALL APP BUNDLE
# Replace existing app (no prompt — that's what this script is for)
if [[ -d "$APP_DIR" ]]; then
  echo "Replacing $APP_DIR"
fi

mkdir -p "$INSTALL_DIR"
rm -rf "$APP_DIR"
ditto "$STAGED_APP_DIR" "$APP_DIR"

# Checkouts under cloud-synced folders (OneDrive/Dropbox) tag files with Finder
# metadata that codesign rejects as detritus; strip it before signing.
xattr -cr "$APP_DIR" 2>/dev/null || true

# The CLI needs its bundled-frameworks path, not the toolchain paths of the
# machine that linked it. Clean every build before any signing branch reseals it.
strip_build_machine_rpaths "$APP_DIR/Contents/MacOS/$CLI_BINARY"

# 13. CODESIGN
if [[ "$FREE_SIGN" == "1" ]]; then
  # One kept identity signs every nested binary inside out: frameworks and
  # their nested executables, helpers and apps, loose libraries, the CLI,
  # then the bundle. The designated requirement keys on the certificate and
  # the bundle ID, so macOS privacy grants and keychain trust stay bound to
  # the same requirement across rebuilds while the same certificate signs.
  # No hardened runtime (library validation needs a team identity) and no
  # timestamp (a self-signed identity has no trusted timestamp authority;
  # the certificate's own validity is the duration control).
  echo "Free signing with $FREE_SIGN_IDENTITY (no hardened runtime, no timestamp)..."
  ENTITLEMENTS="${TRANSCRIBER_ENTITLEMENTS:-$ROOT/scripts/App.entitlements}"
  # A failed nested signature stops the build: the loops run in pipeline
  # subshells, so each codesign exits its subshell on failure.
  find "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Frameworks" -maxdepth 1 -name "*.framework" -type d | while read -r framework; do
    find "$framework" -type f -perm +111 | while read -r binary; do
      if file "$binary" | grep -q "Mach-O"; then
        codesign --force --timestamp=none ${CODESIGN_KEYCHAIN_ARGS[@]+"${CODESIGN_KEYCHAIN_ARGS[@]}"} --sign "$FREE_SIGN_IDENTITY" "$binary" || exit 1
      fi
    done || exit 1
    find "$framework" \( -name "*.xpc" -o -name "*.app" \) -type d | while read -r nested; do
      codesign --force --timestamp=none ${CODESIGN_KEYCHAIN_ARGS[@]+"${CODESIGN_KEYCHAIN_ARGS[@]}"} --sign "$FREE_SIGN_IDENTITY" "$nested" || exit 1
    done || exit 1
    codesign --force --timestamp=none ${CODESIGN_KEYCHAIN_ARGS[@]+"${CODESIGN_KEYCHAIN_ARGS[@]}"} --sign "$FREE_SIGN_IDENTITY" "$framework" || exit 1
  done
  find "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Frameworks" -maxdepth 1 \( -name "*.dylib" -o -name "*.so" \) -type f | while read -r library; do
    if file "$library" | grep -q "Mach-O"; then
      codesign --force --timestamp=none ${CODESIGN_KEYCHAIN_ARGS[@]+"${CODESIGN_KEYCHAIN_ARGS[@]}"} --sign "$FREE_SIGN_IDENTITY" "$library" || exit 1
    fi
  done
  if [[ -f "$APP_DIR/Contents/MacOS/transcriber-cli" ]]; then
    codesign --force --timestamp=none ${CODESIGN_KEYCHAIN_ARGS[@]+"${CODESIGN_KEYCHAIN_ARGS[@]}"} --sign "$FREE_SIGN_IDENTITY" "$APP_DIR/Contents/MacOS/transcriber-cli"
  fi
  codesign --force --timestamp=none ${CODESIGN_KEYCHAIN_ARGS[@]+"${CODESIGN_KEYCHAIN_ARGS[@]}"} --sign "$FREE_SIGN_IDENTITY" --entitlements "$ENTITLEMENTS" "$APP_DIR"
  echo "Verifying free signature..."
  if ! codesign --verify --deep --strict "$APP_DIR" 2>&1; then
    echo "ERROR: free signature verification failed" >&2
    exit 1
  fi
  echo "  Free signature valid."
  "$ROOT/scripts/verify_local_only_entitlements.sh" "$APP_DIR"
elif [[ "$SKIP_SIGN" != "1" ]]; then
  if [[ -z "$SIGN_IDENTITY" ]]; then
    echo "No Developer ID Application signing identity on team $SIGN_TEAM_ID was found." >&2
    echo "Install the team certificate or set TRANSCRIBER_SIGN_IDENTITY. Local builds can run with TRANSCRIBER_SKIP_SIGN=1." >&2
    exit 1
  fi
  if ! security find-identity -v -p codesigning | grep -Fq "$SIGN_IDENTITY"; then
    echo "Signing identity not found: $SIGN_IDENTITY" >&2
    echo "For local contributor builds without this certificate, run: TRANSCRIBER_SKIP_SIGN=1 ./scripts/dev-test.sh" >&2
    exit 1
  fi

  if [[ -n "$PROVISIONING_PROFILE" ]]; then
    if [[ ! -f "$PROVISIONING_PROFILE" ]]; then
      echo "Provisioning profile not found: $PROVISIONING_PROFILE" >&2
      exit 1
    fi
    cp "$PROVISIONING_PROFILE" "$APP_DIR/Contents/embedded.provisionprofile"
  fi

  # Sign all bundled frameworks, including nested Sparkle executables.
  find "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Frameworks" -maxdepth 1 -name "*.framework" -type d | while read -r framework; do
    if [[ "$(basename "$framework")" == "Sparkle.framework" ]]; then
      find "$framework" -type f -perm +111 | while read -r binary; do
        if file "$binary" | grep -q "Mach-O"; then
          codesign --force --options runtime "$CODESIGN_TIMESTAMP" \
            --sign "$SIGN_IDENTITY" "$binary"
        fi
      done
      find "$framework" -name "*.xpc" -type d | while read -r xpc; do
        codesign --force --options runtime "$CODESIGN_TIMESTAMP" \
          --sign "$SIGN_IDENTITY" "$xpc"
      done
      find "$framework" -name "*.app" -type d | while read -r app; do
        codesign --force --options runtime "$CODESIGN_TIMESTAMP" \
          --sign "$SIGN_IDENTITY" "$app"
      done
    fi

    codesign --force --options runtime "$CODESIGN_TIMESTAMP" \
      --sign "$SIGN_IDENTITY" \
      "$framework"
  done

  # Sign loose native runtime libraries. Hardened runtime library validation
  # requires these to have the same Team ID as the app.
  find "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Frameworks" -maxdepth 1 \( -name "*.dylib" -o -name "*.so" \) -type f | while read -r library; do
    if file "$library" | grep -q "Mach-O"; then
      codesign --force --options runtime "$CODESIGN_TIMESTAMP" \
        --sign "$SIGN_IDENTITY" \
        "$library"
    fi
  done

  codesign --force --options runtime "$CODESIGN_TIMESTAMP" \
    --sign "$SIGN_IDENTITY" \
    "$APP_DIR/Contents/MacOS/transcriber-cli"

  # Sign the app bundle with hardened runtime, secure timestamp, and entitlements
  ENTITLEMENTS="${TRANSCRIBER_ENTITLEMENTS:-$ROOT/scripts/App.entitlements}"
  CODESIGN_ENTITLEMENTS="$ENTITLEMENTS"
  TEMP_ENTITLEMENTS=""
  APS_ENVIRONMENT="${TRANSCRIBER_APS_ENVIRONMENT:-}"
  PROFILE_PLIST=""
  SIGN_TEMP_FILES=()
  cleanup_sign_temp_files() {
    local temp_file
    for temp_file in "${SIGN_TEMP_FILES[@]:-}"; do
      [[ -n "$temp_file" ]] && rm -f "$temp_file"
    done
  }
  trap cleanup_sign_temp_files EXIT
  if [[ -n "$PROVISIONING_PROFILE" ]]; then
    PROFILE_PLIST="$(mktemp "${TMPDIR:-/tmp}/transcriber-profile.XXXXXX")"
    SIGN_TEMP_FILES+=("$PROFILE_PLIST")
    if ! security cms -D -i "$PROVISIONING_PROFILE" > "$PROFILE_PLIST" 2>/dev/null; then
      echo "ERROR: could not decode provisioning profile: $PROVISIONING_PROFILE" >&2
      exit 1
    fi

    PROFILE_APP_IDENTIFIER="$(/usr/libexec/PlistBuddy -c 'Print :Entitlements:com.apple.application-identifier' "$PROFILE_PLIST" 2>/dev/null || true)"
    if [[ -z "$PROFILE_APP_IDENTIFIER" ]]; then
      PROFILE_APP_IDENTIFIER="$(/usr/libexec/PlistBuddy -c 'Print :Entitlements:application-identifier' "$PROFILE_PLIST" 2>/dev/null || true)"
    fi
    if [[ -n "$PROFILE_APP_IDENTIFIER" ]]; then
      PROFILE_BUNDLE_ID="${PROFILE_APP_IDENTIFIER#*.}"
      # shellcheck disable=SC2053 # Intentionally glob-match wildcard App IDs such as com.skilled.transcriber.*.
      if [[ "$BUNDLE_ID" != $PROFILE_BUNDLE_ID ]]; then
        echo "ERROR: provisioning profile app identifier '$PROFILE_APP_IDENTIFIER' does not match bundle ID '$BUNDLE_ID'." >&2
        exit 1
      fi
      echo "Using provisioning profile app identifier: $PROFILE_APP_IDENTIFIER"
    fi

    if [[ -z "$APS_ENVIRONMENT" ]]; then
      APS_ENVIRONMENT="$(/usr/libexec/PlistBuddy -c 'Print :Entitlements:com.apple.developer.aps-environment' "$PROFILE_PLIST" 2>/dev/null || true)"
      if [[ -z "$APS_ENVIRONMENT" ]]; then
        APS_ENVIRONMENT="$(/usr/libexec/PlistBuddy -c 'Print :Entitlements:aps-environment' "$PROFILE_PLIST" 2>/dev/null || true)"
      fi
    fi
  fi

  if [[ -n "$APS_ENVIRONMENT" || -n "$PROFILE_PLIST" ]]; then
    TEMP_ENTITLEMENTS="$(mktemp "${TMPDIR:-/tmp}/transcriber-entitlements.XXXXXX")"
    SIGN_TEMP_FILES+=("$TEMP_ENTITLEMENTS")
    cp "$ENTITLEMENTS" "$TEMP_ENTITLEMENTS"
    copy_profile_string_entitlement() {
      local key="$1"
      local value
      [[ -n "$PROFILE_PLIST" ]] || return 0
      value="$(/usr/libexec/PlistBuddy -c "Print :Entitlements:$key" "$PROFILE_PLIST" 2>/dev/null || true)"
      [[ -n "$value" ]] || return 0
      if ! /usr/libexec/PlistBuddy -c "Set :$key $value" "$TEMP_ENTITLEMENTS" 2>/dev/null; then
        /usr/libexec/PlistBuddy -c "Add :$key string $value" "$TEMP_ENTITLEMENTS"
      fi
    }
    copy_profile_string_entitlement "com.apple.application-identifier"
    copy_profile_string_entitlement "application-identifier"
    copy_profile_string_entitlement "com.apple.developer.team-identifier"
    if [[ -n "$APS_ENVIRONMENT" ]]; then
      if ! /usr/libexec/PlistBuddy -c "Set :com.apple.developer.aps-environment $APS_ENVIRONMENT" "$TEMP_ENTITLEMENTS" 2>/dev/null; then
        /usr/libexec/PlistBuddy -c "Add :com.apple.developer.aps-environment string $APS_ENVIRONMENT" "$TEMP_ENTITLEMENTS"
      fi
    fi
    CODESIGN_ENTITLEMENTS="$TEMP_ENTITLEMENTS"
    if [[ -n "$APS_ENVIRONMENT" ]]; then
      echo "Using APNs entitlement: com.apple.developer.aps-environment=$APS_ENVIRONMENT"
    fi
  fi
  codesign --force --options runtime "$CODESIGN_TIMESTAMP" \
    --entitlements "$CODESIGN_ENTITLEMENTS" \
    --sign "$SIGN_IDENTITY" \
    "$APP_DIR"
  if [[ -n "$PROFILE_PLIST" ]]; then
    rm -f "$PROFILE_PLIST"
  fi
  if [[ -n "$TEMP_ENTITLEMENTS" ]]; then
    rm -f "$TEMP_ENTITLEMENTS"
  fi
  trap - EXIT

  # Deep-verify entire bundle — fail fast if any component has an invalid signature
  echo "Verifying deep signature..."
  if ! codesign --verify --deep --strict "$APP_DIR" 2>&1; then
    echo "ERROR: Deep signature verification failed" >&2
    exit 1
  fi
  echo "  Deep signature valid."
  "$ROOT/scripts/verify_local_only_entitlements.sh" "$APP_DIR"
else
  # No Developer ID certificate: ad-hoc sign for local dev instead of leaving the
  # bundle with SwiftPM's incoherent per-binary signature. An ad-hoc *bundle* signature
  # binds Info.plist and adopts the bundle's CFBundleIdentifier (com.skilled.transcriber.*) as the
  # signing identity, which macOS TCC needs to attribute Accessibility / Input-Monitoring
  # grants to the running process. Without it, AXIsProcessTrusted()/CGPreflightListenEventAccess()
  # keep returning false even after the user grants permission, so onboarding stalls.
  #
  # Note: ad-hoc signatures have no stable designated requirement, so the cdhash changes on
  # every rebuild and macOS privacy grants must be re-approved after each dev build. For grants
  # that persist across rebuilds, create a self-signed code-signing certificate and pass its name
  # via TRANSCRIBER_SIGN_IDENTITY. No hardened runtime here: ad-hoc has no Team ID, so library
  # validation would block dlopen of the bundled frameworks/dylibs.
  LOCAL_SIGN_IDENTITY="-"
  if [[ -n "${TRANSCRIBER_SIGN_IDENTITY:-}" ]]; then
    LOCAL_SIGN_IDENTITY="$TRANSCRIBER_SIGN_IDENTITY"
    if ! security find-identity -v -p codesigning | grep -Fq "$LOCAL_SIGN_IDENTITY"; then
      echo "Signing identity not found: $LOCAL_SIGN_IDENTITY" >&2
      exit 1
    fi
    echo "Local signing with TRANSCRIBER_SIGN_IDENTITY=$LOCAL_SIGN_IDENTITY (TRANSCRIBER_SKIP_SIGN=1)..."
  else
    echo "Ad-hoc signing for local dev (TRANSCRIBER_SKIP_SIGN=1; no Developer ID)..."
  fi
  ENTITLEMENTS="${TRANSCRIBER_ENTITLEMENTS:-$ROOT/scripts/App.entitlements}"

  find "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Frameworks" -maxdepth 1 -name "*.framework" -type d | while read -r framework; do
    # Sign every nested standalone Mach-O (e.g. Sparkle's Versions/B/Autoupdate),
    # then nested .xpc/.app bundles, then the framework itself — mirroring the
    # Developer-ID path so `codesign --verify --deep --strict` cannot fail on a
    # nested executable the framework-level sign doesn't reseal.
    find "$framework" -type f -perm +111 | while read -r binary; do
      if file "$binary" | grep -q "Mach-O"; then
          codesign --force --sign "$LOCAL_SIGN_IDENTITY" "$binary"
      fi
    done
    find "$framework" \( -name "*.xpc" -o -name "*.app" \) -type d | while read -r nested; do
      codesign --force --sign "$LOCAL_SIGN_IDENTITY" "$nested"
    done
    codesign --force --sign "$LOCAL_SIGN_IDENTITY" "$framework"
  done

  find "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Frameworks" -maxdepth 1 \( -name "*.dylib" -o -name "*.so" \) -type f | while read -r library; do
    if file "$library" | grep -q "Mach-O"; then
      codesign --force --sign "$LOCAL_SIGN_IDENTITY" "$library"
    fi
  done

  if [[ -f "$APP_DIR/Contents/MacOS/transcriber-cli" ]]; then
    codesign --force --sign "$LOCAL_SIGN_IDENTITY" "$APP_DIR/Contents/MacOS/transcriber-cli"
  fi

  # Sign the bundle last so the Info.plist binding / identity stick.
  codesign --force --sign "$LOCAL_SIGN_IDENTITY" --entitlements "$ENTITLEMENTS" "$APP_DIR"

  echo "Verifying ad-hoc signature..."
  if ! codesign --verify --deep --strict "$APP_DIR" 2>&1; then
    echo "ERROR: ad-hoc signature verification failed" >&2
    exit 1
  fi
  echo "  Local signature valid. Re-approve macOS privacy permissions if prompted after ad-hoc rebuilds."
fi

# 14. SUMMARY
rm -rf "$STAGED_APP_DIR"

echo "Installed $APP_DIR ($(du -sh "$APP_DIR" | cut -f1))"
