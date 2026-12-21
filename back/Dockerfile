# ---- builder: resolve the locked dependencies into /app/.venv with uv
FROM python:3.13-slim-bookworm AS builder

COPY --from=ghcr.io/astral-sh/uv:0.9 /uv /usr/local/bin/uv

ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=never

WORKDIR /app
# Lockfile first so source edits do not bust the dependency layer.
COPY pyproject.toml uv.lock ./
# --compile-bytecode (via UV_COMPILE_BYTECODE): .pyc are built now, not on every cold start.
RUN uv sync --frozen --no-dev --no-install-project

# ---- runtime: no uv, no build tools, non-root
FROM python:3.13-slim-bookworm AS runtime

# Fixed ids above 10000 avoid clashing with host users.
RUN groupadd -g 10001 app && useradd -u 10000 -g app --no-create-home app

WORKDIR /app
COPY --from=builder --chown=app:app /app/.venv /app/.venv
COPY --chown=app:app src ./src
RUN /app/.venv/bin/python -m compileall -q src

ENV PATH="/app/.venv/bin:${PATH}" \
    PYTHONPATH=/app \
    ALEMBIC_CONFIG=/app/src/alembic.ini \
    PYTHONUNBUFFERED=1 \
    PORT=8000

USER app
EXPOSE 8000

# Migrations run from the same image as a Cloud Run Job with a plain `alembic upgrade head`:
# ALEMBIC_CONFIG points alembic at src/alembic.ini from any working directory.
# The shell form is only there to expand $PORT (Cloud Run injects it).
CMD ["sh", "-c", "exec uvicorn src.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
