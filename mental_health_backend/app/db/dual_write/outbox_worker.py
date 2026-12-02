"""
app/db/dual_write/outbox_worker.py — Resilient Transactional Outbox Worker
==========================================================================
Polls and processes durable outbox events from PostgreSQL, delivering them
idempotently to destination systems (e.g. MongoDB inverse replica).
"""

import json
import asyncio
import logging
from typing import Optional, Dict, Any
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.db.postgres.models.outbox import OutboxEvent
from app.db.postgres.repositories.outbox_repository import OutboxRepository
from app.db.dual_write.inverse_sync_manager import InverseSyncManager

logger = logging.getLogger("nivara.outbox.worker")


class OutboxWorker:
    """Processes pending outbox events with bounded exponential backoff and dead-letter handling."""

    def __init__(
        self,
        session_factory: async_sessionmaker[AsyncSession],
        inverse_sync_manager: Optional[InverseSyncManager] = None,
        max_retries: int = 5,
    ):
        self.session_factory = session_factory
        self.inverse_sync = inverse_sync_manager or InverseSyncManager()
        self.max_retries = max_retries
        self._is_running = False

    async def dispatch_event(self, event: OutboxEvent) -> bool:
        """
        Dispatches an outbox event to its designated consumer/handler.
        Returns True on successful delivery, False on recoverable failure.
        """
        try:
            payload: Dict[str, Any] = json.loads(event.payload)
        except Exception as exc:
            logger.error(f"[OutboxWorker] Corrupted payload in event {event.id}: {exc}")
            raise ValueError(f"Invalid JSON payload: {exc}")

        event_type = event.event_type

        # Route by event type to inverse sync methods
        if event_type == "user.created" or event_type == "user.updated":
            return await self.inverse_sync.sync_user_to_mongo(
                custom_id=event.aggregate_id,
                email=payload.get("email"),
                phone_number=payload.get("phone_number"),
                username=payload.get("username"),
                full_name=payload.get("full_name"),
                role=payload.get("role", "patient"),
                is_active=payload.get("is_active", True),
                is_verified=payload.get("is_verified", False),
                legacy_mongo_id=payload.get("legacy_mongo_id"),
            )
        elif event_type == "appointment.created" or event_type == "appointment.updated":
            fee_paise = payload.get("fee_paise", 0)
            fee_inr = payload.get("fee_inr", fee_paise / 100.0 if fee_paise else 0.0)
            return await self.inverse_sync.sync_appointment_to_mongo(
                appointment_id=event.aggregate_id,
                patient_custom_id=str(payload.get("patient_id", "")),
                doctor_custom_id=str(payload.get("professional_id", "")),
                appointment_date=str(payload.get("appointment_date", "")),
                start_time=str(payload.get("start_time", "")),
                end_time=str(payload.get("end_time", "")),
                fee_inr=fee_inr,
                consultation_mode=payload.get("consultation_mode", "video"),
                status=payload.get("status", "SCHEDULED"),
                reason_for_visit=payload.get("reason_for_visit"),
            )
        elif event_type.startswith("session."):
            gross_paise = payload.get("gross_charge_paise", 0)
            earnings_paise = payload.get("expert_earnings_paise", 0)
            comm_paise = payload.get("platform_commission_paise", 0)
            return await self.inverse_sync.sync_consultation_to_mongo(
                session_id=event.aggregate_id,
                patient_custom_id=str(payload.get("patient_id", "")),
                expert_custom_id=str(payload.get("professional_id", "")),
                status=payload.get("status", "COMPLETED"),
                duration_seconds=payload.get("duration_seconds", 0),
                billable_minutes=payload.get("billable_minutes", 0),
                gross_amount_inr=gross_paise / 100.0,
                expert_earnings_inr=earnings_paise / 100.0,
                platform_commission_inr=comm_paise / 100.0,
                termination_reason=payload.get("termination_reason"),
                channel_name=payload.get("channel_name"),
            )
        elif event_type.startswith("wallet."):
            amount_paise = payload.get("amount_paise", 0)
            running_balance = payload.get("running_balance_paise", 0)
            direction = payload.get("direction", "CREDIT")
            return await self.inverse_sync.sync_wallet_transaction_to_mongo(
                transaction_id=str(payload.get("transaction_id", event.id)),
                user_custom_id=event.aggregate_id,
                amount_paise=amount_paise,
                direction=direction,
                running_balance_paise=running_balance,
                transaction_type=payload.get("transaction_type", "TOPUP"),
                reference_id=payload.get("reference_id"),
                reason=payload.get("reason"),
            )
        else:
            logger.info(f"[OutboxWorker] Generic event handled: {event_type} for aggregate {event.aggregate_id}")
            return True

    async def process_batch(self, batch_size: int = 50) -> int:
        """
        Pulls a batch of pending events and processes each within a transaction.
        Returns the count of events successfully processed.
        """
        processed_count = 0

        async with self.session_factory() as session:
            outbox_repo = OutboxRepository(session)
            events = await outbox_repo.fetch_pending_events(batch_size=batch_size)

            if not events:
                return 0

            for event in events:
                try:
                    success = await self.dispatch_event(event)
                    if success:
                        await outbox_repo.mark_processed(event.id)
                        processed_count += 1
                    else:
                        await outbox_repo.mark_failed(
                            event.id,
                            error_message="Destination sync returned False",
                            max_retries=self.max_retries
                        )
                except Exception as exc:
                    logger.warning(f"[OutboxWorker] Failed processing event {event.id}: {exc}")
                    await outbox_repo.mark_failed(
                        event.id,
                        error_message=str(exc),
                        max_retries=self.max_retries
                    )

            await session.commit()

        return processed_count

    async def run_until_empty(self, batch_size: int = 50) -> int:
        """Processes all pending events until none remain. Ideal for tests and cleanup."""
        total = 0
        while True:
            count = await self.process_batch(batch_size=batch_size)
            total += count
            if count == 0:
                break
        return total
