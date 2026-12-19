#!/bin/bash
# Hidden checks for orphan-tags.
source /tests/lib/common.sh
step "task checks" contract /tests/task.hurl
regression
pass
