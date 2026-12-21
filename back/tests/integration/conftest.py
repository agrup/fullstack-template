from collections.abc import AsyncIterator

import pytest
from httpx import ASGITransport, AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine
from sqlalchemy.pool import NullPool

from src import models  # noqa: F401  (registers every model on the metadata)
from src.api.v1.dependencies.auth import get_current_user
from src.api.v1.dependencies.db import db_session
from src.core.config import settings
from src.core.database import SQLBase
from src.core.security import AuthPayload
from src.main import app

TEST_UID = "test-user"
TEST_EMAIL = "test@example.com"


def pytest_collection_modifyitems(items: list[pytest.Item]) -> None:
    for item in items:
        if "tests/integration" in str(item.path):
            item.add_marker(pytest.mark.integration)


class UserSwitcher:
    """Overrides the auth dependency; call it to act as another uid mid-test."""

    def __call__(self, uid: str = TEST_UID, email: str | None = TEST_EMAIL) -> None:
        app.dependency_overrides[get_current_user] = lambda: AuthPayload(uid=uid, email=email)


@pytest.fixture
async def session_factory() -> AsyncIterator[async_sessionmaker[AsyncSession]]:
    """A clean schema per test. NullPool: no connection outlives the test's event loop."""
    engine = create_async_engine(settings.database_url, poolclass=NullPool)
    async with engine.begin() as connection:
        await connection.run_sync(SQLBase.metadata.drop_all)
        await connection.run_sync(SQLBase.metadata.create_all)
    yield async_sessionmaker(engine, class_=AsyncSession, expire_on_commit=False, autoflush=False)
    async with engine.begin() as connection:
        await connection.run_sync(SQLBase.metadata.drop_all)
    await engine.dispose()


@pytest.fixture
async def anonymous_client(session_factory: async_sessionmaker[AsyncSession]) -> AsyncIterator[AsyncClient]:
    """Real auth dependency: requests without a valid Firebase token get 401."""

    async def _session() -> AsyncIterator[AsyncSession]:
        async with session_factory() as session:
            yield session

    app.dependency_overrides[db_session] = _session
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as client:
        yield client
    app.dependency_overrides.clear()


@pytest.fixture
def as_user() -> UserSwitcher:
    return UserSwitcher()


@pytest.fixture
async def client(anonymous_client: AsyncClient, as_user: UserSwitcher) -> AsyncClient:
    as_user()
    return anonymous_client
