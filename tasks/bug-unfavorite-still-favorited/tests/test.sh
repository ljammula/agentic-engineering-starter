#!/bin/bash
# Hidden checks for bug-unfavorite-still-favorited.
source /tests/lib/common.sh
step "task checks" contract /tests/task.hurl
regression
pass
