"""Whole-tree leak check: every file in this repo is public.

A copy of the hub's check (agentic-engineering verify.py): each non-blank, non-comment line of the deny list
(DENY, default ~/.config/agentic-engineering/leak-words.txt; CI writes the LEAK_WORDS secret there) must not
appear in any file, ignoring case. Also refuses credential-shaped strings and absolute home paths, which run
results could carry. Without a deny list the word scan is skipped, unless REQUIRE_DENY=1 (CI).
"""
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_DENY = os.path.expanduser("~/.config/agentic-engineering/leak-words.txt")
SKIPPED_PARTS = {".git", "node_modules", ".jobs", "__pycache__", "coverage"}
SECRET = re.compile(r"sk-ant-[A-Za-z0-9_-]{8,}|sk-(proj|live|test)-[A-Za-z0-9_-]{8,}|gh[pousr]_[A-Za-z0-9]{20,}")
# Home directories: macOS capitalises the prefix; a Linux one is not part of a longer path (~pages/home/...).
HOME_PATH = re.compile(r"/Us" r"ers/[A-Za-z]|(?<![\w~])/ho" r"me/[A-Za-z]")


def deny_words(path):
    """Deny-list entries, lowercased. Entries holding a "/" are path fragments meant to catch home directories;
    this app's API routes (/api/users/...) would match them, so HOME_PATH covers them here instead."""
    lines = [ln.strip() for ln in Path(path).read_text(encoding="utf-8").splitlines()]
    return [(i, w.lower()) for i, w in enumerate(lines, 1) if w and not w.startswith("#") and "/" not in w]


def candidate_files(root):
    """What would be published: in a git checkout, tracked files plus untracked ones not ignored;
    elsewhere every file outside the skipped folders."""
    root = Path(root)
    if (root / ".git").exists():
        out = subprocess.run(["git", "-C", str(root), "ls-files", "-z", "--cached", "--others", "--exclude-standard"],
                             capture_output=True, check=True).stdout
        return sorted(root / p for p in out.decode("utf-8").split("\0") if p)
    return sorted(f for f in root.rglob("*") if not SKIPPED_PARTS.intersection(f.relative_to(root).parts))


def tree_files(root, skip=None):
    skip = Path(skip).resolve() if skip else None
    for f in candidate_files(root):
        if f.is_file() and f.resolve() != skip:
            yield f


def scan_file(f, rel, words):
    data = f.read_bytes()
    binary = b"\0" in data[:8192]
    # Binary files (fonts, images, bytecode) are read byte for byte, so a word in their metadata still matches.
    text = data.decode("latin-1") if binary else data.decode("utf-8", errors="replace")
    problems = [f"{rel} matches deny-list line {n}" for n, w in words if w in text.lower()]
    if SECRET.search(text):
        problems.append(f"{rel} holds a credential-shaped string")
    if HOME_PATH.search(text):
        problems.append(f"{rel} holds an absolute home path")
    return problems


def run(root=ROOT, deny=None, require_deny=None):
    deny = deny or os.environ.get("DENY", DEFAULT_DENY)
    if require_deny is None:
        require_deny = os.environ.get("REQUIRE_DENY") == "1"
    have_deny = Path(deny).is_file() and bool(deny_words(deny))
    if not have_deny and require_deny:
        print("FAIL leak check: REQUIRE_DENY=1 but the deny list is missing or empty")
        return 1
    words = deny_words(deny) if have_deny else []
    problems = []
    for f in tree_files(root, skip=deny if have_deny else None):
        problems += scan_file(f, f.relative_to(root).as_posix(), words)
    for p in problems:
        print("     " + p)
    label = "leak check" if have_deny else "leak check (secrets and paths only; no deny list)"
    print(("FAIL " if problems else "ok   ") + label)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(run())
