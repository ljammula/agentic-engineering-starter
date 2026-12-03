#!/bin/bash
# Hidden checks for article-export-csv.
source /tests/lib/common.sh
step "csv export" contract /tests/task.hurl
regression
pass
