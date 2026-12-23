# Step: a second model reviews before hand-over

**Practice.** When the change is finished, a reviewer on a different model reads the diff and the touched files
against the task's instructions, and gets only the instructions, never the author's own conclusion. Findings are
reproduced before they are fixed; two rounds at most.

## Do it

1. Copy `overlay/.claude/agents/reviewer.md` (a subagent on a different model from your main one) and
   `overlay/.claude/skills/pre-pr-review/SKILL.md` into your repo's `.claude/`.
2. Add the line in `overlay/CLAUDE.md` to your `CLAUDE.md`.
3. Check: finish a change and see the agent call the `reviewer` subagent with the instructions only.

Codex reads `AGENTS.md`, not `.claude/`. For Codex, add the section in `overlay/AGENTS.md` to your `AGENTS.md`: the
reviewer is a fresh `codex exec` process in a read-only sandbox, given the instructions only. It runs on the same
model as the author, so it tests a second reader with fresh context, not a second model. Check: finish a change
and see a `codex exec` call in the session log.

## How it was measured

**Measured on the reviewer itself: it caught every missed place, including the 6 the app's tests missed.** Run
on the whole change, the practice could not show a gain: the bare agent passed all 40 runs of the review tasks
(Claude Code on Sonnet and Haiku, `results/baseline/review-*.json`), so the with-practice arm was not run. The
review cases test the reviewer directly instead (`scripts/review_cases.py`): a task's reference fix with one of the
two broken places left unfixed, or the full fix as a control. The reviewer prompt above got the task's instruction
and nothing else, one fresh run per case (Opus 5.5).

| Cases | Reviewer found the missed place | Note |
|---|---|---|
| 4 misses the app's Go tests catch | 4 of 4 | `make verify` alone would have caught these |
| 6 misses with the Go tests green | 6 of 6 | only reading finds these |
| 4 correct fixes | 0 false alarms | one review found a real gap the hidden checks miss |

The 6 green cases: two `bug-update-blank-fields` misses, and four misses whose catching tests were removed from
the commit (`*-notest`). The real gap: the first reference fix for `bug-update-blank-fields` gave a title of 1 to 3
spaces "is too short" instead of "can't be blank"; the reference fix is corrected. Cost: about 156k tokens and 36
seconds a review (median), 2.19M tokens in all, mostly the fixed prompt each fresh reviewer carries. Results:
`results/pre-pr-review/reviewer-direct.json`.

What it means: the reviewer earns its cost where the tests don't cover the neighbour of the changed code. Where
they do, the author's own `make verify` finds the same miss for free. Limits: one run per case, one reviewer model,
seeded misses of one kind (a second place that serves the same behaviour).
