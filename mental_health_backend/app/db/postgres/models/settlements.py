"""
app/db/postgres/models/settlements.py — Professional Payout & Settlement Model
==============================================================================
Tracks bi-weekly and monthly practitioner payout batches with exact 85/15 split math.
Zero remainder leakage: total_gross_paise = platform_commission_paise + net_payable_paise.
"""

import uuid
from datetime import datetime, date
from typing import Optional
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy import String, BigInteger, Date, DateTime, ForeignKey, CheckConstraint, Index, Uuid
from app.db.postgres.base import Base, TimestampMixin

class Settlement(Base, TimestampMixin):
    __tablename__ = "settlements"

    id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4
    )
    settlement_id: Mapped[str] = mapped_column(
        String(64),
        unique=True,
        nullable=False,
        index=True,
        comment="Authoritative business settlement ID e.g. STL-202611-0001"
    )
    professional_id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("professionals.id", ondelete="RESTRICT"),
        nullable=False,
        index=True
    )
    period_start: Mapped[date] = mapped_column(Date, nullable=False)
    period_end: Mapped[date] = mapped_column(Date, nullable=False)
    total_gross_paise: Mapped[int] = mapped_column(
        BigInteger,
        nullable=False,
        comment="Total gross consultations revenue in paise"
    )
    platform_commission_paise: Mapped[int] = mapped_column(
        BigInteger,
        nullable=False,
        comment="Authoritative 15% platform commission in integer paise"
    )
    net_payable_paise: Mapped[int] = mapped_column(
        BigInteger,
        nullable=False,
        comment="Authoritative 85% practitioner payout in integer paise (gross - commission)"
    )
    status: Mapped[str] = mapped_column(
        String(32),
        default="PENDING",
        nullable=False,
        index=True,
        comment="PENDING, PROCESSED, RECONCILED, ON_HOLD"
    )
    bank_reference: Mapped[Optional[str]] = mapped_column(
        String(128),
        nullable=True,
        comment="NEFT/IMPS/UTR bank payment reference number"
    )
    processed_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime(timezone=True),
        nullable=True
    )

    # Relationships
    professional: Mapped["Professional"] = relationship("Professional")

    __table_args__ = (
        CheckConstraint("total_gross_paise >= 0", name="ck_settlement_gross_non_negative"),
        CheckConstraint("platform_commission_paise >= 0", name="ck_settlement_comm_non_negative"),
        CheckConstraint("net_payable_paise >= 0", name="ck_settlement_net_non_negative"),
        Index("idx_settlements_prof_period", "professional_id", "period_start", "period_end"),
    )

    @property
    def total_gross_rupees(self) -> float:
        return round(self.total_gross_paise / 100.0, 2)

    @property
    def platform_commission_rupees(self) -> float:
        return round(self.platform_commission_paise / 100.0, 2)

    @property
    def net_payable_rupees(self) -> float:
        return round(self.net_payable_paise / 100.0, 2)

    def __repr__(self) -> str:
        return (
            f"<Settlement(id={self.settlement_id}, prof_id={self.professional_id}, "
            f"gross={self.total_gross_paise}p, net={self.net_payable_paise}p, status='{self.status}')>"
        )
