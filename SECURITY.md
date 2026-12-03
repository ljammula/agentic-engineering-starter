# Security

## Reporting

Open a GitHub issue without exploit detail and ask for a private channel, or use GitHub's private
vulnerability reporting on this repository.

## What runs where

```text
host: harbor (Python, uv tool)  --docker compose-->  task container (root, network on)
                                                       /app            frozen app, agent's workspace
                                                       claude / codex  installed per trial by Harbor
                                                     after the agent:  git diff of /app -> change.patch
                                --docker compose-->  verifier container (fresh, same image)
                                                       change.patch applied, test/build config restored,
                                                       /tests copied in, hidden checks run -> reward
```

The agent is treated as untrusted towards the score: it never sees the hidden checks, and only its patch reaches
the verifier (`tasks/README.md`, "How a run is checked"; reviewed in `REVIEWS.md`).

The app is a teaching sandbox: it is never deployed, and its database is a throwaway SQLite file per run.

## Adopted open source (audited 2026-12-03)

| Component | Version | Checks | Result |
|---|---|---|---|
| [Harbor](https://github.com/laude-institute/harbor) (runner, Apache-2.0) | 0.27.0 | GitHub advisories; `pip-audit` of its installed environment; source read for telemetry, privileges and secret handling | No advisories. 0.20.0 had 52 known vulnerabilities in 7 dependencies; 0.27.0 has none. Use 0.27.0 or later |
| RealWorld Go API (MIT) | `NOTICE.md` commit | `govulncheck` (latest) in the image after `go get -u ./...` | No vulnerabilities |
| RealWorld React client (MIT) | `NOTICE.md` commit | Trivy, HIGH and CRITICAL | After `yarn upgrade`, removing orval and two `resolutions` (`websocket-driver`, `serialize-javascript`): none fixable left |
| Base images | `node:24-trixie-slim`, `golang:1.27-trixie`, pinned by digest; `apt-get upgrade` at build | Trivy, HIGH and CRITICAL | 189 Debian findings with no fixed package yet; 19 in `tar` bundled inside the image's npm (no npm 11 release ships the fix; the app uses yarn) |
| Hurl (contract tests) | 8.1.0, release tarball checked by SHA-256 | — | — |

Re-run: `trivy image --scanners vuln --severity HIGH,CRITICAL agentic-engineering-starter-app:1`;
`go run golang.org/x/vuln/cmd/govulncheck@latest ./...` in `app/api`; `uvx pip-audit` on Harbor's environment.

## Harbor: what to know before running it

| Topic | Finding (0.27.0 source) | What this repo does |
|---|---|---|
| Telemetry | On by default. Sends PostHog events per command and job: model and agent names, token counts, cost, durations, flags, which coding agent launched Harbor, and the names of public git repos you run. No task content, prompts or private repo names. Opt out with `HARBOR_TELEMETRY=0` | Every script here sets `HARBOR_TELEMETRY=0`; set it in your shell too |
| Container privileges | The task container has no `privileged`, no added capabilities and no Docker socket. It runs as root with network on. The optional egress sidecar (only for restricted network modes) has `NET_ADMIN` and `NET_RAW` | Tasks use the default container |
| Agent permissions | Claude Code runs with `bypassPermissions` (`IS_SANDBOX=1`) inside the container; it is installed per trial with `curl -fsSL https://downloads.claude.ai/claude-code-releases/bootstrap.sh \| bash` | Run only on a machine where the container is the boundary you accept |
| Credentials | Agent environment variables reach the container as `docker compose exec -e KEY=VALUE`: visible in the host's process list during a run and readable by the agent. After each trial Harbor replaces secret values passed with `--ae` (names containing KEY, SECRET, TOKEN, PASSWORD, CREDENTIAL or AUTH) with `[REDACTED]` in the trial directory | Pass the subscription token with `--ae 'CLAUDE_CODE_OAUTH_TOKEN=${CLAUDE_CODE_OAUTH_TOKEN}'` so it is scrubbed; never commit job directories (`results/` holds only computed numbers, and the leak check refuses credential-shaped strings and home paths) |
| Auth | Claude Code: `CLAUDE_FORCE_OAUTH=1` drops any API key and fails fast when `CLAUDE_CODE_OAUTH_TOKEN` (from `claude setup-token`) is missing. Each trial gets its own `CLAUDE_CONFIG_DIR`, so runs start from a clean config | Results record the CLI version and model id only |
| Codex auth | Codex CLI with a ChatGPT login: Harbor uploads a copy of the `auth.json` named by `CODEX_AUTH_JSON_PATH` into a secrets directory in the container (not the trial's log directory) and clears any API key. The host file is never mounted, but a refresh inside a trial can rotate the login on the provider's side | `scripts/measure-codex.sh` uses a Codex home kept only for trials (mode 600), and refuses to export when a token value from it, or a token-shaped string, appears in the job output (`scripts/secret_scan.py`). Codex writes the account id into its own session log; it stays in the job directory |
| Agent versions | Harbor installs the newest CLI release unless told otherwise | `scripts/measure.sh` and `scripts/measure-codex.sh` pin the release (`CLAUDE_VERSION`, `CODEX_VERSION`), so a baseline and its arms run the same CLI |

## Public-repo checks

`make verify` runs `scripts/leak_check.py` over the whole tree: the owner's deny list (CI secret `LEAK_WORDS`),
credential-shaped strings and absolute home paths. CI requires the deny list except on fork pull requests.
