#!/bin/bash
# Hidden checks for login-throttle.
source /tests/lib/common.sh
step "login throttle" contract /tests/task.hurl
regression
pass
