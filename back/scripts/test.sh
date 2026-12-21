#!/usr/bin/env bash
# Run the whole suite (unit + integration). Integration tests need Postgres with the `app_test`
# database (`make up` provides it); override with TEST_DATABASE_URL. Extra args go to pytest.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

uv run coverage run -m pytest "$@"
uv run coverage report -m
