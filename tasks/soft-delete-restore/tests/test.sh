#!/bin/bash
# Hidden checks for soft-delete-restore.
source /tests/lib/common.sh
step "restore" contract /tests/task.hurl
regression
pass
