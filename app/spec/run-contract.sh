#!/bin/sh
# Runs the RealWorld Hurl suite against a fresh API server on a throwaway database.
# Usage: sh spec/run-contract.sh [hurl files...]  (default: every file in spec/hurl)
set -eu

dir=$(cd "$(dirname "$0")" && pwd)
port=${PORT:-18080}
tmp=$(mktemp -d)
trap 'kill "$pid" 2>/dev/null || true; rm -rf "$tmp"' EXIT INT TERM

(cd "$dir/../api" && go build -o "$tmp/api" .)
DB_PATH="$tmp/app.db" PORT="$port" GIN_MODE=release "$tmp/api" >"$tmp/api.log" 2>&1 &
pid=$!

i=0
until curl -fsS -o /dev/null "http://127.0.0.1:$port/api/tags"; do
  i=$((i + 1))
  if [ "$i" -ge 100 ]; then
    echo "api did not start" >&2
    cat "$tmp/api.log" >&2
    exit 1
  fi
  sleep 0.1
done

if [ "$#" -eq 0 ]; then
  set -- "$dir"/hurl/*.hurl
fi
hurl --test --jobs 1 --variable "host=http://127.0.0.1:$port" --variable "uid=$(date +%s)$$" "$@"
