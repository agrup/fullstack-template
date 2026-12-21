from fastapi import APIRouter

from src.api.v1.dependencies.auth import CurrentUser
from src.api.v1.schemas.common import MeResponse

router = APIRouter()


@router.get("/me", response_model=MeResponse)
async def me(user: CurrentUser) -> MeResponse:
    """The identity carried by the bearer token."""
    return MeResponse(uid=user.uid, email=user.email)
