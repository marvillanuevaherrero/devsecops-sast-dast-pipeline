#!/usr/bin/env bash
set -euo pipefail
mkdir -p reports
# The target MUST be a local, authorized lab. Never scan third-party systems.
docker compose up --build -d
trap 'docker compose down' EXIT
for i in $(seq 1 45); do
  if curl --fail --silent http://127.0.0.1:8080/health >/dev/null; then break; fi
  sleep 2
done
curl --fail http://127.0.0.1:8080/health
# Linux Docker host networking: the ZAP container reaches the host-bound lab.
# On Docker Desktop use host.docker.internal; see README for alternatives.
docker run --rm --add-host host.docker.internal:host-gateway   -v "$(pwd)/reports:/zap/wrk:rw"   ghcr.io/zaproxy/zaproxy:stable zap-baseline.py   -t http://host.docker.internal:8080 -m 1 -J zap.json -r zap.html
