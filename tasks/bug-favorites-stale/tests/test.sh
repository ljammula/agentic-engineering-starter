#!/bin/bash
# Hidden checks for bug-favorites-stale.
source /tests/lib/common.sh
step "task checks" contract /tests/task.hurl
regression
pass
