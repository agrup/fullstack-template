from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from src.api.v1.router import v1_router
from src.core.config import settings
from src.core.trace import setup_tracing
from src.logging import configure_logging
from src.middlewares import LoggingMiddleware

configure_logging(settings.log_level)


def create_app() -> FastAPI:
    app = FastAPI(title="My App API", version="0.1.0")
    app.include_router(v1_router)
    app.add_middleware(LoggingMiddleware)
    # Added last so it wraps everything, including error responses.
    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.allowed_origins,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )
    setup_tracing(app)
    return app


app = create_app()
