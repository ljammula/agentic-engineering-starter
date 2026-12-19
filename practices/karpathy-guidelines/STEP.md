# Step: think small and verify

**Practice.** State assumptions, write the minimum code, touch only what the request needs, and define the check that
proves it done.

## Do it

1. Add the rules in `overlay/CLAUDE.md` to your `CLAUDE.md`.
2. Check: after a task, every changed line traces to what you asked for.

## How it was measured

Scored on diff size, not passes (the bare agent already passes these tasks). `scripts/diff_size.py` counts the lines
changed (added plus deleted) and files touched in each run's patch.

Pilot, fixed before the first run: `article-search`, `bookmarks`, `comment-edit`, `soft-delete-restore` and
`tag-popular`, 1 run each with the overlay on Sonnet 5.5, against the median of the 5 recorded bare runs
(`results/baseline/claude-code-sonnet.json`). "No gain" if more than 1 of the 5 runs fails, or lines changed is below
the bare median on fewer than 3 of the 5 tasks. Cap: 1.5M tokens. Results: `results/karpathy-guidelines/`.

One run per task is noisy: a second set of bare runs (`results/baseline/routing-bare.json`) is below the bare median on
2 of the same 5 tasks. Meeting the 3-of-5 bar would justify more runs, not a claim of a gain.
