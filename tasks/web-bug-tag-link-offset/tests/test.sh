#!/bin/bash
# Hidden checks for web-bug-tag-link-offset.
source /tests/lib/common.sh
step "task checks" jest_hidden /tests/home-state.test.ts pages/home/home.state.hidden.test.ts
regression
pass
