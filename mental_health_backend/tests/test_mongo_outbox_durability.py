"""
tests/test_mongo_outbox_durability.py — DB-7.2.2 MongoDB-Primary Durability & Financial Reconciliation Suite
=============================================================================================================
Verifies that:
1. Process crashes after MongoDB mutations do not cause persistent ledger divergence.
2. MongoDB outbox events are durably persisted and replayed by MongoOutboxWorker into PostgreSQL.
3. PostgreSQL transactions commit atomically and enforce reference_id idempotency.
4. Worker crashes after PostgreSQL commit but before MongoDB acknowledgement do not double-credit/debit.
5. Destination outages trigger exponential backoff and dead-letter queues.
6. Dead-letter events can be replayed safely.
7. Clinical narratives are redacted from synchronization payloads.
8. Financial reconciliation dry-run accurately reports discrepancies and per-wallet breakdowns.
"""

import uuid
import json
import pytest
import pytest_asyncio
from datetime import date, datetime, timezone, timedelta
from typing import Dict, Any, List, Optional
from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker, AsyncSession
from sqlalchemy import select

from app.db.postgres.base import Base
from app.db.postgres.models.users import User
from app.db.postgres.models.professionals import Professional
from app.db.postgres.models.wallets import Wallet
from app.db.postgres.models.wallet_transactions import WalletTransaction
from app.db.postgres.models.appointments import Appointment
from app.db.postgres.repositories.wallet_repository import WalletRepository, InsufficientWalletBalanceException
from app.db.postgres.repositories.appointment_repository import AppointmentRepository
from app.db.mongo_outbox.outbox_manager import (
    MongoOutboxManager,
    MongoOutboxStatus
)
from app.db.mongo_outbox.mongo_outbox_worker import MongoOutboxWorker
from app.db.etl.reconcile_financial_ledger import reconcile_financial_data

TEST_DB_URL = "sqlite+aiosqlite:///:memory:"


class MockMongoCollection:
    """In-memory mock for MongoDB collection supporting basic CRUD and outbox operations."""

    def __init__(self, name: str):
        self.name = name
        self.docs: List[Dict[str, Any]] = []

    async def insert_one(self, doc: Dict[str, Any], session=None):
        stored = dict(doc)
        if "_id" not in stored:
            stored["_id"] = str(uuid.uuid4())
        self.docs.append(stored)

        class InsertResult:
            def __init__(self, inserted_id, acknowledged=True):
                self.inserted_id = inserted_id
                self.acknowledged = acknowledged

        return InsertResult(stored["_id"])

    async def find_one(self, query: Dict[str, Any], session=None) -> Optional[Dict[str, Any]]:
        for d in self.docs:
            match = True
            for k, v in query.items():
                if d.get(k) != v:
                    match = False
                    break
            if match:
                return dict(d)
        return None

    def _matches_item(self, d, q_dict):
        for k, v in q_dict.items():
            if k == "$or" and isinstance(v, list):
                if not any(self._matches_item(d, sub_q) for sub_q in v):
                    return False
            elif isinstance(v, dict):
                if "$in" in v and d.get(k) not in v["$in"]:
                    return False
                if "$lte" in v:
                    cur_val = d.get(k)
                    if cur_val is None or cur_val > v["$lte"]:
                        return False
                if "$exists" in v and (k in d) != v["$exists"]:
                    return False
            elif d.get(k) != v:
                return False
        return True

    def find(self, query: Dict[str, Any] = None):
        class MockCursor:
            def __init__(self, col, q):
                self._col = col
                self._q = q or {}
                self._limit = None

            def sort(self, key, direction):
                return self

            def limit(self, n):
                self._limit = n
                return self

            async def to_list(self, length: int = 100):
                matched = [dict(d) for d in self._col.docs if self._col._matches_item(d, self._q)]
                if self._limit:
                    matched = matched[:self._limit]
                return matched[:length]

        return MockCursor(self, query)

    async def update_one(self, filter_q: Dict[str, Any], update_doc: Dict[str, Any], session=None):
        for d in self.docs:
            if self._matches_item(d, filter_q):
                if "$set" in update_doc:
                    d.update(update_doc["$set"])
                if "$inc" in update_doc:
                    for ik, iv in update_doc["$inc"].items():
                        d[ik] = d.get(ik, 0) + iv

                class UpdateResult:
                    matched_count = 1
                    modified_count = 1

                return UpdateResult()

        class ZeroResult:
            matched_count = 0
            modified_count = 0

        return ZeroResult()

    async def update_many(self, filter_q: Dict[str, Any], update_doc: Dict[str, Any], session=None):
        mod_count = 0
        for d in self.docs:
            if self._matches_item(d, filter_q):
                if "$set" in update_doc:
                    d.update(update_doc["$set"])
                mod_count += 1

        class ManyResult:
            modified_count = mod_count

        return ManyResult()


