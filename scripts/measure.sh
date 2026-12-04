#!/bin/bash
# Run Claude Code (subscription login) on one arm's tasks, then export the results.
# Usage: scripts/measure.sh <tasks dir> <concept|baseline> <label> [runs per task] [task name...]
#   tasks dir: tasks/ (baseline) or .arms/<name>/tasks (scripts/arm.sh)
#   label:     result set name; the baseline and the arm compared with it must share it
# Env: MODEL (default claude-sonnet-5-5), CLAUDE_VERSION (the Claude Code release every trial installs,
#      default 2.1.335; one version for a baseline and its arms), JOBS (concurrent trials, default 2),
#      CLAUDE_CODE_OAUTH_TOKEN (from `claude setup-token`) or the file TOKEN_FILE (mode 0600,
#      default ~/.config/agentic-engineering/claude-oauth-token).
# Each run counts against the subscription's usage limits.
set -euo pipefail

tasks=${1:?usage: scripts/measure.sh <tasks dir> <concept|baseline> <label> [runs] [task...]}
concept=${2:?concept or baseline}
label=${3:?label}
runs=${4:-5}
shift $(($# < 4 ? $# : 4))
root=$(cd "$(dirname "$0")/.." && pwd)
model=${MODEL:-claude-sonnet-5-5}
version=${CLAUDE_VERSION:-2.1.335}
token_file=${TOKEN_FILE:-$HOME/.config/agentic-engineering/claude-oauth-token}

if [ -z "${CLAUDE_CODE_OAUTH_TOKEN:-}" ]; then
  [ -f "$token_file" ] || { echo "no CLAUDE_CODE_OAUTH_TOKEN and no $token_file; run claude setup-token" >&2; exit 1; }
  mode=$(python3 -I -c 'import os, sys; print(format(os.stat(sys.argv[1]).st_mode & 0o777, "o"))' "$token_file")
  [ "$mode" = 600 ] || { echo "$token_file must be mode 600 (is $mode)" >&2; exit 1; }
  CLAUDE_CODE_OAUTH_TOKEN=$(cat "$token_file")
fi
export CLAUDE_CODE_OAUTH_TOKEN HARBOR_TELEMETRY=0

include=()  # empty means all tasks; expanded with + so bash 3.2 under set -u accepts it
for t in "$@"; do include+=(-i "$t"); done

out=$root/.jobs/runs/$concept-$label
mkdir -p "$out"
# The token goes in as a ${VAR} template so Harbor resolves it and scrubs its value from the trial directory.
harbor run -p "$tasks" -a claude-code --ak "version=$version" -m "anthropic/$model" -k "$runs" -n "${JOBS:-2}" -o "$out" -q \
  --ae CLAUDE_FORCE_OAUTH=1 --ae 'CLAUDE_CODE_OAUTH_TOKEN=${CLAUDE_CODE_OAUTH_TOKEN}' ${include[@]+"${include[@]}"}

if grep -rIl --exclude-dir=node_modules 'sk-ant-o' "$out" >/dev/null 2>&1; then
  echo "a token-shaped string is in $out; not exporting (delete the job directory)" >&2
  exit 1
fi
python3 "$root/scripts/export_results.py" --concept "$concept" --label "$label" "$out"/*/
