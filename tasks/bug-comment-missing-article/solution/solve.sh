#!/bin/bash
# Reference solution (oracle): the patch below, applied to the frozen app.
set -euo pipefail
cd /app
git apply /solution/solution.patch
