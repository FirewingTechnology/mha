"""
app/db/postgres/models/wallet_transactions.py — Append-Only Financial Ledger Model
==================================================================================
Immutable financial transaction ledger. Every balance change must insert a row here.
"""

import uuid
from datetime import datetime
from typing import Optional
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy import BigInteger, String, Text, DateTime, ForeignKey, CheckConstraint, func, Index, Uuid
from app.db.postgres.base import Base

class WalletTransaction(Base):
    __tablename__ = "wallet_transactions"

    id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4
    )
    transaction_id: Mapped[str] = mapped_column(
        String(64),
        unique=True,
        nullable=False,
        index=True,
        comment="Authoritative reference e.g. TX-TOPUP-..., TX-CONS-..."
    )
    wallet_id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("wallets.id", ondelete="RESTRICT"),
        nullable=False,
        index=True
    )
    user_id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("users.id", ondelete="RESTRICT"),
        nullable=False,
        index=True
    )
    counterparty_user_id: Mapped[Optional[uuid.UUID]] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("users.id", ondelete="RESTRICT"),
        nullable=True,
        index=True,
        comment="Optional counterparty (e.g. professional receiving funds, or platform escrow)"
    )
    amount_paise: Mapped[int] = mapped_column(
        BigInteger,
        nullable=False,
        comment="Absolute value of transaction in paise"
    )
    direction: Mapped[str] = mapped_column(
        String(8),
        nullable=False,
        comment="'CREDIT' (inflow) or 'DEBIT' (outflow)"
    )
    running_balance_paise: Mapped[int] = mapped_column(
        BigInteger,
        nullable=False,
        comment="Authoritative wallet balance immediately following this transaction"
    )
    transaction_type: Mapped[str] = mapped_column(
        String(32),
        nullable=False,
        index=True,
        comment="'TOPUP', 'CONSULTATION_DEBIT', 'REFUND', 'ADJUSTMENT', 'COMMISSION_PAYOUT'"
    )
    reference_id: Mapped[Optional[str]] = mapped_column(
        String(64),
        nullable=True,
        index=True,
        comment="External reference ID (Razorpay order/payment ID, consultation session ID)"
    )
    reason: Mapped[str] = mapped_column(
        Text,
        nullable=False
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        server_default=func.now(),
        nullable=False,
        index=True
    )

    # Relationships
    wallet: Mapped["Wallet"] = relationship("Wallet", back_populates="transactions")
    user: Mapped["User"] = relationship("User", foreign_keys=[user_id])
    counterparty: Mapped[Optional["User"]] = relationship("User", foreign_keys=[counterparty_user_id])

    __table_args__ = (
        CheckConstraint("amount_paise >= 0", name="ck_wallet_tx_amount_positive"),
        CheckConstraint("direction IN ('CREDIT', 'DEBIT')", name="ck_wallet_tx_direction"),
        Index("idx_wallet_tx_user_created", "user_id", "created_at"),
        Index("idx_wallet_tx_wallet_created", "wallet_id", "created_at"),
    )

    @property
    def amount_inr(self) -> float:
        """Helper property converting paise to rupees for read-only presentation."""
        return round(self.amount_paise / 100.0, 2)

    @property
    def running_balance_inr(self) -> float:
        """Helper property converting running balance paise to rupees."""
        return round(self.running_balance_paise / 100.0, 2)

    @property
    def balance_after_paise(self) -> int:
        return self.running_balance_paise

    def __repr__(self) -> str:
        return f"<WalletTransaction(tx_id='{self.transaction_id}', amount_paise={self.amount_paise}, direction='{self.direction}')>"
