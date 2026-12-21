from pydantic import BaseModel


class HealthResponse(BaseModel):
    status: str


class MeResponse(BaseModel):
    uid: str
    email: str | None
