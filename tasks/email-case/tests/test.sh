#!/bin/bash
# Hidden checks for email-case.
source /tests/lib/common.sh
step "case-insensitive email" contract /tests/task.hurl
regression
pass
