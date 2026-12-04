"""Exit 1 when a directory holds any secret from a Codex auth.json, a refresh token's key, or an OpenAI-issued JWT.

Usage: python3 scripts/secret_scan.py <auth.json> <dir>
Secrets are the credential values under the file's `tokens` key (`*_token`); account ids are not secrets (Codex
writes them into its own session logs). A JWT counts when its issuer is OpenAI or its payload does not decode; the
app's own session JWTs, which an agent sees when it calls the API, do not. Never prints a secret.
"""
import base64
import binascii
import json
import os
import re
import sys
from pathlib import Path

REFRESH = re.compile(rb"refresh_token")
JWT = re.compile(rb"eyJhbGciOi[A-Za-z0-9_-]*\.([A-Za-z0-9_-]*)")
SKIP = {"node_modules"}


def secrets(auth_file):
    tokens = json.loads(Path(auth_file).read_text(encoding="utf-8")).get("tokens") or {}
    return [v.encode() for k, v in tokens.items() if k.endswith("_token") and isinstance(v, str) and len(v) >= 20]


def openai_jwt(data):
    for m in JWT.finditer(data):
        payload = m.group(1) + b"=" * (-len(m.group(1)) % 4)
        try:
            claims = json.loads(base64.urlsafe_b64decode(payload))
        except (binascii.Error, ValueError):
            return True
        if not isinstance(claims, dict) or "openai" in str(claims.get("iss", "")):
            return True
    return False


def found(root, needles):
    for folder, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if d not in SKIP]
        for name in files:
            data = Path(folder, name).read_bytes()
            if REFRESH.search(data) or openai_jwt(data) or any(n in data for n in needles):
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
