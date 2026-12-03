# Agent guide

Before you report a task as finished, follow "Before you say done" below. The full check is `make verify`; the API contract is `make contract`.

## Before you say done

A task is done when the checks prove it, not when the code looks right.

1. Run the repo's full check (`make verify`) and read its exit status. A non-zero exit means not done: fix it and
   run it again.
2. Re-read the task's instructions line by line and check each stated behaviour against your change: paths,
   fields, status codes, error messages, edge cases.
3. Exercise the behaviour itself, not only unit tests: for an API change, start the server and call the endpoint
   with the inputs the instructions name, including the error cases.
4. Ask what nearby behaviour the change could break, and run those checks (here: `make contract`, the API's
   whole contract suite).
5. If a check fails and you cannot fix it, say so plainly with the output; do not report done.
