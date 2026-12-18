# agentic-engineering-starter

A frozen app, twenty-four coding tasks with hidden tests, and measured results for the practices in the
[agentic-engineering](https://github.com/ljammula/agentic-engineering) hub's "Engineering with agents" track.

Each practice (repo context, a definition of done, guarded external effects, second-model review, model routing)
is measured the same way: the same tasks, run by a coding agent five times each, without and with the practice's
files added. Tests the agent never sees decide whether a task passed.

## What is here

| Path | What |
|---|---|
| `app/` | The frozen app: the [RealWorld](https://github.com/realworld-apps/realworld) "Conduit" API in Go (`api/`), its React + TypeScript client (`web/`), and the API contract with its Hurl suite (`spec/`) |
| `image/` | The Docker image every task starts from (Go, Node, Hurl, the app as one git commit) |
| `tasks/` | Twenty-four [Harbor](https://github.com/laude-institute/harbor) tasks in the Terminal-Bench layout; see `tasks/README.md` |
| `taskkit/` | The hidden checks shared by every task (copied into each `tests/lib/`) |
| `practices/` | One folder per measured practice: the files it adds and `STEP.md`, the steps to do it yourself |
| `results/` | Per-task results: `results/<practice>/<label>.json` |
| `scripts/` | Leak check, task checks, results export |

## Run it

Needs Docker, Python 3.12 and Harbor (`uv tool install harbor`).

```text
make image                       build the frozen app image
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
