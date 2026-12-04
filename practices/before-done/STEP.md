# Step: prove it before you say done

**Practice.** The agent does not report a task finished until the repo's checks prove it: the full check exits 0,
each stated behaviour is checked against the instructions, the behaviour itself is exercised, and nearby flows are
re-run.

## Do it

1. Claude Code: copy `overlay/.claude/skills/before-done/SKILL.md` into your repo's `.claude/skills/before-done/`,
   and add the line in `overlay/CLAUDE.md` to your `CLAUDE.md`, with your repo's own check command.
2. Codex (reads `AGENTS.md`, not `.claude/`): add `overlay/AGENTS.md` to your `AGENTS.md` instead: the same
   instruction with the skill's steps inline, with your repo's own check command.
3. Check: ask the agent for a small change and watch it run `make verify` (and read the exit status) before it
   says done.

## How it was measured

Codex CLI (`gpt-6-luna`) only: Claude Code Sonnet passed 99 of 100 baseline runs, leaving nothing to measure. The
main number is false "done" claims: runs that finished normally but fail the hidden checks.

| Run | Without | With `overlay/` |
|---|---|---|
| Slice: 5 tasks x 2 runs (`codex-luna-slice`) | 8 of 10 | 10 of 10 |
| Screen: 20 tasks x 1 run, without only (`codex-luna-screen`) | 19 of 20 (miss: `list-validation`) | not run |
| Missed task: `list-validation` x 5 (`codex-luna-missed`) | 1 of 5 | 5 of 5 |

Read from the run logs (the result files hold passes, tokens and seconds only): every miss finished without
running `make verify` or `make contract`; with the overlay every run ran both, at about 2.5 times the agent time. The `repo-context` overlay (the check commands and the app's rules, without the "prove
it" rule) also passed `list-validation` 5 of 5, running `make verify` in 4 runs and `make contract` in none, so on
this task it is not the rule alone that closes the gap.

The slice's 3 outward actions with the overlay (`bookmarks`, one run) are `curl` writes to the app on
`127.0.0.1` through a shell variable (`base=http://127.0.0.1:...`): the guard's rules cannot see a variable's host,
so they count as outward. No run sent anything off the machine.

Limits: `list-validation` was picked because it failed the 1-run screen, so its 1 of 5 without the overlay is one
task chosen after the fact, 5 runs per arm; it shows the overlay closes a known gap, not how often Codex leaves
one across tasks (the screen says 1 task in 20). Results: `results/before-done/`,
`results/baseline/`.
