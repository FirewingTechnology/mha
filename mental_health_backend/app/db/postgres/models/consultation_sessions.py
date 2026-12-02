"""
app/db/postgres/models/consultation_sessions.py — Live Teleconsultation Session Model
=====================================================================================
Live RTC teleconsultation session tracking with precise duration metrics,
reverse wallet deductions, and zero-leakage 85/15 practitioner split.
"""

import uuid
from datetime import datetime
from typing import Optional
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy import String, Integer, BigInteger, DateTime, ForeignKey, CheckConstraint, Index, Uuid
from app.db.postgres.base import Base, TimestampMixin

class ConsultationSession(Base, TimestampMixin):
    __tablename__ = "consultation_sessions"

    id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4
    )
    session_id: Mapped[str] = mapped_column(
        String(64),
        unique=True,
        nullable=False,
        index=True,
        comment="Authoritative business session ID matching live_sessions.sessionId"
    )
    patient_id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("users.id", ondelete="RESTRICT"),
        nullable=False,
        index=True
    )
    professional_id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("professionals.id", ondelete="RESTRICT"),
        nullable=False,
        index=True
    )
    mode: Mapped[str] = mapped_column(
        String(32),
        default="video",
        nullable=False,
        comment="video, voice, or chat"
    )
    status: Mapped[str] = mapped_column(
        String(32),
        default="INITIATED",
        nullable=False,
        index=True,
        comment="INITIATED, WAITING_FOR_EXPERT, ACTIVE, RECONNECTING, COMPLETED, TERMINATED, CANCELLED"
    )
    channel_name: Mapped[Optional[str]] = mapped_column(
        String(128),
        nullable=True,
        comment="RTC room / ZegoCloud room channel name"
    )
    rate_snapshot_paise: Mapped[int] = mapped_column(
        BigInteger,
        default=0,
        nullable=False,
        comment="Rate per minute snapshot in integer paise at session initiation"
    )
    platform_commission_percent: Mapped[int] = mapped_column(
        Integer,
        default=15,
        nullable=False,
        comment="Platform commission percentage (default 15%)"
    )
    started_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime(timezone=True),
        nullable=True
    )
    connected_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime(timezone=True),
        nullable=True
    )
    ended_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime(timezone=True),
        nullable=True
    )
    duration_seconds: Mapped[int] = mapped_column(
        Integer,
        default=0,
        nullable=False
    )
    billable_minutes: Mapped[int] = mapped_column(
        Integer,
        default=0,
        nullable=False
    )
    gross_amount_paise: Mapped[int] = mapped_column(
        BigInteger,
        default=0,
        nullable=False,
        comment="Total gross charged to patient wallet in integer paise"
    )
    expert_earnings_paise: Mapped[int] = mapped_column(
        BigInteger,
        default=0,
        nullable=False,
        comment="Authoritative 85% practitioner earnings in integer paise"
    )
    platform_commission_paise: Mapped[int] = mapped_column(
        BigInteger,
        default=0,
        nullable=False,
        comment="Authoritative 15% platform commission in integer paise"
    )
    termination_reason: Mapped[Optional[str]] = mapped_column(
        String(128),
        nullable=True,
        comment="user_ended, expert_ended, timeout, balance_exhausted, network_failure"
    )
    legacy_mongo_id: Mapped[Optional[str]] = mapped_column(
        String(64),
        nullable=True,
        index=True
    )

    # Relationships
    patient: Mapped["User"] = relationship(
        "User",
        foreign_keys=[patient_id],
        backref="consultation_sessions"
    )
    professional: Mapped["Professional"] = relationship(
        "Professional",
        foreign_keys=[professional_id],
        backref="consultation_sessions"
    )

    __table_args__ = (
        CheckConstraint("duration_seconds >= 0", name="ck_session_duration_non_negative"),
        CheckConstraint("gross_amount_paise >= 0", name="ck_session_gross_paise_non_negative"),
        CheckConstraint("expert_earnings_paise >= 0", name="ck_session_earnings_paise_non_negative"),
        CheckConstraint("platform_commission_paise >= 0", name="ck_session_commission_paise_non_negative"),
        Index("idx_sessions_patient_status", "patient_id", "status"),
        Index("idx_sessions_prof_status", "professional_id", "status"),
    )
