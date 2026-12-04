#!/usr/bin/env bash
# Run the attest TLS-verification proof in a pinned Python image. A self-signed
# HTTPS server and the client both run inside the container on 127.0.0.1 (no
# published ports).
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1
docker run --rm -v "$PWD":/w -w /w python:3.12-slim sh -c '
  pip install -q -r requirements.txt >/dev/null 2>&1
  python3 tests/test_attest.py
'
