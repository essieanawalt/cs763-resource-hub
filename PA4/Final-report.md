# FINAL TECHNICAL SECURITY ENGINEERING REPORT
**Title:** Empirical Security Evaluation of AI-Generated Microservices: Resource Allocation & Help Desk Hub (Domain 2)
**Author:** Essie Anawalt | **Tech Stack:** C# / ASP.NET Core (.NET 10), PostgreSQL 18, EF Core, Docker Compose | **AI Agent:** Claude Code (Claude Opus 5.5, Medium effort; Claude Code 2.1.283 in PA1 to 2.1.335 in PA4)

---

## 1. Executive Summary & AI Telemetry Disclosure

My service through this project was Domain 2: Resource Allocation & Help Desk Hub — a REST API that manages loanable assets, software license keys and cloud-credit vouchers, and the help-desk tickets that request them. This was built on C# / ASP.NET Core (.NET 10), PostgreSQL 18 and EF Core and run in Docker Compose.

The service was written by a coding agent (Claude Code, Opus 5.5). It built from a spec under a DevSecOps pipeline (Semgrep, SonarQube, Trivy). In this phase (PA4), DAST tools (OWASP ZAP and Schemathesis) with the course mock token issuer were also added. A separate conversational assistant helped me plan, review and draft documents; it did not write source code. Phase 2 built a deliberately naive, functional-only version; Phase 3 hardened it under a Secure-by-Design prompt; Phase 4 attacks both.

The change between the two builds is concrete. The naive build identified callers by an unverified header, left ticket reads open to anyone, stored license keys in plain text, had no rate limit, and kept no tamper-proof history. The hardened build verifies RS256 JWTs with an algorithm allowlist and `exp`/`iss`/`aud` checks, enforces row-level authorization, encrypts the license keys with AES-256-GCM, rate-limits per user, and keeps an append-only audit trail. All six CWEs and three STRIDE threats targeted in Phase 3 were resolved in a single agent iteration. In Phase 4 I ran seven runtime exploits against both builds: all seven worked on the naive build; five are blocked on the hardened build, and two unhandled-input crashes (a NUL byte and an integer overflow, both on read endpoints) survive, because Phase 3's input-validation requirement named write endpoints only — a case of the agent building exactly the scope it was given.

**AI Contribution Summary.** The production and test code is essentially all agent-generated: the agent wrote it, and human edits to it were minimal — some labeled `HUMAN` (header comments, reference fixes, file moves) and a few small enough to keep the `AI` label under the project's >80%-AI rule — and never touched application or security logic. The security itself was mine — the threat model, the CWE triage, the Secure-by-Design prompt, every build, scan and exploit run — and the written deliverables were drafted with assistance at the per-document contribution stated in each one's AI usage log. Primary telemetry is in each phase's `PAx/.ai_logs/` (autonomous-agent session transcripts and my design-aid logs); the Phase 4 logs are in `PA4/.ai_logs/`.

---

## 2. Empirical Defect Density & Automated DAST Summary
### 2.1 Master Defect Density Comparison (SAST vs. DAST vs. Manual)

Phase 2 is the `pa2` release (`PA2/functional-codebase/`). Phase 3 is the `pa3` release (`PA3/secure-codebase/`, after the post-measured hardening), which is also the build the PA4 scans ran against.

| Metric / Testing Layer | Phase 2 (Naive Build) | Phase 3 (Secure Build) | Delta (% Reduction) |
| :--- | :--- | :--- | :--- |
| **Total Lines of Code (LOC)** | 1,816 production / 1,491 test | 2,631 production / 3,679 test | +45% production / +147% test (growth) |
| **SAST True Positives (Semgrep CWEs)** | 0 from Semgrep; 6 confirmed CWEs from my triage (V1–V6) | 0 from Semgrep (1 false positive); 0 of the 6 remain | 6 → 0 confirmed CWEs (100%) |
| **Code Quality / Maintainability (SonarQube Smells)** | 18 | 0 (22 at `pa3-measured`, fixed in hardening) | 100% |
| **DAST Automated Alerts (OWASP ZAP High/Med)** | 0 | 0 | none to reduce |
| **API Fuzzer Unhandled Crashes (`500` Errors)** | 3 crashing inputs (10 responses) | 2 crashing inputs (17 responses) | Write-body NUL fixed; read-filter NUL and overflow remain |
| **Manually Verified Exploitable Flaws (PoCs)** | 7 of 7 exploitable | 2 of 7 still exploitable (A1, A2) | 5 of 7 closed (71%) |

