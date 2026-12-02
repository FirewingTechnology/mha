"""
app/db/postgres/base.py — Declarative Base, Mixins & Model Serialization
========================================================================
Foundational classes for all PostgreSQL relational models using SQLAlchemy 2.0.
"""

from datetime import datetime, timezone
from typing import Any, Dict
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column
from sqlalchemy import DateTime, Boolean, func

class Base(DeclarativeBase):
    """Root declarative base class for all SQLAlchemy 2.0 models."""
    
    def to_dict(self) -> Dict[str, Any]:
        """Serializes model attributes to a standard dictionary."""
        result = {}
        for col in self.__table__.columns:
            val = getattr(self, col.name)
            if isinstance(val, datetime):
                result[col.name] = val.isoformat()
            else:
                result[col.name] = val
        return result

    def __repr__(self) -> str:
        attrs = [f"{c.name}={getattr(self, c.name)!r}" for c in self.__table__.columns[:3]]
        return f"<{self.__class__.__name__}({', '.join(attrs)})>"

class TimestampMixin:
    """Mixin that injects timezone-aware created_at and updated_at timestamps."""
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        server_default=func.now(),
        nullable=False
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        server_default=func.now(),
        onupdate=func.now(),
        nullable=False
    )

class SoftDeleteMixin:
    """Mixin for models requiring logical soft deletion rather than physical row removal."""
    is_deleted: Mapped[bool] = mapped_column(
        Boolean,
        default=False,
        nullable=False
    )
