#!/bin/bash
# Hidden checks for profile-stats.
source /tests/lib/common.sh
step "profile stats" contract /tests/task.hurl
regression
pass
