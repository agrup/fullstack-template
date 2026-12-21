from datetime import UTC, datetime

from src.helpers.patching import UNSET, UnsetType
from src.items.domain.entities import Item
from src.items.domain.repositories import ItemNotFoundError


class InMemoryItemRepository:
    """Satisfies IItemRepository without a database — enough to test use-case logic."""

    def __init__(self) -> None:
        self.items: dict[int, Item] = {}
        self._next_id = 1

    async def list(self, owner_uid: str, search: str | None = None) -> list[Item]:
        found = [item for item in self.items.values() if item.owner_uid == owner_uid]
        if search:
            needle = search.lower()
            found = [i for i in found if needle in i.name.lower() or needle in (i.description or "").lower()]
        return sorted(found, key=lambda item: item.id)

    async def get(self, owner_uid: str, item_id: int) -> Item:
        item = self.items.get(item_id)
        if item is None or item.owner_uid != owner_uid:
            raise ItemNotFoundError(item_id)
        return item

    async def create(self, owner_uid: str, name: str, description: str | None) -> Item:
        now = datetime.now(UTC)
        item = Item(self._next_id, owner_uid, name, description, now, now)
        self.items[item.id] = item
        self._next_id += 1
        return item

    async def update(
        self,
        owner_uid: str,
        item_id: int,
        name: str | UnsetType = UNSET,
        description: str | None | UnsetType = UNSET,
    ) -> Item:
        current = await self.get(owner_uid, item_id)
        if isinstance(name, UnsetType) and isinstance(description, UnsetType):
            return current
        updated = Item(
            id=current.id,
            owner_uid=current.owner_uid,
            name=current.name if isinstance(name, UnsetType) else name,
            description=current.description if isinstance(description, UnsetType) else description,
            created_at=current.created_at,
            updated_at=datetime.now(UTC),
        )
        self.items[item_id] = updated
        return updated

    async def delete(self, owner_uid: str, item_id: int) -> None:
        await self.get(owner_uid, item_id)
        del self.items[item_id]
