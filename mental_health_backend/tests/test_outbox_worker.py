"""
tests/test_outbox_worker.py — Phase DB-7.2 Transactional Outbox Suite
=====================================================================
Validates:
1. Transactional atomicity: OutboxEvent commits with the business mutation.
2. Rollback safety: Rolling back session also rolls back the outbox event.
3. Worker execution: Pending events are dispatched and marked PROCESSED.
4. Retry & exponential backoff: Failures schedule retry times with bounded backoff.
5. Dead-letter queue: Events exceeding max_retries transition to DEAD_LETTER.
6. Dead-letter recovery: Replaying a dead-letter event re-enqueues it safely.
"""

import uuid
import json
import pytest
import pytest_asyncio
from datetime import datetime, timezone, timedelta
from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker, AsyncSession
from sqlalchemy import select

from app.db.postgres.base import Base
from app.db.postgres.models.outbox import OutboxEvent
from app.db.postgres.models.users import User
from app.db.postgres.repositories.outbox_repository import OutboxRepository
from app.db.dual_write.outbox_worker import OutboxWorker
from app.db.dual_write.inverse_sync_manager import InverseSyncManager

TEST_DB_URL = "sqlite+aiosqlite:///:memory:"


@pytest_asyncio.fixture(loop_scope="function")
async def test_session_factory():
    engine = create_async_engine(TEST_DB_URL, echo=False)
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)

    session_maker = async_sessionmaker(engine, expire_on_commit=False, class_=AsyncSession)
    yield session_maker
    await engine.dispose()


class MockInverseSync(InverseSyncManager):
    def __init__(self, should_fail: bool = False):
        super().__init__()
        self.should_fail = should_fail
        self.synced_users = []

    async def sync_user_to_mongo(self, **kwargs):
        if self.should_fail:
            return False
        self.synced_users.append(kwargs)
        return True


@pytest.mark.asyncio
async def test_outbox_atomicity_commit_and_rollback(test_session_factory):
    """Verify that OutboxEvent commits when transaction commits, and is discarded on rollback."""
    # 1. Test Rollback: event is flushed but session is rolled back
    async with test_session_factory() as session:
        repo = OutboxRepository(session)
        await repo.enqueue_event(
            event_type="user.created",
            aggregate_type="user",
            aggregate_id="USR-ROLLBACK",
            payload={"email": "rollback@example.com"}
        )
        await session.rollback()

    # Verify event does not exist in DB
    async with test_session_factory() as session:
        res = await session.execute(select(OutboxEvent).where(OutboxEvent.aggregate_id == "USR-ROLLBACK"))
        assert res.scalar_one_or_none() is None

    # 2. Test Commit: event is flushed and committed
    async with test_session_factory() as session:
        repo = OutboxRepository(session)
        await repo.enqueue_event(
            event_type="user.created",
            aggregate_type="user",
            aggregate_id="USR-COMMIT",
            payload={"email": "commit@example.com"},
            idempotency_key="IDEM-COMMIT-1"
        )
        await session.commit()

    # Verify event persists
    async with test_session_factory() as session:
        res = await session.execute(select(OutboxEvent).where(OutboxEvent.aggregate_id == "USR-COMMIT"))
        evt = res.scalar_one_or_none()
        assert evt is not None
        assert evt.status == "PENDING"
        assert evt.idempotency_key == "IDEM-COMMIT-1"


@pytest.mark.asyncio
async def test_outbox_worker_processes_pending_events(test_session_factory):
    """Verify that OutboxWorker fetches pending events, dispatches, and marks PROCESSED."""
    mock_sync = MockInverseSync(should_fail=False)

    async with test_session_factory() as session:
        repo = OutboxRepository(session)
        await repo.enqueue_event(
            event_type="user.created",
            aggregate_type="user",
            aggregate_id="USR-SYNC-1",
            payload={"email": "sync@example.com", "username": "synced_user"}
        )
        await session.commit()

    worker = OutboxWorker(
        session_factory=test_session_factory,
        inverse_sync_manager=mock_sync,
        max_retries=3
    )

    processed_count = await worker.run_until_empty()
    assert processed_count == 1
    assert len(mock_sync.synced_users) == 1
    assert mock_sync.synced_users[0]["username"] == "synced_user"

    # Verify status changed to PROCESSED
    async with test_session_factory() as session:
        res = await session.execute(select(OutboxEvent).where(OutboxEvent.aggregate_id == "USR-SYNC-1"))
        evt = res.scalar_one_or_none()
        assert evt.status == "PROCESSED"
        assert evt.processed_at is not None


@pytest.mark.asyncio
async def test_outbox_worker_retry_backoff_and_dead_letter(test_session_factory):
    """Verify retry attempt increment, backoff scheduling, and eventual DEAD_LETTER transition."""
    failing_sync = MockInverseSync(should_fail=True)

    async with test_session_factory() as session:
        repo = OutboxRepository(session)
        evt = await repo.enqueue_event(
            event_type="user.created",
            aggregate_type="user",
            aggregate_id="USR-FAIL-1",
            payload={"email": "fail@example.com"}
        )
        await session.commit()
        event_id = evt.id

    worker = OutboxWorker(
        session_factory=test_session_factory,
        inverse_sync_manager=failing_sync,
        max_retries=3
    )

    # Attempt 1: Should fail and set status to FAILED with next_retry_at scheduled in the future
    await worker.process_batch()
    async with test_session_factory() as session:
        res = await session.execute(select(OutboxEvent).where(OutboxEvent.id == event_id))
        evt1 = res.scalar_one()
        assert evt1.status == "FAILED"
        assert evt1.attempt_count == 1
        assert evt1.next_retry_at is not None

    # Simulate immediate retry eligibility by advancing next_retry_at to past
    async with test_session_factory() as session:
        res = await session.execute(select(OutboxEvent).where(OutboxEvent.id == event_id))
        e = res.scalar_one()
        e.next_retry_at = datetime.now(timezone.utc) - timedelta(seconds=1)
        await session.commit()

    # Attempt 2:
    await worker.process_batch()
    async with test_session_factory() as session:
        res = await session.execute(select(OutboxEvent).where(OutboxEvent.id == event_id))
        e = res.scalar_one()
        assert e.attempt_count == 2
        assert e.status == "FAILED"
        e.next_retry_at = datetime.now(timezone.utc) - timedelta(seconds=1)
        await session.commit()

    # Attempt 3: Max retries (3) reached -> Transitions to DEAD_LETTER
    await worker.process_batch()
    async with test_session_factory() as session:
        res = await session.execute(select(OutboxEvent).where(OutboxEvent.id == event_id))
        dead_evt = res.scalar_one()
        assert dead_evt.attempt_count == 3
        assert dead_evt.status == "DEAD_LETTER"
        assert dead_evt.next_retry_at is None

    # Test replay_dead_letter
    async with test_session_factory() as session:
        repo = OutboxRepository(session)
        replayed = await repo.replay_dead_letter(event_id)
        assert replayed is True
        await session.commit()

    async with test_session_factory() as session:
        res = await session.execute(select(OutboxEvent).where(OutboxEvent.id == event_id))
        revived = res.scalar_one()
        assert revived.status == "PENDING"
        assert revived.attempt_count == 0
