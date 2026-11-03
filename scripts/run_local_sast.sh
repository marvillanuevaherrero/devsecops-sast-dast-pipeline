#!/usr/bin/env bash
set -euo pipefail
mkdir -p reports
semgrep scan --config .semgrep.yml --error --json --output reports/semgrep.json demo_app
semgrep scan --config p/python --config p/security-audit --error --json --output reports/semgrep-community.json demo_app
