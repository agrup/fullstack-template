from collections.abc import AsyncIterator

from sqlalchemy.ext.asyncio import AsyncSession

from src.core.database import SessionFactory


async def db_session() -> AsyncIterator[AsyncSession]:
    """One session per request; anything left uncommitted is rolled back on close."""
    async with SessionFactory() as session:
        yield session
