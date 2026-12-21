from typing import Annotated

import structlog
from fastapi import Depends, HTTPException, status
from fastapi.concurrency import run_in_threadpool
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from src.core.security import AuthPayload, InvalidTokenError, verify_id_token

logger = structlog.get_logger(__name__)

_bearer = HTTPBearer(auto_error=False)
_UNAUTHORIZED = HTTPException(
    status_code=status.HTTP_401_UNAUTHORIZED,
    detail="Invalid or missing token",
    headers={"WWW-Authenticate": "Bearer"},
)


async def get_current_user(
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer)],
) -> AuthPayload:
    """The caller's verified identity. Tests override this dependency with a fixed uid."""
    if credentials is None:
        raise _UNAUTHORIZED
    try:
        # firebase-admin is synchronous (it may fetch Google's public keys): keep it off the event loop.
        payload = await run_in_threadpool(verify_id_token, credentials.credentials)
    except InvalidTokenError as error:
        logger.debug("token rejected", reason=str(error))
        raise _UNAUTHORIZED from error
    structlog.contextvars.bind_contextvars(user_uid=payload.uid)
    return payload


CurrentUser = Annotated[AuthPayload, Depends(get_current_user)]
