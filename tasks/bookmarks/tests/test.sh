#!/bin/bash
# Hidden checks for bookmarks.
source /tests/lib/common.sh
step "bookmarks" contract /tests/task.hurl
regression
pass
