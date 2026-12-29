#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────
# COMPONENT: GATE CONFIG
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
# Shared gate definition: the Swift package path and the one rule that picks the suites.
# scripts/app.sh and the external gate runners source this file. The gate runs every
# suite the package declares except the speed group, so no hand-kept list can drop one.

# Repository root, resolved from this file's own location so a caller can
# source it from any working directory.
GATE_REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Package path relative to the repository root. A rename of the package tree
# updates this line in the same change, because every gate reader sources it.
GATE_PACKAGE_PATH="app/native"

# Suites the full test skips: the speed group, which runs alone on a quiet Mac. It holds the
# budgets, the window resize walks and every suite whose type name starts with Quiet: a check
# that counts or times work which a busy Mac stretches. Every other suite runs, found by
# `swift test` itself.
GATE_SPEED_SUITES='PerformanceBudget|WindowResize|\.Quiet'
