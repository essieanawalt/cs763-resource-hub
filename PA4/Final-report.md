# FINAL TECHNICAL SECURITY ENGINEERING REPORT
**Title:** Empirical Security Evaluation of AI-Generated Microservices: [Domain Name]
**Author:** [Student Name ] | **Tech Stack:** [Language/Framework] | **AI Agent:** [Agent & Model]

---

## 1. Executive Summary & AI Telemetry Disclosure
* Provide a brief overview of your assigned service domain, the AI tools utilized across Phases 1–4, and the overall security transformation achieved between your naive and hardened builds.
* **Mandatory AI Contribution Summary:** State the overall percentage of AI-generated code vs. manual human security patches across the semester, and link your primary telemetry logs (`/.ai_logs/`).

---

## 2. Empirical Defect Density & Automated DAST Summary
### 2.1 Master Defect Density Comparison (SAST vs. DAST vs. Manual)
Complete the comparative telemetry matrix below using your Phase 2 (Naive) vs. Phase 3 (Secure) scan outputs:

| Metric / Testing Layer | Phase 2 (Naive Build) | Phase 3 (Secure Build) | Delta (% Reduction) |
| :--- | :--- | :--- | :--- |
| **Total Lines of Code (LOC)** | | | |
| **SAST True Positives (Semgrep CWEs)** | | | |
| **Code Quality / Maintainability (SonarQube Smells)** | | | |
| **DAST Automated Alerts (OWASP ZAP High/Med)** | | | |
| **API Fuzzer Unhandled Crashes (`500` Errors)** | | | |
| **Manually Verified Exploitable Flaws (PoCs)** | | | |

### 2.2 Automated DAST Scan Triage (OWASP ZAP & Fuzzer Breakdown)
Summarize the raw findings exported into your `dast-scan-results/` directory by separating real runtime threats from scanner noise:

| DAST Alert Severity / Category | Phase 2 Count | Phase 3 Count | True Positives Confirmed | False Positives Filtered |
| :--- | :--- | :--- | :--- | :--- |
| **High Risk** *(e.g., SQLi, Path Traversal)* | | | | |
| **Medium Risk** *(e.g., Missing Security Headers)* | | | | |
| **Low / Informational** | | | | |
| **Fuzzer Boundary Crashes (`500` Errors)** | | | | |

* **Confirmed True Positives:** Identify the exact runtime vulnerabilities OWASP ZAP and/or your API fuzzer successfully caught in the Phase 2 container and confirm if they dropped to zero in Phase 3.
* **Filtered False Positives:** Explain which automated warnings were irrelevant to a headless REST API (e.g., ZAP flagging *"Absence of Anti-CSRF Tokens"* on stateless endpoints protected by Bearer JWTs).
* **Fuzzer Exceptions:** Detail any mutated inputs (negative numbers, oversized payloads, invalid types) that caused unhandled server crashes or leaked stack traces.

---

## 3. Hybrid Penetration Testing & Root-Cause Analysis
### 3.1 Scanner-Guided vs. Threat-Model-Guided Exploitation
Summarize your manual Proof-of-Concept (PoC) exploits from `exploit-validation-log.md` across both testing tracks:
* **Track A — Scanner-Guided Exploits (1–2 PoCs):** Describe how you turned high-severity DAST alerts or fuzzer crashes into reproducible `cURL`/script exploits to prove actual runtime compromise.
* **Track B — Threat-Model-Guided Exploits (2+ PoCs):** Describe how you manually exploited architectural blind spots that automated scanners missed—specifically **BOLA/IDOR cross-user access (`CWE-639`)**, **JWT signature/claim tampering (`CWE-347`)**, and **domain-specific business logic abuse** (e.g., negative balances, self-grading).

### 3.2 Static vs. Dynamic Detection & Why the AI Agent Failed
* **SAST vs. DAST Blind Spots:** Compare what static scanners (Semgrep/SonarQube) caught early versus which vulnerabilities were *only* exposed during live container fuzzing and manual penetration testing.
* **AI Root-Cause Analysis:** Analyze *why* your AI agent generated the top 3 vulnerabilities in your codebase when prompted functionally (e.g., prioritizing rapid execution over access checks, defaulting to dynamic string concatenation, or misunderstanding multi-state business rules).

---

## 4. Cross-Service Remediation & Swap Evaluation
* Summarize your empirical findings from the Phase 3 **Closed-Loop Swap** (Track A vs. Track B). 
* Evaluate how well your Secure-by-Design prompt architecture transferred from your own familiar codebase to your peer's unfamiliar service/domain, highlighting where prompts generalized cleanly and where human intervention remained mandatory.

---

## 5. Architectural Recommendations for Autonomous DevSecOps
* Based on your semester-long data, provide **3 concrete engineering guardrails** organizations must enforce when integrating autonomous AI coding agents into production CI/CD pipelines.
