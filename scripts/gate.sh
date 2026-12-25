#!/usr/bin/env bash
# The gate: every check in order, stopping at the first failure. It runs on at most four cores, and
# each step's output shows only when the step fails.
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ -z "${GATE_PINNED:-}" ]]; then
  # Every tool below sizes its pool by the cores it may use, so pinning the gate caps them all
  GATE_PINNED=1 exec taskset --cpu-list 0-3 "$0" "$@"
fi
export PATH="$PWD/node_modules/.bin:$PATH"

step() {
  local name=$1 output
  shift
  local start=$EPOCHREALTIME
  if ! output=$("$@" 2>&1); then
    printf 'FAIL %s: %s\n%s\n' "$name" "$*" "$output"
    exit 1
  fi
  printf 'ok   %-10s %5d ms\n' "$name" $(((${EPOCHREALTIME/./} - ${start/./}) / 1000))
}

mkdir -p .tmp
step format oxfmt --check
step lint oxlint --max-warnings 0
step typecheck tsc
step levels bun run test:levels
step pack bun run pack --check
# Formats, lints, imports and type-checks the GDScript, and checks the docs' links
step verify godot-cli verify --fresh
step game godot-cli test
# Of the steps' own processes, on the second line; awk reads it from a file, as a pipe has none
times >.tmp/gate-times
awk -v wall="$SECONDS" 'NR == 2 { print "gate passed in " wall " s; CPU, user and system: " $0 }' .tmp/gate-times
