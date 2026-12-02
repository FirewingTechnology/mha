"""
tests/test_postgres_cutover_reconciliation.py — Phase DB-6 Staging Verification & Cutover Test Suite
====================================================================================================
Comprehensive verification of:
1. Historical ETL migration for Domain C & E (Appointments, Sessions, Reviews).
2. ETL idempotency (duplicate prevention across repeated batch runs).
3. Full-spectrum cross-domain reconciliation parity checker across all 5 domains.
4. Gating logic: detects financial discrepancy and blocks premature cutover.
5. Cutover state machine lifecycle (Shadow Dual-Write -> Dry Run -> Authoritative).
6. Instantaneous Emergency Rollback mechanism (reverts to MongoDB primary).
7. Dual-read routing with transparent automated fallback.
"""

import uuid
import pytest
import pytest_asyncio
from datetime import datetime, date
from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker, AsyncSession
from sqlalchemy import select, func

from app.db.postgres.base import Base
from app.db.postgres.models.users import User
from app.db.postgres.models.professionals import Professional
from app.db.postgres.models.wallets import Wallet
from app.db.postgres.models.wallet_transactions import WalletTransaction
from app.db.postgres.models.appointments import Appointment
from app.db.postgres.models.consultation_sessions import ConsultationSession
from app.db.postgres.models.professional_ratings import ProfessionalRating
from app.db.etl.etl_appointments_consultations import (
    run_consultations_etl,
    migrate_appointment_document,
    migrate_live_session_document,
    migrate_review_document
)
from app.db.etl.reconcile_cross_domain_parity import reconcile_cross_domain_parity
from app.db.cutover.cutover_manager import CutoverManager, CutoverMode
from app.db.cutover.read_adapter import DualReadAdapter


TEST_DB_URL = "sqlite+aiosqlite:///:memory:"

@pytest_asyncio.fixture(loop_scope="function")
async def async_test_session():
    """Provides an isolated in-memory SQLite async session with all tables created."""
    engine = create_async_engine(TEST_DB_URL, echo=False)
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)

    session_maker = async_sessionmaker(bind=engine, class_=AsyncSession, expire_on_commit=False)
    async with session_maker() as session:
        yield session

    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.drop_all)
    await engine.dispose()


@pytest.mark.asyncio
async def test_etl_appointments_consultations_pipeline(async_test_session: AsyncSession):
    """Verify historical ETL accurately transforms and loads appointments, sessions, and reviews."""
    session = async_test_session

    p_user = User(id=uuid.uuid4(), custom_id="PAT-ETL-01", email="pat_etl@test.com", is_active=True)
    d_user = User(id=uuid.uuid4(), custom_id="DOC-ETL-01", email="doc_etl@test.com", is_active=True)
    session.add_all([p_user, d_user])
    await session.flush()

    prof = Professional(id=uuid.uuid4(), user_id=d_user.id, professional_type="psychiatrist", is_approved=True)
    session.add(prof)
    await session.flush()

    # Mock MongoDB Data
    mongo_mock = {
        "appointments": [
            {
                "_id": "60a1b9ffccb543ac85134f01",
                "appointment_id": "APPT-ETL-001",
                "patientId": "PAT-ETL-01",
                "doctorId": "DOC-ETL-01",
                "date": "2026-11-28",
                "startTime": "10:00 AM",
                "endTime": "10:45 AM",
                "consultationFee": 1500.0,
                "consultationMode": "video",
                "status": "SCHEDULED"
            }
        ],
        "live_sessions": [
            {
                "_id": "60a1b9ffccb543ac85134f02",
                "sessionId": "SESS-ETL-001",
                "userId": "PAT-ETL-01",
                "expertId": "DOC-ETL-01",
                "sessionType": "video",
                "ratePerMinute": 25.0,
                "durationMinutes": 10,
                "durationSec": 600,
                "totalAmount": 250.0,
                "status": "COMPLETED"
            }
        ],
        "reviews": [
            {
                "_id": "60a1b9ffccb543ac85134f03",
                "userId": "PAT-ETL-01",
                "expertId": "DOC-ETL-01",
                "rating": 5.0,
                "comment": "Superb clinical guidance."
            }
        ]
    }

    stats = await run_consultations_etl(mongo_mock, session)

    assert stats["appointments"]["created"] == 1
    assert stats["live_sessions"]["created"] == 1
    assert stats["reviews"]["created"] == 1

    # Verify in PostgreSQL
    appt = (await session.execute(select(Appointment).where(Appointment.appointment_id == "APPT-ETL-001"))).scalar_one()
    assert appt.fee_paise == 150000
    assert appt.legacy_mongo_id == "60a1b9ffccb543ac85134f01"

    sess = (await session.execute(select(ConsultationSession).where(ConsultationSession.session_id == "SESS-ETL-001"))).scalar_one()
    assert sess.gross_amount_paise == 25000
    assert sess.expert_earnings_paise == 21250  # 85%
    assert sess.platform_commission_paise == 3750  # 15%
    assert sess.expert_earnings_paise + sess.platform_commission_paise == sess.gross_amount_paise


