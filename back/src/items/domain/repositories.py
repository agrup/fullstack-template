from typing import Protocol

from src.helpers.patching import UNSET, UnsetType
from src.items.domain.entities import Item


class ItemNotFoundError(Exception):
    """The id does not exist *for this owner* — another user's item raises this too."""

    def __init__(self, item_id: int) -> None:
        self.item_id = item_id
        super().__init__(f"Item {item_id} not found")


class IItemRepository(Protocol):
    """Every method is scoped by `owner_uid`; there is no unscoped access."""

    async def list(self, owner_uid: str, search: str | None = None) -> list[Item]: ...

    async def get(self, owner_uid: str, item_id: int) -> Item: ...

    async def create(self, owner_uid: str, name: str, description: str | None) -> Item: ...

    async def update(
        self,
        owner_uid: str,
        item_id: int,
        name: str | UnsetType = UNSET,
        description: str | None | UnsetType = UNSET,
    ) -> Item:
        """Write the provided fields; an UNSET field is left untouched."""
        ...

    async def delete(self, owner_uid: str, item_id: int) -> None: ...
