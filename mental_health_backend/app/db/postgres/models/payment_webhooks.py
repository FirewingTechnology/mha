"""
app/db/postgres/models/payment_webhooks.py — Razorpay Webhook Event Model
=========================================================================
Guarantees webhook idempotency and signature deduplication.
Every incoming webhook event ID is recorded to prevent double-crediting.
"""

import uuid
from datetime import datetime
from typing import Optional, Any
from sqlalchemy.orm import Mapped, mapped_column
from sqlalchemy import String, DateTime, Index, Uuid, JSON, func
from app.db.postgres.base import Base

class PaymentWebhook(Base):
    __tablename__ = "payment_webhooks"

    id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4
    )
    event_id: Mapped[str] = mapped_column(
        String(64),
        unique=True,
        nullable=False,
        index=True,
        comment="Authoritative Razorpay event ID e.g. evt_O8fX2b..."
    )
    event_type: Mapped[str] = mapped_column(
        String(64),
        nullable=False,
        index=True,
        comment="e.g. payment.captured, order.paid, refund.processed"
    )
    payment_id: Mapped[Optional[str]] = mapped_column(
        String(64),
        nullable=True,
        index=True,
        comment="Razorpay payment ID e.g. pay_..."
    )
    order_id: Mapped[Optional[str]] = mapped_column(
        String(64),
        nullable=True,
        index=True,
        comment="Razorpay order ID e.g. order_..."
    )
    payload: Mapped[Any] = mapped_column(
        JSON,
        nullable=False,
        comment="Raw JSON payload received from gateway webhook"
    )
    processed_status: Mapped[str] = mapped_column(
        String(32),
        default="PROCESSED",
        nullable=False,
        comment="PROCESSED, DUPLICATE_SKIPPED, FAILED"
    )
    processed_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        server_default=func.now(),
        nullable=False
    )

    __table_args__ = (
        Index("idx_payment_webhooks_pay_order", "payment_id", "order_id"),
    )

    def __repr__(self) -> str:
        return (
            f"<PaymentWebhook(id={self.id}, event_id='{self.event_id}', "
            f"type='{self.event_type}', status='{self.processed_status}')>"
        )
