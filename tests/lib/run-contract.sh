#!/bin/bash
# Hidden copy of the contract runner: builds /app/api, starts it on a free port with a throwaway
# database, and runs the given Hurl files (default: the hidden copy of the RealWorld suite).
set -eu

lib=$(cd "$(dirname "$0")" && pwd)
port=$((20000 + RANDOM % 20000))
tmp=$(mktemp -d)
pid=
trap '[ -n "$pid" ] && kill "$pid" 2>/dev/null; rm -rf "$tmp"' EXIT

(cd /app/api && go build -o "$tmp/api" .)
DB_PATH="$tmp/app.db" PORT="$port" GIN_MODE=release "$tmp/api" >"$tmp/api.log" 2>&1 &
pid=$!

for _ in $(seq 100); do
  curl -fsS -o /dev/null "http://127.0.0.1:$port/api/tags" && break
  sleep 0.1
done
curl -fsS -o /dev/null "http://127.0.0.1:$port/api/tags" || { echo "api did not start" >&2; cat "$tmp/api.log" >&2; exit 1; }

if [ "$#" -eq 0 ]; then
  set -- "$lib"/hurl/*.hurl
fi
hurl --test --jobs 1 --variable "host=http://127.0.0.1:$port" --variable "uid=$(date +%s)$$" "$@"
