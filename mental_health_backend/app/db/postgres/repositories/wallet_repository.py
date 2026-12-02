"""
app/db/postgres/repositories/wallet_repository.py — Wallet & Append-Only Ledger Repository
========================================================================================
Authoritative financial repository executing atomic balance updates and ledger logging
under exclusive row-level locks.
"""

from typing import Optional, List, Tuple
import uuid
from datetime import datetime, timezone
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, update, func
from sqlalchemy.orm import selectinload

from app.db.postgres.models.wallets import Wallet
from app.db.postgres.models.wallet_transactions import WalletTransaction
from app.db.postgres.repositories.base_repository import BaseRepository

class InsufficientWalletBalanceException(Exception):
    """Raised when an atomic debit exceeds the current available integer paise balance."""
    pass

class WalletRepository(BaseRepository[Wallet]):
    def __init__(self, session: AsyncSession):
        super().__init__(Wallet, session)

    async def get_by_user_id(self, user_id: uuid.UUID, for_update: bool = False) -> Optional[Wallet]:
        """Fetch a wallet by user UUID, optionally acquiring an exclusive row-level lock."""
        stmt = select(Wallet).where(Wallet.user_id == user_id)
        if for_update:
            # Check dialect: with_for_update() is standard on PostgreSQL
            stmt = stmt.with_for_update()
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    async def get_transaction_by_reference_id(self, reference_id: str) -> Optional[WalletTransaction]:
        """Fetch a wallet transaction by external reference_id or idempotency key."""
        stmt = select(WalletTransaction).where(WalletTransaction.reference_id == reference_id)
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    async def get_or_create_wallet(self, user_id: uuid.UUID, initial_balance_paise: int = 0) -> Wallet:
        """Retrieves existing wallet or initializes a new wallet with zero/specified balance."""
        wallet = await self.get_by_user_id(user_id, for_update=False)
        if wallet:
            return wallet

        wallet = Wallet(
            user_id=user_id,
            balance_paise=initial_balance_paise,
            currency="INR"
        )
        self.session.add(wallet)
        await self.session.flush()

        if initial_balance_paise > 0:
            tx = WalletTransaction(
                transaction_id=f"TX-INIT-{uuid.uuid4().hex[:10].upper()}",
                wallet_id=wallet.id,
                user_id=user_id,
                amount_paise=initial_balance_paise,
                direction="CREDIT",
                running_balance_paise=initial_balance_paise,
                transaction_type="TOPUP",
                reason="Initial wallet creation credit"
            )
            self.session.add(tx)
            await self.session.flush()

        return wallet

    async def credit_wallet_atomic(
        self,
        *,
        user_id: uuid.UUID,
        amount_paise: int,
        transaction_type: str = "TOPUP",
        reference_id: Optional[str] = None,
        reason: str = "Wallet top-up",
        counterparty_user_id: Optional[uuid.UUID] = None,
        custom_tx_id: Optional[str] = None
    ) -> Tuple[Wallet, WalletTransaction]:
        """
        Atomically credits a user's wallet under an exclusive row-level lock.
        All values are strictly 64-bit integer paise.
        """
        if amount_paise <= 0:
            raise ValueError(f"Credit amount must be positive, got {amount_paise} paise")

        # Idempotency check: if reference_id was already credited for this user, return existing state
        if reference_id:
            stmt = select(WalletTransaction).where(
                WalletTransaction.reference_id == reference_id,
                WalletTransaction.direction == "CREDIT",
                WalletTransaction.user_id == user_id
            )
            result = await self.session.execute(stmt)
            existing_tx = result.scalar_one_or_none()
            if existing_tx:
                wallet = await self.get_by_user_id(user_id)
                return wallet, existing_tx

        wallet = await self.get_by_user_id(user_id, for_update=True)
        if not wallet:
            wallet = await self.get_or_create_wallet(user_id, initial_balance_paise=0)
            # Re-lock wallet for update
            wallet = await self.get_by_user_id(user_id, for_update=True)

        wallet.balance_paise += amount_paise
        wallet.updated_at = datetime.now(timezone.utc)

        tx_id = custom_tx_id or f"TX-CR-{uuid.uuid4().hex[:12].upper()}"
        tx = WalletTransaction(
            transaction_id=tx_id,
            wallet_id=wallet.id,
            user_id=user_id,
            counterparty_user_id=counterparty_user_id,
            amount_paise=amount_paise,
            direction="CREDIT",
            running_balance_paise=wallet.balance_paise,
            transaction_type=transaction_type,
            reference_id=reference_id,
            reason=reason
        )
        self.session.add(tx)
        await self.session.flush()

        return wallet, tx

    async def debit_wallet_atomic(
        self,
        *,
        user_id: uuid.UUID,
        amount_paise: int,
        transaction_type: str = "CONSULTATION_DEBIT",
        reference_id: Optional[str] = None,
        reason: str = "Consultation deduction",
        counterparty_user_id: Optional[uuid.UUID] = None,
        custom_tx_id: Optional[str] = None
    ) -> Tuple[Wallet, WalletTransaction]:
        """
        Atomically debits a user's wallet under an exclusive row-level lock.
        Raises InsufficientWalletBalanceException if available balance is lower than amount_paise.
        """
        if amount_paise <= 0:
            raise ValueError(f"Debit amount must be positive, got {amount_paise} paise")

        # Idempotency check: if reference_id was already debited for this user, return existing state
        if reference_id:
            stmt = select(WalletTransaction).where(
                WalletTransaction.reference_id == reference_id,
                WalletTransaction.direction == "DEBIT",
                WalletTransaction.user_id == user_id
            )
            result = await self.session.execute(stmt)
            existing_tx = result.scalar_one_or_none()
            if existing_tx:
                wallet = await self.get_by_user_id(user_id)
                return wallet, existing_tx

        wallet = await self.get_by_user_id(user_id, for_update=True)
        if not wallet:
            raise InsufficientWalletBalanceException("Wallet not found; cannot debit.")

        if wallet.balance_paise < amount_paise:
            raise InsufficientWalletBalanceException(
                f"Insufficient wallet balance: available={wallet.balance_paise}p, required={amount_paise}p"
            )

        wallet.balance_paise -= amount_paise
        wallet.updated_at = datetime.now(timezone.utc)

        tx_id = custom_tx_id or f"TX-DB-{uuid.uuid4().hex[:12].upper()}"
        tx = WalletTransaction(
            transaction_id=tx_id,
            wallet_id=wallet.id,
            user_id=user_id,
            counterparty_user_id=counterparty_user_id,
            amount_paise=amount_paise,
            direction="DEBIT",
            running_balance_paise=wallet.balance_paise,
            transaction_type=transaction_type,
            reference_id=reference_id,
            reason=reason
        )
        self.session.add(tx)
        await self.session.flush()

        return wallet, tx

    async def list_user_transactions(
        self,
        user_id: uuid.UUID,
        limit: int = 50,
        offset: int = 0
    ) -> List[WalletTransaction]:
        """Returns paginated, time-ordered transactions from the append-only ledger."""
        stmt = (
            select(WalletTransaction)
            .where(WalletTransaction.user_id == user_id)
            .order_by(WalletTransaction.created_at.desc())
            .limit(limit)
            .offset(offset)
        )
        result = await self.session.execute(stmt)
        return list(result.scalars().all())
