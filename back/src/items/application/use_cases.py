"""Item use cases. `name` is trimmed on write; `description` is trimmed and blank becomes None."""

from src.helpers.patching import UNSET, UnsetType
from src.items.domain.entities import Item
from src.items.domain.repositories import IItemRepository


def _clean_description(description: str | None) -> str | None:
    if description is None:
        return None
    return description.strip() or None


class ListItemsUseCase:
    def __init__(self, repo: IItemRepository) -> None:
        self._repo = repo

    async def execute(self, owner_uid: str, search: str | None = None) -> list[Item]:
        needle = (search or "").strip() or None
        return await self._repo.list(owner_uid, needle)


class GetItemUseCase:
    def __init__(self, repo: IItemRepository) -> None:
        self._repo = repo

    async def execute(self, owner_uid: str, item_id: int) -> Item:
        return await self._repo.get(owner_uid, item_id)


class CreateItemUseCase:
    def __init__(self, repo: IItemRepository) -> None:
        self._repo = repo

    async def execute(self, owner_uid: str, name: str, description: str | None = None) -> Item:
        return await self._repo.create(owner_uid, name.strip(), _clean_description(description))


class UpdateItemUseCase:
    """PATCH semantics: only the fields the caller sent are written."""

    def __init__(self, repo: IItemRepository) -> None:
        self._repo = repo

    async def execute(
        self,
        owner_uid: str,
        item_id: int,
        name: str | UnsetType = UNSET,
        description: str | None | UnsetType = UNSET,
    ) -> Item:
        clean_name = name if isinstance(name, UnsetType) else name.strip()
        clean_description = description if isinstance(description, UnsetType) else _clean_description(description)
        return await self._repo.update(owner_uid, item_id, name=clean_name, description=clean_description)


class DeleteItemUseCase:
    def __init__(self, repo: IItemRepository) -> None:
        self._repo = repo

    async def execute(self, owner_uid: str, item_id: int) -> None:
        await self._repo.delete(owner_uid, item_id)
