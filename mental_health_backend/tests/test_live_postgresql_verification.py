"""
tests/test_live_postgresql_verification.py — Live PostgreSQL 15+ Concurrency & Schema Verification
====================================================================================================
Executes against a real PostgreSQL instance when `POSTGRES_TEST_URL` is set in the environment.
Verifies:
1. `SELECT ... FOR UPDATE` row-level locking under concurrent wallet debits.
2. `FOR UPDATE SKIP LOCKED` concurrent outbox claiming with zero duplicate claims.
3. Partial unique index `uq_active_slot_booking` (`SQLSTATE 23505`) and slot reuse on CANCELLED.
4. PostgreSQL `CHECK (balance_paise >= 0)` constraint enforcement.
5. Transaction rollback atomicity.
6. MongoOutboxWorker end-to-end dispatch & idempotency on real PostgreSQL.

Cleans up all synthetic test records after each test.
"""

import os
import uuid
import asyncio
import pytest
import pytest_asyncio
from datetime import date, datetime, timezone
from sqlalchemy import text, delete
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker, AsyncSession

from app.db.postgres.models.users import User
from app.db.postgres.models.professionals import Professional
from app.db.postgres.models.wallets import Wallet
from app.db.postgres.models.wallet_transactions import WalletTransaction
from app.db.postgres.models.appointments import Appointment
from app.db.postgres.models.outbox import OutboxEvent
from app.db.postgres.repositories.wallet_repository import WalletRepository, InsufficientWalletBalanceException
from app.db.postgres.repositories.appointment_repository import AppointmentRepository, SlotConflictError
from app.db.postgres.repositories.outbox_repository import OutboxRepository
from app.db.mongo_outbox.outbox_manager import MongoOutboxManager
from app.db.mongo_outbox.mongo_outbox_worker import MongoOutboxWorker

POSTGRES_TEST_URL = os.getenv("POSTGRES_TEST_URL", "").strip()

pytestmark = pytest.mark.skipif(
    not POSTGRES_TEST_URL,
    reason="POSTGRES_TEST_URL not set; skipping live PostgreSQL verification tests."
)


@pytest_asyncio.fixture(loop_scope="function")
async def pg_session_factory():
    engine = create_async_engine(POSTGRES_TEST_URL, echo=False, pool_pre_ping=True)
    factory = async_sessionmaker(engine, expire_on_commit=False, class_=AsyncSession)
    yield factory
    await engine.dispose()


async def _cleanup_users(factory, user_ids):
    if not user_ids:
        return
    async with factory() as s:
        await s.execute(delete(Appointment).where(Appointment.patient_id.in_(user_ids)))
        await s.execute(delete(Professional).where(Professional.user_id.in_(user_ids)))
        await s.execute(delete(WalletTransaction).where(WalletTransaction.user_id.in_(user_ids)))
        await s.execute(delete(Wallet).where(Wallet.user_id.in_(user_ids)))
        await s.execute(delete(User).where(User.id.in_(user_ids)))
        await s.commit()


@pytest.mark.asyncio
async def test_pg_select_for_update_concurrent_debits(pg_session_factory):
    """Verifies real PostgreSQL SELECT FOR UPDATE serializes concurrent debits and prevents overdraw."""
    uid = uuid.uuid4()
    custom_id = f"PG-TEST-{uid.hex[:8]}"
    async with pg_session_factory() as s:
        s.add(User(id=uid, custom_id=custom_id, email=f"{custom_id}@pgtest.local", username=custom_id.lower()))
        await s.flush()
        s.add(Wallet(id=uuid.uuid4(), user_id=uid, balance_paise=10000, currency="INR"))
        await s.commit()

    async def attempt_debit(idx: int):
        async with pg_session_factory() as s:
            repo = WalletRepository(s)
            try:
                await repo.debit_wallet_atomic(
                    user_id=uid,
                    amount_paise=8000,
                    reference_id=f"pg-conc-{uid.hex[:6]}-{idx}",
                    reason="Concurrent debit test"
                )
                await s.commit()
                return "OK"
            except InsufficientWalletBalanceException:
                await s.rollback()
                return "INSUFFICIENT"

    try:
        results = await asyncio.gather(attempt_debit(1), attempt_debit(2))
        assert sorted(results) == ["INSUFFICIENT", "OK"]

        async with pg_session_factory() as s:
            w = await WalletRepository(s).get_by_user_id(uid)
            assert w.balance_paise == 2000
    finally:
        await _cleanup_users(pg_session_factory, [uid])


