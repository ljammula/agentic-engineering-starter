"""Rework: how many of the agent's own `make verify` runs exited non-zero, read from its trajectory.

Harbor writes the agent's trajectory as ATIF (`agent/trajectory.json`): steps with tool calls and the
observation for each call. Claude Code's Bash call carries `command`; Codex's `exec` call carries JavaScript in
`input` that runs one or more `tools.exec_command({cmd: "..."})`, and its result shows no exit code.
A shell call whose command runs `make verify` (or `make -C app verify`) counts when its result reports a non-zero
exit, or when make itself reports a failed target (`make: *** ... Error N`), which still shows when the call's own
exit is masked (`make verify || true`, `make verify | tail`) and is the only failure sign in a Codex result.
Limits: a run whose output is discarded (`make verify >/dev/null || true`) is not seen, and a call that runs
other commands after `make verify` is judged on the whole call's output.
None when the trial has no trajectory (e.g. the oracle agent).
"""
import json
import re
from pathlib import Path

VERIFY = re.compile(r"\bmake\b[^;&|\n]*\bverify\b")
NONZERO = re.compile(r"(exit code|exit status|exited with code)[:\s]*([1-9]\d*)", re.I)
MAKE_FAILED = re.compile(r"make(\[\d+\])?: \*\*\* .*Error \d+")
# The `cmd` of an exec_command({...}) call: a double-quoted string, or a template literal without ${...}.
CODEX_CMD = re.compile(r'exec_command\(\s*\{[^{}]*?\bcmd\s*:\s*("(?:[^"\\]|\\.)*"|`[^`$]*`)')


def codex_commands(script):
    commands = []
    for literal in CODEX_CMD.findall(script):
        if literal.startswith("`"):
            commands.append(literal[1:-1])
            continue
        try:
            commands.append(json.loads(literal))
        except ValueError:
            commands.append(literal[1:-1])
    return [c for c in commands if c]


def shell_commands(call):
    """The shell commands one tool call runs (several for a Codex script)."""
    args = call.get("arguments") or {}
    if isinstance(args, str):
        try:
            args = json.loads(args)
        except ValueError:
            return [args]
    if not isinstance(args, dict):
        return []
    command = args.get("command") or args.get("cmd")
    if isinstance(command, list):
        return [" ".join(map(str, command))]
    if command:
        return [command]
    return codex_commands(args.get("input") or "")


def shell_command(call):
    return "\n".join(shell_commands(call))


def failed(result):
    text = result if isinstance(result, str) else json.dumps(result)
    return bool(NONZERO.search(text) or MAKE_FAILED.search(text))


def observations(step):
    obs = step.get("observation") or {}
    return {r.get("source_call_id"): r.get("content") for r in obs.get("results") or []}


def rework_count(agent_dir):
    path = Path(agent_dir) / "trajectory.json"
    if not path.is_file():
        return None
    trajectory = json.loads(path.read_text(encoding="utf-8"))
    count = 0
    for step in trajectory.get("steps") or []:
        results = observations(step)
        for call in step.get("tool_calls") or []:
            if VERIFY.search(shell_command(call)) and failed(results.get(call.get("tool_call_id"), "")):
                count += 1
    return count
