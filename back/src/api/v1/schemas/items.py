from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field, field_validator


class ItemCreate(BaseModel):
    name: str = Field(min_length=1, max_length=120)
    description: str | None = None


class ItemPatch(BaseModel):
    """Absent field = untouched. `description: null` clears it; `name: null` is rejected."""

    name: str | None = Field(default=None, min_length=1, max_length=120)
    description: str | None = None

    @field_validator("name")
    @classmethod
    def name_not_null(cls, value: str | None) -> str | None:
        # Only runs when the client sent `name`, so None here means an explicit null.
        if value is None:
            raise ValueError("name cannot be null")
        return value


class ItemResponse(BaseModel):
    """`owner_uid` is deliberately absent: it never leaves the API."""

    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    description: str | None
    created_at: datetime
    updated_at: datetime
