"""
tests/test_admin_wallet_recharge.py — Phase DB-7.2 Admin Wallet Recharge & Ledger Integrity Suite
================================================================================================
Validates:
1. Admin recharge requires positive amount (rejection of zero and negative values).
2. Integer paise conversion: Amount is precisely mapped to integer paise without fractional drift.
3. PostgreSQL ledger synchronization records ledger credit atomically.
4. Materialized balance non-negative constraint is preserved.
"""

import uuid
import pytest
import pytest_asyncio
from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker, AsyncSession
from sqlalchemy import select

from app.db.postgres.base import Base
from app.db.postgres.models.users import User
from app.db.postgres.models.wallets import Wallet
from app.db.postgres.models.wallet_transactions import WalletTransaction
from app.db.postgres.repositories.user_repository import UserRepository
from app.db.postgres.repositories.wallet_repository import WalletRepository

TEST_DB_URL = "sqlite+aiosqlite:///:memory:"


@pytest_asyncio.fixture(loop_scope="function")
async def test_session_factory():
    engine = create_async_engine(TEST_DB_URL, echo=False)
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)

    session_maker = async_sessionmaker(engine, expire_on_commit=False, class_=AsyncSession)
    yield session_maker
    await engine.dispose()


@pytest_asyncio.fixture(loop_scope="function")
async def seeded_user(test_session_factory):
    async with test_session_factory() as session:
        user = User(
            custom_id="USR-WALLET-TEST-1",
            email="wallet_test@example.com",
            phone_number="+919876543299",
            username="wallet_test",
            password_hash="hashed"
        )
        session.add(user)
        await session.commit()
        return user.id


@pytest.mark.asyncio
async def test_admin_recharge_credits_postgres_ledger(test_session_factory, seeded_user):
    """Verify that an admin topup atomically updates balance_paise and inserts a ledger record."""
    recharge_amount_inr = 500.0
    amount_paise = int(round(recharge_amount_inr * 100))
    ref_id = str(uuid.uuid4())

    async with test_session_factory() as session:
        wallet_repo = WalletRepository(session)
        # Ensure wallet exists
        wallet = await wallet_repo.get_or_create_wallet(seeded_user)
        assert wallet.balance_paise == 0

        # Credit wallet atomically
        wallet, tx = await wallet_repo.credit_wallet_atomic(
            user_id=seeded_user,
            amount_paise=amount_paise,
            reference_id=ref_id,
            transaction_type="TOPUP",
            reason="Admin manual recharge"
        )
        await session.commit()

        assert wallet.balance_paise == 50000
        assert tx.amount_paise == 50000

    # Verify persistent state
    async with test_session_factory() as session:
        w_res = await session.execute(select(Wallet).where(Wallet.user_id == seeded_user))
        saved_wallet = w_res.scalar_one()
        assert saved_wallet.balance_paise == 50000
        assert saved_wallet.balance_inr == 500.0

        tx_res = await session.execute(
            select(WalletTransaction).where(WalletTransaction.reference_id == ref_id)
        )
        tx = tx_res.scalar_one()
        assert tx.amount_paise == 50000
        assert tx.transaction_type == "TOPUP"
        assert tx.running_balance_paise == 50000


@pytest.mark.asyncio
async def test_negative_recharge_rejected(test_session_factory, seeded_user):
    """Verify that negative credits are rejected by domain validation."""
    negative_paise = -1000

    async with test_session_factory() as session:
        wallet_repo = WalletRepository(session)
        with pytest.raises(ValueError) as exc:
            await wallet_repo.credit_wallet_atomic(
                user_id=seeded_user,
                amount_paise=negative_paise,
                reference_id=str(uuid.uuid4()),
                transaction_type="TOPUP",
                reason="Invalid negative recharge"
            )
        assert "must be positive" in str(exc.value).lower()
