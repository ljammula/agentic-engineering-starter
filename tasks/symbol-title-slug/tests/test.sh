#!/bin/bash
# Hidden checks for symbol-title-slug.
source /tests/lib/common.sh
step "task checks" contract /tests/task.hurl
regression
pass
