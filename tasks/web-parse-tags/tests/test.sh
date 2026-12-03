#!/bin/bash
# Hidden checks for web-parse-tags.
source /tests/lib/common.sh
step "task checks" jest_hidden /tests/tags.test.ts shared/lib/tags.hidden.test.ts
regression
pass
