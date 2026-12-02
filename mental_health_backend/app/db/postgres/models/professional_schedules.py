"""
app/db/postgres/models/professional_schedules.py — Professional Schedule Model
==============================================================================
Weekly availability templates and slot allocation parameters for healthcare practitioners.
"""

import uuid
from typing import Optional
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy import String, Integer, Boolean, ForeignKey, Index, Uuid, UniqueConstraint
from app.db.postgres.base import Base, TimestampMixin

class ProfessionalSchedule(Base, TimestampMixin):
    __tablename__ = "professional_schedules"

    id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4
    )
    professional_id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("professionals.id", ondelete="CASCADE"),
        nullable=False,
        index=True
    )
    day_of_week: Mapped[str] = mapped_column(
        String(16),
        nullable=False,
        comment="Day name e.g. Monday, Tuesday, Wednesday, Thursday, Friday, Saturday, Sunday"
    )
    start_time: Mapped[str] = mapped_column(
        String(16),
        nullable=False,
        comment="Slot start time string e.g. 09:00 AM or 09:00"
    )
    end_time: Mapped[str] = mapped_column(
        String(16),
        nullable=False,
        comment="Slot end time string e.g. 05:00 PM or 17:00"
    )
    slot_duration_minutes: Mapped[int] = mapped_column(
        Integer,
        default=45,
        nullable=False
    )
    buffer_minutes: Mapped[int] = mapped_column(
        Integer,
        default=15,
        nullable=False
    )
    is_active: Mapped[bool] = mapped_column(
        Boolean,
        default=True,
        nullable=False
    )

    # Relationships
    professional: Mapped["Professional"] = relationship(
        "Professional",
        backref="schedules"
    )

    __table_args__ = (
        Index("idx_schedule_prof_day", "professional_id", "day_of_week"),
    )
