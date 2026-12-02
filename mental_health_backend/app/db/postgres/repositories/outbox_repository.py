"""
app/db/postgres/repositories/outbox_repository.py — Transactional Outbox Repository
===================================================================================
Manages persistent outbox events within PostgreSQL transaction boundaries.
"""

import json
import logging
from datetime import datetime, timezone, timedelta
from typing import Optional, List, Dict, Any
from uuid import UUID

from sqlalchemy import select, func, and_, or_
from sqlalchemy.ext.asyncio import AsyncSession
from app.db.postgres.models.outbox import OutboxEvent

logger = logging.getLogger("nivara.outbox.repository")


class OutboxRepository:
    def __init__(self, session: AsyncSession):
        self.session = session

    async def enqueue_event(
        self,
        event_type: str,
        aggregate_type: str,
        aggregate_id: str,
        payload: Dict[str, Any],
        idempotency_key: Optional[str] = None,
        correlation_id: Optional[str] = None,
    ) -> OutboxEvent:
        """
        Enqueues an event within the caller's active database transaction.
        Does NOT commit — atomicity is tied to the caller's session commit.
        """
        # Ensure payload is serialized cleanly
        payload_str = json.dumps(payload, default=str)

        event = OutboxEvent(
            event_type=event_type,
            aggregate_type=aggregate_type,
            aggregate_id=str(aggregate_id),
            payload=payload_str,
            schema_version=1,
            status="PENDING",
            attempt_count=0,
            idempotency_key=idempotency_key,
            correlation_id=correlation_id,
        )
        self.session.add(event)
        await self.session.flush()
        return event

    async def fetch_pending_events(self, batch_size: int = 50) -> List[OutboxEvent]:
        """
        Fetches up to `batch_size` pending or retry-ready events.
        Applies SELECT ... FOR UPDATE SKIP LOCKED where supported by the database dialect.
        """
        now = datetime.now(timezone.utc)
        stmt = (
            select(OutboxEvent)
            .where(
                or_(
                    OutboxEvent.status == "PENDING",
                    and_(
                        OutboxEvent.status == "FAILED",
                        OutboxEvent.next_retry_at <= now,
                    ),
                )
            )
            .order_by(OutboxEvent.created_at.asc())
            .limit(batch_size)
        )

        # Check if the dialect supports FOR UPDATE SKIP LOCKED (PostgreSQL does, SQLite does not)
        bind = self.session.bind
        dialect_name = bind.dialect.name if bind else "postgresql"
        if dialect_name == "postgresql":
            stmt = stmt.with_for_update(skip_locked=True)

        result = await self.session.execute(stmt)
        return list(result.scalars().all())

    async def mark_processed(self, event_id: UUID) -> bool:
        stmt = select(OutboxEvent).where(OutboxEvent.id == event_id)
        result = await self.session.execute(stmt)
        event = result.scalar_one_or_none()
        if not event:
            return False

        event.status = "PROCESSED"
        event.processed_at = datetime.now(timezone.utc)
        await self.session.flush()
        return True

    async def mark_failed(
        self,
        event_id: UUID,
        error_message: str,
        max_retries: int = 5
    ) -> bool:
        stmt = select(OutboxEvent).where(OutboxEvent.id == event_id)
        result = await self.session.execute(stmt)
        event = result.scalar_one_or_none()
        if not event:
            return False

        event.attempt_count += 1
        event.last_error = error_message[:2000]

        if event.attempt_count >= max_retries:
            event.status = "DEAD_LETTER"
            event.next_retry_at = None
            logger.error(
                f"[OutboxRepository] Event {event_id} ({event.event_type}) exceeded max retries ({max_retries}). "
                f"Moved to DEAD_LETTER. Last error: {error_message}"
            )
        else:
            event.status = "FAILED"
            # Bounded exponential backoff: 2, 4, 8, 16, 32 seconds
            backoff_seconds = min(300, 2 ** event.attempt_count)
            event.next_retry_at = datetime.now(timezone.utc) + timedelta(seconds=backoff_seconds)
            logger.warning(
                f"[OutboxRepository] Event {event_id} ({event.event_type}) attempt {event.attempt_count} failed. "
                f"Scheduled retry in {backoff_seconds}s."
            )

        await self.session.flush()
        return True

    async def replay_dead_letter(self, event_id: UUID) -> bool:
        """Administrative method to revive a dead-letter event."""
        stmt = select(OutboxEvent).where(OutboxEvent.id == event_id)
        result = await self.session.execute(stmt)
        event = result.scalar_one_or_none()
        if not event:
            return False

        event.status = "PENDING"
        event.attempt_count = 0
        event.next_retry_at = None
        await self.session.flush()
        return True
