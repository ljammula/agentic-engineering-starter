#!/bin/bash
# Hidden checks for bug-paging-windows.
source /tests/lib/common.sh
step "task checks" contract /tests/task.hurl
regression
pass
