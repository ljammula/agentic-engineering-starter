# Shared hidden checks, sourced by each task's tests/test.sh.
# The verifier runs in a fresh container from the task's image (task.toml: environment_mode = "separate"), so /app
# is the frozen app and no process the agent started is alive. The agent's work arrives only as a patch
# (/tmp/agent-change/change.patch, collected from its container and uploaded to the same path); it is applied
# here, then the files that define how checks run are put back to their frozen versions.
# The reward is 0 until pass() runs; a failed step exits 0 so Harbor still reads the reward file.
set -u

LIB=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
CHANGE=${AGENT_CHANGE:-/tmp/agent-change/change.patch}
# Test and build configuration the tasks never ask to change; an edit to them is discarded before checking.
PROTECTED=(Makefile spec api/go.mod api/go.sum web/package.json web/yarn.lock web/tsconfig.json
  web/jest.config.js web/src/shared/lib/test)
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

apply_change() {
  cd /app || return 1
  if [ ! -f "$CHANGE" ]; then
    echo "no change collected at $CHANGE" >&2
    ls -la "$(dirname "$CHANGE")" >&2 2>/dev/null
    return 1
  fi
  if [ -s "$CHANGE" ]; then
    git apply --binary --whitespace=nowarn "$CHANGE" || return 1
  fi
  git checkout -q HEAD -- "${PROTECTED[@]}"
}

step "apply the agent's change" apply_change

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
