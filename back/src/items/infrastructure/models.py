from sqlalchemy import String, Text
from sqlalchemy.orm import Mapped, mapped_column

from src.core.database import SQLBase, TimestampMixin


class ItemModel(TimestampMixin, SQLBase):
    __tablename__ = "items"

    id: Mapped[int] = mapped_column(primary_key=True)
    owner_uid: Mapped[str] = mapped_column(String(128), index=True)
    name: Mapped[str] = mapped_column(String(120))
    description: Mapped[str | None] = mapped_column(Text)
