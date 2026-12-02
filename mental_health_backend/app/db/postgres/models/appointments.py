"""
app/db/postgres/models/appointments.py — Telehealth Scheduled Appointment Model
================================================================================
Authoritative structured appointment records with integer paise consultation fee,
slot collision prevention, and lifecycle state management.
"""

import uuid
from datetime import date
from typing import Optional
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy import String, BigInteger, Date, Text, ForeignKey, CheckConstraint, Index, Uuid, UniqueConstraint, text
from app.db.postgres.base import Base, TimestampMixin

class Appointment(Base, TimestampMixin):
    __tablename__ = "appointments"

    id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4
    )
    appointment_id: Mapped[str] = mapped_column(
        String(64),
        unique=True,
        nullable=False,
        index=True,
        comment="Authoritative business appointment ID or string UUID matching MongoDB"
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
    appointment_date: Mapped[date] = mapped_column(
        Date,
        nullable=False,
        index=True
    )
    start_time: Mapped[str] = mapped_column(
        String(16),
        nullable=False,
        comment="e.g. 10:00 AM or 10:00"
    )
    end_time: Mapped[str] = mapped_column(
        String(16),
        nullable=False,
        comment="e.g. 10:45 AM or 10:45"
    )
    consultation_mode: Mapped[str] = mapped_column(
        String(32),
        default="video",
        nullable=False,
        comment="video, audio, or chat"
    )
    fee_paise: Mapped[int] = mapped_column(
        BigInteger,
        default=0,
        nullable=False,
        comment="Authoritative consultation fee in integer paise (1 INR = 100 paise)"
    )
    payment_status: Mapped[str] = mapped_column(
        String(32),
        default="PENDING",
        nullable=False,
        comment="PENDING, PAID, REFUNDED, FAILED"
    )
    status: Mapped[str] = mapped_column(
        String(32),
        default="SCHEDULED",
        nullable=False,
        index=True,
        comment="SCHEDULED, CONFIRMED, IN_PROGRESS, COMPLETED, CANCELLED, RESCHEDULED, NO_SHOW"
    )
    reason_for_visit: Mapped[Optional[str]] = mapped_column(
        Text,
        nullable=True
    )
    cancellation_reason: Mapped[Optional[str]] = mapped_column(
        Text,
        nullable=True
    )
    notes: Mapped[Optional[str]] = mapped_column(
        Text,
        nullable=True
    )
    legacy_mongo_id: Mapped[Optional[str]] = mapped_column(
        String(64),
        nullable=True,
        index=True,
        comment="MongoDB _id string for backward compatibility"
    )

    # Relationships
    patient: Mapped["User"] = relationship(
        "User",
        foreign_keys=[patient_id],
        backref="appointments"
    )
    professional: Mapped["Professional"] = relationship(
        "Professional",
        foreign_keys=[professional_id],
        backref="appointments"
    )

    @property
    def fee_inr(self) -> float:
        """Helper to convert integer fee_paise to INR rupees."""
        return self.fee_paise / 100.0

    __table_args__ = (
        CheckConstraint("fee_paise >= 0", name="ck_appointment_fee_paise_non_negative"),
        Index("idx_appointments_patient_status", "patient_id", "status"),
        Index("idx_appointments_prof_date_slot", "professional_id", "appointment_date", "start_time"),
        Index(
            "uq_active_slot_booking",
            "professional_id",
            "appointment_date",
            "start_time",
            unique=True,
            postgresql_where=text("status NOT IN ('CANCELLED', 'NO_SHOW', 'COMPLETED', 'REJECTED')"),
            sqlite_where=text("status NOT IN ('CANCELLED', 'NO_SHOW', 'COMPLETED', 'REJECTED')")
        ),
    )
