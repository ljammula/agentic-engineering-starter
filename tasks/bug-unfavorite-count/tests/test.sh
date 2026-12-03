#!/bin/bash
# Hidden checks for bug-unfavorite-count.
source /tests/lib/common.sh
step "unfavorite count" contract /tests/task.hurl
regression
pass
