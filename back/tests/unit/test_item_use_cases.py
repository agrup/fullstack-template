import pytest

from src.items.application.use_cases import (
    CreateItemUseCase,
    DeleteItemUseCase,
    GetItemUseCase,
    ListItemsUseCase,
    UpdateItemUseCase,
)
from src.items.domain.repositories import ItemNotFoundError
from tests.unit.fake_item_repository import InMemoryItemRepository

OWNER = "user-a"
OTHER = "user-b"


@pytest.fixture
def repo() -> InMemoryItemRepository:
    return InMemoryItemRepository()


async def test_create_trims_name_and_blanks_description(repo: InMemoryItemRepository) -> None:
    item = await CreateItemUseCase(repo).execute(OWNER, "  Lamp  ", "   ")

    assert item.name == "Lamp"
    assert item.description is None
    assert item.owner_uid == OWNER


async def test_list_is_scoped_to_owner_and_filtered_by_search(repo: InMemoryItemRepository) -> None:
    create = CreateItemUseCase(repo)
    await create.execute(OWNER, "Desk lamp")
    await create.execute(OWNER, "Chair", "goes with the desk")
    await create.execute(OWNER, "Sofa")
    await create.execute(OTHER, "Desk")

    everything = await ListItemsUseCase(repo).execute(OWNER)
    matching = await ListItemsUseCase(repo).execute(OWNER, "  DESK ")

    assert [item.name for item in everything] == ["Desk lamp", "Chair", "Sofa"]
    assert [item.name for item in matching] == ["Desk lamp", "Chair"]


async def test_get_another_owners_item_raises_not_found(repo: InMemoryItemRepository) -> None:
    item = await CreateItemUseCase(repo).execute(OTHER, "Private")

    with pytest.raises(ItemNotFoundError):
        await GetItemUseCase(repo).execute(OWNER, item.id)


async def test_update_writes_only_sent_fields(repo: InMemoryItemRepository) -> None:
    item = await CreateItemUseCase(repo).execute(OWNER, "Old", "keep me")

    renamed = await UpdateItemUseCase(repo).execute(OWNER, item.id, name=" New ")
    cleared = await UpdateItemUseCase(repo).execute(OWNER, item.id, description=None)

    assert (renamed.name, renamed.description) == ("New", "keep me")
    assert (cleared.name, cleared.description) == ("New", None)


async def test_update_missing_item_raises_not_found(repo: InMemoryItemRepository) -> None:
    with pytest.raises(ItemNotFoundError):
        await UpdateItemUseCase(repo).execute(OWNER, 999, name="x")


async def test_delete_removes_only_own_item(repo: InMemoryItemRepository) -> None:
    item = await CreateItemUseCase(repo).execute(OWNER, "Gone soon")

    with pytest.raises(ItemNotFoundError):
        await DeleteItemUseCase(repo).execute(OTHER, item.id)
    await DeleteItemUseCase(repo).execute(OWNER, item.id)

    assert await ListItemsUseCase(repo).execute(OWNER) == []
