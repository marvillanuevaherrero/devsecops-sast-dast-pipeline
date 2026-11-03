# Architecture and trust boundaries

1. GitHub Actions runs independent `tests`, `sast`, and `dast` jobs.
2. The SAST job analyzes source files without running them. Local rules flag `eval`, `shell=True`, and Flask debug mode; community rules add broader checks.
3. The DAST job builds the Docker image, binds the target to runner loopback, verifies `/health`, and runs the ZAP baseline passive scanner against the local target.
4. Findings are stored as workflow artifacts. Any non-zero blocking scanner exit fails the corresponding job.
5. No production deployment is performed. No credentials or external target are required.

## Threat model

- Trust boundary: pull-request source code is untrusted; do not inject privileged secrets into PR jobs.
- ZAP is authorized to scan only the ephemeral local lab.
- SAST is pattern-based; false positives and false negatives are expected.
- Passive DAST does not demonstrate exploitation and cannot find every vulnerability.
- `fixtures/insecure_example.py` is test data, excluded from production SAST scans.
- Dependency ranges and action tags should be pinned to immutable digests/SHAs before high-assurance production adoption.
