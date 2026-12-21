from fastapi import APIRouter

from src.api.v1.routers import health, items, me

v1_router = APIRouter(prefix="/api/v1")
v1_router.include_router(health.router, tags=["health"])
v1_router.include_router(me.router, tags=["me"])
v1_router.include_router(items.router, prefix="/items", tags=["items"])
