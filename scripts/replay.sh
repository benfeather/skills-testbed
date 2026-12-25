#!/usr/bin/env bash
# Plays a replay headless and prints its final state and counters as one line of JSON.
#   scripts/replay.sh replays/NAME.replay [PACK]
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo 'usage: scripts/replay.sh REPLAY [PACK]' >&2
  exit 2
fi
arguments=()
for file in "$@"; do
  arguments+=("$(realpath -- "$file")")
done
cd "$(dirname "$0")/.."
# godot-cli prints the script's lines first, then its log and job
output=$(bunx --no-install godot-cli engine run -- -s res://replay/play_replay.gd -- "${arguments[@]}")
head -n 1 <<<"$output"
