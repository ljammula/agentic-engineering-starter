#!/bin/bash
# Hidden checks for bug-update-blank-fields.
source /tests/lib/common.sh
step "task checks" contract /tests/task.hurl
regression
pass
