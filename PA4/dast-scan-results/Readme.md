# DAST TELEMETRY & FUZZING MANIFEST

* **Student Name:** \[Insert Name\]  
* **Assigned Domain & Stack:** \[e.g., Domain 1: Artifact Indexer \| Python / FastAPI\]  
* **DAST Tools Utilized:** \[e.g., OWASP ZAP v2.15.0 (API Scan Mode), ffuf v2.1.0, Custom Python JWT Fuzzer\]

## 1\. Directory Contents

* `naive_zap_report.json` / `.html` — Full automated API scan against the Phase 2 container (`localhost:8001`).  
* `secure_zap_report.json` / `.html` — Full automated API scan against the Phase 3 container (`localhost:8002`).  
* `api_fuzzing_telemetry.log` — Raw output from parameter/endpoint fuzzing (e.g., testing negative integers, oversized payloads, invalid HTTP methods).

## 2\. Scan Execution Parameters

* **OpenAPI/Swagger Definition Fed to Scanner:** `[e.g., http://localhost:8001/openapi.json]`  
* **Authentication Context Provided to Scanner:** `[e.g., Valid Student Role JWT Bearer Token]`  
* **Scan Policy / Intensity:** `[e.g., API Active Scan - High Threshold, SQLi & Path Traversal rules enabled]`