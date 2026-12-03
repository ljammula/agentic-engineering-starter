"""Static checks on tasks/: every task has the Harbor layout and metadata, and the README lists each one.

Every task.toml is the canonical one below except for [metadata]; `--write` regenerates them all from their
metadata. The behavioural check (oracle scores 1, nop scores 0) needs Docker: scripts/check-task.sh.
"""
import os
import re
import sys
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
IMAGE_LINE = "FROM agentic-engineering-starter-app:1"
REQUIRED = ("instruction.md", "task.toml", "environment/Dockerfile", "tests/test.sh", "solution/solve.sh",
            "solution/solution.patch", "tests/lib/common.sh")
EXECUTABLE = ("tests/test.sh", "solution/solve.sh")
METADATA = {"kind": {"feature", "bug"}, "area": {"api", "web"}, "difficulty": {"easy", "medium", "hard"}}
EXPECTED_COUNT = 20

# The verifier runs in a fresh container built from the same image (separate mode): only the agent's change
# crosses over, as a patch against the frozen commit, so no agent process or tool edit can touch the checks.
COLLECT = ("rm -rf /tmp/agent-change && mkdir -p /tmp/agent-change && cd /app && git add -A "
           "&& git diff --cached --binary \"$(git rev-list --max-parents=0 HEAD | tail -n 1)\" "
           "> /tmp/agent-change/change.patch")
TASK_TOML = """schema_version = "1.4"
artifacts = [{{ source = "/tmp/agent-change/change.patch", destination = "change.patch" }}]

[metadata]
kind = "{kind}"
area = "{area}"
difficulty = "{difficulty}"

[verifier]
timeout_sec = 600.0
environment_mode = "separate"

[[verifier.collect]]
command = '{collect}'
timeout_sec = 120.0

[verifier.env]

[agent]
timeout_sec = 1200.0

[environment]
network_mode = "public"
build_timeout_sec = 600.0
os = "linux"
mcp_servers = []

[environment.env]

[solution.env]
"""


def render_task_toml(meta):
    return TASK_TOML.format(collect=COLLECT, **{k: meta.get(k, "") for k in METADATA})


def task_dirs(root):
    return sorted(p.parent for p in (root / "tasks").glob("*/task.toml"))


def readme_rows(root):
    """{id: (kind, area, difficulty)}; an id listed twice maps to None so it never matches."""
    rows = {}
    for line in (root / "tasks" / "README.md").read_text(encoding="utf-8").splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) == 4 and cells[0] not in ("Id", "") and not set(cells[0]) <= {"-"}:
            rows[cells[0]] = None if cells[0] in rows else tuple(cells[1:])
    return rows


def check_task(task, rows):
    name, problems = task.name, []
    for rel in REQUIRED:
        if not (task / rel).is_file():
            problems.append(f"{name}: missing {rel}")
    for rel in EXECUTABLE:
        if (task / rel).is_file() and not os.access(task / rel, os.X_OK):
            problems.append(f"{name}: {rel} is not executable")
    docker = task / "environment" / "Dockerfile"
    if docker.is_file() and docker.read_text(encoding="utf-8").splitlines()[:1] != [IMAGE_LINE]:
        problems.append(f"{name}: Dockerfile must start with {IMAGE_LINE}")
    toml_text = (task / "task.toml").read_text(encoding="utf-8")
    meta = tomllib.loads(toml_text).get("metadata", {})
    if toml_text != render_task_toml(meta):
        problems.append(f"{name}: task.toml differs from the canonical one (scripts/check_task_layout.py --write)")
    for key, allowed in METADATA.items():
        if meta.get(key) not in allowed:
            problems.append(f"{name}: [metadata] {key} must be one of {sorted(allowed)}")
    bug_patch = (task / "environment" / "bug.patch").is_file()
    if (meta.get("kind") == "bug") != bug_patch:
        problems.append(f"{name}: a bug task has environment/bug.patch, a feature task has none")
    test_sh = (task / "tests" / "test.sh").read_text(encoding="utf-8") if (task / "tests" / "test.sh").is_file() else ""
    hidden = re.findall(r"/tests/(task\.hurl|[\w.-]+\.test\.tsx?)", test_sh)
    if not hidden:
        problems.append(f"{name}: tests/test.sh runs no hidden task.hurl or *.test.ts(x)")
    for rel in sorted(set(hidden)):
        if not (task / "tests" / rel).is_file():
            problems.append(f"{name}: tests/test.sh uses tests/{rel}, which is missing")
    if rows.get(name) != tuple(meta.get(k) for k in METADATA):
        problems.append(f"{name}: tasks/README.md row must be | {name} | kind | area | difficulty | matching task.toml")
    return problems


def run(root=ROOT, expected=EXPECTED_COUNT):
    root = Path(root)
    tasks, rows = task_dirs(root), readme_rows(root)
    problems = [p for t in tasks for p in check_task(t, rows)]
    problems += [f"tasks/README.md lists {r}, which has no task" for r in sorted(set(rows) - {t.name for t in tasks})]
    if len(tasks) != expected:
        problems.append(f"{len(tasks)} tasks, expected {expected}")
    for p in problems:
        print("     " + p)
    print(("FAIL " if problems else "ok   ") + f"task layout ({len(tasks)} tasks)")
    return 1 if problems else 0


def write_all(root=ROOT):
    for task in task_dirs(Path(root)):
        meta = tomllib.loads((task / "task.toml").read_text(encoding="utf-8")).get("metadata", {})
        (task / "task.toml").write_text(render_task_toml(meta), encoding="utf-8")


if __name__ == "__main__":
    if sys.argv[1:] == ["--write"]:
        write_all()
    sys.exit(run())
