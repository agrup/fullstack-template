from fastapi import APIRouter

from src.api.v1.schemas.common import HealthResponse

router = APIRouter()


@router.get("/health", response_model=HealthResponse)
async def health() -> HealthResponse:
    """Liveness probe. No auth and no database access, so it stays cheap for Cloud Run."""
    return HealthResponse(status="ok")
