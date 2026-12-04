# Run Z3-secure-zap-slow

| Field | Value |
|---|---|
| Prepared | 2026-12-04 16:04:41 EST |
| Build | secure (Compose project in PA3/secure-codebase) |
| Git commit | 2144d9d0acb6a9fbefe2a0c9f7a8b70365d5a9c8 (10 uncommitted paths in the working tree) |
| API image id | sha256:fe49cab3146596a857e0758ad0fc6af188e8a9c0a6895d35af53cfb4306efb1c |
| Scan ticket id | 0df0ad79-9a60-4734-8b92-98d74bdd3409 (created by prep/create-ticket.sh as course instructor ...0001) |
| Scan identity | 40000000-0000-4000-8000-000000000006 (administrator), Bearer token with that sub and role admin from SECURE_SCAN_TOKEN (token not recorded) |
| OpenAPI copy | openapi-secure.json (validated with openapi-spec-validator 0.7.2) |

## Scan

### ZAP
| Field | Value |
|---|---|
| Image | zaproxy/zap-stable@sha256:d0fa70b1d435b883ed66ab97f8b50a5406dc75e9fbaeef80a8884293c8f9437c |
| Mode | zap-api-scan.py, active scan on, -O http://api:8080, network secure-codebase_frontend |
| Auth | Authorization header on every request to host "api" (ZAP_AUTH_HEADER* environment variables) |
| ZAP options (-z) | -silent -config scanner.threadPerHost=1 -config scanner.delayInMs=250 |
| Started | 2026-12-04 16:04:49 EST |
| Ended | 2026-12-04 16:27:13 EST |
| Duration | 1344 s |
| ZAP exit code | 2 |
