# Run S1-naive-schemathesis

| Field | Value |
|---|---|
| Prepared | 2026-12-04 15:50:57 EST |
| Build | naive (Compose project in the repo root) |
| Git commit | 2144d9d0acb6a9fbefe2a0c9f7a8b70365d5a9c8 (8 uncommitted paths in the working tree) |
| API image id | sha256:9013cc3978221b3cc3ff65991dd054261a8bdf1d934dbcfb646e43e152c1f7a2 |
| Scan ticket id | 11a45877-d462-4b51-985f-cf37b6f88206 (created by prep/create-ticket.sh as course instructor ...0001) |
| Scan identity | 40000000-0000-4000-8000-000000000006 (administrator), X-User-Id header |
| OpenAPI copy | openapi-naive.json (validated with openapi-spec-validator 0.7.2) |

## Scan

### Schemathesis
| Field | Value |
|---|---|
| Image | schemathesis/schemathesis@sha256:ea0be63919ce3aec1fb4b1a3d26e20981af9696271b71cf23f37e3a7acd7339e |
| Command | schemathesis --config-file schemathesis.toml run /work/openapi-naive.json --url http://api:8080 --checks all --seed 763 --generation-database none --report junit,har,vcr,json,html --report-dir /work/schemathesis-report --no-color |
| Network / target | cs763-resource-hub_default, http://api:8080 |
| Auth | X-User-Id: 40000000-0000-4000-8000-000000000006 |
| Seed | 763 |
| Rate limit | none (normal speed) |
| Started | 2026-12-04 15:52:58 EST |
| Ended | 2026-12-04 15:53:07 EST |
| Duration | 9 s |
| Exit code | 1 |
