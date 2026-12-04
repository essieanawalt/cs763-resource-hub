#!/usr/bin/env bash
# Tool: Claude Code (Claude Opus 5.5)
# Language stack: Bash + Python 3 (standard library only)
# Prompt Summary: "PA4 scan runs: replace every bearer token and JWT-shaped string in a run folder with [REDACTED: token], check none are left and report the count"
# AI Contribution: Whole file: token patterns, in-place replacement over every file in the folder, recheck and count (~100%)
# Human Modifications: None yet
# Verification: Run on Z1-naive-zap and S1-naive-schemathesis (naive build, no tokens expected); not yet run on a folder that holds real tokens
# Confidence: Medium
#
# Usage: mask-tokens.sh <run-folder>
# Patterns (bytes, so binary-safe):
#   JWT:    eyJ<base64url>.eyJ<base64url>.<base64url>   (any three-part token whose header starts eyJ)
#   Bearer: "Bearer <token>" with a token of 16+ characters  -> "Bearer [REDACTED: token]"
# If SECURE_SCAN_TOKEN or SECURE_TICKET_TOKEN is set, their exact values are also replaced and
# checked for (the values are never printed). Exit 1 if anything token-shaped is left.

set -euo pipefail
[ "$#" -eq 1 ] && [ -d "$1" ] || { echo "usage: $0 <run-folder>" >&2; exit 2; }

python3 - "$1" <<'PY'
import os, re, sys

root = sys.argv[1]
RED = b"[REDACTED: token]"
JWT = re.compile(rb"eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]*")
BEARER = re.compile(rb"(?i)(bearer\s+)(?!\[REDACTED)([A-Za-z0-9\-._~+/]{16,}=*)")
literals = [os.environ[n].encode() for n in ("SECURE_SCAN_TOKEN", "SECURE_TICKET_TOKEN") if os.environ.get(n)]

def scrub(data):
    n = 0
    for lit in literals:
        c = data.count(lit); n += c
        data = data.replace(lit, RED)
    data, c = JWT.subn(RED, data); n += c
    data, c = BEARER.subn(lambda m: m.group(1) + RED, data); n += c
    return data, n

def left(data):
    return len(JWT.findall(data)) + len(BEARER.findall(data)) + sum(data.count(l) for l in literals)

total, files = 0, 0
for d, _, names in os.walk(root):
    for name in names:
        p = os.path.join(d, name)
        if os.path.islink(p):
            continue
        with open(p, "rb") as f:
            data = f.read()
        new, n = scrub(data)
        if n:
            with open(p, "wb") as f:
                f.write(new)
            total += n; files += 1
            print("  %s: %d replaced" % (os.path.relpath(p, root), n))

remaining = 0
for d, _, names in os.walk(root):
    for name in names:
        p = os.path.join(d, name)
        if not os.path.islink(p):
            with open(p, "rb") as f:
                r = left(f.read())
            if r:
                remaining += r
                print("  STILL PRESENT: %s (%d)" % (os.path.relpath(p, root), r))

print("mask-tokens: %d replaced in %d files; %d left" % (total, files, remaining))
sys.exit(1 if remaining else 0)
PY
