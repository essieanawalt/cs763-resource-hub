#!/usr/bin/env bash
# Tool: Claude Code (Claude Opus 5.5)
# Language stack: Bash (curl, python3 for JSON)
# Prompt Summary: "PA4 scan prep: create one ticket on one build (naive or secure) with the 'course' request example from openapi.json, as course instructor ...0001"
# AI Contribution: Whole file: argument handling, request body taken from openapi.json, per-build auth header, id/status output (~100%)
# Human Modifications: None yet
# Verification: Run once against the naive build (201, id printed); GET /api/v1/assets/tickets/<id> on the naive build returned 200; not run against the secure build
# Confidence: High
#
# Usage:  create-ticket.sh naive
#         SECURE_TICKET_TOKEN=... create-ticket.sh secure
# Output: one line "ticketId=<id> status=<code>"; exit 1 with a message on stderr if creation fails.
# The token is read only from SECURE_TICKET_TOKEN; this script never creates or prints a token.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OPENAPI="$SCRIPT_DIR/../openapi.json"
USER_ID="40000000-0000-4000-8000-000000000001"   # course instructor, CS501 A1

if [ "$#" -ne 1 ]; then
  echo "usage: $0 naive|secure" >&2
  exit 2
fi

case "$1" in
  naive)
    BASE="http://127.0.0.1:8080"
    AUTH_HEADER="X-User-Id: $USER_ID"
    ;;
  secure)
    BASE="http://127.0.0.1:8081"
    if [ -z "${SECURE_TICKET_TOKEN:-}" ]; then
      echo "error: SECURE_TICKET_TOKEN is not set (token for sub $USER_ID, role faculty_instructor)" >&2
      exit 2
    fi
    AUTH_HEADER="Authorization: Bearer $SECURE_TICKET_TOKEN"
    ;;
  *)
    echo "usage: $0 naive|secure" >&2
    exit 2
    ;;
esac

# Same body on both builds: the "course" example of POST /api/v1/assets/tickets, read from openapi.json.
BODY="$(python3 -c '
import json, sys
d = json.load(open(sys.argv[1]))
ex = d["paths"]["/api/v1/assets/tickets"]["post"]["requestBody"]["content"]["application/json"]["examples"]["course"]["value"]
print(json.dumps(ex))
' "$OPENAPI")"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

# Header passed on stdin (-H @-) so the token does not appear in the process list.
STATUS="$(printf '%s\n' "$AUTH_HEADER" | curl -sS -o "$TMP" -w '%{http_code}' \
  -X POST "$BASE/api/v1/assets/tickets" \
  -H @- \
  -H 'Content-Type: application/json' \
  --data-binary "$BODY")" || { echo "error: request to $BASE failed" >&2; exit 1; }

if [ "$STATUS" != "201" ]; then
  echo "error: ticket creation failed, status=$STATUS" >&2
  exit 1
fi

TICKET_ID="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["id"])' "$TMP")" \
  || { echo "error: 201 but no id in response, status=$STATUS" >&2; exit 1; }

echo "ticketId=$TICKET_ID status=$STATUS"