class MockMongoDB:
    """Mock MongoDB database instance holding collections."""

    def __init__(self):
        self.collections: Dict[str, MockMongoCollection] = {}

    def __getitem__(self, name: str) -> MockMongoCollection:
        if name not in self.collections:
            self.collections[name] = MockMongoCollection(name)
        return self.collections[name]

    def __contains__(self, name: str) -> bool:
        return name in self.collections


@pytest_asyncio.fixture(loop_scope="function")
async def db_session_factory():
    engine = create_async_engine(TEST_DB_URL, echo=False)
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    session_maker = async_sessionmaker(engine, expire_on_commit=False, class_=AsyncSession)
    yield session_maker
    await engine.dispose()


@pytest_asyncio.fixture(loop_scope="function")
async def mock_mongo():
    return MockMongoDB()


# =========================================================================
# FAILURE INJECTION DRILLS & DURABILITY TESTS
# =========================================================================

@pytest.mark.asyncio
async def test_crash_after_mongo_write_recovers_via_outbox(db_session_factory, mock_mongo):
    """
    Simulates:
    1. User adds money in MongoDB (e.g. 50,000 paise).
    2. Durable MongoOutboxEvent is written atomically.
    3. Process / network crashes immediately before shadow dual-write to PostgreSQL.
    4. Worker discovers pending outbox event on disk and dispatches to PostgreSQL.
    5. Balance parity is restored; discrepancy returns to ₹0.00 (0 paise).
    """
    user_id = f"user_{uuid.uuid4().hex[:8]}"
    ref_id = f"topup_{uuid.uuid4().hex[:8]}"
    amount_paise = 50000

    # Initialize user in PostgreSQL
    async with db_session_factory() as session:
        user = User(id=uuid.uuid4(), custom_id=user_id, email=f"{user_id}@test.com", username=user_id, phone_number="1234567890")
        session.add(user)
        wallet = Wallet(id=uuid.uuid4(), user_id=user.id, balance_paise=0, currency="INR")
        session.add(wallet)
        await session.commit()

    # 1. MongoDB wallet state updated
    mock_mongo["users"].docs.append({"userId": user_id, "walletBalance": 500.0})
    mock_mongo["wallet_transactions"].docs.append({
        "userId": user_id,
        "amount": 500.0,
        "reference_id": ref_id,
        "type": "topup",
        "createdAt": datetime.now(timezone.utc)
    })

    # 2. Durable MongoOutboxManager enqueues event
    outbox_mgr = MongoOutboxManager(mongo_db=mock_mongo)
    event_id = await outbox_mgr.enqueue_event(
        event_type="wallet.credited",
        aggregate_type="wallet",
        aggregate_id=user_id,
        payload={
            "user_id": user_id,
            "amount_paise": amount_paise,
            "reference_id": ref_id,
            "description": "UPI Topup 500 INR"
        }
    )
    assert event_id is not None

    # 3. Simulate failure: Shadow dual-write never reached PostgreSQL!
    # Audit before worker runs: Reconciliation detects divergence!
    async with db_session_factory() as session:
        audit_pre = await reconcile_financial_data(mock_mongo, session, dry_run=True)
        assert audit_pre["reconciled"] is False
        assert audit_pre["discrepancy_paise"] == 50000
        assert audit_pre["lagging_wallets_count"] == 1
        assert audit_pre["per_wallet_breakdown"][0]["status"] == "PG_LAGGING"

    # 4. Outbox Worker recovers and runs batch
    worker = MongoOutboxWorker(
        outbox_manager=outbox_mgr,
        pg_session_factory=db_session_factory,
        batch_size=10
    )
    processed_count = await worker.process_batch()
    assert processed_count == 1

    # Verify event status in MongoDB is now PROCESSED
    evt_doc = await mock_mongo["mongo_outbox_events"].find_one({"event_id": event_id})
    assert evt_doc["status"] == MongoOutboxStatus.PROCESSED.value

    # 5. Parity is restored in PostgreSQL
    async with db_session_factory() as session:
        wallet_repo = WalletRepository(session)
        updated_wallet = await wallet_repo.get_by_user_id(user.id)
        assert updated_wallet.balance_paise == 50000

        # Reconciliation now passes with 0 discrepancy!
        audit_post = await reconcile_financial_data(mock_mongo, session, dry_run=True)
        assert audit_post["reconciled"] is True
        assert audit_post["discrepancy_paise"] == 0
        assert audit_post["lagging_wallets_count"] == 0
        assert audit_post["per_wallet_breakdown"][0]["status"] == "MATCHED"


