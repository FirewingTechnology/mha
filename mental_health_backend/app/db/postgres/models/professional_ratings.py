"""
app/db/postgres/models/professional_ratings.py — Patient Feedback & Ratings Model
==================================================================================
Verified patient ratings and feedback tied to completed appointments or consultation sessions.
"""

import uuid
from typing import Optional
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy import String, Float, Boolean, Text, ForeignKey, CheckConstraint, Index, Uuid
from app.db.postgres.base import Base, TimestampMixin

class ProfessionalRating(Base, TimestampMixin):
    __tablename__ = "professional_ratings"

    id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4
    )
    patient_id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True
    )
    professional_id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("professionals.id", ondelete="CASCADE"),
        nullable=False,
        index=True
    )
    appointment_id: Mapped[Optional[uuid.UUID]] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("appointments.id", ondelete="SET NULL"),
        nullable=True,
        index=True
    )
    session_id: Mapped[Optional[uuid.UUID]] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("consultation_sessions.id", ondelete="SET NULL"),
        nullable=True,
        index=True
    )
    rating: Mapped[float] = mapped_column(
        Float,
        nullable=False,
        comment="Numerical rating score between 1.0 and 5.0"
    )
    review_text: Mapped[Optional[str]] = mapped_column(
        Text,
        nullable=True
    )
    is_verified: Mapped[bool] = mapped_column(
        Boolean,
        default=True,
        nullable=False,
        comment="True if feedback is backed by an actual completed consultation"
    )
    legacy_mongo_id: Mapped[Optional[str]] = mapped_column(
        String(64),
        nullable=True,
        index=True
    )

    # Relationships
    patient: Mapped["User"] = relationship("User", foreign_keys=[patient_id])
    professional: Mapped["Professional"] = relationship("Professional", foreign_keys=[professional_id])
    appointment: Mapped[Optional["Appointment"]] = relationship("Appointment", foreign_keys=[appointment_id])
    consultation_session: Mapped[Optional["ConsultationSession"]] = relationship("ConsultationSession", foreign_keys=[session_id])

    __table_args__ = (
        CheckConstraint("rating >= 1.0 AND rating <= 5.0", name="ck_professional_rating_range"),
        Index("idx_ratings_prof_rating", "professional_id", "rating"),
    )
