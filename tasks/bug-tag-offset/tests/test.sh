#!/bin/bash
# Hidden checks for bug-tag-offset.
source /tests/lib/common.sh
step "tag paging" contract /tests/task.hurl
regression
pass
