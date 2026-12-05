# DAST TELEMETRY & FUZZING MANIFEST

## AI Usage Log

| Item | Detail |
|---|---|
| Conceptual AI contribution | ~65% AI / ~35% me |
| My part | Chose the tools (ZAP plus a schema-based fuzzer), the run plan (secure build scanned as shipped and slowed under its rate limit), the scan identity, the per-scan ticket, the asset ids each operation uses, and pinning the tools; ran the three secure scans myself; checked the results |
| AI part | Claude Code wrote `openapi.json`, the scripts in `prep/` and ran the naive scans; the Claude chat assistant reviewed each step, counted the results and drafted this file from our notes |
| Design-aid prompts | `PA4/.ai_logs/2026-12-03_dast-setup-log.md`; agent transcripts in `PA4/.ai_logs/agent/` |

---

* **Student Name:** Essie Anawalt
* **Assigned Domain & Stack:** Domain 2: Resource Allocation & Help Desk Hub \| C# / ASP.NET Core (.NET 10), PostgreSQL 18, EF Core
* **DAST Tools Utilized:** OWASP ZAP 2.17.1 (API scan, `zaproxy/zap-stable@sha256:d0fa70b1…9437c`); Schemathesis 4.35.0 (OpenAPI-based API fuzzer, `schemathesis/schemathesis@sha256:ea0be639…7339e`). Both run in Docker, pinned by digest, natively on arm64

## 1\. Directory Contents

Both builds ran locally with Docker Compose: the naive build (PA2) on `127.0.0.1:8080` and the secure build (PA3) on `127.0.0.1:8081`. The scanners ran in their own containers on each build's Compose network and reached the API as `http://api:8080`.

| Run folder | Tool | Target | Speed | What it's for |
|---|---|---|---|---|
| `Z1-naive-zap/` | ZAP | naive | normal | Baseline scan of the naive build |
| `Z2-secure-zap/` | ZAP | secure | normal | The secure build as shipped, to see whether its rate limit (300 requests/min per user) engages under an automated attack |
| `Z3-secure-zap-slow/` | ZAP | secure | slowed (1 thread, 250 ms delay) | A full scan under the rate limit, comparable with Z1 |
| `S1-naive-schemathesis/` | Schemathesis | naive | normal | Fuzzing the naive build |
| `S2-secure-schemathesis/` | Schemathesis | secure | 4 requests/s | Fuzzing the secure build under the rate limit |

Each run folder holds:

* `run-info.md`: date and time, build, git commit, API image id, scan ticket id, scan identity (never a token), tool image and options, start and end time, exit code
* The OpenAPI copy that run used (`openapi-naive.json` or `openapi-secure.json`)
* ZAP runs: `<build>_zap_report.html`, `.json` and `.md`, the console log, `<build>_zap_messages.json` (every request and response ZAP sent, from a ZAP hook) and `<build>_zap_requested_urls.txt`
* Schemathesis runs: `api_fuzzing_telemetry.log` (console output), `schemathesis-report/` (HAR, JSON, JUnit, VCR and HTML), `schema-coverage.html`, `schemathesis.toml`

Other files:

* `openapi.json`: the OpenAPI 3.0.3 description of the API, shared by both builds (14 operations, both auth schemes, seeded ids as examples). The service has no OpenAPI description of its own, so Claude Code wrote it from the endpoint and contract code; validated with `openapi-spec-validator` 0.7.2
* `prep/`: the scripts that prepare and run every scan (below)
* The template's file names map to these folders: `naive_zap_report.*` is in `Z1-naive-zap/`, `secure_zap_report.*` in `Z3-secure-zap-slow/` (and in `Z2-secure-zap/` for the as-shipped run), and `api_fuzzing_telemetry.log` in each Schemathesis folder

## 2\. Scan Execution Parameters

