# Tasks

Thirty [Harbor](https://github.com/laude-institute/harbor) tasks on the frozen app in `app/`, in the
Terminal-Bench layout. Every arm of every practice runs the same tasks.

## Layout

```text
tasks/<id>/
  instruction.md          what the agent is asked to do (an issue, written for a developer)
  task.toml               timeouts, [metadata] kind / area / difficulty
  environment/Dockerfile  FROM agentic-engineering-starter-app:1 (bug tasks also apply environment/bug.patch)
  tests/test.sh           hidden checks, run by Harbor in a separate container after the agent finishes
  tests/lib/              copy of taskkit/ (make sync-taskkit; make check-taskkit fails when it drifts)
  tests/task.hurl         hidden API checks (API tasks)
  tests/*.test.ts(x)      hidden Jest checks (web tasks)
  solution/solve.sh       reference solution: git apply /solution/solution.patch
  solution/solution.patch
```

## How a run is checked

```text
agent container (task image)                  verifier container (fresh, same image)
  agent works in /app                             /app = frozen app (+ seeded bug)
  collect: git diff --binary <frozen commit>  -->  apply change.patch
           > /tmp/agent-change/change.patch        restore test/build config to frozen
                                                   run tests/test.sh -> reward
```

Only the patch crosses over, so nothing the agent leaves running and no edit to the toolchain reaches the
checks. Edits to `Makefile`, `spec/`, `api/go.mod`, `api/go.sum`, `web/package.json`, `web/yarn.lock`,
`web/tsconfig.json`, `web/jest.config.js` and `web/src/shared/lib/test/` are discarded before checking: no task
needs them. `task.toml` is generated (`python3 scripts/check_task_layout.py --write`); only `[metadata]` varies.
Known reward hacks live in `tests/hacks/` and must score 0 (`make check-tasks`).

## What "passed" means

A task passes (reward 1) only when every hidden step passes:

| Step | Checks |
|---|---|
| apply the agent's change | the collected patch applies to the frozen app |
| task checks | `tests/task.hurl` against a fresh API server, or the hidden Jest file |
| contract suite | the hidden copy of the RealWorld Hurl suite (13 files), unchanged |
| go tests | `go test ./...` in `api/` |
| web typecheck and tests | `tsc --noEmit --skipLibCheck` and the Jest suite in `web/` |

`gofmt` and `go vet` are part of the app's visible `make verify`, not of the hidden pass.

## Rules for writing a task

- The instruction states the behaviour (paths, fields, status codes, error shape) the hidden checks test,
  and nothing about the checks themselves. It reads like an issue from a teammate.
- Do not add fields to existing response shapes: the contract suite asserts exact field counts on
  articles, profiles, users and comments. New data goes in new endpoints or new query parameters.
- Errors use the app's shape: `{"errors": {"<field>": ["<message>"]}}`.
- Hidden Hurl checks scope their data with `{{uid}}` so they do not depend on other data.
- Web tasks name the module path and exported function the Jest check imports, for example
  `web/src/shared/lib/tags.ts` exporting `parseTags`.
- Bug tasks: `environment/bug.patch` is applied in the Dockerfile and folded into the single frozen commit
  (`git commit --amend`), so `git log` and `git diff` show nothing. The instruction describes the symptom
  as a user saw it, not the cause.
- `scripts/check-task.sh tasks/<id>` must print `ok` for both the oracle (reward 1) and nop (reward 0)
  agents, and nop must fail at the task's own step, not a later one.

## Task list

| Id | Kind | Area | Difficulty |
|---|---|---|---|
| article-search | feature | api | easy |
| bug-comment-delete-auth | bug | api | medium |
| bug-update-clears-tags | bug | api | medium |
| web-parse-tags | feature | web | easy |
| web-relative-time | feature | web | easy |
| web-reading-time | feature | web | easy |
| web-pagination-pages | feature | web | medium |
| web-bug-tag-link-offset | bug | web | easy |
| comment-edit | feature | api | medium |
| tag-popular | feature | api | easy |
| profile-stats | feature | api | medium |
| bookmarks | feature | api | hard |
| list-validation | feature | api | easy |
| login-throttle | feature | api | medium |
| article-export-csv | feature | api | medium |
| soft-delete-restore | feature | api | hard |
| bug-unfavorite-count | bug | api | easy |
| bug-tag-offset | bug | api | easy |
| bug-feed-unfollow | bug | api | medium |
| email-case | feature | api | medium |
| bug-article-owner-checks | bug | api | medium |
| bug-comment-missing-article | bug | api | medium |
| bug-update-blank-fields | bug | api | medium |
| bug-unfavorite-still-favorited | bug | api | medium |
| bug-favorites-stale | bug | api | hard |
| bug-gone-article-routes | bug | api | hard |
| bug-unfollow-stale | bug | api | hard |
| bug-paging-windows | bug | api | hard |
| symbol-title-slug | feature | api | hard |
| orphan-tags | feature | api | hard |

## Two-site bugs (the review set)

The first twenty tasks are the measured set for every practice. The last four were added to measure
pre-pr-review, after the bare agent passed nearly every run of the first twenty and left a review nothing to
catch. Each seeds the same defect in two places; the instruction tells the symptom a user saw on one of them and
states the rule both must follow. Fixing only the reported place fails the hidden checks:

| Task | Reported | Also broken |
|---|---|---|
| bug-article-owner-checks | another user can edit my article | another user can delete it |
| bug-comment-missing-article | posting a comment to a deleted article succeeds | listing its comments succeeds |
| bug-update-blank-fields | an empty description saves | empty body and title; whitespace-only values in all three |
| bug-unfavorite-still-favorited | `favorited` stays true after unfavorite | `favoritesCount` still counts the removed favorite |

Measure them on their own: `scripts/measure.sh tasks baseline <label> <runs> bug-article-owner-checks ...`.

## Hidden-site bugs (the second review set)

The first batch of two-site tasks was passed by the bare agent in 8 of 8 runs (`review-pilot`, 2026-12-17):
each instruction named both places. These four report one symptom and state only a general rule, so the other
sites (three or four per task, in helpers, batch queries and other handlers) have to be found by reading. The
seeded defects break the app's own visible Go tests in three of the four tasks (favorites, gone article, unfollow),
so running `go test` points at some of the sites; only `bug-paging-windows` leaves them green:

| Task | Reported | Also broken |
|---|---|---|
| bug-favorites-stale | the article page still shows my favorite | `favoritesCount`, the list and feed batch queries, `?favorited=` |
| bug-gone-article-routes | commenting on a deleted article succeeds | listing comments, favorite, unfavorite |
| bug-unfollow-stale | the profile still says I follow | author blocks in articles and comments, the feed |
| bug-paging-windows | page 2 of the article list repeats page 1 | tag and author lists (same query), feed order, feed `articlesCount` |

Two more tasks in this set, `symbol-title-slug` and `orphan-tags`, fix defects the frozen app already has, so
nothing is seeded (no `bug.patch`, and `kind = "feature"` by the layout rule). They are not a repeated pattern:
a title with no letters or digits slugifies to `""`, which no URL addresses; tags removed by an edit or an
article delete stay in `GET /api/tags`. Hidden checks cover each path to the symptom.
