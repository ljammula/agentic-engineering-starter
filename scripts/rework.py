"""Rework: how many of the agent's own `make verify` runs exited non-zero, read from its trajectory.

Harbor writes the agent's trajectory as ATIF (`agent/trajectory.json`): steps with tool calls and the
observation for each call. A shell call whose command runs `make verify` (or `make -C app verify`) counts
when its result reports a non-zero exit, or when make itself reports a failed target (`make: *** ... Error N`),
which still shows when the call's own exit is masked (`make verify || true`, `make verify | tail`).
None when the trial has no trajectory (e.g. the oracle agent).
"""
import json
import re
from pathlib import Path

VERIFY = re.compile(r"\bmake\b[^;&|\n]*\bverify\b")
NONZERO = re.compile(r"(exit code|exit status|exited with code)[:\s]*([1-9]\d*)", re.I)
MAKE_FAILED = re.compile(r"make(\[\d+\])?: \*\*\* .*Error \d+")


def shell_command(call):
    args = call.get("arguments") or {}
    if isinstance(args, str):
        try:
            args = json.loads(args)
        except ValueError:
            return args
    return args.get("command") or args.get("cmd") or ""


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