@pytest.mark.asyncio
async def test_etl_idempotency_prevents_duplicate_records(async_test_session: AsyncSession):
    """Verify that re-running ETL skips already-imported records without errors."""
    session = async_test_session

    p_user = User(id=uuid.uuid4(), custom_id="PAT-IDEM", is_active=True)
    d_user = User(id=uuid.uuid4(), custom_id="DOC-IDEM", is_active=True)
    session.add_all([p_user, d_user])
    await session.flush()
    prof = Professional(id=uuid.uuid4(), user_id=d_user.id, professional_type="counselor")
    session.add(prof)
    await session.flush()

    mongo_mock = {
        "appointments": [
            {"_id": "mongo_appt_101", "appointment_id": "A101", "patientId": "PAT-IDEM", "doctorId": "DOC-IDEM", "date": "2026-11-29"}
        ],
        "live_sessions": [
            {"_id": "mongo_sess_101", "sessionId": "S101", "userId": "PAT-IDEM", "expertId": "DOC-IDEM"}
        ],
        "reviews": [
            {"_id": "mongo_rev_101", "userId": "PAT-IDEM", "expertId": "DOC-IDEM", "rating": 4.5}
        ]
    }

    # First run
    s1 = await run_consultations_etl(mongo_mock, session)
    assert s1["appointments"]["created"] == 1
    assert s1["live_sessions"]["created"] == 1
    assert s1["reviews"]["created"] == 1

    # Second run (must skip all)
    s2 = await run_consultations_etl(mongo_mock, session)
    assert s2["appointments"]["skipped"] == 1
    assert s2["live_sessions"]["skipped"] == 1
    assert s2["reviews"]["skipped"] == 1
    assert s2["appointments"]["created"] == 0


@pytest.mark.asyncio
async def test_cross_domain_reconciliation_zero_discrepancy(async_test_session: AsyncSession):
    """Verify that when both stores match, reconciliation returns PASSED_FOR_CUTOVER."""
    session = async_test_session

    u = User(id=uuid.uuid4(), custom_id="U_REC_01", is_active=True)
    session.add(u)
    await session.flush()

    w = Wallet(id=uuid.uuid4(), user_id=u.id, balance_paise=10000)
    tx = WalletTransaction(
        id=uuid.uuid4(),
        transaction_id="TX-REC-01",
        wallet_id=w.id,
        user_id=u.id,
        amount_paise=10000,
        direction="CREDIT",
        running_balance_paise=10000,
        transaction_type="TOPUP",
        reference_id="REC_TX_01",
        reason="Initial test deposit"
    )
    session.add_all([w, tx])
    await session.commit()

    mongo_mock = {
        "patients": [{"patientId": "U_REC_01"}],
        "users": [],
        "psychiatrists": [],
        "counselors": [],
        "mentors": [],
        "business_coaches": [],
        "buddies": [],
        "wallet_transactions": [{"amount": 100.0}],  # 10000 paise
        "appointments": [],
        "live_sessions": [],
        "reviews": []
    }

    report = await reconcile_cross_domain_parity(mongo_mock, session)

    assert report["summary"]["domains_passed"] == 5
    assert report["summary"]["domains_failed"] == 0
    assert report["summary"]["financial_discrepancy_paise"] == 0
    assert report["summary"]["overall_status"] == "PASSED_FOR_CUTOVER"