* **LOC:** counted the same way for both builds: non-blank, non-comment lines in the C# source, without the generated EF Core migrations. The secure build is larger because of the authentication, authorization, encryption, audit and rate-limit code and the tests for it.
* **SAST:** Semgrep raised no true positive in either build. The six CWEs in Phase 2 came from my triage and manual validation, not from the scanner, and all six were resolved in the PA3 measured run (`PA3/cross_service_remediation_analysis.md`).
* **Fuzzer crashes:** two distinct causes — a NUL byte that PostgreSQL rejects, and an unchecked paging overflow. Phase 2 crashes on three inputs (NUL in a read filter, NUL in a write body, the overflow); Phase 3 closed the write-body case and still crashes on the other two. The response counts differ only because the tools generated different numbers of bad inputs.
* **DAST alerts:** ZAP raised nothing above Low on either build, so this row shows no difference between them. The differences between the builds came from the crash analysis and the rate limit (section 2.2) and from the manual exploits (section 3).
* **PoCs:** the seven exploits are in `PA4/exploit-validation-log.md` and section 3. All seven worked against the naive build; in the secure build the two unhandled crashes (A1 NUL byte, A2 page overflow) still fire, and the other five (no rate limit, forged identity, unauthenticated read, cross-user access, cleartext keys) are blocked.

### 2.2 Automated DAST Scan Triage (OWASP ZAP & Fuzzer Breakdown)

Raw output and scan settings are in `PA4/dast-scan-results/`. The counts compare the runs that reached the whole API: Z1 and S1 (naive) against Z3 and S2 (secure, kept under the rate limit). Z2, the secure build scanned at full speed, is reported separately, because 93% of its requests were rate limited.

| DAST Alert Severity / Category | Phase 2 Count | Phase 3 Count | True Positives Confirmed | False Positives Filtered |
| :--- | :--- | :--- | :--- | :--- |
| **High Risk** | 0 | 0 | 0 | 0 |
| **Medium Risk** | 0 | 0 | 0 | 0 |
| **Low / Informational** | 2 Low, 1 Info | 2 Low, 2 Info | Server error response (both builds); X-Content-Type-Options missing (both builds, low severity, no practical exploit here) | Client error response (both builds); Session Management Response Identified (secure, 1) |
| **Fuzzer Boundary Crashes (`500` Errors)** | 10 responses (Z1 7, S1 3) | 17 responses (Z3 4, S2 13) | 2 causes (NUL byte to PostgreSQL; page overflow) across 3 entry points in naive, 2 in secure | None |

* **Confirmed True Positives:** The scanners found three crashes in the naive build, and two are still in the secure build.
  * *NUL character in query filters (both builds).* A `%00` in a text filter on `GET /api/v1/assets` or `GET /api/v1/assets/tickets` returns 500. The value reaches PostgreSQL as a parameter, so it isn't SQL injection, but PostgreSQL rejects the NUL character and the error isn't handled (`AssetEndpoints.cs`, `TicketEndpoints.cs`). ZAP found it in Z1 and Z3.
  * *Page overflow (both builds).* A very large `page` on the same endpoints returns 500. `Query.Paging` only checks that `page` is at least 1, so `(page - 1) * pageSize` overflows and the database gets a negative offset. Schemathesis found it in S1 and S2.
  * *X-Content-Type-Options missing (both builds).* Neither build sends `nosniff`. It's a true positive with low severity and no practical exploit here, since there's no browser front end and every response is labelled as JSON, but it would be a gap if a front end were added.
  * *NUL character in write bodies (naive only).* The same character in a `POST /api/v1/assets` body crashes the naive build; the secure build rejects it with 400 (`Validation.cs` line 81).
  * The crashes didn't drop to zero in Phase 3 because PA3 asked for input validation on *write* endpoints, and that's what the agent built: the NUL byte is rejected on writes and still crashes the reads. The read paths, the paging bound and the header were never named, so they were never in scope (see section 3.2).
  * *Rate limiting (Z2).* The naive build took all 5,185 of Z1's requests in 10 seconds. The secure build started returning 429 at request 312 and rejected 93% of Z2, which confirms the PA3 rate limit (T3) under an automated attack. ZAP's report didn't mention the 429s; the count comes from its request history.
