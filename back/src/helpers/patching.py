"""Sentinel for partial updates.

`None` cannot mean both "clear this column" and "the client did not send it". `UNSET` is the
third state: a field whose value is UNSET was absent from the request and must not be touched.
"""

from typing import Literal, Self


class UnsetType:
    _instance: "UnsetType | None" = None

    def __new__(cls) -> Self:
        if cls._instance is None:
            cls._instance = super().__new__(cls)
        return cls._instance  # type: ignore[return-value]

    def __repr__(self) -> Literal["UNSET"]:
        return "UNSET"

    def __bool__(self) -> Literal[False]:
        return False


UNSET = UnsetType()
