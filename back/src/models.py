"""Import every SQLAlchemy model here so Alembic autogenerate sees the full metadata."""

from src.items.infrastructure.models import ItemModel

__all__ = ["ItemModel"]
