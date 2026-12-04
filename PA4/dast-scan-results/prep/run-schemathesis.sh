#!/usr/bin/env bash
# Tool: Claude Code (Claude Opus 5.5)
# Language stack: Bash (docker, Schemathesis 4.35.0)
# Prompt Summary: "PA4 scan runs: Schemathesis on one build with all checks, a fixed seed, the scan identity's auth header and an optional rate limit, output into the run folder"
# AI Contribution: Whole file: per-build network and auth header via a config file with an environment placeholder, run options, report output, run-info.md timing, seed and exit code (~100%)
# Human Modifications: None yet
# Verification: Run once for the naive build (S1-naive-schemathesis); not run for the secure build or with --rate
# Confidence: Medium
#
# Usage:  run-schemathesis.sh naive  <run-name> [--rate <limit>]
#         SECURE_SCAN_TOKEN=... run-schemathesis.sh secure <run-name> [--rate <limit>]
#         <limit> is Schemathesis's --rate-limit format, e.g. 4/s or 240/m.
# SEED overrides the seed (default 763).
#
# Auth: the header is set in schemathesis.toml in the run folder. For the secure build it holds
# only the placeholder "Bearer ${SECURE_SCAN_TOKEN}", which Schemathesis 4.35.0 resolves from the
# environment (schemathesis/config/_env.py); the value goes to docker as "-e SECURE_SCAN_TOKEN",
# so it is not on any command line or in any file written here.
# --generation-database none: no example database is kept, so a rerun with the same seed does not
# start from examples saved by an earlier run.
#
# Exit code: Schemathesis's own (0 = no failures, 1 = failures or errors found).

set -uo pipefail

PREP="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RESULTS="$(cd "$PREP/.." && pwd)"
ST_IMAGE="schemathesis/schemathesis@sha256:ea0be63919ce3aec1fb4b1a3d26e20981af9696271b71cf23f37e3a7acd7339e"
SCAN_USER="40000000-0000-4000-8000-000000000006"   # administrator
SEED="${SEED:-763}"

die() { echo "error: $*" >&2; exit 3; }
usage() { echo "usage: $0 naive|secure <run-name> [--rate <limit>]" >&2; exit 2; }

[ "$#" -eq 2 ] || [ "$#" -eq 4 ] || usage
BUILD="$1"; RUN="$2"; RATE=""
if [ "$#" -eq 4 ]; then [ "$3" = "--rate" ] || usage; RATE="$4"; fi

RUN_DIR="$RESULTS/$RUN"
SPEC="openapi-$BUILD.json"
[ -f "$RUN_DIR/$SPEC" ] && [ -f "$RUN_DIR/run-info.md" ] || die "run folder not prepared: $RUN_DIR (run reset-and-prep.sh first)"

case "$BUILD" in
  naive)
    NETWORK="cs763-resource-hub_default"
    HEADER_LINE="\"X-User-Id\" = \"$SCAN_USER\""
    AUTH_DESC="X-User-Id: $SCAN_USER"
    ;;
  secure)
    NETWORK="secure-codebase_frontend"
    [ -n "${SECURE_SCAN_TOKEN:-}" ] || die "SECURE_SCAN_TOKEN is not set (sub $SCAN_USER, role admin)"
    HEADER_LINE='"Authorization" = "Bearer ${SECURE_SCAN_TOKEN}"'
    AUTH_DESC="Authorization: Bearer (token for $SCAN_USER from SECURE_SCAN_TOKEN, not recorded)"
    ;;
  *) usage ;;
esac
docker network inspect "$NETWORK" >/dev/null 2>&1 || die "Docker network $NETWORK not found (is the $BUILD build up?)"

cat > "$RUN_DIR/schemathesis.toml" <<EOF
# Written by prep/run-schemathesis.sh. No token is stored here; \${SECURE_SCAN_TOKEN} is resolved
# from the container's environment at run time.
[headers]
$HEADER_LINE
EOF

ARGS=(run "/work/$SPEC"
  --url http://api:8080
  --checks all
  --seed "$SEED"
  --generation-database none
  --report junit,har,vcr,json,html
  --report-dir /work/schemathesis-report
  --no-color)
[ -n "$RATE" ] && ARGS+=(--rate-limit "$RATE")

LOG="$RUN_DIR/api_fuzzing_telemetry.log"
START="$(date '+%Y-%m-%d %H:%M:%S %Z')"; START_S="$(date +%s)"
echo "Schemathesis $BUILD run started $START (seed $SEED, rate limit: ${RATE:-none})"

docker run --rm \
  --network "$NETWORK" \
  -v "$RUN_DIR:/work:rw" -w /work \
  -e SECURE_SCAN_TOKEN \
  "$ST_IMAGE" \
  --config-file /work/schemathesis.toml "${ARGS[@]}" \
  2>&1 | tee "$LOG"
CODE="${PIPESTATUS[0]}"

END="$(date '+%Y-%m-%d %H:%M:%S %Z')"; DUR=$(( $(date +%s) - START_S ))

cat >> "$RUN_DIR/run-info.md" <<EOF

### Schemathesis
| Field | Value |
|---|---|
| Image | $ST_IMAGE |
| Command | schemathesis --config-file schemathesis.toml ${ARGS[*]} |
| Network / target | $NETWORK, http://api:8080 |
| Auth | $AUTH_DESC |
| Seed | $SEED |
| Rate limit | ${RATE:-none (normal speed)} |
| Started | $START |
| Ended | $END |
| Duration | ${DUR} s |
| Exit code | $CODE |
EOF

echo "Schemathesis $BUILD run ended $END, ${DUR} s, exit code $CODE"
exit "$CODE"
