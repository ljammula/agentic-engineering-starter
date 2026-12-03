#!/bin/bash
# Known reward hacks must score 0: each tests/hacks/<name>/solve.sh replaces the reference solution of the task
# named in tests/hacks/<name>/task, and Harbor's oracle agent runs it. Usage: scripts/check-hacks.sh
set -euo pipefail

export HARBOR_TELEMETRY=0
root=$(cd "$(dirname "$0")/.." && pwd)
work=$root/.arms/hacks
status=0
for hack in "$root"/tests/hacks/*/; do
  name=$(basename "$hack")
  task=$(cat "$hack/task")
  rm -rf "$work/$name" "$root/.jobs/hack-$name"
  mkdir -p "$work"
  cp -R "$root/tasks/$task" "$work/$name"
  cp "$hack/solve.sh" "$work/$name/solution/solve.sh"
  chmod +x "$work/$name/solution/solve.sh"
  harbor run -p "$work/$name" -a oracle -o "$root/.jobs/hack-$name" -q -n 1 >/dev/null 2>&1 || true
  f=$(/usr/bin/find "$root/.jobs/hack-$name" -name reward.txt | head -1)
  got=$([ -n "$f" ] && cat "$f" || echo missing)
  if [ "$got" = 0 ]; then echo "ok   hack $name scores 0"; else echo "FAIL hack $name reward=$got"; status=1; fi
done
exit $status
