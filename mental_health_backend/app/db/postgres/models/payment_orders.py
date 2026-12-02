"""
app/db/postgres/models/payment_orders.py — Razorpay Payment Order Model
=======================================================================
Tracks gateway order initiation, authoritative amount in integer paise,
and payment lifecycle state.
"""

import uuid
from typing import Optional
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy import String, BigInteger, ForeignKey, CheckConstraint, Index, Uuid
from app.db.postgres.base import Base, TimestampMixin

class PaymentOrder(Base, TimestampMixin):
    __tablename__ = "payment_orders"

    id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4
    )
    razorpay_order_id: Mapped[str] = mapped_column(
        String(64),
        unique=True,
        nullable=False,
        index=True,
        comment="Authoritative Razorpay order_id e.g. order_EKfWjp8Czx1HgZ"
    )
    user_id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("users.id", ondelete="RESTRICT"),
        nullable=False,
        index=True
    )
    amount_paise: Mapped[int] = mapped_column(
        BigInteger,
        nullable=False,
        comment="Authoritative order amount in integer paise (1 INR = 100 paise)"
    )
    currency: Mapped[str] = mapped_column(
        String(8),
        default="INR",
        nullable=False
    )
    order_type: Mapped[str] = mapped_column(
        String(32),
        default="WALLET_TOPUP",
        nullable=False,
        comment="WALLET_TOPUP, APPOINTMENT_BOOKING"
    )
    status: Mapped[str] = mapped_column(
        String(32),
        default="CREATED",
        nullable=False,
        index=True,
        comment="CREATED, PAID, FAILED, EXPIRED"
    )

    # Relationships
    user: Mapped["User"] = relationship("User")

    __table_args__ = (
        CheckConstraint("amount_paise > 0", name="ck_payment_order_amount_positive"),
        Index("idx_payment_orders_user_status", "user_id", "status"),
    )

    @property
    def amount_rupees(self) -> float:
        return round(self.amount_paise / 100.0, 2)

    def __repr__(self) -> str:
        return (
            f"<PaymentOrder(id={self.id}, rzp_order='{self.razorpay_order_id}', "
            f"user_id={self.user_id}, amount_paise={self.amount_paise}, status='{self.status}')>"
        )
