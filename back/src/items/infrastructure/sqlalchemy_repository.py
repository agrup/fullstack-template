from sqlalchemy import delete, func, or_, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from src.helpers.patching import UNSET, UnsetType
from src.items.domain.entities import Item
from src.items.domain.repositories import ItemNotFoundError
from src.items.infrastructure.models import ItemModel


class SQLAlchemyItemRepository:
    """Every statement filters by `owner_uid`, without exception. Each write commits its own transaction."""

    def __init__(self, session: AsyncSession) -> None:
        self._session = session

    async def list(self, owner_uid: str, search: str | None = None) -> list[Item]:
        statement = select(ItemModel).where(ItemModel.owner_uid == owner_uid)
        if search:
            pattern = f"%{search}%"
            statement = statement.where(or_(ItemModel.name.ilike(pattern), ItemModel.description.ilike(pattern)))
        rows = await self._session.scalars(statement.order_by(ItemModel.id))
        return [_to_entity(row) for row in rows]

    async def get(self, owner_uid: str, item_id: int) -> Item:
        row = await self._session.scalar(
            select(ItemModel).where(ItemModel.id == item_id, ItemModel.owner_uid == owner_uid)
        )
        if row is None:
            raise ItemNotFoundError(item_id)
        return _to_entity(row)

    async def create(self, owner_uid: str, name: str, description: str | None) -> Item:
        row = ItemModel(owner_uid=owner_uid, name=name, description=description)
        self._session.add(row)
        await self._session.flush()
        await self._session.refresh(row)
        await self._session.commit()
        return _to_entity(row)

    async def update(
        self,
        owner_uid: str,
        item_id: int,
        name: str | UnsetType = UNSET,
        description: str | None | UnsetType = UNSET,
    ) -> Item:
        changes: dict[str, object] = {}
        if not isinstance(name, UnsetType):
            changes["name"] = name
        if not isinstance(description, UnsetType):
            changes["description"] = description
        if not changes:
            # Nothing to write: a no-op PATCH must not move updated_at.
            return await self.get(owner_uid, item_id)

        changes["updated_at"] = func.now()
        result = await self._session.execute(
            update(ItemModel)
            .where(ItemModel.id == item_id, ItemModel.owner_uid == owner_uid)
            .values(**changes)
            .returning(ItemModel)
        )
        row = result.scalar_one_or_none()
        if row is None:
            await self._session.rollback()
            raise ItemNotFoundError(item_id)
        entity = _to_entity(row)
        await self._session.commit()
        return entity

    async def delete(self, owner_uid: str, item_id: int) -> None:
        result = await self._session.execute(
            delete(ItemModel).where(ItemModel.id == item_id, ItemModel.owner_uid == owner_uid).returning(ItemModel.id)
        )
        if result.scalar_one_or_none() is None:
            await self._session.rollback()
            raise ItemNotFoundError(item_id)
        await self._session.commit()


def _to_entity(row: ItemModel) -> Item:
    return Item(
        id=row.id,
        owner_uid=row.owner_uid,
        name=row.name,
        description=row.description,
        created_at=row.created_at,
        updated_at=row.updated_at,
    )