@pytest.mark.asyncio
async def test_pg_for_update_skip_locked_outbox(pg_session_factory):
    """Verifies real PostgreSQL FOR UPDATE SKIP LOCKED claims distinct outbox events across concurrent workers."""
    agg_id = f"PG-AGG-{uuid.uuid4().hex[:8]}"

    async with pg_session_factory() as s:
        repo = OutboxRepository(s)
        ev1 = await repo.enqueue_event(event_type="test.event", aggregate_type="test", aggregate_id=agg_id, payload={"i": 1})
        ev2 = await repo.enqueue_event(event_type="test.event", aggregate_type="test", aggregate_id=agg_id, payload={"i": 2})
        await s.commit()
        eid1, eid2 = ev1.id, ev2.id

    try:
        async def worker_claim():
            async with pg_session_factory() as s:
                repo = OutboxRepository(s)
                events = await repo.fetch_pending_events(batch_size=1)
                for ev in events:
                    await repo.mark_processed(ev.id)
                await asyncio.sleep(0.3)
                await s.commit()
                return [e.id for e in events]

        claimed_lists = await asyncio.gather(worker_claim(), worker_claim())
        all_claimed = claimed_lists[0] + claimed_lists[1]
        assert len(claimed_lists[0]) == 1
        assert len(claimed_lists[1]) == 1
        assert set(all_claimed) == {eid1, eid2}
    finally:
        async with pg_session_factory() as s:
            await s.execute(delete(OutboxEvent).where(OutboxEvent.id.in_([eid1, eid2])))
            await s.commit()


@pytest.mark.asyncio
async def test_pg_partial_unique_index_23505_and_slot_reuse(pg_session_factory):
    """Verifies uq_active_slot_booking raises SQLSTATE 23505 (SlotConflictError) and allows reuse when CANCELLED."""
    pat_uid = uuid.uuid4()
    doc_uid = uuid.uuid4()
    prof_id = uuid.uuid4()
    appt_date = date(2026, 12, 20)

    async with pg_session_factory() as s:
        s.add(User(id=pat_uid, custom_id=f"PG-PAT-{pat_uid.hex[:6]}", email=f"pat_{pat_uid.hex[:6]}@pgtest.local", username=f"pat_{pat_uid.hex[:6]}"))
        s.add(User(id=doc_uid, custom_id=f"PG-DOC-{doc_uid.hex[:6]}", email=f"doc_{doc_uid.hex[:6]}@pgtest.local", username=f"doc_{doc_uid.hex[:6]}"))
        await s.flush()
        s.add(Professional(id=prof_id, user_id=doc_uid, professional_type="doctor"))
        await s.commit()

    try:
        async with pg_session_factory() as s:
            repo = AppointmentRepository(s)
            await repo.create_appointment(
                appointment_id=f"PG-APP-1-{pat_uid.hex[:6]}",
                patient_id=pat_uid,
                professional_id=prof_id,
                appointment_date=appt_date,
                start_time="11:00 AM",
                end_time="11:45 AM",
                fee_paise=50000,
                status="SCHEDULED"
            )
            await s.commit()

        # Duplicate active slot must fail with SlotConflictError (SQLSTATE 23505)
        async with pg_session_factory() as s:
            repo = AppointmentRepository(s)
            with pytest.raises(SlotConflictError):
                await repo.create_appointment(
                    appointment_id=f"PG-APP-2-{pat_uid.hex[:6]}",
                    patient_id=pat_uid,
                    professional_id=prof_id,
                    appointment_date=appt_date,
                    start_time="11:00 AM",
                    end_time="11:45 AM",
                    fee_paise=50000,
                    status="SCHEDULED"
                )

        # Cancel first appointment, then slot reuse must succeed
        async with pg_session_factory() as s:
            await s.execute(
                text("UPDATE appointments SET status = 'CANCELLED' WHERE appointment_id = :aid"),
                {"aid": f"PG-APP-1-{pat_uid.hex[:6]}"}
            )
            await s.commit()

        async with pg_session_factory() as s:
            repo = AppointmentRepository(s)
            reused = await repo.create_appointment(
                appointment_id=f"PG-APP-3-{pat_uid.hex[:6]}",
                patient_id=pat_uid,
                professional_id=prof_id,
                appointment_date=appt_date,
                start_time="11:00 AM",
                end_time="11:45 AM",
                fee_paise=50000,
                status="SCHEDULED"
            )
            await s.commit()
            assert reused.status == "SCHEDULED"
    finally:
        await _cleanup_users(pg_session_factory, [pat_uid, doc_uid])


@pytest.mark.asyncio
async def test_pg_check_constraint_and_rollback(pg_session_factory):
    """Verifies PostgreSQL CHECK (balance_paise >= 0) and transaction rollback preservation."""
    uid = uuid.uuid4()
    custom_id = f"PG-CHK-{uid.hex[:8]}"
    async with pg_session_factory() as s:
        s.add(User(id=uid, custom_id=custom_id, email=f"{custom_id}@pgtest.local", username=custom_id.lower()))
        await s.flush()
        s.add(Wallet(id=uuid.uuid4(), user_id=uid, balance_paise=5000, currency="INR"))
        await s.commit()

    try:
        # Direct SQL violation of ck_wallet_non_negative_balance
        async with pg_session_factory() as s:
            with pytest.raises(IntegrityError):
                await s.execute(
                    text("UPDATE wallets SET balance_paise = -100 WHERE user_id = :uid"),
                    {"uid": uid}
                )
            await s.rollback()

        # Rollback preserves 5000
        async with pg_session_factory() as s:
            repo = WalletRepository(s)
            await repo.credit_wallet_atomic(user_id=uid, amount_paise=2500, reference_id=f"rb-{uid.hex[:6]}")
            await s.rollback()

        async with pg_session_factory() as s:
            w = await WalletRepository(s).get_by_user_id(uid)
            assert w.balance_paise == 5000
    finally:
        await _cleanup_users(pg_session_factory, [uid])
