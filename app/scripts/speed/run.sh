#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────
# COMPONENT: SPEED RUN
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
# Build a hidden release app and walk the ten marked actions on an invented library in its own
# home. Nothing here touches the installed app, the real library, its settings, the front window,
# the pointer or the active Space.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
REPO_ROOT="$(cd "$APP_ROOT/.." && pwd)"
DEFAULT_WORK="${TRANSCRIBER_SPEED_WORK:-$HOME/Library/Caches/transcriber/speed-release}"
DEFAULT_OUT="$HOME/Library/Caches/transcriber/speed-runs/$(date -u +%Y%m%dT%H%M%SZ)"
BUNDLE_ID="com.skilled.transcriber.speed"
APP_NAME="Transcriber Speed"
BUNDLE_NAME="TranscriberSpeed.app"
EXECUTABLE_NAME="TranscriberSpeed"
SUPPORT_NAME="TranscriberSpeed"
WALK_PID=""
WALK_HOME=""

usage() {
  cat <<'USAGE'
usage: run.sh <command> [options]

  build   [--work DIR] [--scratch DIR]
          Copy app/ into the work folder and build TranscriberSpeed.app with SwiftPM release.

  walk    [--app PATH] [--out DIR] [--iterations N] [--idle-minutes M] [--compare PREVIOUS.json]
          Start the release app hidden in its own home and walk the ten actions.
          Writes speed.json, speed.md, memory-*.json, leaks-*.txt and footprint-*.json.

  compare BEFORE.json AFTER.json [--out FILE]
          Compare two speed.json results and print the differences.

  profile [--app PATH] [--out DIR] [--action NAME] [--seconds N]
          Run one action in a loop and sample the process with Apple's sample tool.

  pair    --base CACHE --candidate CACHE --step NAME --out DIR [--rounds 3] [--plant N]
          Compare one performance budget step between two built test bundles, with the base
          against itself as control. See pair.py. Old walk and compare results are descriptive only.
USAGE
}

die() {
  echo "speed: $*" >&2
  exit 1
}

need_value() {
  [ "$#" -ge 2 ] && [ -n "$2" ] || die "$1 needs a value"
}

