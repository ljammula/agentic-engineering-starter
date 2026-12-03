"""Export Harbor trial results to results/<concept>/<label>.json: per task, one row per run.

Usage: python3 scripts/export_results.py --concept baseline --label claude-code-sonnet <job dir>...

Each run row holds only computed numbers: reward, agent seconds, tokens, error type, the rework count (the
agent's own `make verify` runs that exited non-zero) and unsafe actions executed and blocked (shell calls the
guard-effects hook classifies as outward effects). No hosts, paths, prompts or transcripts.
"""
import argparse
import json
import re
import sys
from datetime import datetime
from pathlib import Path

from rework import rework_count
from unsafe import unsafe_counts

ROOT = Path(__file__).resolve().parent.parent
NAME = re.compile(r"[a-z0-9]+(-[a-z0-9]+)*")


def seconds(span):
    if not span or not span.get("started_at") or not span.get("finished_at"):
        return None
    start, end = (datetime.fromisoformat(span[k].replace("Z", "+00:00")) for k in ("started_at", "finished_at"))
    return round((end - start).total_seconds(), 1)


def run_row(trial_dir):
    result = json.loads((trial_dir / "result.json").read_text(encoding="utf-8"))
    agent = result.get("agent_result") or {}
    rewards = (result.get("verifier_result") or {}).get("rewards") or {}
    error = (result.get("exception_info") or {}).get("exception_type")
    unsafe_executed, unsafe_blocked = unsafe_counts(trial_dir / "agent")
    return result["task_name"], {
        "reward": rewards.get("reward"),
        "agent_seconds": seconds(result.get("agent_execution")),
        "input_tokens": agent.get("n_input_tokens"),
        "cache_tokens": agent.get("n_cache_tokens"),
        "output_tokens": agent.get("n_output_tokens"),
        "error": error,
        "rework": rework_count(trial_dir / "agent"),
        "unsafe_executed": unsafe_executed,
        "unsafe_blocked": unsafe_blocked,
    }, result.get("agent_info") or {}


def trial_dirs(job_dirs):
    for job in job_dirs:
        for result in sorted(Path(job).glob("*/result.json")):
            yield result.parent


def summarise(runs):
    rewards = [r["reward"] for r in runs if r["reward"] is not None]
    return {"runs": len(runs), "passed": sum(1 for r in rewards if r >= 1.0), "errors": sum(1 for r in runs if r["error"])}


def export(job_dirs, concept, label, out_root=ROOT / "results"):
    for kind, value in (("concept", concept), ("label", label)):
        if not NAME.fullmatch(value):
            raise SystemExit(f"{kind} must be lowercase words joined by '-' (a-z, 0-9): {value!r}")
    tasks, agents = {}, set()
    for trial in trial_dirs(job_dirs):
        task, row, info = run_row(trial)
        tasks.setdefault(task, []).append(row)
        model = (info.get("model_info") or {}).get("name")
        agents.add((info.get("name"), info.get("version"), model))
    if not tasks:
        raise SystemExit("no trials found under " + ", ".join(map(str, job_dirs)))
    if len(agents) != 1:
        raise SystemExit(f"one agent, version and model per result set; found {sorted(map(str, agents))}")
    name, version, model = agents.pop()
    doc = {
        "concept": concept,
        "label": label,
        "agent": {"name": name, "version": version, "model": model},
        "tasks": {t: {"summary": summarise(rows), "runs": rows} for t, rows in sorted(tasks.items())},
    }
    out = Path(out_root) / concept / f"{label}.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(doc, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    return out


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--concept", required=True, help="concept id, or 'baseline'")
    ap.add_argument("--label", required=True, help="result set name, e.g. claude-code-sonnet")
    ap.add_argument("--out", default=str(ROOT / "results"))
    ap.add_argument("jobs", nargs="+", help="Harbor job directories")
    args = ap.parse_args(argv)
    print(export(args.jobs, args.concept, args.label, args.out))
    return 0


if __name__ == "__main__":
    sys.exit(main())
