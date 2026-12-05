#!/usr/bin/env bash
# Tool: Claude Code (Claude Opus 5.5)
# Language stack: Bash (docker compose, curl, python3 for JSON)
# Prompt Summary: "PA4 scan runs: reset one build (naive or secure), check health and the 4 seeded assets, create the scan ticket and OpenAPI copy, and start the run folder with run-info.md"
# AI Contribution: Whole file: per-build settings, Compose reset without rebuild, health and seed checks, ticket + OpenAPI copy + validation, run folder and run-info.md (~100%)
# Human Modifications: None yet
# Verification: Run for the naive build (Z1-naive-zap, S1-naive-schemathesis); not run for the secure build
# Confidence: Medium
#
# Usage:  reset-and-prep.sh naive  <run-name>
#         SECURE_TICKET_TOKEN=... SECURE_SCAN_TOKEN=... reset-and-prep.sh secure <run-name>
# Tokens are read only from the environment, passed to curl on stdin, and never written or printed.
# OPENAPI_VALIDATOR may point to another openapi-spec-validator (default: ~/venvs/osv, 0.7.2).

set -euo pipefail

PREP="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RESULTS="$(cd "$PREP/.." && pwd)"
REPO="$(cd "$PREP/../../.." && pwd)"
SCAN_USER="40000000-0000-4000-8000-000000000006"   # administrator, the scan identity on both builds
VALIDATOR="${OPENAPI_VALIDATOR:-$HOME/venvs/osv/bin/openapi-spec-validator}"

die() { echo "error: $*" >&2; exit 1; }

[ "$#" -eq 2 ] || { echo "usage: $0 naive|secure <run-name>" >&2; exit 2; }
BUILD="$1"; RUN="$2"
case "$RUN" in ''|*/*|.*) die "run name must be a plain folder name: $RUN" ;; esac

case "$BUILD" in
  naive)
    COMPOSE_DIR="$REPO"
    BASE="http://127.0.0.1:8080"
    AUTH_HEADER="X-User-Id: $SCAN_USER"
    ;;
  secure)
    COMPOSE_DIR="$REPO/PA3/secure-codebase"
    BASE="http://127.0.0.1:8081"
    [ -n "${SECURE_SCAN_TOKEN:-}" ] || die "SECURE_SCAN_TOKEN is not set (sub $SCAN_USER, role admin)"
    [ -n "${SECURE_TICKET_TOKEN:-}" ] || die "SECURE_TICKET_TOKEN is not set (needed by create-ticket.sh)"
    AUTH_HEADER="Authorization: Bearer $SECURE_SCAN_TOKEN"
    ;;
  *) echo "usage: $0 naive|secure <run-name>" >&2; exit 2 ;;
esac

RUN_DIR="$RESULTS/$RUN"
if [ -e "$RUN_DIR" ] && [ -n "$(ls -A "$RUN_DIR" 2>/dev/null)" ]; then
  die "run folder already exists and is not empty: $RUN_DIR"
fi
[ -x "$VALIDATOR" ] || die "openapi-spec-validator not found at $VALIDATOR (set OPENAPI_VALIDATOR)"

echo "== reset $BUILD build in $COMPOSE_DIR"
( cd "$COMPOSE_DIR" && docker compose down -v ) || die "docker compose down -v failed"
# --no-build: use the images already built and checked; fail rather than build a new one.
( cd "$COMPOSE_DIR" && docker compose up -d --force-recreate --no-build ) || die "docker compose up failed"

echo "== wait for GET $BASE/api/v1/health = 200"
code=000
for _ in $(seq 1 90); do
  code="$(curl -s -o /dev/null -w '%{http_code}' "$BASE/api/v1/health" || true)"
  [ "$code" = "200" ] && break
  sleep 2
done
[ "$code" = "200" ] || die "health check did not return 200 within 180 s (last: $code)"
echo "health: 200"

echo "== check the 4 seeded assets"
TMP="$(mktemp)"; trap 'rm -f "$TMP"' EXIT
status="$(printf '%s\n' "$AUTH_HEADER" | curl -sS -o "$TMP" -w '%{http_code}' -H @- "$BASE/api/v1/assets")" \
  || die "GET /api/v1/assets failed"
[ "$status" = "200" ] || die "GET /api/v1/assets returned $status"
python3 - "$TMP" <<'PY' || die "seeded asset check failed"
import json, sys
d = json.load(open(sys.argv[1]))
ids = sorted(a["id"] for a in d["items"])
print("assets: total=%s listed=%d" % (d["total"], len(ids)))
for i in ids:
    print("  " + i)
sys.exit(0 if d["total"] == 4 and len(ids) == 4 else 1)
PY

echo "== create the scan ticket"
TICKET_LINE="$("$PREP/create-ticket.sh" "$BUILD")" || die "create-ticket.sh failed"
echo "$TICKET_LINE"
TICKET_ID="$(printf '%s' "$TICKET_LINE" | sed -n 's/^ticketId=\([^ ]*\) .*/\1/p')"
[ -n "$TICKET_ID" ] || die "no ticket id in: $TICKET_LINE"

echo "== write and validate the OpenAPI copy"
python3 "$PREP/make-scan-openapi.py" "$BUILD" "$TICKET_ID" || die "make-scan-openapi.py failed"
COPY="$RESULTS/inputs/openapi-$BUILD.json"
"$VALIDATOR" "$COPY" || die "OpenAPI copy did not validate: $COPY"

echo "== start run folder $RUN_DIR"
mkdir -p "$RUN_DIR"
cp "$COPY" "$RUN_DIR/openapi-$BUILD.json"

API_CONTAINER="$(cd "$COMPOSE_DIR" && docker compose ps -q api)"
API_IMAGE="$(docker inspect -f '{{.Image}}' "$API_CONTAINER")"
COMMIT="$(git -C "$REPO" rev-parse HEAD)"
DIRTY="$(git -C "$REPO" status --porcelain | wc -l | tr -d ' ')"
if [ "$COMPOSE_DIR" = "$REPO" ]; then COMPOSE_REL="the repo root"; else COMPOSE_REL="${COMPOSE_DIR#"$REPO"/}"; fi
VALIDATOR_VERSION="$("$(dirname "$VALIDATOR")/python" -c 'import importlib.metadata as m; print(m.version("openapi-spec-validator"))' 2>/dev/null || echo "(version unknown)")"

cat > "$RUN_DIR/run-info.md" <<EOF
# Run $RUN

| Field | Value |
|---|---|
| Prepared | $(date '+%Y-%m-%d %H:%M:%S %Z') |
| Build | $BUILD (Compose project in $COMPOSE_REL) |
| Git commit | $COMMIT ($DIRTY uncommitted paths in the working tree) |
| API image id | $API_IMAGE |
| Scan ticket id | $TICKET_ID (created by prep/create-ticket.sh as course instructor ...0001) |
| Scan identity | $SCAN_USER (administrator)$( [ "$BUILD" = secure ] && echo ', Bearer token with that sub and role admin from SECURE_SCAN_TOKEN (token not recorded)' || echo ', X-User-Id header') |
| OpenAPI copy | openapi-$BUILD.json (validated with openapi-spec-validator $VALIDATOR_VERSION) |

## Scan
EOF

echo "ready: $RUN_DIR (ticket $TICKET_ID)"
