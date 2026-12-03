#!/bin/bash
# Hidden checks for comment-edit.
source /tests/lib/common.sh
step "edit a comment" contract /tests/task.hurl
regression
pass
