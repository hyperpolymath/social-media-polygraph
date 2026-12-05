#!/usr/bin/env bash
# SPDX-License-Identifier: MPL-2.0
#
# Run the AffineScript compiler.
# Compiler: $AFFINESCRIPT if set, else the pinned build from
# scripts/install-affinescript.sh, else `affinescript` on PATH.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
pinned="$root/.affinescript/compiler"

if [ -z "${AFFINESCRIPT:-}" ]; then
  if [ -x "$pinned/_build/default/bin/main.exe" ]; then
    AFFINESCRIPT="$pinned/_build/default/bin/main.exe"
  elif command -v affinescript >/dev/null 2>&1; then
    AFFINESCRIPT=affinescript
  else
    echo "affinescript not found. Run 'just setup-compiler' (scripts/install-affinescript.sh) first." >&2
    exit 127
  fi
fi
if [ -z "${AFFINESCRIPT_STDLIB:-}" ] && [ -d "$pinned/stdlib" ]; then
  export AFFINESCRIPT_STDLIB="$pinned/stdlib"
fi
export AFFINESCRIPT_PATH="$root/frontend/src${AFFINESCRIPT_PATH:+:$AFFINESCRIPT_PATH}"

# shellcheck disable=SC2086 # AFFINESCRIPT may be a multi-word command
exec $AFFINESCRIPT "$@"