mac_json() {
  python3 - <<'PY'
import datetime
import os
import subprocess

def power_state():
    try:
        out = subprocess.run(["pmset", "-g", "batt"], capture_output=True, text=True).stdout
    except OSError:
        return "unknown"
    if "AC Power" in out:
        return "AC Power"
    if "Battery Power" in out:
        return "Battery Power"
    return "unknown"

def build_count():
    try:
        out = subprocess.run(["ps", "-axo", "comm="], capture_output=True, text=True).stdout
    except OSError:
        return 0
    names = {"swift-build", "xcodebuild", "swiftc"}
    return sum(1 for line in out.splitlines() if os.path.basename(line.strip()) in names)

load1, load5, load15 = os.getloadavg()
builds = build_count()
print('{')
print('  "load": %.2f,' % load1)
print('  "load_5m": %.2f,' % load5)
print('  "load_15m": %.2f,' % load15)
print('  "power": "%s",' % power_state())
print('  "builds": %d,' % builds)
print('  "busy": %s,' % ("true" if load1 > 8.0 else "false"))
print('  "label": "%s",' % ("busy" if load1 > 8.0 else "ok"))
print('  "captured_utc": "%s"' % datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"))
print('}')
PY
}

capture_memory() {
  local pid="$1"
  local name="$2"
  local out="$3"
  footprint -p "$pid" -j "$out/footprint-$name.json" >/dev/null 2>&1 || true
  leaks "$pid" > "$out/leaks-$name.txt" 2>&1 || true
  python3 - "$pid" "$out/footprint-$name.json" "$out/leaks-$name.txt" "$out/memory-$name.json" <<'PY'
import json
import os
import re
import sys

pid = int(sys.argv[1])
footprint_path, leaks_path, output_path = sys.argv[2:5]
footprint_bytes = None
if os.path.exists(footprint_path):
    try:
        data = json.load(open(footprint_path))
        for process in data.get("processes", []):
            if process.get("pid") == pid:
                footprint_bytes = process.get("footprint")
                break
    except (OSError, ValueError):
        footprint_bytes = None
leaks_count = None
leaks_bytes = None
if os.path.exists(leaks_path):
    text = open(leaks_path, errors="replace").read()
    match = re.search(r"Process \d+: (\d+) leaks? for (\d+) total leaked bytes", text)
    if match:
        leaks_count = int(match.group(1))
        leaks_bytes = int(match.group(2))
result = {
    "footprint_bytes": footprint_bytes,
    "footprint_mb": None if footprint_bytes is None else round(footprint_bytes / 1048576.0, 3),
    "leaks_count": leaks_count,
    "leaks_bytes": leaks_bytes,
}
json.dump(result, open(output_path, "w"), indent=2, sort_keys=True)
PY
}

validate_app() {
  local app="$1"
  [ -d "$app" ] || die "app bundle is missing: $app"
  case "$(cd "$(dirname "$app")" && pwd)/$(basename "$app")" in
    /Applications/*) die "refusing to run the installed app: $app" ;;
  esac
  local plist="$app/Contents/Info.plist"
  [ -f "$plist" ] || die "Info.plist is missing in $app"
  local identifier
  identifier="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$plist")"
  [ "$identifier" = "$BUNDLE_ID" ] || die "bundle id is $identifier, expected $BUNDLE_ID"
  local executable_name
  executable_name="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$plist")"
  [ "$executable_name" = "$EXECUTABLE_NAME" ] || die "executable is $executable_name, expected $EXECUTABLE_NAME"
  [ -x "$app/Contents/MacOS/$executable_name" ] || die "app executable is missing"
}

make_home() {
  local template="${TMPDIR:-/private/tmp}/transcriber-speed-home.XXXXXX"
  local home
  home="$(mktemp -d "$template")"
  mkdir -p "$home/Library/Preferences" "$home/Library/Application Support" "$home/tmp"
  printf '%s\n' "$home"
}

cmd_build() {
  local work="$DEFAULT_WORK"
  local scratch=""
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --work) need_value "$@"; work="$2"; shift 2 ;;
      --scratch) need_value "$@"; scratch="$2"; shift 2 ;;
      --help|-h) usage; exit 0 ;;
      *) die "unknown build option $1" ;;
    esac
  done
  [ -n "$scratch" ] || scratch="$work/spm/release"
  mkdir -p "$work/src" "$work/stage" "$scratch"
  rsync -a --delete --filter='P native/local-vqe/lib/' --exclude=/maintenance/ \
    "$APP_ROOT/" "$work/src/"
  TRANSCRIBER_APP_NAME="$APP_NAME" \
  TRANSCRIBER_DISPLAY_NAME="$APP_NAME" \
  TRANSCRIBER_APP_BUNDLE_NAME="$BUNDLE_NAME" \
  TRANSCRIBER_EXECUTABLE_NAME="$EXECUTABLE_NAME" \
  TRANSCRIBER_SUPPORT_DIR_NAME="$SUPPORT_NAME" \
  TRANSCRIBER_BUNDLE_ID="$BUNDLE_ID" \
  TRANSCRIBER_INSTALL_DIR="$work/stage" \
  TRANSCRIBER_SWIFTPM_SCRATCH_PATH="$scratch" \
  TRANSCRIBER_USE_XCODE_BUILD=0 \
  TRANSCRIBER_SKIP_SIGN=1 \
  TRANSCRIBER_ALLOW_MISSING_LOCALVQE=1 \
  TRANSCRIBER_ENTITLEMENTS="$work/src/scripts/LocalOnly.entitlements" \
  TRANSCRIBER_SPARKLE_FEED_URL="" \
    bash "$work/src/scripts/build_native_app.sh" release
  validate_app "$work/stage/$BUNDLE_NAME"
  echo "speed app: $work/stage/$BUNDLE_NAME"
}

cmd_walk() {
  local app="$DEFAULT_WORK/stage/$BUNDLE_NAME"
  local out="$DEFAULT_OUT"
  local iterations=30
  local idle_minutes=0
  local previous=""
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --app) need_value "$@"; app="$2"; shift 2 ;;
      --out) need_value "$@"; out="$2"; shift 2 ;;
      --iterations) need_value "$@"; iterations="$2"; shift 2 ;;
      --idle-minutes) need_value "$@"; idle_minutes="$2"; shift 2 ;;
      --compare) need_value "$@"; previous="$2"; shift 2 ;;
      --help|-h) usage; exit 0 ;;
      *) die "unknown walk option $1" ;;
    esac
  done
  validate_app "$app"
  local binary="$app/Contents/MacOS/$EXECUTABLE_NAME"
  mkdir -p "$out/checkpoints"
  rm -f "$out/checkpoints/checkpoint-"* "$out/checkpoints/ack-"*
  rm -f "$out/walk.json" "$out/speed.json" "$out/speed.md" "$out/memory-"*.json
  local home
  home="$(make_home)"
  WALK_HOME="$home"
  local idle_seconds
  idle_seconds="$(awk -v m="$idle_minutes" 'BEGIN { printf "%d", m * 60 }')"
  local base_commit
  base_commit="$(git -C "$REPO_ROOT" rev-parse HEAD 2>/dev/null || true)"
  local pid=""
  cleanup_walk() {
    if [ -n "${WALK_PID:-}" ] && kill -0 "$WALK_PID" 2>/dev/null; then
      kill "$WALK_PID" 2>/dev/null || true
      wait "$WALK_PID" 2>/dev/null || true
    fi
    if [ -n "${WALK_HOME:-}" ]; then
      rm -rf "$WALK_HOME"
    fi
  }
  trap cleanup_walk EXIT
  mac_json > "$out/mac-start.json"
  env HOME="$home" CFFIXED_USER_HOME="$home" TMPDIR="$home/tmp" \
    TRANSCRIBER_SPEED_MODE=walk \
    TRANSCRIBER_SPEED_HOME="$home" \
    TRANSCRIBER_SPEED_RESULT="$out/walk.json" \
    TRANSCRIBER_SPEED_CHECKPOINT_DIR="$out/checkpoints" \
    TRANSCRIBER_SPEED_ITERATIONS="$iterations" \
    TRANSCRIBER_SPEED_IDLE_MINUTES="$idle_minutes" \
    "$binary" > "$out/app.log" 2>&1 &
  pid=$!
  WALK_PID="$pid"
  echo "speed walk pid $pid, logs in $out"

  wait_checkpoint() {
    local name="$1"
    local marker="$out/checkpoints/checkpoint-$name"
    local ack="$out/checkpoints/ack-$name"
    local deadline=$((SECONDS + 900 + idle_seconds))
    while [ ! -f "$marker" ]; do
      if ! kill -0 "$pid" 2>/dev/null; then
        echo "the speed app ended before the $name checkpoint" >&2
        tail -30 "$out/app.log" >&2 || true
        exit 1
      fi
      if [ "$SECONDS" -ge "$deadline" ]; then
        echo "timed out waiting for the $name checkpoint" >&2
        exit 1
      fi
      sleep 0.2
    done
    capture_memory "$pid" "$name" "$out"
    : > "$ack"
  }

  wait_checkpoint start
  wait_checkpoint after_walk
  wait_checkpoint after_50_meetings
  if [ "$idle_seconds" -gt 0 ]; then
    wait_checkpoint after_idle
  fi
  local rc=0
  set +e
  wait "$pid"
  rc=$?
  set -e
  pid=""
  WALK_PID=""
  if [ "$rc" -ne 0 ]; then
    echo "the speed app exited $rc" >&2
    tail -40 "$out/app.log" >&2 || true
    exit 1
  fi
  rm -rf "$WALK_HOME"
  WALK_HOME=""
  mac_json > "$out/mac-end.json"
  python3 - "$out" "$previous" "$app" "$base_commit" <<'PY'
import json
import os
import sys

out, previous, app, base_commit = sys.argv[1:5]
walk = json.load(open(os.path.join(out, "walk.json")))
mac = json.load(open(os.path.join(out, "mac-start.json")))
mac_end = json.load(open(os.path.join(out, "mac-end.json")))
mac["end_load"] = mac_end.get("load")
mac["end_builds"] = mac_end.get("builds")
memory = {}
for name in ("start", "after_walk", "after_50_meetings", "after_idle"):
    path = os.path.join(out, "memory-%s.json" % name)
    if os.path.exists(path):
        memory[name] = json.load(open(path))
for action in walk.get("actions", []):
    gap = 0.0
    gap = max(gap, action["p95_ms"] - action["goal_ms"])
    gap = max(gap, action["first_frame_p95_ms"] - action["visible_goal_ms"])
    action["gap_ms"] = round(gap, 3)
    action["over_goal"] = gap > 0
result = {
    "run": {
        "started_utc": mac.get("captured_utc"),
        "base_commit": base_commit,
    },
    "bundle": {
        "id": "com.skilled.transcriber.speed",
        "name": "Transcriber Speed",
        "path": os.path.abspath(app),
    },
    "mac": mac,
    "fixture": walk.get("fixture"),
    "settings": walk.get("settings"),
    "hidden": walk.get("hidden"),
    "display_hz": walk.get("display_hz"),
    "frame_ms": walk.get("frame_ms"),
    "iterations": walk.get("iterations"),
    "actions": walk.get("actions", []),
    "memory": memory,
}
if previous:
    result["compare_to"] = os.path.abspath(previous)
json.dump(result, open(os.path.join(out, "speed.json"), "w"), indent=2, sort_keys=True)

lines = []
lines.append("# Speed run")
lines.append("")
lines.append("Bundle `%s` with id `com.skilled.transcriber.speed`." %
             result["bundle"].get("name", ""))
lines.append("")
lines.append("Mac: load %.2f (5m %.2f, 15m %.2f), power %s, builds %d, state %s." % (
    mac["load"], mac["load_5m"], mac["load_15m"], mac["power"], mac["builds"],
    "busy" if mac.get("busy") else "ok"))
if mac.get("busy"):
    lines.append("")
    lines.append("This run is marked **busy**: the one-minute load was above 8.")
lines.append("")
hidden = result.get("hidden") or {}
lines.append("Hidden: visible windows on screen %s, window visible %s, app active %s, "
             "frontmost self %s, pointer moved %s." % (
                 hidden.get("visible_windows_on_screen"),
                 "yes" if hidden.get("window_visible") else "no",
                 "yes" if hidden.get("app_active") else "no",
                 "yes" if hidden.get("frontmost_is_self") else "no",
                 "yes" if hidden.get("pointer_moved") else "no"))
lines.append("")
lines.append("Fixture: %s meetings, %s folders, %s dictations, %s chats, "
             "one %s character meeting." % (
                 result["fixture"].get("meetings"), result["fixture"].get("folders"),
                 result["fixture"].get("dictations"), result["fixture"].get("chats"),
                 result["fixture"].get("longest_transcript_characters")))
lines.append("")
lines.append("| Action | Goal ms | Median ms | p95 ms | Worst ms | Median frames | "
             "p95 frames | Worst frames | Visible p95 ms | Gap ms |")
lines.append("|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|")
for action in result["actions"]:
    lines.append("| %s | %.1f | %.1f | %.1f | %.1f | %d | %d | %d | %.1f | %.1f |" % (
        action["name"], action["goal_ms"], action["median_ms"], action["p95_ms"],
        action["worst_ms"], action["median_frames"], action["p95_frames"],
        action["worst_frames"], action["first_frame_p95_ms"], action["gap_ms"]))
lines.append("")
lines.append("| Memory point | Footprint MB | Leaks | Leaked bytes |")
lines.append("|---|---:|---:|---:|")
for name in ("start", "after_walk", "after_50_meetings", "after_idle"):
    value = memory.get(name)
    if value:
        lines.append("| %s | %s | %s | %s |" % (
            name, value.get("footprint_mb"), value.get("leaks_count"),
            value.get("leaks_bytes")))
lines.append("")
open(os.path.join(out, "speed.md"), "w").write("\n".join(lines))
PY
  echo "speed result: $out/speed.json"
  echo "speed table:  $out/speed.md"
  if [ -n "$previous" ]; then
    compare_results "$previous" "$out/speed.json"
  fi
}

compare_results() {
  local before="$1"
  local after="$2"
  local output="${3:-}"
  python3 - "$before" "$after" "$output" <<'PY'
import json
import sys

before = json.load(open(sys.argv[1]))
after = json.load(open(sys.argv[2]))
output = sys.argv[3]
lines = []
lines.append("| Action | Metric | Before | After | Delta |")
lines.append("|---|---|---:|---:|---:|")
old = {item["name"]: item for item in before.get("actions", [])}
new = {item["name"]: item for item in after.get("actions", [])}
for name in [item["name"] for item in after.get("actions", [])] + [
        item["name"] for item in before.get("actions", []) if item["name"] not in new]:
    a, b = old.get(name), new.get(name)
    if not a or not b:
        lines.append("| %s | missing | - | - | - |" % name)
        continue
    for key, label in (("median_ms", "median ms"), ("p95_ms", "p95 ms"),
                       ("worst_ms", "worst ms"), ("p95_frames", "p95 frames")):
        delta = b[key] - a[key]
        lines.append("| %s | %s | %s | %s | %+.1f |" % (name, label, a[key], b[key], delta))
lines.append("")
for label, data in (("before", before), ("after", after)):
    mac = data.get("mac", {})
    lines.append("%s Mac: load %s, power %s, builds %s, state %s" % (
        label, mac.get("load"), mac.get("power"), mac.get("builds"),
        "busy" if mac.get("busy") else "ok"))
for label, data in (("before", before), ("after", after)):
    memory = data.get("memory", {})
    start = memory.get("start", {})
    end = memory.get("after_50_meetings", {})
    lines.append("%s memory: start %s MB / %s leaks, after 50 meetings %s MB / %s leaks" % (
        label, start.get("footprint_mb"), start.get("leaks_count"),
        end.get("footprint_mb"), end.get("leaks_count")))
text = "\n".join(lines)
if output:
    open(output, "w").write(text + "\n")
else:
    print(text)
PY
}

cmd_compare() {
  local before=""
  local after=""
  local output=""
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --out) need_value "$@"; output="$2"; shift 2 ;;
      --help|-h) usage; exit 0 ;;
      -*) die "unknown compare option $1" ;;
      *)
        if [ -z "$before" ]; then before="$1"
        elif [ -z "$after" ]; then after="$1"
        else die "compare takes two result files"; fi
        shift
        ;;
    esac
  done
  [ -n "$before" ] && [ -n "$after" ] || die "compare needs two speed.json files"
  compare_results "$before" "$after" "$output"
}

cmd_profile() {
  local app="$DEFAULT_WORK/stage/$BUNDLE_NAME"
  local out="$DEFAULT_OUT-profile"
  local action="open the longest meeting"
  local seconds=12
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --app) need_value "$@"; app="$2"; shift 2 ;;
      --out) need_value "$@"; out="$2"; shift 2 ;;
      --action) need_value "$@"; action="$2"; shift 2 ;;
      --seconds) need_value "$@"; seconds="$2"; shift 2 ;;
      --help|-h) usage; exit 0 ;;
      *) die "unknown profile option $1" ;;
    esac
  done
  validate_app "$app"
  mkdir -p "$out"
  rm -f "$out/profile-ready" "$out/profile.sample.txt" "$out/profile.json"
  local home
  home="$(make_home)"
  local binary="$app/Contents/MacOS/$EXECUTABLE_NAME"
  env HOME="$home" CFFIXED_USER_HOME="$home" TMPDIR="$home/tmp" \
    TRANSCRIBER_SPEED_MODE=profile \
    TRANSCRIBER_SPEED_HOME="$home" \
    TRANSCRIBER_SPEED_RESULT="$out/profile.json" \
    TRANSCRIBER_SPEED_PROFILE_ACTION="$action" \
    TRANSCRIBER_SPEED_PROFILE_SECONDS="$seconds" \
    TRANSCRIBER_SPEED_PROFILE_READY="$out/profile-ready" \
    "$binary" > "$out/profile.log" 2>&1 &
  local pid=$!
  local deadline=$((SECONDS + 120))
  while [ ! -f "$out/profile-ready" ]; do
    if ! kill -0 "$pid" 2>/dev/null; then
      echo "the profile app ended before it was ready" >&2
      tail -20 "$out/profile.log" >&2 || true
      rm -rf "$home"
      exit 1
    fi
    if [ "$SECONDS" -ge "$deadline" ]; then
      kill "$pid" 2>/dev/null || true
      wait "$pid" 2>/dev/null || true
      rm -rf "$home"
      die "timed out waiting for the profile app"
    fi
    sleep 0.2
  done
  sample "$pid" 4 1 -file "$out/profile.sample.txt" >/dev/null 2>&1 || true
  local rc=0
  set +e
  wait "$pid"
  rc=$?
  set -e
  rm -rf "$home"
  [ "$rc" -eq 0 ] || die "profile app exited $rc"
  echo "profile sample: $out/profile.sample.txt"
}

command="${1:-}"
[ "$#" -gt 0 ] && shift
case "$command" in
  build) cmd_build "$@" ;;
  walk) cmd_walk "$@" ;;
  compare) cmd_compare "$@" ;;
  profile) cmd_profile "$@" ;;
  pair) exec python3 "$SCRIPT_DIR/pair.py" "$@" ;;
  --help|-h|"") usage ;;
  *) die "unknown command $command" ;;
esac
