#!/bin/bash
# Run Codex CLI (ChatGPT login) on one arm's tasks, then export the results.
# Usage: scripts/measure-codex.sh <tasks dir> <concept|baseline> <label> [runs per task] [task name...]
#   tasks dir: tasks/ (baseline) or .arms/<name>/tasks (scripts/arm.sh)
#   label:     result set name; the baseline and the arm compared with it must share it
# Env: MODEL (default gpt-6-luna), CODEX_VERSION (the Codex release every trial installs, default 0.167.0;
#      one version for a baseline and its arms), JOBS (concurrent trials, default 1: the ChatGPT plan is shared),
#      CODEX_HOME_DIR (a Codex home used only for trials, default ~/.config/agentic-engineering/codex-home;
#      its auth.json must be mode 600). A separate login keeps a token refresh inside a trial from signing out
#      any other Codex home.
# Each run counts against the ChatGPT plan's usage limits.
set -euo pipefail

tasks=${1:?usage: scripts/measure-codex.sh <tasks dir> <concept|baseline> <label> [runs] [task...]}
concept=${2:?concept or baseline}
label=${3:?label}
runs=${4:-5}
shift $(($# < 4 ? $# : 4))
root=$(cd "$(dirname "$0")/.." && pwd)
model=${MODEL:-gpt-6-luna}
version=${CODEX_VERSION:-0.167.0}
home=${CODEX_HOME_DIR:-$HOME/.config/agentic-engineering/codex-home}
auth=$home/auth.json

# Codex reads AGENTS.md, not CLAUDE.md or .claude/, so an overlay without one gives two identical arms: refuse it
# before a run spends the plan's usage on a comparison that cannot differ.
if [ "$concept" != baseline ] && [ ! -f "$root/practices/$concept/overlay/AGENTS.md" ]; then
  echo "practices/$concept/overlay has no AGENTS.md; Codex would not load the practice (it reads AGENTS.md only)" >&2
  exit 1
fi
[ -f "$auth" ] || { echo "no $auth; run: CODEX_HOME=$home codex login" >&2; exit 1; }
mode=$(python3 -I -c 'import os, sys; print(format(os.stat(sys.argv[1]).st_mode & 0o777, "o"))' "$auth")
[ "$mode" = 600 ] || { echo "$auth must be mode 600 (is $mode)" >&2; exit 1; }
export CODEX_AUTH_JSON_PATH=$auth HARBOR_TELEMETRY=0

include=()  # empty means all tasks; expanded with + so bash 3.2 under set -u accepts it
for t in "$@"; do include+=(-i "$t"); done

out=$root/.jobs/runs/$concept-$label
mkdir -p "$out"
harbor run -p "$tasks" -a codex --ak "version=$version" -m "openai/$model" -k "$runs" -n "${JOBS:-1}" -o "$out" -q \
  ${include[@]+"${include[@]}"}

# Refuse to export when any part of the login shows up in the job output: the exact token values from the auth
# file (the refresh token is opaque), or anything shaped like a refresh token or a JWT.
if ! python3 -I "$root/scripts/secret_scan.py" "$auth" "$out"; then
  echo "part of the Codex login is in $out; not exporting (delete the job directory)" >&2
  exit 1
fi
python3 "$root/scripts/export_results.py" --concept "$concept" --label "$label" "$out"/*/
