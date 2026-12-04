"""Exit 1 when a directory holds any secret from a Codex auth.json, a refresh token's key, or an OpenAI-issued JWT.

Usage: python3 scripts/secret_scan.py <auth.json> <dir>
Secrets are the credential values under the file's `tokens` key (`*_token`); account ids are not secrets (Codex
writes them into its own session logs). A JWT counts when its issuer is OpenAI or its payload does not decode; the
app's own session JWTs, which an agent sees when it calls the API, do not. File and folder names are scanned as well
as contents (regular files only; symlinks are not followed). Never prints a secret: a hit names only the scanned directory.
"""
import base64
import binascii
import json
import os
import re
import stat
import sys
from pathlib import Path

REFRESH = re.compile(rb"refresh_token")
JWT = re.compile(rb"eyJhbGciOi[A-Za-z0-9_-]*(?:\.([A-Za-z0-9_-]*))?")
SKIP = {"node_modules"}


def secrets(auth_file):
    tokens = json.loads(Path(auth_file).read_text(encoding="utf-8")).get("tokens") or {}
    return [v.encode() for k, v in tokens.items() if k.endswith("_token") and isinstance(v, str) and len(v) >= 20]


def openai_jwt(data):
    for m in JWT.finditer(data):
        if m.group(1) is None:  # a header with no payload after it (wrapped or cut off): fail closed
            return True
        payload = m.group(1) + b"=" * (-len(m.group(1)) % 4)
        try:
            claims = json.loads(base64.urlsafe_b64decode(payload))
        except (binascii.Error, ValueError, RecursionError):
            return True
        if not isinstance(claims, dict) or "openai" in str(claims.get("iss", "")):
            return True
    return False


def secret_in(data, needles):
    return bool(REFRESH.search(data) or openai_jwt(data) or any(n in data for n in needles))


def found(root, needles):
    for folder, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if d not in SKIP]
        for name in dirs + files:
            if secret_in(os.fsencode(name), needles):
                return True
        for name in files:
            if file_has_secret(Path(folder, name), needles):
                return True
    return False


def file_has_secret(path, needles):
    """Regular files only (a symlink or FIFO is never followed or opened); an unreadable file counts as a hit."""
    try:
        if not stat.S_ISREG(os.lstat(path).st_mode):
            return False
        return secret_in(path.read_bytes(), needles)
    except OSError:
        return True


def main(argv):
    if found(argv[2], secrets(argv[1])):
        print(f"login material under {argv[2]}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