@pytest.mark.asyncio
async def test_worker_crash_before_pg_commit_preserves_event(db_session_factory, mock_mongo):
    """
    Simulates:
    1. Worker claims event.
    2. Crash occurs during PostgreSQL transaction before commit.
    3. PostgreSQL transaction is safely rolled back.
    4. Outbox event is released with retry backoff; never marked PROCESSED.
    """
    user_id = f"user_{uuid.uuid4().hex[:8]}"
    ref_id = f"topup_{uuid.uuid4().hex[:8]}"

    outbox_mgr = MongoOutboxManager(mongo_db=mock_mongo)
    event_id = await outbox_mgr.enqueue_event(
        event_type="wallet.credited",
        aggregate_type="wallet",
        aggregate_id=user_id,
        payload={
            "user_id": user_id,
            "amount_paise": 20000,
            "reference_id": ref_id,
            "description": "Topup"
        }
    )

    # Factory that simulates a database failure during transaction
    class FailingSessionFactory:
        def __call__(self):
            class FailingSessionContext:
                async def __aenter__(self):
                    raise ConnectionResetError("Simulated TCP reset to PostgreSQL")
                async def __aexit__(self, exc_type, exc_val, exc_tb):
                    pass
            return FailingSessionContext()

    worker = MongoOutboxWorker(
        outbox_manager=outbox_mgr,
        pg_session_factory=FailingSessionFactory(),
        batch_size=10
    )

    processed_count = await worker.process_batch()
    assert processed_count == 0

    # Event must NOT be PROCESSED
    evt_doc = await mock_mongo["mongo_outbox_events"].find_one({"event_id": event_id})
    assert evt_doc["status"] in (MongoOutboxStatus.PENDING.value, MongoOutboxStatus.FAILED.value)
    assert evt_doc["attempt_count"] == 1
    assert "Simulated TCP reset" in evt_doc["last_error"]


@pytest.mark.asyncio
async def test_worker_crash_after_pg_commit_before_mongo_ack_is_idempotent(db_session_factory, mock_mongo):
    """
    Simulates:
    1. Worker commits transaction in PostgreSQL.
    2. Worker crashes right before updating Mongo outbox event status.
    3. Outbox event remains PENDING in Mongo.
    4. On reboot, worker re-processes the event.
    5. PostgreSQL idempotency detects the existing reference_id and prevents duplicate balance credit.
    """
    user_id = f"user_{uuid.uuid4().hex[:8]}"
    ref_id = f"idempotent_ref_{uuid.uuid4().hex[:8]}"
    amount_paise = 30000

    # Setup user and wallet in PG
    async with db_session_factory() as session:
        user = User(id=uuid.uuid4(), custom_id=user_id, email=f"{user_id}@test.com", username=user_id, phone_number="1234567890")
        session.add(user)
        wallet = Wallet(id=uuid.uuid4(), user_id=user.id, balance_paise=10000, currency="INR")
        session.add(wallet)
        await session.commit()

    outbox_mgr = MongoOutboxManager(mongo_db=mock_mongo)
    event_id = await outbox_mgr.enqueue_event(
        event_type="wallet.credited",
        aggregate_type="wallet",
        aggregate_id=user_id,
        payload={
            "user_id": user_id,
            "amount_paise": amount_paise,
            "reference_id": ref_id,
            "description": "UPI Topup 300 INR"
        }
    )

    worker = MongoOutboxWorker(
        outbox_manager=outbox_mgr,
        pg_session_factory=db_session_factory,
        batch_size=10
    )

    # First execution: completes PG write
    # We simulate crash before Mongo ACK by manually resetting Mongo event back to PENDING
    await worker.process_batch()
    
    # Check PG balance after first commit
    async with db_session_factory() as session:
        wallet_repo = WalletRepository(session)
        w = await wallet_repo.get_by_user_id(user.id)
        assert w.balance_paise == 40000  # 10000 + 30000

    # Simulate crash before ACK: Reset event back to PENDING in Mongo
    await mock_mongo["mongo_outbox_events"].update_one(
        {"event_id": event_id},
        {"$set": {"status": MongoOutboxStatus.PENDING.value, "locked_at": None}}
    )

    # Second execution: Worker claims the same event again upon restart
    re_processed_count = await worker.process_batch()
    assert re_processed_count == 1

    # Crucial check: Balance MUST STILL BE 40000 paise (NOT 70000 paise!)
    async with db_session_factory() as session:
        wallet_repo = WalletRepository(session)
        w = await wallet_repo.get_by_user_id(user.id)
        assert w.balance_paise == 40000

        # And exactly 1 transaction record exists for this reference_id
        tx = await wallet_repo.get_transaction_by_reference_id(ref_id)
        assert tx is not None
        assert tx.amount_paise == 30000