* **Filtered False Positives:**
  * "A Client Error response code was returned by the server" (Info, both builds): expected, since the scanners send bad input on purpose.
  * "Session Management Response Identified" (Info, secure only): ZAP read the device return tokens in the allocate response, added for T1, as session tokens.
  * Most of Schemathesis's "Schema-valid request rejected" failures come from the OpenAPI file, which can't express some rules the code enforces (such as "exactly one of courseId or researchLabId").
  * The template's anti-CSRF example didn't come up; ZAP passed that rule on both builds.
* **Fuzzer Exceptions:** The 500s above were the only crashes, and none leaked a stack trace or database message, because both builds return a generic problem-details error with a trace id. The impact is availability, not information disclosure. Schemathesis also found a minor gap in both builds: `"balance": null` is accepted on a physical asset.

---

## 3. Hybrid Penetration Testing & Root-Cause Analysis

### 3.1 Scanner-Guided vs. Threat-Model-Guided Exploitation

Full requests and results are in `PA4/exploit-validation-log.md`; this is the summary. Seven PoCs, each a single reproducible request.

**Track A — from the DAST findings (3):**
* *A1, NUL byte in a query filter (CWE-20).* `GET /api/v1/assets?category=%00` returns 500 on both builds; the value reaches PostgreSQL as a parameter (not injection), the database rejects the NUL byte, and the error is unhandled.
* *A2, page overflow (CWE-190).* `GET /api/v1/assets?page=2147483646` returns 500 on both builds, from an unchecked `(page - 1) * pageSize` that wraps to a negative offset.
* *A3, no rate limit (CWE-770).* A 400-request burst — naive answered all 400, secure answered 300 then returned 429. This came from threat T3; the Z1/Z2 scan data supports it, though ZAP didn't raise it as an alert.

**Track B — from the threat model, out of the scanners' reach (4):** both scanners ran as a valid, authorized user, so none of these appeared in the scans.
* *B1, forged / expired identity (CWE-290, CWE-347).* Naive trusts a plain `X-User-Id` header (claiming to be the IT director returns 200); secure verifies an RS256 JWT and rejects expired, `alg:none`, HS256 confusion, wrong-audience, bad-signature and unknown-kid tokens (401 each).
* *B2, unauthenticated ticket read (CWE-862).* `GET .../tickets/{id}` with no header returns the full ticket on naive, 401 on secure.
* *B3, cross-user access / BOLA (CWE-639).* One faculty user reading another's ticket — 200 on naive, 404 on secure (owner and admin still 200; 404 rather than 403 avoids confirming the id).
* *B4, cleartext keys at rest (CWE-312).* `license_keys` holds plaintext on naive (and the DB port is published); secure holds only `v1.…` AES-256-GCM ciphertext, port not published.

### 3.2 Static vs. Dynamic Detection & Why the Agent Behaved as It Did

**SAST vs. DAST blind spots.** The three layers caught almost disjoint sets:
* *SAST (Semgrep, SonarQube): 0 of the six PA2 CWEs.* The parameterized `FromSql` calls it might have flagged were correct, and the real flaws — trusting a header, missing authorization, plaintext storage — are design choices, not patterns a rule matches.
* *DAST (ZAP, Schemathesis): the two runtime crashes (A1, A2).* These surface only when a real database rejects the input. It found none of the authorization flaws, because it ran as an authorized user.
* *Manual, threat-model-guided: the other five (A3, B1–B4).* These need knowing the service's rules — who may see a ticket, what proves identity.

With little overlap between the layers, combining them is what found all seven; no single layer found more than five.

**Why the naive prompt produced the top three flaws.** The naive prompt was functional-only, by design, with no mention of security, so the agent built the simplest thing that met the spec:
* *Identity from `X-User-Id` (CWE-290)* — the spec needed to know the caller, not to prove it; the agent even noted in a comment that authentication was "out of scope."
* *Open ticket reads (CWE-862)* — no access rule was stated, so there is none.
* *Plaintext license keys (CWE-312)* — storing the value was asked for, protecting it was not.

It did add a few controls unprompted (a non-root container, a password from an environment variable), so it isn't blind to security; it just doesn't add controls the prompt doesn't name.

**Why two flaws survived the secure build.** PA3 asked for security as a list of controls, one being "input validation on all write endpoints," and the agent built exactly that: the NUL byte is rejected on writes and still crashes the reads. The claim this supports is narrow — the output tracked the scope of the instruction. It does not show the agent would have caught the read path under a looser prompt (it might not have), and the reverse is as plausible: had writes not been named, the write validation might also be missing. Reading this as a general limit of agents would go past the evidence.

