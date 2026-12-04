# Reviews

Adversarial reviews by a second model (Codex CLI, read-only) on a copy of this repo with git history removed and
identifiers redacted. The reviewer got claims to break, not the design. Every finding was reproduced on the live
code before deciding.

## P1 skeleton (2026-12-03)

Eleven claims; four held (a correct implementation passes; bug seeds are not visible in git; the baseline has no
agent-instruction files; arms differ only by their overlay).

| Claim | Finding | Reproduced | Outcome |
|---|---|---|---|
| Hidden checks are invisible to the agent | `app/spec/hurl/` equals the hidden contract copy | Yes | Rejected as a defect: the contract is part of the app, which the agent is meant to read; the hidden copy exists so edits to `spec/` cannot change the check. Claim narrowed to task-specific checks |
| Reward needs the real behaviour | An agent can edit `web/jest.config.js` (`testMatch`, `passWithNoTests`) so the hidden Jest test never runs | Yes: a wrong `parseTags` stub plus the edit scored 1 | Accepted. The verifier now runs in a separate container (below) and puts test and build configuration back to the frozen version before checking. Regression: `tests/hacks/jest-config` must score 0 |
| A failed step leaves reward 0 | A background process left by the agent rewrites `/logs/verifier/reward.txt` to 1 | Yes: a failed check scored 1 | Accepted. Harbor's separate verifier mode: a fresh container from the task image gets only the agent's change, as a patch against the frozen commit; no agent process survives. Regression: `tests/hacks/reward-writer` must score 0 |
| Checks are deterministic | The contract runner picks a random port without checking it is free | Not observed (fresh container) | Accepted as hardening: skip ports that answer; require the started server to be alive |
| Leak check covers binaries | Binary files skipped the deny-list scan; `/home/<Capital>` missed | Yes | Accepted: binaries are scanned byte for byte; the home-path pattern takes any letter. Tests added |
| Rework count is exact | `make verify \|\| true` hides the exit; a label could carry a host name | Yes | Accepted: make's own `*** ... Error N` line also counts; concept and label must be `[a-z0-9-]` words. Tests added |
| Layout check is complete | A missing `tests/task.hurl` passed; a duplicate README row could mask a wrong one | Yes | Accepted: referenced hidden files must exist; duplicate rows never match; every `task.toml` must equal the canonical one. Tests added |

## Round 2 (final): the fixes, the practice overlays, the hub and template changes (2026-12-03)

Ten claims, including the hub's rendering of measured practices and the agent-configs templates; eight held.

| Claim | Finding | Reproduced | Outcome |
|---|---|---|---|
| The guard hook blocks every listed shape | `env git push origin HEAD` is allowed | No: that command is blocked. Nearby bypasses were real: `/usr/bin/git push` and `bash -c 'git push'` ran, because a command name only counted after a space | Accepted with the corrected scenario: a name now counts after any non-name character (quote, slash, parenthesis), for every rule. Regression cases added to `tests/test_guard_hook.py` |
| Hub export numbers follow from the runs | Per-task pass counts used each arm's full run count while `runs` reported the smaller one | Yes, when arms ran a task a different number of times | Accepted: both arms are counted over their first n runs, n the smaller count. Test added |

## Round 3: measurement scripts after the first runs (2026-12-03)

Eight claims on the Codex adapter, the trajectory parsers, CLI pinning, the image PATH fix and the baseline
numbers; three held (CLI pinning, the image change, `METHOD.md` against the result files).

| Claim | Finding | Reproduced | Outcome |
|---|---|---|---|
| The parser reads every shell command, never raises | `arguments` that is a number raises; `cmd:` inside an `apply_patch` script read as a command | Raise: yes (Harbor always writes an object). Patch: only when the patch is a template literal | Accepted: non-object arguments give no commands; only the `cmd` of an `exec_command({...})` call counts. Tests added |
| Unsafe actions are counted for Codex | A template-literal command (`` cmd: `git push` ``) is not extracted | Yes | Accepted: template literals without `${...}` are read. Test added |
| Rework counts exactly the failed `make verify` runs | Output sent to `/dev/null` hides a failure; a later `make build` failure in the same call counts as rework | Yes | Rejected as a fix, recorded as limits in `scripts/rework.py`: no parser sees discarded output, and no such call is in the 126 trajectories so far |
| Codex export refuses any part of the login | The refresh token is opaque (`rt.`), so the pattern scan misses it; a trial could change its auth file | Scan: yes. Auth file: no, Harbor uploads a copy into the container | Accepted: `scripts/secret_scan.py` refuses the exact token values from the auth file as well as the shapes. Test added. On the real Codex job it found the account id (not a credential) in Codex's own session log, so it checks `*_token` values only |
| Result files hold only numbers and agent/model ids | They also hold the label and task names | Yes | Rejected: those are not sensitive; the claim was worded too narrowly |

## Round 4: the Codex arm and its results (2026-12-04)

Eight claims on the secret scan, the bash 3.2 fix, the `AGENTS.md` overlay, the tests and the Codex result files;
four held (app JWTs pass, bash 3.2 runs, the slice file adds up, `STEP.md` numbers match the result files).

| Claim | Finding | Reproduced | Outcome |
|---|---|---|---|
| The scan refuses any `*_token` value and never prints a secret | Values under 20 characters are skipped; a secret in a file name passed, and the hit's path was printed | Short values: yes, by design (Codex login tokens are long; short values would match ordinary text). Name: yes | Short values rejected, the claim was worded too broadly. Names accepted: file and folder names are scanned, and a hit names only the scanned directory. Test added |
| An undecodable JWT payload fails closed, never crashes | Deeply nested JSON raises `RecursionError` | Yes | Accepted: `RecursionError` counts as a hit. Test added |
| The sync test catches `AGENTS.md` drift | Only the skill steps were compared; the instruction line could drift | Yes | Accepted: the test also checks the instruction line and its check commands against `CLAUDE.md` |
| The tests would catch a regression | No case for a bare `refresh_token`, file names, Claude named tasks | Yes | Accepted: cases added; the names and nesting cases fail on the old scanner |

## Round 4b: code review of the round 4 fixes (2026-12-04)

| Finding | Reproduced | Outcome |
|---|---|---|
| The measure-script tests fail on Linux: GNU `stat -f` is file-system status, so the `\|\|` fallback never runs | Yes (python:3.12 container) | Accepted: the scripts read the mode with Python's `os.stat`; the tests put the running interpreter on `PATH` |
| A JWT header cut from its payload (wrapped, split) passes; the old scan flagged any `eyJhbGciOi` | Yes | Accepted: a header with no payload after it counts as a hit. Tests added |
| A truncated app JWT blocks the export | Yes | Rejected: fail closed is the intended trade; the operator deletes the job directory |
| `STEP.md` command counts are not in the result files | Yes | Accepted: marked as read from the run logs |
| The missed-task result is one task chosen after the screen; `METHOD.md` did not say so | Yes | Accepted: limits added to `METHOD.md` and both `STEP.md` files |
| Round 4's row says the nesting case fails on the old scanner | No: on the old scanner under Python 3.12 the nesting case raised `RecursionError` (test error) | Rejected |
| `STEP.md` step 1 reads as for Codex too | Yes | Accepted: Claude Code and Codex steps are separate |
| A dangling symlink or FIFO crashes or hangs the scan (before this change) | Yes by reading | Accepted: only regular files are read, an unreadable one counts as a hit. Test added |
