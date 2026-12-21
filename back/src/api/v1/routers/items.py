from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, status

from src.api.v1.dependencies.auth import CurrentUser
from src.api.v1.dependencies.items import (
    create_item_use_case,
    delete_item_use_case,
    get_item_use_case,
    list_items_use_case,
    update_item_use_case,
)
from src.api.v1.schemas.items import ItemCreate, ItemPatch, ItemResponse
from src.helpers.patching import UNSET
from src.items.application.use_cases import (
    CreateItemUseCase,
    DeleteItemUseCase,
    GetItemUseCase,
    ListItemsUseCase,
    UpdateItemUseCase,
)
from src.items.domain.repositories import ItemNotFoundError

router = APIRouter()


def _not_found(error: ItemNotFoundError) -> HTTPException:
    return HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(error))


@router.get("", response_model=list[ItemResponse])
async def list_items(
    user: CurrentUser,
    use_case: Annotated[ListItemsUseCase, Depends(list_items_use_case)],
    search: str | None = None,
) -> list[ItemResponse]:
    """The caller's items, ordered by id. `search` matches name or description (case-insensitive)."""
    items = await use_case.execute(user.uid, search)
    return [ItemResponse.model_validate(item) for item in items]


@router.post("", response_model=ItemResponse, status_code=status.HTTP_201_CREATED)
async def create_item(
    body: ItemCreate,
    user: CurrentUser,
    use_case: Annotated[CreateItemUseCase, Depends(create_item_use_case)],
) -> ItemResponse:
    item = await use_case.execute(user.uid, name=body.name, description=body.description)
    return ItemResponse.model_validate(item)


@router.get("/{item_id}", response_model=ItemResponse)
async def get_item(
    item_id: int,
    user: CurrentUser,
    use_case: Annotated[GetItemUseCase, Depends(get_item_use_case)],
) -> ItemResponse:
    try:
        item = await use_case.execute(user.uid, item_id)
    except ItemNotFoundError as error:
        raise _not_found(error) from error
    return ItemResponse.model_validate(item)


@router.patch("/{item_id}", response_model=ItemResponse)
async def update_item(
    item_id: int,
    body: ItemPatch,
    user: CurrentUser,
    use_case: Annotated[UpdateItemUseCase, Depends(update_item_use_case)],
) -> ItemResponse:
    """Partial update: a field absent from the body is left untouched."""
    sent = body.model_fields_set
    try:
        item = await use_case.execute(
            user.uid,
            item_id,
            # `model_fields_set` is what separates "absent" from "sent as null".
            name=body.name if "name" in sent and body.name is not None else UNSET,
            description=body.description if "description" in sent else UNSET,
        )
    except ItemNotFoundError as error:
        raise _not_found(error) from error
    return ItemResponse.model_validate(item)


@router.delete("/{item_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_item(
    item_id: int,
    user: CurrentUser,
    use_case: Annotated[DeleteItemUseCase, Depends(delete_item_use_case)],
) -> None:
    try:
        await use_case.execute(user.uid, item_id)
    except ItemNotFoundError as error:
        raise _not_found(error) from error
