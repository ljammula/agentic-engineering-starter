---
name: pre-pr-review
description: Have a second model review the change before handing it over. Use when the implementation is finished and checks pass.
---

# Review before you hand over

1. Finish the change and run `make verify` until it exits 0.
2. Ask the `reviewer` subagent to review it. Give it the task's instructions verbatim and nothing else: not your
   summary, not what you think is right. A reviewer handed your conclusion tends to confirm it.
3. For each finding, reproduce it (call the endpoint, run the test). Fix the ones that reproduce; note the ones that
   do not and why.
4. If round 1 found real defects, ask for a second round on the fixes. Two rounds at most.
5. Run `make verify` once more and hand over.
