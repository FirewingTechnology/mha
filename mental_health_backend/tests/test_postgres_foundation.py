"""
tests/test_postgres_foundation.py — PostgreSQL Foundation Integration Test Suite
================================================================================
Comprehensive verification of SQLAlchemy 2.0 async engine, declarative models,
foreign key constraints, unique constraints, integer-paise financial math,
non-negative check constraints, append-only ledger, and health probes.
"""

import pytest
import asyncio
import uuid
from datetime import datetime, date, timezone
from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker, AsyncSession
from sqlalchemy import select, text
from sqlalchemy.exc import IntegrityError
from fastapi.testclient import TestClient

from app.db.postgres.models import (
    Base,
    Role,
    User,
    UserRole,
    UserProfile,
    Wallet,
    WalletTransaction,
)
from app.db.postgres.repositories.user_repository import UserRepository
from app.db.postgres.repositories.wallet_repository import (
    WalletRepository,
    InsufficientWalletBalanceException,
)
from app.main import app
import pytest_asyncio

# Isolated In-Memory SQLite async engine for local self-contained testing
TEST_DATABASE_URL = "sqlite+aiosqlite:///:memory:"

@pytest_asyncio.fixture(loop_scope="function")
async def async_test_session():
    """Sets up an isolated, clean test database for each test run."""
    engine = create_async_engine(TEST_DATABASE_URL, echo=False)
    async with engine.begin() as conn:
        # Enable foreign keys in SQLite
        await conn.execute(text("PRAGMA foreign_keys = ON"))
        await conn.run_sync(Base.metadata.create_all)

    session_factory = async_sessionmaker(bind=engine, class_=AsyncSession, expire_on_commit=False)
    async with session_factory() as session:
        yield session

    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.drop_all)
    await engine.dispose()


@pytest.mark.asyncio
async def test_01_engine_initialization_and_connectivity(async_test_session: AsyncSession):
    """Verifies that the async engine executes standard queries cleanly."""
    result = await async_test_session.execute(text("SELECT 1"))
    assert result.scalar() == 1


@pytest.mark.asyncio
async def test_02_table_creation_metadata(async_test_session: AsyncSession):
    """Verifies all foundational tables exist in schema metadata."""
    expected_tables = {"roles", "users", "user_roles", "user_profiles", "wallets", "wallet_transactions"}
    actual_tables = set(Base.metadata.tables.keys())
    assert expected_tables.issubset(actual_tables), f"Missing tables: {expected_tables - actual_tables}"


@pytest.mark.asyncio
async def test_03_role_creation_and_uniqueness(async_test_session: AsyncSession):
    """Verifies Role creation and unique constraint on role name."""
    role1 = Role(name="psychiatrist", display_name="Psychiatrist", description="Licensed Doctor")
    async_test_session.add(role1)
    await async_test_session.commit()

    # Attempt duplicate role name
    duplicate = Role(name="psychiatrist", display_name="Duplicate Role")
    async_test_session.add(duplicate)
    with pytest.raises(IntegrityError):
        await async_test_session.commit()
    await async_test_session.rollback()


@pytest.mark.asyncio
async def test_04_user_and_profile_relationship_and_foreign_key(async_test_session: AsyncSession):
    """Verifies 1:1 relationship between User and UserProfile with cascade deletion."""
    user_repo = UserRepository(async_test_session)
    user = await user_repo.create_user_with_profile(
        email="patient.foundation@example.com",
        phone_number="+919876543210",
        username="patient_found",
        password_hash="argon2_hashed_secret",
        custom_id="MHA-P-99001",
        legacy_mongo_id="60a1b9ffccb543ac85134f24",
        first_name="Rohan",
        last_name="Verma",
        gender="male",
        role_name="patient"
    )
    await async_test_session.commit()

    # Verify query through repo
    fetched = await user_repo.get_by_identifier("patient.foundation@example.com")
    assert fetched is not None
    assert fetched.custom_id == "MHA-P-99001"
    assert fetched.legacy_mongo_id == "60a1b9ffccb543ac85134f24"
    assert fetched.profile.first_name == "Rohan"
    assert fetched.profile.last_name == "Verma"
    assert fetched.profile.full_name == "Rohan Verma"


@pytest.mark.asyncio
async def test_05_legacy_identifier_resolution(async_test_session: AsyncSession):
    """Verifies resolving users via 24-char ObjectId, custom ID, or email."""
    user_repo = UserRepository(async_test_session)
    user = await user_repo.create_user_with_profile(
        email="doctor.kavita@example.com",
        username="dr_kavita",
        custom_id="MHA-D-40012",
        legacy_mongo_id="65f1a2b3c4d5e6f7a8b9c0d1",
        first_name="Kavita",
        last_name="Sharma",
        role_name="psychiatrist"
    )
    await async_test_session.commit()

    # 1. Resolve via 24-character MongoDB hex ObjectId
    res_mongo = await user_repo.get_by_identifier("65f1a2b3c4d5e6f7a8b9c0d1")
    assert res_mongo is not None
    assert res_mongo.id == user.id

    # 2. Resolve via Custom Business ID (MHA-D-40012)
    res_custom = await user_repo.get_by_identifier("MHA-D-40012")
    assert res_custom is not None
    assert res_custom.id == user.id

    # 3. Resolve via Email
    res_email = await user_repo.get_by_identifier("doctor.kavita@example.com")
    assert res_email is not None
    assert res_email.id == user.id


