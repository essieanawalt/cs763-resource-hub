# Run S2-secure-schemathesis

| Field | Value |
|---|---|
| Prepared | 2026-12-04 16:28:53 EST |
| Build | secure (Compose project in PA3/secure-codebase) |
| Git commit | 2144d9d0acb6a9fbefe2a0c9f7a8b70365d5a9c8 (11 uncommitted paths in the working tree) |
| API image id | sha256:fe49cab3146596a857e0758ad0fc6af188e8a9c0a6895d35af53cfb4306efb1c |
| Scan ticket id | 10b1f790-6b28-45ba-99f2-902accb6a4e6 (created by prep/create-ticket.sh as course instructor ...0001) |
| Scan identity | 40000000-0000-4000-8000-000000000006 (administrator), Bearer token with that sub and role admin from SECURE_SCAN_TOKEN (token not recorded) |
| OpenAPI copy | openapi-secure.json (validated with openapi-spec-validator 0.7.2) |

## Scan

### Schemathesis
| Field | Value |
|---|---|
| Image | schemathesis/schemathesis@sha256:ea0be63919ce3aec1fb4b1a3d26e20981af9696271b71cf23f37e3a7acd7339e |
| Command | schemathesis --config-file schemathesis.toml run /work/openapi-secure.json --url http://api:8080 --checks all --seed 763 --generation-database none --report junit,har,vcr,json,html --report-dir /work/schemathesis-report --no-color --rate-limit 4/s |
| Network / target | secure-codebase_frontend, http://api:8080 |
| Auth | Authorization: Bearer (token for 40000000-0000-4000-8000-000000000006 from SECURE_SCAN_TOKEN, not recorded) |
| Seed | 763 |
| Rate limit | 4/s |
| Started | 2026-12-04 16:28:55 EST |
| Ended | 2026-12-04 16:34:58 EST |
| Duration | 363 s |
| Exit code | 1 |
