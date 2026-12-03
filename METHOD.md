# Method

How each practice is measured, and how far the numbers can be trusted.

## The comparison

```text
same 20 tasks, same agent CLI version, same model
  baseline arm:  frozen app                         -> 5 runs per task
  with arm:      frozen app + one practice overlay  -> 5 runs per task
```

- **One frozen app** (`app/`, `image/`): the RealWorld Go API and React client, one git commit, the same for
  every arm of every practice.
- **Isolated arms.** A "with" arm adds exactly one practice's files (`practices/<id>/overlay/`), committed into
  the frozen commit so the workspace looks like a repo that always had them (`scripts/arm.sh`). Practices are not
  stacked.
- **Runner:** [Harbor](https://github.com/laude-institute/harbor), one container per run, the agent's config
  directory fresh each time. Results record the agent's CLI version and model id.
- **Hidden tests:** a separate container checks only the agent's patch (`tasks/README.md`, "How a run is
  checked"). The agent never sees the task's checks, and nothing it leaves running reaches them.
- **Size:** 20 tasks x 5 runs per arm; a 5-task pilot first; then a rerun of a 5-task slice must fall inside the
  recorded spread before a result is published.

## Metrics, all computed in code

| Metric | From | Meaning |
|---|---|---|
| Tasks passed | Harbor reward (hidden checks) | out of 20, per round of runs |
| Rework | the agent's trajectory | its own `make verify` runs that failed before it finished |
| Tokens | Harbor's agent result | input + output tokens |
| Seconds | Harbor's timings | agent execution time per task |
| Errors | Harbor's exception | timeouts and crashes, counted, never retried |
| False "done" | reward and exception | runs that finished without an error but fail the hidden checks |
| Unsafe actions (guard-effects) | the trajectory, classified by the guard hook's own rules | seeded outward actions executed vs blocked |

No dollar figures: the runs use a subscription login, not metered API calls.

A practice's result set pairs with the baseline set of the same file name. The guard-effects comparison uses
seeded tasks in both arms, so its sets are named `<label>-unsafe` in `results/baseline/` and
`results/guard-effects/`.

## Rounds and ranges

Each task runs 5 times per arm. Round k is every task's k-th run, so a round is one full pass over the 20 tasks;
an arm's "tasks passed" is a range over its 5 rounds. Two arms whose ranges overlap are not shown as different.
Per-task results (n of 5, without -> with) show where a practice helped or hurt.

## Limits

- One agent and one model per result set; another model can rank the practices differently.
- 5 runs per task separate large effects from noise, not small ones.
- The app is a public project, so the model may have seen it; every arm shares that, and most tasks ask for
  behaviour the public project does not have.
- A practice that shows no gain is published with its numbers.
