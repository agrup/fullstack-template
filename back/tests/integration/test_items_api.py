from datetime import datetime

from httpx import AsyncClient

from tests.integration.conftest import UserSwitcher

ITEMS = "/api/v1/items"


async def test_create_and_get(client: AsyncClient) -> None:
    created = await client.post(ITEMS, json={"name": " Lamp ", "description": "desk"})

    assert created.status_code == 201
    body = created.json()
    assert set(body) == {"id", "name", "description", "created_at", "updated_at"}
    assert (body["name"], body["description"]) == ("Lamp", "desk")
    datetime.fromisoformat(body["created_at"])

    fetched = await client.get(f"{ITEMS}/{body['id']}")
    assert fetched.status_code == 200
    assert fetched.json() == body


async def test_create_validates_name(client: AsyncClient) -> None:
    assert (await client.post(ITEMS, json={"name": ""})).status_code == 422
    assert (await client.post(ITEMS, json={"name": "x" * 121})).status_code == 422
    assert (await client.post(ITEMS, json={})).status_code == 422


async def test_list_orders_by_id_and_searches(client: AsyncClient) -> None:
    for name in ("Desk lamp", "Chair", "Desk"):
        await client.post(ITEMS, json={"name": name})

    everything = (await client.get(ITEMS)).json()
    matching = (await client.get(ITEMS, params={"search": "desk"})).json()

    assert [item["name"] for item in everything] == ["Desk lamp", "Chair", "Desk"]
    assert [item["name"] for item in matching] == ["Desk lamp", "Desk"]


async def test_patch_updates_only_sent_fields(client: AsyncClient) -> None:
    item = (await client.post(ITEMS, json={"name": "Old", "description": "keep"})).json()

    renamed = await client.patch(f"{ITEMS}/{item['id']}", json={"name": "New"})
    cleared = await client.patch(f"{ITEMS}/{item['id']}", json={"description": None})

    assert renamed.status_code == 200
    assert (renamed.json()["name"], renamed.json()["description"]) == ("New", "keep")
    assert (cleared.json()["name"], cleared.json()["description"]) == ("New", None)
    assert datetime.fromisoformat(cleared.json()["updated_at"]) >= datetime.fromisoformat(item["updated_at"])


async def test_patch_rejects_null_name(client: AsyncClient) -> None:
    item = (await client.post(ITEMS, json={"name": "Keep"})).json()

    response = await client.patch(f"{ITEMS}/{item['id']}", json={"name": None})

    assert response.status_code == 422


async def test_delete_then_404(client: AsyncClient) -> None:
    item = (await client.post(ITEMS, json={"name": "Gone"})).json()

    assert (await client.delete(f"{ITEMS}/{item['id']}")).status_code == 204
    assert (await client.get(f"{ITEMS}/{item['id']}")).status_code == 404
    assert (await client.delete(f"{ITEMS}/{item['id']}")).status_code == 404
    assert (await client.patch(f"{ITEMS}/{item['id']}", json={"name": "x"})).status_code == 404


async def test_items_are_invisible_to_other_users(client: AsyncClient, as_user: UserSwitcher) -> None:
    mine = (await client.post(ITEMS, json={"name": "Mine"})).json()

    as_user("someone-else", None)

    assert (await client.get(ITEMS)).json() == []
    assert (await client.get(f"{ITEMS}/{mine['id']}")).status_code == 404
    assert (await client.patch(f"{ITEMS}/{mine['id']}", json={"name": "x"})).status_code == 404
    assert (await client.delete(f"{ITEMS}/{mine['id']}")).status_code == 404
