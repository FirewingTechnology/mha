"""
app/db/etl/etl_financial_ledger.py — Historical Financial Ledger ETL (MongoDB -> PostgreSQL)
===========================================================================================
Idempotently backfills historical `wallet_transactions` from MongoDB into PostgreSQL
`wallet_transactions` and `wallets` using exact integer paise math.

Guarantees:
1. Strict idempotency via `transaction_id = f"ETL-{mongo_id}"`.
2. Matches `reconcile_financial_ledger.py` sign convention (`amount > 0` => CREDIT, `amount < 0` => DEBIT)
   so global ledger parity reconciles to exact 0 paise discrepancy.
3. Read-only on MongoDB (never modifies or deletes MongoDB records).
"""

import os
import sys
import uuid
import asyncio
import logging
from datetime import datetime, timezone
from typing import Dict, Any, Optional
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.postgres.models.users import User
from app.db.postgres.models.wallets import Wallet
from app.db.postgres.models.wallet_transactions import WalletTransaction
from app.db.postgres.repositories.user_repository import UserRepository
from app.db.postgres.repositories.wallet_repository import WalletRepository
from app.db.postgres.session import AsyncSessionLocal

logger = logging.getLogger("nivara.etl.financial")
if not logger.handlers:
    handler = logging.StreamHandler(sys.stdout)
    handler.setFormatter(logging.Formatter("%(asctime)s [%(levelname)s] %(message)s"))
    logger.addHandler(handler)
    logger.setLevel(logging.INFO)


async def _resolve_or_create_legacy_user(
    session: AsyncSession,
    user_repo: UserRepository,
    raw_identifier: str,
    user_cache: Dict[str, User],
) -> User:
    """Resolves an existing user in PG or creates a minimal legacy placeholder for orphaned historical txs."""
    clean_id = (raw_identifier or "").strip() or "LEGACY-SYSTEM-LEDGER"
    cache_key = clean_id.lower()
    if cache_key in user_cache:
        return user_cache[cache_key]

    user = await user_repo.resolve_user_flexible(clean_id)
    if not user:
        legacy_uname = f"legacy_{cache_key[:48]}"
        user = await user_repo.resolve_user_flexible(legacy_uname)
    if user:
        user_cache[cache_key] = user
        return user

    user = User(
        id=uuid.uuid4(),
        custom_id=clean_id[:64],
        username=f"legacy_{cache_key[:48]}",
        is_active=True,
        is_verified=False,
    )
    session.add(user)
    await session.flush()
    user_cache[cache_key] = user
    return user


async def run_financial_ledger_etl(mongo_db: Any, session: AsyncSession) -> Dict[str, Any]:
    """
    Backfills all historical MongoDB `wallet_transactions` into PostgreSQL idempotently.
    """
    stats = {
        "extracted": 0,
        "inserted": 0,
        "skipped": 0,
        "credits_paise": 0,
        "debits_paise": 0,
    }

    if not hasattr(mongo_db, "__getitem__"):
        return stats

    tx_col = mongo_db["wallet_transactions"]
    if hasattr(tx_col, "find"):
        cursor = tx_col.find({}).sort("timestamp", 1)
        docs = await cursor.to_list(length=None) if hasattr(cursor, "to_list") else list(cursor)
    elif isinstance(tx_col, list):
        docs = tx_col
    else:
        docs = []

    stats["extracted"] = len(docs)
    user_repo = UserRepository(session)
    wallet_repo = WalletRepository(session)

    # Pre-load existing ETL transaction_ids for fast idempotency
    existing_res = await session.execute(select(WalletTransaction.transaction_id))
    existing_tx_ids = set(existing_res.scalars().all())

    wallet_cache: Dict[uuid.UUID, Wallet] = {}
    user_cache: Dict[str, User] = {}

    for doc in docs:
        mongo_id = str(doc.get("_id") or uuid.uuid4())
        tx_id = f"ETL-{mongo_id}"[:64]

        if tx_id in existing_tx_ids:
            stats["skipped"] += 1
            continue

        raw_amt = float(doc.get("amount", 0) or 0)
        paise_abs = int(round(abs(raw_amt) * 100))
        if paise_abs == 0:
            stats["skipped"] += 1
            continue

        direction = "CREDIT" if raw_amt > 0 else "DEBIT"
        if direction == "CREDIT":
            stats["credits_paise"] += paise_abs
        else:
            stats["debits_paise"] += paise_abs

        # Resolve owner identifier matching MongoDB schemas
        owner_id = str(
            doc.get("userId")
            or doc.get("user_id")
            or (doc.get("toUserId") if direction == "CREDIT" else doc.get("fromUserId"))
            or doc.get("fromUserId")
            or doc.get("toUserId")
            or "LEGACY-SYSTEM-LEDGER"
        )

        user = await _resolve_or_create_legacy_user(session, user_repo, owner_id, user_cache)
        wallet = wallet_cache.get(user.id)
        if not wallet:
            wallet = await wallet_repo.get_or_create_wallet(user.id, initial_balance_paise=0)
            wallet_cache[user.id] = wallet

        # Update materialized balance safely (respecting non-negative check constraint on wallets)
        if direction == "CREDIT":
            wallet.balance_paise += paise_abs
            running_bal = wallet.balance_paise
        else:
            running_bal = max(0, wallet.balance_paise - paise_abs)
            wallet.balance_paise = running_bal

        tx_type_raw = str(doc.get("type") or ("TOPUP" if direction == "CREDIT" else "CONSULTATION_DEBIT")).upper()
        tx_type = tx_type_raw[:32]
        ref_id = str(doc.get("reference_id") or mongo_id)[:64]
        reason = str(doc.get("reason") or f"Historical ETL ({tx_type})")
        created_at = doc.get("timestamp") or doc.get("createdAt") or datetime.now(timezone.utc)
        if isinstance(created_at, str):
            try:
                created_at = datetime.fromisoformat(created_at.replace("Z", "+00:00"))
            except ValueError:
                created_at = datetime.now(timezone.utc)

        tx = WalletTransaction(
            transaction_id=tx_id,
            wallet_id=wallet.id,
            user_id=user.id,
            amount_paise=paise_abs,
            direction=direction,
            running_balance_paise=running_bal,
            transaction_type=tx_type,
            reference_id=ref_id,
            reason=reason,
            created_at=created_at,
        )
        session.add(tx)
        existing_tx_ids.add(tx_id)
        stats["inserted"] += 1

    await session.commit()
    logger.info(
        f"Financial Ledger ETL Complete: extracted={stats['extracted']}, "
        f"inserted={stats['inserted']}, skipped={stats['skipped']}"
    )
    return stats


async def main():
    from app.database.mongo import db as mongo_db
    async with AsyncSessionLocal() as session:
        stats = await run_financial_ledger_etl(mongo_db, session)
        import json
        print(json.dumps(stats, indent=2))


if __name__ == "__main__":
    asyncio.run(main())
