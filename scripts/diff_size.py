"""Score runs by diff size: lines changed and files touched in each trial's artifacts/change.patch.

Usage: python3 scripts/diff_size.py --baseline <job dir>... --with <job dir>... [--out <file.json>]

Only the tasks of the "with" arm are compared. A task shrinks when the with arm's median lines changed is below the
baseline's. "Test" lines are those in test files, and are part of the total.
"""
import argparse
import json
import re
import sys
from pathlib import Path
from statistics import median

TEST_FILE = re.compile(r"(_test\.go|\.(test|spec)\.[jt]sx?)$")


def patch_size(text):
    """{"files", "lines", "test_lines"} of a git patch; a line is one added or one deleted line."""
    files = lines = test_lines = 0
    in_hunk = in_test = False
    for line in text.split("\n"):
        if line.startswith("diff --git "):
            files += 1
            in_hunk = False
            in_test = bool(TEST_FILE.search(line))
        elif line.startswith("@@"):
            in_hunk = True
        elif in_hunk and line.startswith(("+", "-")):
            lines += 1
            test_lines += in_test
    return {"files": files, "lines": lines, "test_lines": test_lines}


def arm(job_dirs):
    """{task: [run, ...]} with each run's diff size and reward; a run with no patch is an error, not a zero."""
    tasks = {}
    for job in job_dirs:
        for result in sorted(Path(job).glob("*/result.json")):
            data = json.loads(result.read_text(encoding="utf-8"))
            patch = result.parent / "artifacts" / "change.patch"
            if not patch.is_file():
                raise SystemExit(f"no patch for {result.parent.name}")
            reward = ((data.get("verifier_result") or {}).get("rewards") or {}).get("reward")
            run = {**patch_size(patch.read_text(encoding="utf-8", errors="replace")), "reward": reward}
            tasks.setdefault(data["task_name"].split("/")[-1], []).append(run)
    return tasks


def compare(baseline, with_arm):
    out = {}
    for task, runs in sorted(with_arm.items()):
        if task not in baseline:
            raise SystemExit(f"no baseline run of {task}")
        row = {}
        for name, rs in (("without", baseline[task]), ("with", runs)):
            row[name] = {k: median(r[k] for r in rs) for k in ("lines", "files", "test_lines")}
            row[name]["passed"] = sum((r["reward"] or 0) >= 1.0 for r in rs)
            row[name]["runs"] = len(rs)
            row[name]["lines_range"] = [min(r["lines"] for r in rs), max(r["lines"] for r in rs)]
        row["shrank"] = row["with"]["lines"] < row["without"]["lines"]
        out[task] = row
    return out


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--baseline", nargs="+", required=True)
    ap.add_argument("--with", nargs="+", required=True, dest="with_dirs")
    ap.add_argument("--out")
    args = ap.parse_args(argv)
    tasks = compare(arm(args.baseline), arm(args.with_dirs))
    if not tasks:
        raise SystemExit("no runs in the with arm")
    for task, row in tasks.items():
        a, b = row["without"], row["with"]
        print(f"{task}: lines {a['lines']} {a['lines_range']} -> {b['lines']} (test {a['test_lines']} -> "
              f"{b['test_lines']}), files {a['files']} -> {b['files']}, passed {a['passed']}/{a['runs']} -> "
              f"{b['passed']}/{b['runs']}")
    print(f"shrank: {sum(r['shrank'] for r in tasks.values())} of {len(tasks)}")
    if args.out:
        Path(args.out).write_text(json.dumps({"tasks": tasks}, indent=1) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
