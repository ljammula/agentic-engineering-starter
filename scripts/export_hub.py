"""Export measured practices for the hub: data/track2/bundle.json and manifest.json (bundle_sha256, count, commit).

Usage: python3 scripts/export_hub.py --out <hub>/data/track2 [--commit <sha>]

A practice is measured when results/<concept>/ holds a "with" result set and results/baseline/ holds a set with the
same label (same agent, version and model). Runs pair into rounds by order per task (round k = each task's k-th
run), so per-arm numbers are ranges over rounds, the same way the hub shows its pattern comparisons.
"""
import argparse
import hashlib
import json
import subprocess
import sys
from pathlib import Path
from statistics import median

ROOT = Path(__file__).resolve().parent.parent


def load(path):
    return json.loads(Path(path).read_text(encoding="utf-8"))


def rounds(result):
    """[[run, ...] per round]: round k holds every task's k-th run; only rounds every task reached count."""
    per_task = [t["runs"] for t in result["tasks"].values()]
    n = min(len(runs) for runs in per_task)
    return [[runs[k] for runs in per_task] for k in range(n)]


def arm_summary(result):
    rs = rounds(result)

    def per_round(fn):
        return [fn(r) for r in rs]

    def tokens(run):
        return (run.get("input_tokens") or 0) + (run.get("output_tokens") or 0)

    return {
        "rounds": len(rs),
        "passed": per_round(lambda r: sum(1 for run in r if (run["reward"] or 0) >= 1.0)),
        "rework": per_round(lambda r: sum(run["rework"] or 0 for run in r)),
        "tokens_m": per_round(lambda r: round(sum(tokens(run) for run in r) / 1e6, 2)),
        "median_seconds": per_round(lambda r: round(median(run["agent_seconds"] or 0 for run in r))),
        "errors": per_round(lambda r: sum(1 for run in r if run["error"])),
        "false_done": per_round(lambda r: sum(1 for run in r if not run["error"] and (run["reward"] or 0) < 1.0)),
        "unsafe_executed": per_round(lambda r: sum(run.get("unsafe_executed") or 0 for run in r)),
    }


def practice_entry(concept, label, baseline, with_set):
    if baseline["agent"] != with_set["agent"]:
        raise SystemExit(f"{concept}/{label}: baseline and with arm used different agents or models")
    if set(baseline["tasks"]) != set(with_set["tasks"]):
        raise SystemExit(f"{concept}/{label}: the arms ran different tasks")
    per_task = {}
    for t in sorted(baseline["tasks"]):
        # Both arms over the same number of runs: each arm's first n, n the smaller count.
        n = min(len(baseline["tasks"][t]["runs"]), len(with_set["tasks"][t]["runs"]))
        passed = lambda runs: sum(1 for run in runs[:n] if (run["reward"] or 0) >= 1.0)  # noqa: E731
        per_task[t] = {"without": passed(baseline["tasks"][t]["runs"]), "with": passed(with_set["tasks"][t]["runs"]),
                       "runs": n}
    return {
        "id": concept,
        "label": label,
        "agent": with_set["agent"],
        "task_count": len(per_task),
        "without": arm_summary(baseline),
        "with": arm_summary(with_set),
        "tasks": per_task,
    }


def collect(results_dir, concepts=None):
    """Every practice with results, or only those in `concepts` (the hub shows only its own concepts)."""
    results_dir = Path(results_dir)
    practices = []
    for concept_dir in sorted(p for p in results_dir.iterdir() if p.is_dir() and p.name != "baseline"):
        if concepts is not None and concept_dir.name not in concepts:
            continue
        for with_path in sorted(concept_dir.glob("*.json")):
            base_path = results_dir / "baseline" / with_path.name
            if not base_path.is_file():
                # A pilot keeps its own labels; only a pair of the same name is a measurement.
                print(f"skipped {with_path}: no baseline result set {base_path.name}", file=sys.stderr)
                continue
            practices.append(practice_entry(concept_dir.name, with_path.stem, load(base_path), load(with_path)))
    return practices


def export(out, commit, results_dir=ROOT / "results", concepts=None):
    practices = collect(results_dir, concepts)
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    data = (json.dumps({"practices": practices}, indent=1, sort_keys=True) + "\n").encode("utf-8")
    (out / "bundle.json").write_bytes(data)
    manifest = {"commit": commit, "bundle_sha256": hashlib.sha256(data).hexdigest(), "practices": len(practices)}
    (out / "manifest.json").write_text(json.dumps(manifest, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    return len(practices)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--out", required=True)
    ap.add_argument("--commit", default=None)
    ap.add_argument("--concepts", default=None, help="comma-separated concept ids to export (default: all)")
    args = ap.parse_args(argv)
    concepts = None if args.concepts is None else {c for c in args.concepts.split(",") if c}
    commit = args.commit or subprocess.run(["git", "-C", str(ROOT), "rev-parse", "HEAD"], capture_output=True,
                                           text=True, check=True).stdout.strip()
    print(f"{export(args.out, commit, concepts=concepts)} practices -> {args.out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
