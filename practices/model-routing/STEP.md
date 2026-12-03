# Step: match the model to the job

**Practice.** Searching and reading go to a small model; design, edits and judging results stay with the main
model.

## Do it

1. Copy `overlay/.claude/agents/explorer.md` (a read-only subagent on a small model) into your repo's
   `.claude/agents/`.
2. Add the routing rule in `overlay/CLAUDE.md` to your `CLAUDE.md`.
3. Check: ask "where is the article list handler?" and see the agent hand the search to `explorer`.

## How it was measured

The same twenty tasks ran with and without `overlay/` (`scripts/arm.sh model-routing`), five runs each. The main
numbers are tasks passed per million tokens and seconds per task. Results: `results/model-routing/`.
