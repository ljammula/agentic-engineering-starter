# Step: a second model reviews before hand-over

**Practice.** When the change is finished, a reviewer on a different model reads the diff and the touched files
against the task's instructions, and gets only the instructions, never the author's own conclusion. Findings are
reproduced before they are fixed; two rounds at most.

## Do it

1. Copy `overlay/.claude/agents/reviewer.md` (a subagent on a different model from your main one) and
   `overlay/.claude/skills/pre-pr-review/SKILL.md` into your repo's `.claude/`.
2. Add the line in `overlay/CLAUDE.md` to your `CLAUDE.md`.
3. Check: finish a change and see the agent call the `reviewer` subagent with the instructions only.

## How it was measured

The same twenty tasks ran with and without `overlay/` (`scripts/arm.sh pre-pr-review`), five runs each; eight of
the tasks are seeded bugs. The main number is defects reaching the final change: finished runs that fail the hidden
checks. Results: `results/pre-pr-review/`.
