"""Item model for sample CRUD operations."""

from datetime import datetime, timezone
from uuid import uuid4

from pydantic import BaseModel, Field


class Item(BaseModel):
    """Represents a single item in the system."""

    id: str = Field(default_factory=lambda: str(uuid4()))
    name: str
    description: str | None = None
    price: float = Field(ge=0.0)
    created_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))
    updated_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))


class ItemCreate(BaseModel):
    """Request model for creating an item."""

    name: str = Field(min_length=1, max_length=200)
    description: str | None = None
    price: float = Field(ge=0.0, le=1000000.0)


class ItemUpdate(BaseModel):
    """Request model for updating an item."""

    name: str | None = Field(default=None, min_length=1, max_length=200)
    description: str | None = None
    price: float | None = Field(default=None, ge=0.0, le=1000000.0)