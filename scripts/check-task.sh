#!/bin/bash
# Checks that a task is well formed: Harbor's oracle agent (the reference solution) scores 1 and the
# nop agent (no change) scores 0. Usage: scripts/check-task.sh <task-dir>...
set -euo pipefail

export HARBOR_TELEMETRY=0
root=$(cd "$(dirname "$0")/.." && pwd)
jobs=$root/.jobs/check
mkdir -p "$jobs"
status=0

reward_of() {
  local dir=$1
  local f
  f=$(/usr/bin/find "$dir" -name reward.txt | head -1)
  [ -n "$f" ] && cat "$f" || echo missing
}

for task in "$@"; do
  name=$(basename "$task")
  for agent in oracle nop; do
    out=$jobs/$name-$agent
    rm -rf "$out"
    harbor run -p "$task" -a "$agent" -o "$out" -q -n 1 >"$out.log" 2>&1 || true
    got=$(reward_of "$out")
    want=1
    [ "$agent" = nop ] && want=0
    if [ "$got" = "$want" ]; then
      echo "ok   $name $agent reward=$got"
    else
      echo "FAIL $name $agent reward=$got (want $want); see $out"
      status=1
    fi
  done
done
exit $status
