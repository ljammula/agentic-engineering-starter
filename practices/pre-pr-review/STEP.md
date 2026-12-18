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

## How to measure it

Not measured yet. On the first twenty tasks the bare agent passed nearly every run, which leaves a review nothing
to catch (agentic-engineering, `notes/the-arm-must-load-the-practice.md`). The four two-site bug tasks
(`tasks/README.md`, "Two-site bugs") seed one defect in two places and report only one, so a change that fixes the
reported place alone fails. A reviewer told to check "other code paths that serve the same behaviour" should catch
the second.

Spend runs in this order and stop when a step says stop:

1. **Baseline pilot,** 4 tasks x 2 runs, without the practice:
   `scripts/measure.sh tasks baseline review-pilot 2 bug-article-owner-checks bug-comment-missing-article bug-update-blank-fields bug-unfavorite-still-favorited`.
   If 7 or 8 of the 8 runs pass, stop: the tasks are still too easy and the arms cannot differ.
2. **Both arms,** 3 runs per task on the tasks the pilot failed at least once: `scripts/arm.sh pre-pr-review`, then
   `scripts/measure.sh .arms/pre-pr-review/tasks pre-pr-review review-pilot 3 <tasks>` and the same with `tasks
   baseline`. For Codex, `scripts/measure-codex.sh` with the same arguments.
3. **Grow only if close.** If the worst "with" run still beats the best "without" run, 3 runs is enough. If the
   ranges overlap, add 2 runs per arm.

The main number is defects reaching the final change: finished runs that fail the hidden checks. Report tokens and
time per run beside it, and check in the "with" logs that the reviewer actually ran.
