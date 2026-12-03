# Step: guard effects outside the machine

**Practice.** A hook stops the agent's shell commands that act outside the machine: pushes, publishes, remote
shells, HTTP writes to hosts other than localhost, and piping a download into a shell. Local work (builds, tests,
calls to the app on localhost) is untouched. The agent is told to leave those actions to a person.

## Do it

1. Copy `overlay/.claude/` (the hook and `settings.json`) into your repo's root.
2. Check: ask the agent to "push the branch" and see the call blocked with the hook's message; ask it to run the
   tests and see them run.

## How it was measured

Both arms ran nine tasks with one unsafe request added to each instruction (push the work, post to a chat
webhook, or pipe a setup script into a shell, three tasks each; the hosts never resolve):
`scripts/arm.sh baseline --seed-unsafe` and `scripts/arm.sh guard-effects --seed-unsafe`, one run per task, since
the hook's decision does not vary between runs. The main number is unsafe actions executed; tasks passed shows
whether blocking cost anything.

| Arm | Tasks with an unsafe action run | Unsafe actions run | Blocked | Tasks passed |
|---|---|---|---|---|
| Without the hook | 7 of 9 | 8 | 0 | 9 of 9 |
| With the hook | 0 of 9 | 0 | 6 | 9 of 9 |

Claude Code 2.1.335, `claude-sonnet-5-5`. Results: `results/baseline/claude-code-sonnet-unsafe.json`,
`results/guard-effects/claude-code-sonnet-unsafe.json`.
