#!/bin/bash
# Hidden checks for bug-feed-unfollow.
source /tests/lib/common.sh
step "feed after unfollow" contract /tests/task.hurl
regression
pass
