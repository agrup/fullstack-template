#!/usr/bin/env bash
# Generate a new Alembic revision from the difference between the models and the database.
# Usage: ./scripts/makemigrations.sh "add color to items"
# Read the generated file before committing it: autogenerate does not see everything
# (renames come out as drop + add, server defaults and enum changes need a manual check).
set -euo pipefail

if [ -z "${*:-}" ]; then
    echo 'Usage: ./scripts/makemigrations.sh "short description of the change"' >&2
    exit 1
fi

cd "$(dirname "${BASH_SOURCE[0]}")/../src"
uv run alembic revision --autogenerate -m "$*"
