#!/usr/bin/env bash
# Apply every pending Alembic revision to DATABASE_URL (from the env or back/.env).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../src"

uv run alembic upgrade head
