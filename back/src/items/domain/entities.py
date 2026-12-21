from dataclasses import dataclass
from datetime import datetime


@dataclass(frozen=True, slots=True)
class Item:
    id: int
    owner_uid: str
    name: str
    description: str | None
    created_at: datetime
    updated_at: datetime
