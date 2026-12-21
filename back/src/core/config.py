import json
from enum import StrEnum
from pathlib import Path
from typing import Annotated, Any

from pydantic import field_validator
from pydantic_settings import BaseSettings, NoDecode, SettingsConfigDict

# Anchored to `back/` so the file is found no matter where the process starts (uvicorn, alembic, pytest).
ENV_FILE = Path(__file__).parents[2] / ".env"


class Env(StrEnum):
    local = "local"
    stage = "stage"
    production = "production"


class Settings(BaseSettings):
    # frozen → immutable; extra="ignore" → unknown env vars (e.g. TEST_DATABASE_URL) are skipped.
    model_config = SettingsConfigDict(frozen=True, extra="ignore", env_file=ENV_FILE, env_file_encoding="utf-8")

    project_name: str = "myapp"
    env: Env = Env.local

    database_url: str = "postgresql+asyncpg://app:app@localhost:5432/app"
    database_pool_size: int = 5
    database_max_overflow: int = 10

    firebase_project_id: str = "demo-myapp"
    # When set, firebase-admin verifies tokens against the local Auth emulator instead of Google.
    firebase_auth_emulator_host: str = ""

    # JSON array or comma-separated string, so it can travel as a plain env var from Terraform.
    # NoDecode: otherwise pydantic-settings json.loads the raw value and dies on the comma form.
    allowed_origins: Annotated[list[str], NoDecode] = ["http://localhost:5173"]

    log_level: str = "INFO"
    # Empty = tracing disabled. Otherwise an OTLP/HTTP collector, e.g. http://localhost:4318.
    otel_exporter_otlp_endpoint: str = ""

    @field_validator("allowed_origins", mode="before")
    @classmethod
    def parse_origins(cls, value: Any) -> Any:
        if isinstance(value, str):
            stripped = value.strip()
            if stripped.startswith("["):
                return json.loads(stripped)
            return [origin.strip() for origin in stripped.split(",") if origin.strip()]
        return value


settings = Settings()
