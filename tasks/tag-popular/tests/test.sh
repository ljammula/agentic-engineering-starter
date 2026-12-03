#!/bin/bash
# Hidden checks for tag-popular.
source /tests/lib/common.sh
step "popular tags" contract /tests/task.hurl
regression
pass
