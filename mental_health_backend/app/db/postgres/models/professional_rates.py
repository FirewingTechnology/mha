"""
app/db/postgres/models/professional_rates.py — Consultation Rates Model
=======================================================================
Authoritative per-minute teleconsultation and slot appointment rates in integer paise.
Zero floating-point persistence.
"""

import uuid
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy import String, BigInteger, ForeignKey, CheckConstraint, Uuid
from app.db.postgres.base import Base, TimestampMixin

class ProfessionalRate(Base, TimestampMixin):
    __tablename__ = "professional_rates"

    id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4
    )
    professional_id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("professionals.id", ondelete="CASCADE"),
        unique=True,
        nullable=False,
        index=True
    )
    chat_rate_per_min_paise: Mapped[int] = mapped_column(
        BigInteger,
        default=1500,  # ₹15.00 / min
        nullable=False
    )
    voice_rate_per_min_paise: Mapped[int] = mapped_column(
        BigInteger,
        default=2500,  # ₹25.00 / min
        nullable=False
    )
    video_rate_per_min_paise: Mapped[int] = mapped_column(
        BigInteger,
        default=3500,  # ₹35.00 / min
        nullable=False
    )
    slot_appointment_fee_paise: Mapped[int] = mapped_column(
        BigInteger,
        default=100000,  # ₹1,000.00 / session
        nullable=False
    )
    currency: Mapped[str] = mapped_column(
        String(8),
        default="INR",
        nullable=False
    )

    # Relationships
    professional: Mapped["Professional"] = relationship(
        "Professional",
        back_populates="rates"
    )

    __table_args__ = (
        CheckConstraint(
            "chat_rate_per_min_paise >= 0",
            name="ck_prof_chat_rate_non_negative"
        ),
        CheckConstraint(
            "voice_rate_per_min_paise >= 0",
            name="ck_prof_voice_rate_non_negative"
        ),
        CheckConstraint(
            "video_rate_per_min_paise >= 0",
            name="ck_prof_video_rate_non_negative"
        ),
        CheckConstraint(
            "slot_appointment_fee_paise >= 0",
            name="ck_prof_slot_fee_non_negative"
        ),
    )

    @property
    def chat_rate_rupees(self) -> float:
        return round(self.chat_rate_per_min_paise / 100.0, 2)

    @property
    def voice_rate_rupees(self) -> float:
        return round(self.voice_rate_per_min_paise / 100.0, 2)

    @property
    def video_rate_rupees(self) -> float:
        return round(self.video_rate_per_min_paise / 100.0, 2)

    @property
    def slot_appointment_fee_rupees(self) -> float:
        return round(self.slot_appointment_fee_paise / 100.0, 2)

    def __repr__(self) -> str:
        return (
            f"<ProfessionalRate(professional_id={self.professional_id}, "
            f"chat_paise={self.chat_rate_per_min_paise}, video_paise={self.video_rate_per_min_paise})>"
        )
