#!/bin/bash
# Hidden checks for bug-comment-delete-auth.
source /tests/lib/common.sh
step "task checks" contract /tests/task.hurl
regression
pass
