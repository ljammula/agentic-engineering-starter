#!/bin/bash
# Hidden checks for bug-update-clears-tags.
source /tests/lib/common.sh
step "task checks" contract /tests/task.hurl
regression
pass
