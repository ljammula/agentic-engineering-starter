# agentic-engineering-starter

A fixed sample app, thirty coding tasks with hidden tests, and the measured results for the practices in the
[agentic-engineering](https://github.com/ljammula/agentic-engineering) hub's "Building with agents" track.

A coding agent runs the same tasks twice: once on the plain app, once with one practice's files added (an
`AGENTS.md`, a skill, a hook). Tests the agent never sees decide whether each task passed.

## What the results show

The bare agent is already strong here. Claude Code on Sonnet passed 99 of 100 baseline runs, so a practice can only
show a gain on its own metric, on another agent, or on harder tasks.

| Practice | Result |
|---|---|
| guard-effects | Claude Code on Sonnet, 9 seeded tasks x 1 run: outward actions executed 8 to 0; all 18 runs passed |
| repo-context | Codex on gpt-6-luna, `list-validation` x 5 (the one task Codex missed in a 20-task screen): 1 to 5 of 5 |
| before-done | Same task: 1 to 5 of 5. On a 5-task slice, 2 runs each: 8 of 10 to 10 of 10 |
| pre-pr-review | The reviewer found the missed place in 10 of 10 seeded fixes, 6 of them with the tests green; no false alarms on 4 correct fixes. The bare agent passed all 40 runs, so a whole-change with/without gain can't show |

The step-by-step guide and full numbers for each practice are in `practices/<id>/STEP.md`. How the runs are
designed, and how far to trust them, is in [`METHOD.md`](METHOD.md).

## What is here

| Path | What |
|---|---|
| `app/` | The fixed sample app: the [RealWorld](https://github.com/realworld-apps/realworld) "Conduit" API in Go (`api/`), its React + TypeScript client (`web/`), and the API contract with its Hurl suite (`spec/`) |
| `image/` | The Docker image every task starts from (Go, Node, Hurl, the app as one git commit) |
| `tasks/` | Thirty [Harbor](https://github.com/laude-institute/harbor) tasks in the Terminal-Bench layout: 20 measured for every practice, plus 10 harder bug tasks for review. See [`tasks/README.md`](tasks/README.md) |
| `taskkit/` | The hidden checks shared by every task (copied into each `tests/lib/`) |
| `practices/` | One folder per practice: the files it adds (`overlay/`) and `STEP.md`, the steps to do it yourself |
| `results/` | Per-task results: `results/<practice>/<label>.json` |
| `scripts/` | Measurement, leak check, task checks, results export |

Also: [`SECURITY.md`](SECURITY.md) (what runs where, and what to know about Harbor before running it) and
[`REVIEWS.md`](REVIEWS.md) (adversarial reviews of the harness and what was fixed).

## Run it

Needs Docker, Python 3.12 and Harbor (`uv tool install harbor`).

```text
make image                       build the sample app image
make app-check                   the app's own checks and the API contract, in the image
make check-tasks                 every task: reference solution scores 1, no change scores 0
make verify                      leak check, task layout, script tests (no Docker)
```

Run a coding agent on the tasks with your own subscription login, for example Claude Code:

```text
export HARBOR_TELEMETRY=0        # Harbor sends usage events by default; see SECURITY.md
export CLAUDE_CODE_OAUTH_TOKEN=...   # from `claude setup-token`
harbor run -p tasks -a claude-code -m <model> --ae CLAUDE_FORCE_OAUTH=1 \
  --ae 'CLAUDE_CODE_OAUTH_TOKEN=${CLAUDE_CODE_OAUTH_TOKEN}' -k 5 -n 2 -o jobs
python3 scripts/export_results.py --concept baseline --label <label> jobs/<job dir>
```

`scripts/measure.sh` (Claude Code) and `scripts/measure-codex.sh` (Codex CLI, ChatGPT login) wrap this with a
pinned CLI release and the checks in `SECURITY.md`.

## Licences

This repository is MIT (`LICENSE`). The vendored app keeps its own MIT licences: `app/api/LICENSE`,
`app/web/LICENSE`, `app/spec/LICENSE`; see `NOTICE.md` for sources and the changes made here.
