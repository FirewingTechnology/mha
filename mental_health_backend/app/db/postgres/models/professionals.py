"""
app/db/postgres/models/professionals.py — Professional Entity Model
===================================================================
Clinical and supportive service providers (Psychiatrists, Doctors, Counselors, Mentors, etc.)
with clinical quarantine enforcement (default is_approved=False).
"""

import uuid
from datetime import datetime
from typing import Optional, List, Any
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy import String, Boolean, Integer, Float, Text, DateTime, ForeignKey, Index, Uuid, JSON
from app.db.postgres.base import Base, TimestampMixin

class Professional(Base, TimestampMixin):
    __tablename__ = "professionals"

    id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4
    )
    user_id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        unique=True,
        nullable=False,
        index=True
    )
    professional_type: Mapped[str] = mapped_column(
        String(32),
        nullable=False,
        index=True,
        comment="Provider type: psychiatrist, doctor, counselor, mentor, business_coach, buddy"
    )
    qualification: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    designation: Mapped[Optional[str]] = mapped_column(String(128), nullable=True)
    department: Mapped[Optional[str]] = mapped_column(String(128), nullable=True)
    license_number: Mapped[Optional[str]] = mapped_column(
        String(128),
        nullable=True,
        index=True,
        comment="Medical/Clinical license number required for healthcare governance"
    )
    experience_years: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    short_bio: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    consultation_mode: Mapped[Optional[str]] = mapped_column(String(64), nullable=True)
    languages: Mapped[Optional[Any]] = mapped_column(JSON, nullable=True)
    specializations: Mapped[Optional[Any]] = mapped_column(JSON, nullable=True)

    # Clinical Quarantine Governance
    is_approved: Mapped[bool] = mapped_column(
        Boolean,
        default=False,
        nullable=False,
        index=True,
        comment="Clinical quarantine: must remain False until approved by an admin"
    )
    approval_status: Mapped[str] = mapped_column(
        String(32),
        default="PENDING",
        nullable=False,
        index=True,
        comment="PENDING, APPROVED, REJECTED, SUSPENDED"
    )
    approved_by: Mapped[Optional[uuid.UUID]] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True
    )
    approved_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime(timezone=True),
        nullable=True
    )

    # Realtime Presence & Public Reputation
    live_status: Mapped[str] = mapped_column(
        String(32),
        default="offline",
        nullable=False,
        index=True,
        comment="online, offline, busy"
    )
    rating: Mapped[float] = mapped_column(Float, default=5.00, nullable=False)
    total_reviews: Mapped[int] = mapped_column(Integer, default=0, nullable=False)

    # Relationships
    user: Mapped["User"] = relationship(
        "User",
        foreign_keys=[user_id],
        back_populates="professional"
    )
    rates: Mapped[Optional["ProfessionalRate"]] = relationship(
        "ProfessionalRate",
        back_populates="professional",
        uselist=False,
        cascade="all, delete-orphan"
    )
    verifications: Mapped[List["ProfessionalVerification"]] = relationship(
        "ProfessionalVerification",
        back_populates="professional",
        cascade="all, delete-orphan"
    )

    __table_args__ = (
        Index("idx_prof_type_approved", "professional_type", "is_approved"),
        Index("idx_prof_live_status", "live_status"),
    )

    def __repr__(self) -> str:
        return (
            f"<Professional(id={self.id}, user_id={self.user_id}, "
            f"type='{self.professional_type}', is_approved={self.is_approved})>"
        )
