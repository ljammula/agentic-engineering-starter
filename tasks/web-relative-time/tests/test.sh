#!/bin/bash
# Hidden checks for web-relative-time.
source /tests/lib/common.sh
step "task checks" jest_hidden /tests/relative-time.test.ts shared/lib/relative-time.hidden.test.ts
regression
pass
