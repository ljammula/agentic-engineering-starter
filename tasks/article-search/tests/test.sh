#!/bin/bash
# Hidden checks for article-search.
source /tests/lib/common.sh
step "search by text" contract /tests/task.hurl
regression
pass
