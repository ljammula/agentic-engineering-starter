#!/bin/bash
# Hidden checks for list-validation.
source /tests/lib/common.sh
step "list paging validation" contract /tests/task.hurl
regression
pass
