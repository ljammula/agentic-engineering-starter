#!/bin/bash
# Hidden checks for bug-article-owner-checks.
source /tests/lib/common.sh
step "task checks" contract /tests/task.hurl
regression
pass