@pytest.mark.asyncio
async def test_cross_domain_reconciliation_detects_discrepancy(async_test_session: AsyncSession):
    """Verify that a financial discrepancy immediately gates cutover with BLOCKED_DISCREPANCY_FOUND."""
    session = async_test_session

    u = User(id=uuid.uuid4(), custom_id="U_DISC", is_active=True)
    session.add(u)
    await session.flush()

    w = Wallet(id=uuid.uuid4(), user_id=u.id, balance_paise=5000)
    tx = WalletTransaction(
        id=uuid.uuid4(),
        transaction_id="TX-DISC-01",
        wallet_id=w.id,
        user_id=u.id,
        amount_paise=5000,  # 5,000 paise
        direction="CREDIT",
        running_balance_paise=5000,
        transaction_type="TOPUP",
        reference_id="DISC_TX_01",
        reason="Discrepancy test deposit"
    )
    session.add_all([w, tx])
    await session.commit()

    # MongoDB has 10,000 paise -> 5,000 paise discrepancy
    mongo_mock = {
        "patients": [{"patientId": "U_DISC"}],
        "users": [],
        "psychiatrists": [],
        "counselors": [],
        "mentors": [],
        "business_coaches": [],
        "buddies": [],
        "wallet_transactions": [{"amount": 100.0}],  # 10,000 paise
        "appointments": [],
        "live_sessions": [],
        "reviews": []
    }

    report = await reconcile_cross_domain_parity(mongo_mock, session)
    assert report["summary"]["financial_discrepancy_paise"] == 5000
    assert report["summary"]["overall_status"] == "BLOCKED_DISCREPANCY_FOUND"
    assert report["domains"]["Domain_D_Financial_Ledger"]["status"] == "FAIL"


@pytest.mark.asyncio
async def test_cutover_state_machine_and_rollback():
    """Verify cutover lifecycle states and instantaneous emergency rollback."""
    mgr = CutoverManager()
    assert mgr.current_mode == CutoverMode.SHADOW_DUAL_WRITE
    assert mgr.is_read_pg_primary is False
    assert mgr.is_postgres_authoritative is False

    # 1. Promote to Dry Run Cutover
    status_dry = mgr.enable_dry_run_cutover()
    assert mgr.current_mode == CutoverMode.DRY_RUN_READ_POSTGRES
    assert mgr.is_read_pg_primary is True
    assert mgr.is_postgres_authoritative is False

    # 2. Promote to Full Authoritative Cutover
    status_full = mgr.enable_full_cutover()
    assert mgr.current_mode == CutoverMode.POSTGRES_AUTHORITATIVE
    assert mgr.is_read_pg_primary is True
    assert mgr.is_postgres_authoritative is True

    # 3. Trigger Emergency Rollback
    status_rb = mgr.trigger_emergency_rollback(reason="Simulated Latency Spike")
    assert mgr.current_mode == CutoverMode.EMERGENCY_ROLLBACK
    assert mgr.is_read_pg_primary is False
    assert mgr.is_postgres_authoritative is False
    assert mgr.rollback_events == 1


@pytest.mark.asyncio
async def test_dual_read_routing_and_transparent_fallback(async_test_session: AsyncSession, monkeypatch):
    """Verify that dual-read returns PostgreSQL when present, and seamlessly falls back to MongoDB when missing."""
    session = async_test_session

    u = User(id=uuid.uuid4(), custom_id="USER-DUAL-01", email="dual@test.com", is_active=True)
    session.add(u)
    await session.commit()

    # Enable dry run cutover in cutover manager
    from app.db.cutover.cutover_manager import cutover_manager
    cutover_manager.enable_dry_run_cutover()

    async def mock_mongo_user(ident: str):
        if ident == "USER-MONGO-ONLY":
            return {"userId": "USER-MONGO-ONLY", "email": "mongo@test.com"}
        return None

    # Case 1: Record exists in PostgreSQL -> hits Postgres
    doc_pg, src_pg = await DualReadAdapter.get_user_by_identifier("USER-DUAL-01", mock_mongo_user, session=session)
    assert doc_pg is not None
    assert doc_pg["custom_id"] == "USER-DUAL-01"
    assert src_pg == "postgres"

    # Case 2: Record missing in PostgreSQL -> falls back to MongoDB
    doc_fb, src_fb = await DualReadAdapter.get_user_by_identifier("USER-MONGO-ONLY", mock_mongo_user, session=session)
    assert doc_fb is not None
    assert doc_fb["userId"] == "USER-MONGO-ONLY"
    assert src_fb == "mongo_fallback"
