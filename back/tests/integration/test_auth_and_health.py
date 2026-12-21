from httpx import AsyncClient

from tests.integration.conftest import TEST_EMAIL, TEST_UID


async def test_health_needs_no_auth(anonymous_client: AsyncClient) -> None:
    response = await anonymous_client.get("/api/v1/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


async def test_me_without_token_is_401(anonymous_client: AsyncClient) -> None:
    response = await anonymous_client.get("/api/v1/me")

    assert response.status_code == 401
    assert response.json() == {"detail": "Invalid or missing token"}


async def test_garbage_token_is_401(anonymous_client: AsyncClient) -> None:
    response = await anonymous_client.get("/api/v1/items", headers={"Authorization": "Bearer not-a-jwt"})

    assert response.status_code == 401
    assert response.json() == {"detail": "Invalid or missing token"}


async def test_me_returns_the_token_identity(client: AsyncClient) -> None:
    response = await client.get("/api/v1/me")

    assert response.status_code == 200
    assert response.json() == {"uid": TEST_UID, "email": TEST_EMAIL}
