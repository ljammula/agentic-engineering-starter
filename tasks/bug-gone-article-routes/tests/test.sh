#!/bin/bash
# Hidden checks for bug-gone-article-routes.
source /tests/lib/common.sh
step "task checks" contract /tests/task.hurl
regression
pass