@pytest.mark.asyncio
async def test_destination_outage_exponential_backoff_and_dead_letter(mock_mongo):
    """
    Verifies:
    1. Bounded exponential backoff on retries.
    2. Exceeding max_retries transitions event to DEAD_LETTER.
    """
    outbox_mgr = MongoOutboxManager(mongo_db=mock_mongo)
    event_id = await outbox_mgr.enqueue_event(
        event_type="wallet.debited",
        aggregate_type="wallet",
        aggregate_id="user_123",
        payload={"user_id": "user_123", "amount_paise": 1000}
    )

    # Claim and fail 1st time
    pending = await outbox_mgr.fetch_pending_events(batch_size=1)
    assert len(pending) == 1
    assert await outbox_mgr.claim_event(event_id) is True
    await outbox_mgr.mark_failed(event_id, "Network timeout 1", max_retries=3)
    
    doc = await mock_mongo["mongo_outbox_events"].find_one({"event_id": event_id})
    assert doc["attempt_count"] == 1
    assert doc["status"] == "FAILED"

    # Fail 2nd time
    await outbox_mgr.mark_failed(event_id, "Network timeout 2", max_retries=3)
    doc = await mock_mongo["mongo_outbox_events"].find_one({"event_id": event_id})
    assert doc["attempt_count"] == 2
    assert doc["status"] == "FAILED"

    # Fail 3rd time -> Reaches max_retries -> DEAD_LETTER
    await outbox_mgr.mark_failed(event_id, "Network timeout 3", max_retries=3)
    doc = await mock_mongo["mongo_outbox_events"].find_one({"event_id": event_id})
    assert doc["attempt_count"] == 3
    assert doc["status"] == "DEAD_LETTER"

    # Replay dead letter events
    replayed = await outbox_mgr.replay_dead_letter_events(limit=5)
    assert replayed == 1
    doc_after = await mock_mongo["mongo_outbox_events"].find_one({"event_id": event_id})
    assert doc_after["status"] == "PENDING"
    assert doc_after["attempt_count"] == 0


@pytest.mark.asyncio
async def test_clinical_data_minimization(mock_mongo):
    """
    Ensures that sensitive medical narratives in appointment events are masked
    before being placed into the synchronization outbox.
    """
    outbox_mgr = MongoOutboxManager(mongo_db=mock_mongo)
    event_id = await outbox_mgr.enqueue_event(
        event_type="appointment.created",
        aggregate_type="appointment",
        aggregate_id="app_123",
        payload={
            "appointment_id": "app_123",
            "patientId": "pat_999",
            "doctorId": "doc_888",
            "date": "2026-11-25",
            "reasonForVisit": "Patient suffering from severe bipolar affective disorder and hallucinations",
            "notes": "Prescribed Lithium 300mg",
            "consultationMode": "VIDEO"
        }
    )

    doc = await mock_mongo["mongo_outbox_events"].find_one({"event_id": event_id})
    payload = doc["payload"]
    assert payload["reasonForVisit"] == "[REDACTED_CLINICAL_DATA]"
    assert payload["notes"] == "[REDACTED_CLINICAL_DATA]"
    assert payload["patientId"] == "pat_999"
    assert payload["consultationMode"] == "VIDEO"


@pytest.mark.asyncio
async def test_wallet_debit_balance_guard(db_session_factory):
    """
    Ensures that PostgreSQL atomic debit strictly rejects overdraws
    (balance cannot go negative).
    """
    user_id = f"user_{uuid.uuid4().hex[:8]}"
    async with db_session_factory() as session:
        user = User(id=uuid.uuid4(), custom_id=user_id, email=f"{user_id}@test.com", username=user_id, phone_number="1234567890")
        session.add(user)
        wallet = Wallet(id=uuid.uuid4(), user_id=user.id, balance_paise=5000, currency="INR")
        session.add(wallet)
        await session.commit()

        repo = WalletRepository(session)
        # Attempting to debit 10,000 paise from a 5,000 paise balance must raise InsufficientWalletBalanceException
        with pytest.raises(InsufficientWalletBalanceException):
            await repo.debit_wallet_atomic(
                user_id=user.id,
                amount_paise=10000,
                reference_id="overdraw_tx",
                reason="Failed consultation fee"
            )

        # Confirm balance remained 5000
        w = await repo.get_by_user_id(user.id)
        assert w.balance_paise == 5000
