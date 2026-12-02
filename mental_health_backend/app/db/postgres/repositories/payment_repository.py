"""
app/db/postgres/repositories/payment_repository.py — Payment & Settlement Repository
===================================================================================
Asynchronous queries and ACID mutations for payment orders, webhook event deduplication,
and exact 85/15 practitioner commission settlements with zero remainder leakage.
"""

import uuid
from datetime import datetime, date
from typing import Optional, List, Dict, Any
from sqlalchemy import select, update, func, desc
from sqlalchemy.ext.asyncio import AsyncSession
from app.db.postgres.repositories.base_repository import BaseRepository
from app.db.postgres.models.payment_orders import PaymentOrder
from app.db.postgres.models.payment_webhooks import PaymentWebhook
from app.db.postgres.models.settlements import Settlement

class PaymentRepository:
    def __init__(self, session: AsyncSession):
        self.session = session

    # ── Payment Orders ─────────────────────────────────────────────────────────

    async def create_order(
        self,
        user_id: uuid.UUID,
        razorpay_order_id: str,
        amount_paise: int,
        order_type: str = "WALLET_TOPUP"
    ) -> PaymentOrder:
        """Creates and tracks a new Razorpay order in integer paise."""
        order = PaymentOrder(
            user_id=user_id,
            razorpay_order_id=razorpay_order_id,
            amount_paise=amount_paise,
            order_type=order_type,
            status="CREATED"
        )
        self.session.add(order)
        await self.session.flush()
        return order

    async def get_order_by_razorpay_id(self, razorpay_order_id: str) -> Optional[PaymentOrder]:
        """Fetch order by gateway order ID."""
        stmt = select(PaymentOrder).where(PaymentOrder.razorpay_order_id == razorpay_order_id)
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    async def update_order_status(self, razorpay_order_id: str, status: str) -> Optional[PaymentOrder]:
        """Updates payment order status (PAID, FAILED, EXPIRED)."""
        stmt = (
            update(PaymentOrder)
            .where(PaymentOrder.razorpay_order_id == razorpay_order_id)
            .values(status=status.upper(), updated_at=datetime.utcnow())
            .returning(PaymentOrder)
        )
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    # ── Webhook Idempotency ───────────────────────────────────────────────────

    async def is_webhook_processed(self, event_id: str) -> bool:
        """Checks if a Razorpay webhook event ID has already been recorded."""
        stmt = select(func.count(PaymentWebhook.id)).where(PaymentWebhook.event_id == event_id)
        result = await self.session.execute(stmt)
        return (result.scalar_one() or 0) > 0

    async def record_webhook_event(
        self,
        event_id: str,
        event_type: str,
        payment_id: Optional[str] = None,
        order_id: Optional[str] = None,
        payload: Optional[Dict[str, Any]] = None,
        status: str = "PROCESSED"
    ) -> PaymentWebhook:
        """Records webhook event for idempotency and signature deduplication."""
        webhook_rec = PaymentWebhook(
            event_id=event_id,
            event_type=event_type,
            payment_id=payment_id,
            order_id=order_id,
            payload=payload or {},
            processed_status=status
        )
        self.session.add(webhook_rec)
        await self.session.flush()
        return webhook_rec

    # ── 85/15 Settlements ─────────────────────────────────────────────────────

    async def create_settlement(
        self,
        professional_id: uuid.UUID,
        period_start: date,
        period_end: date,
        total_gross_paise: int,
        settlement_id: Optional[str] = None
    ) -> Settlement:
        """
        Creates an authoritative settlement batch.
        Enforces exact 85/15 commission integer math with ZERO remainder leakage:
            commission_paise = (total_gross_paise * 15) // 100
            net_payable_paise = total_gross_paise - commission_paise
        """
        if total_gross_paise < 0:
            raise ValueError("total_gross_paise cannot be negative")

        comm_paise = (total_gross_paise * 15) // 100
        net_paise = total_gross_paise - comm_paise
        assert comm_paise + net_paise == total_gross_paise, "Commission math leakage detected!"

        stl_id = settlement_id or f"STL-{datetime.utcnow().strftime('%Y%m')}-{uuid.uuid4().hex[:6].upper()}"

        settlement = Settlement(
            settlement_id=stl_id,
            professional_id=professional_id,
            period_start=period_start,
            period_end=period_end,
            total_gross_paise=total_gross_paise,
            platform_commission_paise=comm_paise,
            net_payable_paise=net_paise,
            status="PENDING"
        )
        self.session.add(settlement)
        await self.session.flush()
        return settlement

    async def list_settlements_for_professional(
        self,
        professional_id: uuid.UUID
    ) -> List[Settlement]:
        """Fetch settlement history for a specific provider."""
        stmt = (
            select(Settlement)
            .where(Settlement.professional_id == professional_id)
            .order_by(desc(Settlement.period_end))
        )
        result = await self.session.execute(stmt)
        return list(result.scalars().all())
