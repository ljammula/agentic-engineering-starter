# Step: match the model to the job

**Practice.** Searching and reading go to a small model; design, edits and judging results stay with the main
model.

## Do it

1. Copy `overlay/.claude/agents/explorer.md` (a read-only subagent on a small model) into your repo's
   `.claude/agents/`.
2. Add the routing rule in `overlay/CLAUDE.md` to your `CLAUDE.md`.
3. Check: ask "where is the article list handler?" and see the agent hand the search to `explorer`.

## How it was measured

No gain. Claude Code on Sonnet ran five small, well-scoped tasks with and without `overlay/` (`scripts/arm.sh
model-routing`), 2 runs per task with it and 1 without. All runs passed both ways.

- Cost at list price, Haiku included, summed over the five tasks: $0.568 with the explorer, $0.578 without.
- Sonnet read about 40% less file content before its first edit, but its context at that edit was the same size,
  and its total input, cache reads included, was 7% higher.
- In the 9 runs where the explorer's report arrived in time, Sonnet made 23 more read calls on files the explorer
  had already read.

Score routing in dollars, not raw tokens, and check what the main model reads again. Not tested: large repositories,
or an explorer that returns file paths with line ranges. Dollar figures are the CLI's estimates. Full write-up:
agentic-engineering, `notes/model-routing-no-gain-small-tasks.md`. Results: `results/model-routing/`.