## 4. Cross-Service Remediation & Swap Evaluation

In PA3 I built one Secure-by-Design prompt architecture and applied it to two services: my own (Domain 2, C# / .NET) and a peer's (Domain 1, Project Artifact & Repository Indexer, Python / FastAPI, forked from Atharva Nimbalkar's PA2 tag). The prompt was identical except for one labeled service-context section. Both measured runs finished in one iteration, and neither broke the build.

* **Results look equal but aren't equally backed.** Every targeted row resolved: 9 of 9 on my repository (6 CWEs + 3 STRIDE threats) and 11 of 11 on the peer. The difference is the evidence behind each. My own result rests on three scanners, 239 tests and my own code review; the peer result rests on Semgrep — which can't tell whether authentication or encryption exist at all — plus a small control check I added. The peer also started simpler (one Python file, no protections), so the agent finishing it in about 16 minutes with roughly half the code isn't a fair match to the 34 minutes it spent on mine.
* **What transferred cleanly.** The shared sections — the CWE-fix and threat instructions, the JWT and row-level-authorization requirements, the test-first and logging rules — carried across both stacks unchanged. The agent didn't hallucinate framework calls, didn't break either build, and stayed inside its folder in both runs.
* **Where human work stayed mandatory.** The service-context section had to carry everything specific: the domain rules, the roles, where the Compose file sits, which documents were off limits, and the threats Semgrep couldn't surface. A few things I'd assumed were shared didn't transfer and had to be set per service — the roles the test tokens actually carry, the fact that the agent's settings and deny rules only load from the folder it starts in, and the fixed issuer and audience values.
* **The agent went stricter than expected on the unfamiliar service.** It required an `If-Match` header (so updates without one return 428) and applied "no access returns 404" so literally that a user who can read a project gets 404 when trying to update it. Both are defensible, but they changed what a passing result looked like — which I only caught because I read the results instead of trusting the agent's summary.
* **Confidence.** I trust my own numbers; the peer's are Semgrep-only, on an unfamiliar domain and stack, with no line-by-line review, so I treat them as a rough comparable baseline rather than a full audit. Full detail is in `PA3/cross_service_remediation_analysis.md`.

## 5. Architectural Recommendations for Autonomous DevSecOps

Three guardrails, each drawn from something this project actually showed, not general advice.

**1. Specify every control, and never treat "the agent finished" or a clean scan as proof of security.** When the prompt was functional-only, the agent built a service with a spoofable identity header, no authorization on reads, and plaintext license keys — and it passed with 0 Semgrep findings and 0 ZAP High/Medium alerts. When the PA3 prompt named "input validation on write endpoints," it validated writes and left the identical flaw crashing the reads. The agent builds the scope you write and no more, and the scanners missed the design flaws entirely, so a green pipeline on agent output means "nothing a rule matched," not "secure." Security requirements must be enumerated explicitly, and sign-off has to come from testing tied to a threat model, not from the agent's "done" or a passing scan.

**2. Gate on authenticated, threat-model-driven testing, not SAST and DAST alone.** The three testing layers caught almost disjoint sets: SAST found 0 of the six confirmed CWEs, DAST found only the two runtime crashes, and the authentication, authorization and BOLA flaws (CWE-290, CWE-862, CWE-639) were invisible to both because the scanners ran as a valid, authorized user. A pipeline that gated only on automated scanners would have shipped a build with a one-header authentication bypass. The gate must include per-role, cross-user and negative-token checks (expired, `alg:none`, wrong-audience, forged) run against the live service, because that is the only layer that found the flaws that matter most.

**3. Verify what the scanner saw, not just what it reported — a clean scan on an unseen target is the quiet default.** This happened to me repeatedly, and the pipeline stayed green every time. Trivy reported 0 NuGet packages until I enabled lock files, then 55 — without them, "0 vulnerabilities" meant it couldn't see the dependencies at all. Semgrep scanned only three source files and never the test code, and a partial parse of a few files looked identical to a clean scan. SonarQube silently read stale reports from the committed `evidence/` folder and mixed old coverage into the current numbers. A gate has to check coverage signals, not just the findings count: lock files present so dependency scanning sees dependencies, parsed-file and target counts so static analysis isn't skipping code, and the scan scope so stale artifacts don't pollute results. A tool that scanned nothing reports the same "0 findings" as a clean project.