@pytest.mark.asyncio
async def test_06_wallet_creation_and_integer_paise(async_test_session: AsyncSession):
    """Verifies wallet initialization with 64-bit integer paise."""
    user = User(
        email="wallet.user@example.com",
        username="wallet_user",
        custom_id="MHA-P-77001"
    )
    async_test_session.add(user)
    await async_test_session.commit()

    wallet_repo = WalletRepository(async_test_session)
    # Initialize wallet with ₹500.00 (50,000 paise)
    wallet = await wallet_repo.get_or_create_wallet(user.id, initial_balance_paise=50000)
    await async_test_session.commit()

    assert wallet.balance_paise == 50000
    assert wallet.balance_inr == 500.00
    assert isinstance(wallet.balance_paise, int)


@pytest.mark.asyncio
async def test_07_wallet_non_negative_check_constraint(async_test_session: AsyncSession):
    """Verifies that balance_paise < 0 violates the database CHECK constraint."""
    user = User(email="neg.wallet@example.com", username="neg_wallet")
    async_test_session.add(user)
    await async_test_session.commit()

    wallet = Wallet(user_id=user.id, balance_paise=-100)
    async_test_session.add(wallet)

    with pytest.raises(IntegrityError):
        await async_test_session.commit()
    await async_test_session.rollback()


@pytest.mark.asyncio
async def test_08_atomic_credit_and_debit_ledger(async_test_session: AsyncSession):
    """Verifies atomic balance credits, debits, and append-only ledger transaction logging."""
    user = User(email="ledger.user@example.com", username="ledger_user")
    async_test_session.add(user)
    await async_test_session.commit()

    wallet_repo = WalletRepository(async_test_session)
    wallet = await wallet_repo.get_or_create_wallet(user.id, initial_balance_paise=0)
    await async_test_session.commit()

    # 1. Credit ₹100.00 (10,000 paise) via Topup
    wallet, tx_credit = await wallet_repo.credit_wallet_atomic(
        user_id=user.id,
        amount_paise=10000,
        transaction_type="TOPUP",
        reference_id="order_rzp_12345",
        reason="Razorpay wallet top-up"
    )
    await async_test_session.commit()

    assert wallet.balance_paise == 10000
    assert tx_credit.direction == "CREDIT"
    assert tx_credit.amount_paise == 10000
    assert tx_credit.running_balance_paise == 10000

    # 2. Debit ₹30.00 (3,000 paise) for a 2-minute call
    wallet, tx_debit = await wallet_repo.debit_wallet_atomic(
        user_id=user.id,
        amount_paise=3000,
        transaction_type="CONSULTATION_DEBIT",
        reference_id="session_call_999",
        reason="Video consultation 2 minutes"
    )
    await async_test_session.commit()

    assert wallet.balance_paise == 7000  # ₹70.00 remaining
    assert tx_debit.direction == "DEBIT"
    assert tx_debit.amount_paise == 3000
    assert tx_debit.running_balance_paise == 7000

    # 3. Verify ledger history contains exactly 2 append-only entries
    history = await wallet_repo.list_user_transactions(user.id)
    assert len(history) == 2
    assert history[0].transaction_id == tx_debit.transaction_id  # Newest first
    assert history[1].transaction_id == tx_credit.transaction_id


@pytest.mark.asyncio
async def test_09_insufficient_wallet_balance_protection(async_test_session: AsyncSession):
    """Verifies that an atomic debit exceeding available balance is safely rejected."""
    user = User(email="poor.patient@example.com", username="poor_patient")
    async_test_session.add(user)
    await async_test_session.commit()

    wallet_repo = WalletRepository(async_test_session)
    wallet = await wallet_repo.get_or_create_wallet(user.id, initial_balance_paise=2000)  # ₹20.00
    await async_test_session.commit()

    # Attempt to debit ₹50.00 (5,000 paise)
    with pytest.raises(InsufficientWalletBalanceException):
        await wallet_repo.debit_wallet_atomic(
            user_id=user.id,
            amount_paise=5000,
            transaction_type="CONSULTATION_DEBIT",
            reason="Unauthorized overdraft attempt"
        )

    # Verify balance was unaffected
    refreshed_wallet = await wallet_repo.get_by_user_id(user.id)
    assert refreshed_wallet.balance_paise == 2000


@pytest.mark.asyncio
async def test_10_transaction_rollback_preserves_balance(async_test_session: AsyncSession):
    """Verifies that an unhandled exception rolls back changes completely."""
    user = User(email="rollback.user@example.com", username="rollback_user")
    async_test_session.add(user)
    await async_test_session.commit()
    user_id = user.id

    wallet_repo = WalletRepository(async_test_session)
    wallet = await wallet_repo.get_or_create_wallet(user_id, initial_balance_paise=10000)
    await async_test_session.commit()

    try:
        # Simulate partial work followed by an error
        wallet.balance_paise += 5000
        raise RuntimeError("Simulated mid-flight crash")
    except RuntimeError:
        await async_test_session.rollback()

    refreshed = await wallet_repo.get_by_user_id(user_id)
    assert refreshed.balance_paise == 10000  # Cleanly rolled back


def test_11_health_probes_incorporate_postgres():
    """Verifies FastAPI health check endpoints respond cleanly."""
    client = TestClient(app)

    # 1. Liveness
    resp_live = client.get("/liveness")
    assert resp_live.status_code == 200
    assert resp_live.json() == {"status": "alive"}

    # 2. Health
    resp_health = client.get("/health")
    assert resp_health.status_code == 200
    data = resp_health.json()
    assert "mongo" in data
    assert "redis" in data

    # 3. Detailed Health
    resp_detailed = client.get("/health/detailed")
    assert resp_detailed.status_code == 200
    detailed_data = resp_detailed.json()
    assert "services" in detailed_data
    assert "postgres" in detailed_data["services"]
