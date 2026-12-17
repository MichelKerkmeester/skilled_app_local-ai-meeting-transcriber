#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────
# COMPONENT: STORE NOTARY PROFILE
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail

PROFILE_NAME="${1:-${TRANSCRIBER_NOTARY_PROFILE:-TranscriberNotary}}"
APPLE_ID="${APPLE_ID:-${TRANSCRIBER_APPLE_ID:-}}"
TEAM_ID="${APPLE_TEAM_ID:-${TRANSCRIBER_TEAM_ID:-58W55QJ567}}"
APP_PASSWORD="${APPLE_APP_SPECIFIC_PASSWORD:-${TRANSCRIBER_APP_SPECIFIC_PASSWORD:-}}"

if [[ -z "$APPLE_ID" ]]; then
  echo "Set APPLE_ID or TRANSCRIBER_APPLE_ID before storing a notary profile." >&2
  exit 1
fi

ARGS=(
  store-credentials
  "$PROFILE_NAME"
  --apple-id "$APPLE_ID"
  --team-id "$TEAM_ID"
)

if [[ -n "$APP_PASSWORD" ]]; then
  ARGS+=(--password "$APP_PASSWORD")
else
  echo "No app-specific password provided; notarytool will prompt securely." >&2
fi

echo "Storing notarytool keychain profile: $PROFILE_NAME"
xcrun notarytool "${ARGS[@]}"