* **OpenAPI/Swagger Definition Fed to Scanner:** a per-run copy of `openapi.json`, made by `prep/make-scan-openapi.py`. ZAP only uses the first example of a shared parameter, so the copy gives each operation its own parameter: GET and PUT asset use `…0003` (the license asset, which holds the encrypted license keys in the secure build), return uses `…0002` (a laptop), DELETE uses `…0004` (the voucher), and every ticket operation uses the scan ticket. The server is overridden to `http://api:8080`
* **Authentication Context Provided to Scanner:** the administrator (`40000000-0000-4000-8000-000000000006`) on both builds, so the scans reach the most operations. Naive: `X-User-Id` header. Secure: `Authorization: Bearer` with an RS256 token from the course mock token issuer (`sub` = that user, role `admin`, 4-hour lifetime). The header reaches ZAP through its `ZAP_AUTH_HEADER*` environment variables, so the token is never on a command line; `prep/mask-tokens.sh` replaced every token in the output before commit
* **Scan Policy / Intensity:** ZAP's API scan with the default active and passive rules (ascanrules-release-84, pscanrules-release-79, openapi-beta-58), started with `-silent` so no add-ons are updated and every run uses the same rules (this also means the beta passive rules did not run). Schemathesis with all checks on and a fixed seed (763); S2 limited to 4 requests/s

### How each run was prepared

1. `prep/reset-and-prep.sh <build> <run>`: deletes and recreates the build's database (`down -v`, then `up` without rebuilding, so the image is the same in every run), waits for the health check, checks the 4 seeded assets, creates one scan ticket as the course instructor `…0001` with `prep/create-ticket.sh` (same request on both builds), makes and validates the OpenAPI copy, and writes `run-info.md`
2. `prep/run-zap.sh <build> <run> [--slow]` or `prep/run-schemathesis.sh <build> <run> [--rate <limit>]`
3. `prep/mask-tokens.sh <run folder>`

Claude Code ran Z1 and S1; I ran Z2, Z3 and S2 with the same scripts, with tokens taken straight from the issuer into environment variables and never shown. Z1 was run twice; the second run reproduced the first exactly (same alerts, same 5,185 requests, same status counts) and is the one kept.

## 3\. Results at a glance

| Run | Requests | Reached the app | 429 | 500 | ZAP alerts (High / Medium / Low / Info) | Schemathesis unique failures |
|---|---|---|---|---|---|---|
| Z1 naive | 5,185 | 5,161 | 0 | 7 | 0 / 0 / 2 / 1 | n/a |
| Z2 secure, as shipped | 5,067 | ~306 | 4,735 | 0 | 0 / 0 / 1 / 2 | n/a |
| Z3 secure, slowed | 5,186 | 5,161 | 0 | 4 | 0 / 0 / 2 / 2 | n/a |
| S1 naive | 1,544 | 1,544 | 0 | 3 | n/a | 14 |
| S2 secure, 4/s | 1,369 | 1,369 | 0 | 13 | n/a | 13 |

The triage of these results (true and false positives, root causes) is in `PA4/Final-report.md`, section 2.2.

## 4\. Limitations

* **Scan identity:** both scanners sent a valid identity on every request, as the administrator. That gives the widest reach, but it means the scans could not find authentication or authorization flaws (spoofed `X-User-Id`, unauthenticated reads, cross-user access). Those are covered by the manual exploits in `PA4/exploit-validation-log.md`
* **The OpenAPI file:** it describes the naive build's reads as needing no auth, so Schemathesis treated open access as correct. It can't express some rules the code enforces (for example "exactly one of courseId or researchLabId"), which caused most of Schemathesis's "schema-valid request rejected" failures; one of them comes from its own allocations example sending both ids
* **Data changes during a scan:** the active scans create, change and delete records, including the seeded ones and the scan ticket, so later requests in a run can hit records already deleted. Every run starts from a fresh database for this reason
* **Coverage gaps:** as the administrator, S2 could not create tickets (only faculty can, so that operation returned only 403); one ticket operation in S2 kept returning 404 after the ticket was deleted
* **Not covered by ZAP's output:** ZAP reported Z2 with one header warning and no alert about the 429s; the rate-limit result comes from counting status codes in `secure_zap_messages.json`, not from ZAP's alerts
