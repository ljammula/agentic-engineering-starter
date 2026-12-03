"""Exit 1 when a directory holds any secret from a Codex auth.json, or a refresh-token- or JWT-shaped string.

Usage: python3 scripts/secret_scan.py <auth.json> <dir>
Secrets are the credential values under the file's `tokens` key (`*_token`); account ids are not secrets (Codex
writes them into its own session logs). Never prints a secret.
"""
import json
import os
import re
import sys
from pathlib import Path

SHAPED = re.compile(rb"refresh_token|eyJhbGciOi")
SKIP = {"node_modules"}


def secrets(auth_file):
    tokens = json.loads(Path(auth_file).read_text(encoding="utf-8")).get("tokens") or {}
    return [v.encode() for k, v in tokens.items() if k.endswith("_token") and isinstance(v, str) and len(v) >= 20]


def found(root, needles):
    for folder, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if d not in SKIP]
        for name in files:
            data = Path(folder, name).read_bytes()
            if SHAPED.search(data) or any(n in data for n in needles):
                return Path(folder, name)
    return None


def main(argv):
    hit = found(argv[2], secrets(argv[1]))
    if hit:
        print(f"login material in {hit}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
