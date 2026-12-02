"""
app/db/mongo_outbox/mongo_outbox_worker.py — MongoDB Outbox Synchronization Worker
=================================================================================
Durable synchronization worker that reads events from MongoDB `mongo_outbox_events`
and replicates them idempotently to PostgreSQL under ACID transaction boundaries.

Guarantees:
1. At-Least-Once Delivery with Idempotent Deduplication at Destination.
2. Two-Phase Discipline: Destination PostgreSQL transaction commits BEFORE MongoDB outbox
   record is marked PROCESSED.
3. Crash Safety: Crashes during processing leave events eligible for safe replay.
4. Bounded Exponential Backoff and Dead-Letter Queue for unrecoverable errors.
"""

import logging
from datetime import datetime, timezone
from typing import Optional, Dict, Any
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.db.mongo_outbox.outbox_manager import MongoOutboxManager, mongo_outbox_manager
from app.db.postgres.repositories.user_repository import UserRepository
from app.db.postgres.repositories.wallet_repository import WalletRepository
from app.db.postgres.repositories.appointment_repository import AppointmentRepository, SlotConflictError

logger = logging.getLogger("nivara.mongo_outbox.worker")


class MongoOutboxWorker:
    """Worker polling MongoDB outbox events and writing idempotently to PostgreSQL."""

    def __init__(
        self,
        session_factory: Optional[async_sessionmaker[AsyncSession]] = None,
        outbox_manager: Optional[MongoOutboxManager] = None,
        max_retries: int = 5,
        pg_session_factory: Optional[async_sessionmaker[AsyncSession]] = None,
        batch_size: int = 50,
    ):
        self.session_factory = session_factory or pg_session_factory
        self.outbox_manager = outbox_manager or mongo_outbox_manager
        self.max_retries = max_retries
        self.batch_size = batch_size

    async def dispatch_event_to_postgres(self, event_doc: Dict[str, Any], pg_session: AsyncSession) -> bool:
        """
        Dispatches an individual event into PostgreSQL within the active session transaction.
        Must be idempotent using reference_id or idempotency_key.
        """
        event_type = event_doc.get("event_type", "")
        payload = event_doc.get("payload", {})
        aggregate_id = event_doc.get("aggregate_id", "")
        idempotency_key = event_doc.get("idempotency_key") or event_doc.get("event_id")

        user_repo = UserRepository(pg_session)
        wallet_repo = WalletRepository(pg_session)
        appt_repo = AppointmentRepository(pg_session)

        if event_type in ("wallet.credit", "wallet.credited"):
            user = await user_repo.resolve_user_flexible(aggregate_id)
            if not user:
                logger.warning(f"[MongoOutboxWorker] User {aggregate_id} not found in PostgreSQL for wallet.credit")
                return False

            amount_paise = int(payload.get("amount_paise", 0))
            ref_id = payload.get("reference_id") or idempotency_key
            tx_type = payload.get("transaction_type", "TOPUP")
            reason = payload.get("reason", "Wallet credit")

            await wallet_repo.credit_wallet_atomic(
                user_id=user.id,
                amount_paise=amount_paise,
                reference_id=ref_id,
                transaction_type=tx_type,
                reason=reason
            )
            return True

        elif event_type in ("wallet.debit", "wallet.debited"):
            user = await user_repo.resolve_user_flexible(aggregate_id)
            if not user:
                logger.warning(f"[MongoOutboxWorker] User {aggregate_id} not found in PostgreSQL for wallet.debit")
                return False

            amount_paise = int(payload.get("amount_paise", 0))
            ref_id = payload.get("reference_id") or idempotency_key
            tx_type = payload.get("transaction_type", "CONSULTATION_DEBIT")
            reason = payload.get("reason", "Wallet deduction")

            await wallet_repo.debit_wallet_atomic(
                user_id=user.id,
                amount_paise=amount_paise,
                reference_id=ref_id,
                transaction_type=tx_type,
                reason=reason
            )
            return True

        elif event_type == "appointment.created":
            patient = await user_repo.resolve_user_flexible(payload.get("patient_id", ""))
            prof_custom_id = payload.get("professional_id") or payload.get("doctor_id")
            prof_user = await user_repo.resolve_user_flexible(prof_custom_id)

            if not patient or not prof_user:
                logger.warning(f"[MongoOutboxWorker] Patient or professional missing in PG for appointment sync")
                return False

            from app.db.postgres.repositories.professional_repository import ProfessionalRepository
            prof_repo = ProfessionalRepository(pg_session)
            prof = await prof_repo.get_by_user_id(prof_user.id)
            if not prof:
                logger.warning(f"[MongoOutboxWorker] Professional profile missing in PG for {prof_user.id}")
                return False

            appt_date_val = payload.get("appointment_date")
            if isinstance(appt_date_val, str):
                appt_date_val = datetime.strptime(appt_date_val[:10], "%Y-%m-%d").date()

            fee_paise = int(payload.get("fee_paise", 0))

            try:
                await appt_repo.create_appointment(
                    appointment_id=aggregate_id,
                    patient_id=patient.id,
                    professional_id=prof.id,
                    appointment_date=appt_date_val,
                    start_time=str(payload.get("start_time", "10:00 AM")),
                    end_time=str(payload.get("end_time", "10:45 AM")),
                    fee_paise=fee_paise,
                    consultation_mode=payload.get("consultation_mode", "video"),
                    status=payload.get("status", "SCHEDULED"),
                    legacy_mongo_id=payload.get("legacy_mongo_id")
                )
            except SlotConflictError:
                # If slot is already booked in PG, this is an idempotent re-run or pre-existing slot
                logger.info(f"[MongoOutboxWorker] Slot collision or existing booking for {aggregate_id}; resolved idempotently.")

            return True

        else:
            logger.info(f"[MongoOutboxWorker] Unhandled event type {event_type} marked successful")
            return True

    async def process_batch(self, batch_size: int = 50) -> int:
        """
        Pulls a batch of pending MongoDB outbox events, dispatches each to PostgreSQL,
        commits the PostgreSQL transaction, and marks the MongoDB outbox record PROCESSED.
        """
        pending_events = await self.outbox_manager.fetch_pending_events(batch_size=batch_size)
        if not pending_events:
            return 0

        processed_count = 0

        for event_doc in pending_events:
            event_id = event_doc.get("event_id")
            if not event_id:
                continue

            # Atomically claim event in MongoDB
            claimed = await self.outbox_manager.claim_event(event_id)
            if not claimed:
                continue

            try:
                # 1. Execute and commit inside PostgreSQL transaction boundary
                async with self.session_factory() as pg_session:
                    success = await self.dispatch_event_to_postgres(event_doc, pg_session)
                    if success:
                        await pg_session.commit()
                    else:
                        await pg_session.rollback()
                        await self.outbox_manager.mark_failed(
                            event_id,
                            error_message="PostgreSQL dispatch returned False",
                            max_retries=self.max_retries
                        )
                        continue

                # 2. Only after PostgreSQL transaction commits, mark MongoDB event PROCESSED
                await self.outbox_manager.mark_processed(event_id)
                processed_count += 1

            except Exception as exc:
                logger.warning(f"[MongoOutboxWorker] Failed to sync event {event_id} to PostgreSQL: {exc}")
                await self.outbox_manager.mark_failed(
                    event_id,
                    error_message=str(exc),
                    max_retries=self.max_retries
                )

        return processed_count

    async def run_until_empty(self, batch_size: int = 50) -> int:
        """Processes all pending events until none remain."""
        total = 0
        while True:
            count = await self.process_batch(batch_size=batch_size)
            total += count
            if count == 0:
                break
        return total

    async def run_forever(self, poll_interval_seconds: float = 5.0, batch_size: int = 50) -> None:
        """Persistent background polling loop for staging/production worker processes."""
        import asyncio
        import signal

        stop_event = asyncio.Event()
        loop = asyncio.get_running_loop()
        for sig in (signal.SIGINT, signal.SIGTERM):
            try:
                loop.add_signal_handler(sig, stop_event.set)
            except NotImplementedError:
                pass

        logger.info(f"[MongoOutboxWorker] Starting background worker (poll={poll_interval_seconds}s, batch={batch_size})")
        while not stop_event.is_set():
            try:
                processed = await self.run_until_empty(batch_size=batch_size)
                if processed:
                    logger.info(f"[MongoOutboxWorker] Synchronized {processed} outbox event(s) to PostgreSQL.")
            except Exception as exc:
                logger.error(f"[MongoOutboxWorker] Polling cycle error: {exc}")

            try:
                await asyncio.wait_for(stop_event.wait(), timeout=poll_interval_seconds)
            except asyncio.TimeoutError:
                continue


async def _main() -> None:
    import os
    from app.db.postgres.session import AsyncSessionLocal

    poll_seconds = float(os.getenv("OUTBOX_POLL_INTERVAL_SECONDS", "5.0"))
    batch_size = int(os.getenv("OUTBOX_BATCH_SIZE", "50"))
    worker = MongoOutboxWorker(session_factory=AsyncSessionLocal, batch_size=batch_size)
    await worker.run_forever(poll_interval_seconds=poll_seconds, batch_size=batch_size)


if __name__ == "__main__":
    import asyncio
    logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")
    asyncio.run(_main())
