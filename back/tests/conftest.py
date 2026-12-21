import os
from pathlib import Path

from dotenv import dotenv_values

# Must run before anything imports `src`: Settings and the engine read DATABASE_URL at import time.
# The API under test talks to the test database, never to the dev one. Precedence: environment, then back/.env.
_dotenv = dotenv_values(Path(__file__).resolve().parents[1] / ".env")
os.environ["DATABASE_URL"] = (
    os.environ.get("TEST_DATABASE_URL")
    or _dotenv.get("TEST_DATABASE_URL")
    or "postgresql+asyncpg://app:app@localhost:5432/app_test"
)
# Never reach a real Firebase project from the suite. Emulator mode makes firebase-admin verify tokens
# offline without Google credentials (a CI runner has none); the host is never contacted for verification.
os.environ["FIREBASE_AUTH_EMULATOR_HOST"] = "localhost:9099"
os.environ["FIREBASE_PROJECT_ID"] = "demo-myapp"
os.environ["OTEL_EXPORTER_OTLP_ENDPOINT"] = ""
