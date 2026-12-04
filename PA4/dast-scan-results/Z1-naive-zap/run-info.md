# Run Z1-naive-zap

| Field | Value |
|---|---|
| Prepared | 2026-12-04 15:58:56 EST |
| Build | naive (Compose project in the repo root) |
| Git commit | 2144d9d0acb6a9fbefe2a0c9f7a8b70365d5a9c8 (8 uncommitted paths in the working tree) |
| API image id | sha256:9013cc3978221b3cc3ff65991dd054261a8bdf1d934dbcfb646e43e152c1f7a2 |
| Scan ticket id | 00f8b3bd-3422-4138-95c3-35a3673bb642 (created by prep/create-ticket.sh as course instructor ...0001) |
| Scan identity | 40000000-0000-4000-8000-000000000006 (administrator), X-User-Id header |
| OpenAPI copy | openapi-naive.json (validated with openapi-spec-validator 0.7.2) |

## Scan

### ZAP
| Field | Value |
|---|---|
| Image | zaproxy/zap-stable@sha256:d0fa70b1d435b883ed66ab97f8b50a5406dc75e9fbaeef80a8884293c8f9437c |
| Mode | zap-api-scan.py, active scan on, -O http://api:8080, network cs763-resource-hub_default |
| Auth | X-User-Id header on every request to host "api" (ZAP_AUTH_HEADER* environment variables) |
| ZAP options (-z) | -silent |
| Started | 2026-12-04 16:00:00 EST |
| Ended | 2026-12-04 16:00:10 EST |
| Duration | 10 s |
| ZAP exit code | 2 |
