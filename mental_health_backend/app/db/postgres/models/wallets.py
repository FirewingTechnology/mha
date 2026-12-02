"""
app/db/postgres/models/wallets.py — User Wallet Model
=====================================================
Materialized user balance in 64-bit integer paise with database-enforced non-negativity.
"""

import uuid
from datetime import datetime
from typing import List
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy import BigInteger, String, DateTime, ForeignKey, CheckConstraint, func, Index, Uuid
from app.db.postgres.base import Base

class Wallet(Base):
    __tablename__ = "wallets"

    id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4
    )
    user_id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("users.id", ondelete="RESTRICT"),
        unique=True,
        nullable=False,
        index=True
    )
    balance_paise: Mapped[int] = mapped_column(
        BigInteger,
        default=0,
        nullable=False,
        comment="Authoritative balance in integer paise (1 INR = 100 paise)"
    )
    currency: Mapped[str] = mapped_column(
        String(8),
        default="INR",
        nullable=False
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        server_default=func.now(),
        onupdate=func.now(),
        nullable=False
    )

    # Relationships
    user: Mapped["User"] = relationship("User", back_populates="wallet")
    transactions: Mapped[List["WalletTransaction"]] = relationship(
        "WalletTransaction",
        back_populates="wallet",
        cascade="all, delete-orphan",
        order_by="desc(WalletTransaction.created_at)"
    )

    __table_args__ = (
        CheckConstraint("balance_paise >= 0", name="ck_wallet_balance_non_negative"),
        Index("idx_wallets_balance", "balance_paise"),
    )

    @property
    def balance_inr(self) -> float:
        """Helper property converting paise to rupees for read-only presentation."""
        return round(self.balance_paise / 100.0, 2)

    @property
    def balance_rupees(self) -> float:
        return self.balance_inr

    def __repr__(self) -> str:
        return f"<Wallet(user_id={self.user_id}, balance_paise={self.balance_paise})>"
