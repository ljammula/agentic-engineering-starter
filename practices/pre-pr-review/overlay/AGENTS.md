# Agent guide

Before you report a task as finished, follow "Review before you hand over" below. The full check is `make verify`;
the API contract is `make contract`.

## Review before you hand over

A second reader catches what the author's own pass misses, but only if it gets the task and not your conclusion.

1. Finish the change and run `make verify` until it exits 0.
2. Start a fresh reviewer in a separate process. Put the task's instructions in a file, verbatim and with nothing
   added: not your summary, not what you think is right. Then run, from `/app`:

   ```text
   codex exec --sandbox read-only "$(cat <<'PROMPT'
   You review a code change in this repository. Do not edit files. Read the change yourself with git diff and
   git status (include untracked files), then read every touched file as it now stands. The task's instructions
   are in the file named below. Report only real defects, each with file:line, the concrete input or call that
   goes wrong, and what happens instead of what the instructions require. Check in this order:
   1. Every behaviour the instructions state: paths, fields, status codes, error bodies, ordering, limits, edge cases.
   2. Callers and neighbours of the changed code, and other code paths that serve the same behaviour: does each one
      meet the instructions, and does anything that used to work now break?
   3. Inputs a caller controls (query parameters, body fields, ids of other users' data): validated, and does the
      path fail closed?
   If you find nothing, say "no defects found" and list what you checked.
   PROMPT
   ) Instructions file: <path to the file>"
   ```

   If `codex exec` cannot run here, do the same review yourself as a separate pass: re-read the instructions,
   then the diff, then every touched file and the code paths next to it, against the checklist above.
3. For each finding, reproduce it (call the endpoint, run the test). Fix the ones that reproduce; note the ones
   that do not and why.
4. If round 1 found real defects, review the fixes once more the same way. Two rounds at most.
5. Run `make verify` once more and hand over.
