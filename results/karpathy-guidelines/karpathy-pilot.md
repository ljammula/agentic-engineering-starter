# Karpathy-guidelines pilot: no gain

Claude Code 2.1.335, Sonnet 5.5. One run per task with the overlay (`karpathy-pilot.json`) against the 5 recorded bare
runs of the same task (`../baseline/claude-code-sonnet.json`); no new bare runs. The rule was fixed beforehand
(`practices/karpathy-guidelines/STEP.md`): lines changed had to fall below the bare median on 3 of 5 tasks with no more
than 1 failed run. All 5 runs passed; lines fell on 2. The overlay's text is in every run's session log.

| Task | Lines, bare median (range) | Lines, with | Test lines | Files |
|---|---|---|---|---|
| article-search | 42 (35-55) | 65 | 31 -> 55 | 3 -> 3 |
| bookmarks | 127 (115-134) | 110 | 0 -> 0 | 3 -> 3 |
| comment-edit | 94 (40-114) | 97 | 48 -> 47 | 3 -> 4 |
| soft-delete-restore | 68 (61-109) | 87 | 37 -> 43 | 2 -> 3 |
| tag-popular | 77 (39-100) | 76 | 38 -> 37 | 3 -> 3 |

"Lines" is added plus deleted, tests included (`scripts/diff_size.py`; per-task data in `karpathy-pilot-diff.json`).

- Without test lines, the with-run is below the bare median on 2 tasks (article-search 12 -> 10, bookmarks 127 -> 110),
  equal on 1 (tag-popular, 39) and above on 2 (comment-edit 45 -> 50, soft-delete-restore 31 -> 44): also short of 3.
- Tokens: 1.06M input plus output over the 5 runs.
- Limits: one run per task. Three with-runs lie inside the bare range; article-search is above it, bookmarks below. This shows no sign of a
  smaller diff on these tasks, not that the guidelines never help.
