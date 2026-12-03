#!/bin/bash
# Hidden checks for web-pagination-pages.
source /tests/lib/common.sh
step "task checks" jest_hidden /tests/pagination.test.ts shared/lib/pagination.hidden.test.ts
regression
pass
