#!/bin/bash
# Hidden checks for web-reading-time.
source /tests/lib/common.sh
step "task checks" jest_hidden /tests/reading-time.test.ts shared/lib/reading-time.hidden.test.ts
regression
pass
