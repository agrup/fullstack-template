from typing import Annotated

from fastapi import Depends
from sqlalchemy.ext.asyncio import AsyncSession

from src.api.v1.dependencies.db import db_session
from src.items.application.use_cases import (
    CreateItemUseCase,
    DeleteItemUseCase,
    GetItemUseCase,
    ListItemsUseCase,
    UpdateItemUseCase,
)
from src.items.domain.repositories import IItemRepository
from src.items.infrastructure.sqlalchemy_repository import SQLAlchemyItemRepository


def item_repository(session: Annotated[AsyncSession, Depends(db_session)]) -> IItemRepository:
    return SQLAlchemyItemRepository(session)


RepoDep = Annotated[IItemRepository, Depends(item_repository)]


def list_items_use_case(repo: RepoDep) -> ListItemsUseCase:
    return ListItemsUseCase(repo)


def get_item_use_case(repo: RepoDep) -> GetItemUseCase:
    return GetItemUseCase(repo)


def create_item_use_case(repo: RepoDep) -> CreateItemUseCase:
    return CreateItemUseCase(repo)


def update_item_use_case(repo: RepoDep) -> UpdateItemUseCase:
    return UpdateItemUseCase(repo)


def delete_item_use_case(repo: RepoDep) -> DeleteItemUseCase:
    return DeleteItemUseCase(repo)
