#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────
# COMPONENT: RUN CI TESTS
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
# Runs every Swift suite but the speed group, from app/. The suites come from
# `swift test` itself, so a new or renamed suite needs no list.
set -euo pipefail

# Benchmarks may narrow the test target locally, but a full run must see every test.
unset TRANSCRIBER_CLEANUP_EVALUATION_ONLY

# 1. THE RULE
# shellcheck source=../../scripts/gate-config.sh
source "$(dirname "$0")/../../scripts/gate-config.sh"

build_args=(--package-path native --build-system native)
if [[ -n "${TRANSCRIBER_SWIFTPM_SCRATCH_PATH:-}" ]]; then
  build_args+=(--scratch-path "${TRANSCRIBER_SWIFTPM_SCRATCH_PATH}")
fi

# 2. BUILD AND TEST
# Nested Swift Testing bundles do not consistently discover MLX's resource
# bundle. Build first, then supply the actual compiled library to GPU tests.
swift build "${build_args[@]}" --build-tests
bin_path="$(swift build "${build_args[@]}" --show-bin-path)"
metallib="$(find "${bin_path}" -path '*mlx-swift_Cmlx.bundle/*' -name default.metallib -print -quit)"
if [[ -z "${metallib}" || ! -f "${metallib}" ]]; then
  scratch="${TRANSCRIBER_SWIFTPM_SCRATCH_PATH:-.build}"
  if [[ "$scratch" != /* ]]; then
    scratch="$PWD/native/$scratch"
  fi
  metallib="$bin_path/transcriber-test.metallib"
  bash scripts/build_mlx_test_metallib.sh "$scratch/checkouts/mlx-swift" "$metallib"
fi
export TRANSCRIBER_MLX_EVAL_METALLIB="${metallib}"
# Hundreds of concurrent cases can starve caption tasks and diarizer preload
# coordination on small runners. Serialize cases while preserving concurrency
# exercised inside each test, rather than weakening their deadlines.
echo "Running every suite but ${GATE_SPEED_SUITES}"
swift test "${build_args[@]}" --skip-build --no-parallel --skip "${GATE_SPEED_SUITES}"

# 3. SUITES THAT RUN ALONE
# These suites change the process-wide zoom, so they run alone after the main run, where
# they would race every pixel and size assertion that expects actual size. Their dashboard
# pages scan folders under the home directory, so they run against an empty synthetic home.
zoom_home="$(mktemp -d)"
zoom_status=0
# One process per suite: suites in one process run side by side and would share the zoom.
for zoom_suite in TranscriberZoomGlobalTests MeetingLiveLayoutZoomTests MeetingAudioWarningZoomTests \
  MeetingPageScrollZoomTests ShortcutsScrollZoomTests; do
  CFFIXED_USER_HOME="${zoom_home}" TRANSCRIBER_ZOOM_GLOBAL_TESTS=1 \
    swift test "${build_args[@]}" --skip-build --filter "${zoom_suite}" || zoom_status=$?
done
# The folder goes whether the run passed or failed; set -e would otherwise leave it behind.
rm -rf "${zoom_home}"
if [[ "${zoom_status}" -ne 0 ]]; then
  exit "${zoom_status}"
fi
python3 scripts/test_meeting_video_encoding.py
