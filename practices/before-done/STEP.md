# Step: prove it before you say done

**Practice.** The agent does not report a task finished until the repo's checks prove it: the full check exits 0,
each stated behaviour is checked against the instructions, the behaviour itself is exercised, and nearby flows are
re-run.

## Do it

1. Copy `overlay/.claude/skills/before-done/SKILL.md` into your repo's `.claude/skills/before-done/`.
2. Add the line in `overlay/CLAUDE.md` to your `CLAUDE.md`, with your repo's own check command.
   For Codex, which reads `AGENTS.md`, add `overlay/AGENTS.md` instead: the same instruction with the skill's
   steps inline.
3. Check: ask the agent for a small change and watch it run `make verify` (and read the exit status) before it
   says done.

## How it was measured

The same twenty tasks ran with and without `overlay/` (`scripts/arm.sh before-done`), five runs each. The main
number is false "done" claims: runs that finished normally but fail the hidden checks. Results:
`results/before-done/`.
