# DevSecOps SAST + DAST Security Pipeline

[![Security pipeline](https://github.com/OWNER/REPOSITORY/actions/workflows/security.yml/badge.svg)](https://github.com/OWNER/REPOSITORY/actions/workflows/security.yml)

Reproducible GitHub Actions security pipeline that analyzes Python application source with **Semgrep** and tests a running local web service with **OWASP ZAP Baseline**. Built to demonstrate defensive CI security gates, actionable reporting, and separation of static and dynamic security testing.

> Replace `OWNER/REPOSITORY` in the badge URL after creating your GitHub repository.

## Features

- **SAST:** custom Semgrep rules and community Python/security-audit rules; findings block the job.
- **DAST:** OWASP ZAP Baseline passive scan against an ephemeral Docker-hosted Flask service.
- **CI gates:** independent unit-test, static-analysis, and dynamic-analysis jobs.
- **Artifacts:** machine-readable Semgrep JSON and ZAP JSON/HTML reports, including on failure.
- **Safe target:** deliberately minimal application, health check, security headers, no real credentials or user data.
- **Hardening:** container runs as a non-root user, with read-only filesystem and dropped Linux capabilities under Compose.
- **Documentation:** architecture, threat model, triage, operational limitations, and verification commands.

## Architecture

```text
GitHub push / pull request
        |
        +--> Unit tests + Ruff
        |
        +--> Semgrep custom rules + community rules --> JSON artifacts
        |
        +--> Docker build --> local Flask app --> OWASP ZAP Baseline
                                                  |
                                               JSON + HTML
```

## Requirements

- Python 3.11+ (3.12 used in CI)
- Docker Engine / Docker Desktop with Compose plugin
- GitHub Actions enabled on the repository
- Optional local Semgrep CLI for SAST

## Quick start

```bash
python -m venv .venv
source .venv/bin/activate  # Windows PowerShell: .\.venv\Scripts\Activate.ps1
python -m pip install -e '.[dev]'
python -m pytest -q
ruff check demo_app tests
```

Start the local target:

```bash
docker compose up --build -d
curl http://127.0.0.1:8080/health
docker compose down
```

Local SAST (install `semgrep>=1.90,<2` first):

```bash
bash scripts/run_local_sast.sh
```

Local DAST on Linux with Docker:

```bash
bash scripts/run_local_dast.sh
```

For Windows, run the GitHub Actions workflow (recommended) or adapt the Docker host gateway according to Docker Desktop networking. Do not scan third-party URLs.

## CI behavior

Workflow: `.github/workflows/security.yml`. Push to `main`, open a pull request, or use **Run workflow**. The `tests`, `sast`, and `dast` jobs run separately; scan failures produce failed jobs. Download reports from the workflow run's **Artifacts** section.

| Check | Target | Evidence | Blocking |
| --- | --- | --- | --- |
| Pytest + Ruff | `demo_app`, `tests` | GitHub Actions logs | Yes |
| Semgrep custom | `demo_app` | `semgrep-custom.json` | Yes |
| Semgrep community | `demo_app` | `semgrep-community.json` | Yes |
| OWASP ZAP Baseline | local `http://127.0.0.1:8080` | `zap.json`, `zap.html` | Yes |

## Rules and validation fixtures

`.semgrep.yml` includes detection for dangerous Python `eval`, subprocess `shell=True`, and Flask debug mode. `fixtures/insecure_example.py` contains **non-executed, deliberately insecure source snippets** to help verify matching behavior. It is excluded from the application scan. To inspect the fixture intentionally:

```bash
semgrep scan --config .semgrep.yml fixtures/insecure_example.py
```

This command is expected to report findings. Do not run the fixture as an application.

## Security and limitations

- ZAP Baseline is a **passive** scan; it is not an active exploit test and does not guarantee coverage of all routes or authentication states.
- No deployment to production is included. This repository implements a pre-deployment CI security gate.
- Semgrep rules are heuristics and require review for false positives/negatives.
- Third-party tools, registry rules, and container tags can change over time; pin immutable versions for a production rollout.
- The workflow has not been validated against a live GitHub-hosted runner in this delivery; run it after publication and inspect the artifacts before claiming CI success.
- See [Architecture](docs/ARCHITECTURE.md) and [Operations](docs/OPERATIONS.md).

## Suggested GitHub topics

`devsecops` `sast` `dast` `semgrep` `owasp-zap` `github-actions` `application-security` `python`

## License

MIT. See [LICENSE](LICENSE).

**Por Mar Villanueva Herrero**
