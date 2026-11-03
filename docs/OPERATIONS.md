# Operations and triage

## Interpreting results

- SAST JSON: `results` contains matched rules, locations, and metadata.
- ZAP JSON/HTML: review risk, confidence, affected URL, evidence, and remediation.
- A passing pipeline means configured checks did not fail; it is not proof of security.

## Security gate policy

- Custom Semgrep ERROR rules block merges.
- Community Semgrep rules run with `--error` and block on findings.
- ZAP baseline fails on WARN/FAIL findings by default; explicit reviewed rule exceptions may be introduced via `-c` and a documented justification.
- Do not use `continue-on-error` on the security scan steps.

## Troubleshooting

- If DAST times out, inspect `docker compose logs` and `/health`.
- If a community Semgrep registry rule changes, record the rule version and update baselines intentionally.
- GitHub-hosted Ubuntu runners support `--network host`; Docker Desktop may need `host.docker.internal`.
- ZAP reports are uploaded even if the scan fails.
