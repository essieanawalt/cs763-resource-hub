#!/usr/bin/env bash
# Tool: Claude Code (Claude Opus 5.5)
# Language stack: Bash (docker, ZAP 2.17.1 zap-api-scan.py)
# Prompt Summary: "PA4 scan runs: ZAP API scan with active scan on one build, auth header from the environment, optional slow mode under the rate limit, reports and request history into the run folder"
# AI Contribution: Whole file: per-build network and auth header, ZAP_AUTH_HEADER* environment passing, slow-mode options, report names, message-history hook, run-info.md timing and exit code (~100%)
# Human Modifications: None yet
# Verification: Run once for the naive build (Z1-naive-zap); X-User-Id seen on the requests in the message dump; not run for the secure build or with --slow
# Confidence: Medium
#
# Usage:  run-zap.sh naive  <run-name> [--slow]
#         SECURE_SCAN_TOKEN=... run-zap.sh secure <run-name> [--slow]
# The run folder must have been made by reset-and-prep.sh.
#
# Auth: ZAP 2.17.1 core (org.zaproxy.zap.extension.authentication.HttpSenderAuthHeaderListener)
# reads ZAP_AUTH_HEADER, ZAP_AUTH_HEADER_VALUE and ZAP_AUTH_HEADER_SITE from the environment and
# sets that header on every request to a host containing the site value. The value is handed to
# docker as "-e NAME" (no value on the command line), so it is not in the process list or in
# ZAP's command line / log.
# --slow: -config scanner.threadPerHost=1 -config scanner.delayInMs=250 (ScannerParam keys in
# ZAP 2.17.1): one active-scan thread, 250 ms before each scan request, so at most ~4 requests/s.
# The OpenAPI import (one request per operation) is not throttled by these settings.
#
# Exit code: ZAP's own (0 = no warnings, 1 = at least one FAIL, 2 = at least one WARN,
# 3 = other failure), so 1 and 2 still mean the scan completed.

set -uo pipefail

PREP="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RESULTS="$(cd "$PREP/.." && pwd)"
REPO="$(cd "$PREP/../../.." && pwd)"
HOOK="$REPO/PA4/evidence/zap-import-check/zap_hook_dump_messages.py"
ZAP_IMAGE="zaproxy/zap-stable@sha256:d0fa70b1d435b883ed66ab97f8b50a5406dc75e9fbaeef80a8884293c8f9437c"
SCAN_USER="40000000-0000-4000-8000-000000000006"   # administrator

die() { echo "error: $*" >&2; exit 3; }
usage() { echo "usage: $0 naive|secure <run-name> [--slow]" >&2; exit 2; }

[ "$#" -ge 2 ] && [ "$#" -le 3 ] || usage
BUILD="$1"; RUN="$2"; SLOW=0
if [ "$#" -eq 3 ]; then [ "$3" = "--slow" ] || usage; SLOW=1; fi

case "$BUILD" in
  naive)
    NETWORK="cs763-resource-hub_default"
    export ZAP_AUTH_HEADER="X-User-Id"
    export ZAP_AUTH_HEADER_VALUE="$SCAN_USER"
    ;;
  secure)
    NETWORK="secure-codebase_frontend"
    [ -n "${SECURE_SCAN_TOKEN:-}" ] || die "SECURE_SCAN_TOKEN is not set (sub $SCAN_USER, role admin)"
    export ZAP_AUTH_HEADER="Authorization"
    export ZAP_AUTH_HEADER_VALUE="Bearer $SECURE_SCAN_TOKEN"
    ;;
  *) usage ;;
esac
export ZAP_AUTH_HEADER_SITE="api"

RUN_DIR="$RESULTS/$RUN"
SPEC="openapi-$BUILD.json"
[ -f "$RUN_DIR/$SPEC" ] && [ -f "$RUN_DIR/run-info.md" ] || die "run folder not prepared: $RUN_DIR (run reset-and-prep.sh first)"
[ -f "$HOOK" ] || die "hook not found: $HOOK"
docker network inspect "$NETWORK" >/dev/null 2>&1 || die "Docker network $NETWORK not found (is the $BUILD build up?)"

ZAP_OPTS="-silent"
[ "$SLOW" -eq 1 ] && ZAP_OPTS="$ZAP_OPTS -config scanner.threadPerHost=1 -config scanner.delayInMs=250"

CONSOLE="$RUN_DIR/${BUILD}_zap_console.log"
START="$(date '+%Y-%m-%d %H:%M:%S %Z')"; START_S="$(date +%s)"
echo "ZAP $BUILD scan started $START (slow=$SLOW, options: $ZAP_OPTS)"

docker run --rm \
  --network "$NETWORK" \
  -v "$RUN_DIR:/zap/wrk:rw" \
  -v "$HOOK:/zap/hook_dump_messages.py:ro" \
  -e ZAP_AUTH_HEADER -e ZAP_AUTH_HEADER_VALUE -e ZAP_AUTH_HEADER_SITE \
  "$ZAP_IMAGE" \
  zap-api-scan.py \
    -t "/zap/wrk/$SPEC" -f openapi \
    -O http://api:8080 \
    -r "${BUILD}_zap_report.html" \
    -J "${BUILD}_zap_report.json" \
    -w "${BUILD}_zap_report.md" \
    --hook /zap/hook_dump_messages.py \
    -z "$ZAP_OPTS" \
  2>&1 | tee "$CONSOLE"
CODE="${PIPESTATUS[0]}"

END="$(date '+%Y-%m-%d %H:%M:%S %Z')"; DUR=$(( $(date +%s) - START_S ))

# The hook writes fixed names; give them the build prefix.
[ -f "$RUN_DIR/zap-messages.json" ] && mv "$RUN_DIR/zap-messages.json" "$RUN_DIR/${BUILD}_zap_messages.json"
[ -f "$RUN_DIR/zap-requested-urls.txt" ] && mv "$RUN_DIR/zap-requested-urls.txt" "$RUN_DIR/${BUILD}_zap_requested_urls.txt"

cat >> "$RUN_DIR/run-info.md" <<EOF

### ZAP
| Field | Value |
|---|---|
| Image | $ZAP_IMAGE |
| Mode | zap-api-scan.py, active scan on, -O http://api:8080, network $NETWORK |
| Auth | $ZAP_AUTH_HEADER header on every request to host "api" (ZAP_AUTH_HEADER* environment variables) |
| ZAP options (-z) | $ZAP_OPTS |
| Started | $START |
| Ended | $END |
| Duration | ${DUR} s |
| ZAP exit code | $CODE |
EOF

echo "ZAP $BUILD scan ended $END, ${DUR} s, exit code $CODE"
exit "$CODE"
