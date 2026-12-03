# Shared hidden checks, sourced by each task's tests/test.sh.
# Harbor copies tests/ to /tests only after the agent finishes, so none of this is in the agent's workspace.
# The reward is 0 until pass() runs; a failed step exits 0 so Harbor still reads the reward file.
set -u

LIB=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
mkdir -p /logs/verifier
echo 0 >/logs/verifier/reward.txt

step() {
  local name=$1
  shift
  echo "== $name"
  if ! "$@"; then
    echo "HIDDEN CHECK FAILED: $name"
    exit 0
  fi
}

# contract [hurl files...]: the hidden copy of the RealWorld suite (default) or the given files, on a fresh server.
contract() {
  bash "$LIB/run-contract.sh" "$@"
}

# jest_hidden <test file> <dest under /app/web/src>: copy a hidden Jest test in and run only it.
jest_hidden() {
  local src=$1 dest=/app/web/src/$2
  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"
  (cd /app/web && yarn -s jest --silent --coverage=false "$dest")
}

go_tests() {
  (cd /app/api && go test ./... >/tmp/hidden-go-test.log 2>&1) || { tail -60 /tmp/hidden-go-test.log; return 1; }
}

web_checks() {
  (cd /app/web && yarn -s tsc --noEmit --skipLibCheck -p . && yarn -s jest --silent --coverage=false)
}

# regression: the whole frozen contract, the Go tests, the TypeScript typecheck and the Jest suite.
regression() {
  step "contract suite" contract
  step "go tests" go_tests
  step "web typecheck and tests" web_checks
}

pass() {
  echo 1 >/logs/verifier/reward.txt
  echo "ALL HIDDEN CHECKS PASSED"
}
