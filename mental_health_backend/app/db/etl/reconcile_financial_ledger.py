"""
app/db/etl/reconcile_financial_ledger.py — Financial Ledger Reconciliation Engine
================================================================================
Compares historical ledger entries in MongoDB against PostgreSQL `wallet_transactions`
and verifies zero-discrepancy balance parity before financial cutover.

Features in DB-7.2.2:
- Dry-run mode by default (non-destructive, strictly read-only audit).
- Detailed per-wallet discrepancy breakdown (wallet ID, Mongo balance, PG balance, difference in paise, missing records, recommended corrective action).
- Sub-unit integer paise precision (1 INR = 100 paise) avoiding floating point errors.
- Never performs silent balance overwrites.
"""

import sys
import os
import asyncio
import logging
from datetime import datetime
from typing import Dict, Any, List, Optional
from sqlalchemy import select, func, case
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.postgres.models.wallets import Wallet
from app.db.postgres.models.wallet_transactions import WalletTransaction
from app.db.postgres.session import AsyncSessionLocal

logger = logging.getLogger("nivara.reconciliation")
if not logger.handlers:
    handler = logging.StreamHandler(sys.stdout)
    handler.setFormatter(logging.Formatter("%(asctime)s [%(levelname)s] %(message)s"))
    logger.addHandler(handler)
    logger.setLevel(logging.INFO)


async def reconcile_financial_data(
    mongo_db: Any,
    pg_session: AsyncSession,
    dry_run: bool = True
) -> Dict[str, Any]:
    """
    Performs full financial parity audit between MongoDB and PostgreSQL.
    Strictly read-only; audits system-level totals and per-wallet breakdowns.

    :param mongo_db: MongoDB database or mock dict
    :param pg_session: AsyncSession for PostgreSQL
    :param dry_run: If True (default), never modifies any state.
    :return: Detailed reconciliation audit report dictionary.
    """
    logger.info(f"Executing financial ledger reconciliation (dry_run={dry_run})...")

    # 1. MongoDB Ledger Aggregation (Global)
    mongo_net_paise = 0
    mongo_credits_paise = 0
    mongo_debits_paise = 0
    mongo_wallet_balances: Dict[str, int] = {}
    mongo_tx_by_user: Dict[str, List[Dict[str, Any]]] = {}

    tx_col = None
    if hasattr(mongo_db, "__getitem__"):
        try:
            tx_col = mongo_db["wallet_transactions"]
        except Exception:
            tx_col = None

    if tx_col is not None:
        if hasattr(tx_col, "aggregate"):
            pipeline = [
                {"$group": {
                    "_id": None,
                    "total_credits": {"$sum": {"$cond": [{"$gt": ["$amount", 0]}, "$amount", 0]}},
                    "total_debits": {"$sum": {"$cond": [{"$lt": ["$amount", 0]}, {"$abs": "$amount"}, 0]}}
                }}
            ]
            cursor = tx_col.aggregate(pipeline)
            res = await cursor.to_list(1) if hasattr(cursor, "to_list") else list(cursor)
            if res:
                credits_inr = float(res[0].get("total_credits", 0))
                debits_inr = float(res[0].get("total_debits", 0))
                mongo_credits_paise = int(round(credits_inr * 100))
                mongo_debits_paise = int(round(debits_inr * 100))
                mongo_net_paise = mongo_credits_paise - mongo_debits_paise

            # Per-user transaction summation (supports userId, toUserId, fromUserId)
            user_pipe = [
                {"$group": {
                    "_id": {
                        "$ifNull": [
                            "$userId",
                            {
                                "$cond": [
                                    {"$gt": ["$amount", 0]},
                                    {"$ifNull": ["$toUserId", "$fromUserId"]},
                                    {"$ifNull": ["$fromUserId", "$toUserId"]}
                                ]
                            }
                        ]
                    },
                    "net_amount": {"$sum": "$amount"},
                    "tx_count": {"$sum": 1}
                }}
            ]
            user_cursor = tx_col.aggregate(user_pipe)
            user_rows = await user_cursor.to_list(1000) if hasattr(user_cursor, "to_list") else list(user_cursor)
            for r in user_rows:
                u_id = str(r.get("_id") or "")
                if u_id:
                    net_inr = float(r.get("net_amount", 0))
                    mongo_wallet_balances[u_id] = mongo_wallet_balances.get(u_id, 0) + int(round(net_inr * 100))
        elif isinstance(tx_col, list) or isinstance(getattr(tx_col, "docs", None), list):
            raw_docs = tx_col if isinstance(tx_col, list) else tx_col.docs
            for t in raw_docs:
                amt = float(t.get("amount", 0))
                u_id = str(t.get("userId") or t.get("user_id") or "")
                if amt > 0:
                    mongo_credits_paise += int(round(amt * 100))
                else:
                    mongo_debits_paise += int(round(abs(amt) * 100))
                
                paise_val = int(round(amt * 100))
                mongo_wallet_balances[u_id] = mongo_wallet_balances.get(u_id, 0) + paise_val
                if u_id not in mongo_tx_by_user:
                    mongo_tx_by_user[u_id] = []
                mongo_tx_by_user[u_id].append(t)
            mongo_net_paise = mongo_credits_paise - mongo_debits_paise

    # If mongo has user collections with balance field
    users_col = None
    if hasattr(mongo_db, "__getitem__"):
        try:
            users_col = mongo_db["users"]
        except Exception:
            users_col = None

    if users_col is not None:
        if isinstance(users_col, list) or isinstance(getattr(users_col, "docs", None), list):
            raw_users = users_col if isinstance(users_col, list) else users_col.docs
            for d in raw_users:
                if "walletBalance" in d:
                    uid = str(d.get("userId") or d.get("_id"))
                    bal = float(d.get("walletBalance", 0.0))
                    mongo_wallet_balances[uid] = int(round(bal * 100))
        elif hasattr(users_col, "find"):
            try:
                u_cursor = users_col.find({"walletBalance": {"$exists": True}})
                docs = await u_cursor.to_list(1000) if hasattr(u_cursor, "to_list") else list(u_cursor)
                for d in docs:
                    uid = str(d.get("userId") or d.get("_id"))
                    bal = float(d.get("walletBalance", 0.0))
                    mongo_wallet_balances[uid] = int(round(bal * 100))
            except Exception:
                pass

    # 2. PostgreSQL Ledger Summation (Global)
    pg_res = await pg_session.execute(
        select(
            func.coalesce(func.sum(case((WalletTransaction.direction == 'CREDIT', WalletTransaction.amount_paise), else_=0)), 0),
            func.coalesce(func.sum(case((WalletTransaction.direction == 'DEBIT', WalletTransaction.amount_paise), else_=0)), 0)
        )
    )
    pg_credits_raw, pg_debits_raw = pg_res.one()
    pg_credits_paise = int(pg_credits_raw or 0)
    pg_debits_paise = int(pg_debits_raw or 0)
    pg_net_paise = pg_credits_paise - pg_debits_paise

    # 3. PostgreSQL Materialized Wallet Balances & Per-Wallet Breakdown
    from app.db.postgres.models.users import User
    wallets_stmt = select(Wallet, User).outerjoin(User, Wallet.user_id == User.id)
    wallets_exec = await pg_session.execute(wallets_stmt)
    wallet_user_rows = wallets_exec.all()

    pg_wallet_total_paise = sum(w.balance_paise for w, _ in wallet_user_rows)
    pg_wallet_by_key: Dict[str, Wallet] = {}
    canonical_user_id_map: Dict[str, str] = {}

    for w, u in wallet_user_rows:
        uuid_str = str(w.user_id)
        pg_wallet_by_key[uuid_str] = w
        pg_wallet_by_key[uuid_str.lower()] = w
        canonical_id = (u.custom_id or uuid_str) if u else uuid_str
        canonical_user_id_map[uuid_str] = canonical_id
        canonical_user_id_map[uuid_str.lower()] = canonical_id
        if u:
            if u.custom_id:
                pg_wallet_by_key[u.custom_id] = w
                pg_wallet_by_key[u.custom_id.lower()] = w
                canonical_user_id_map[u.custom_id] = canonical_id
                canonical_user_id_map[u.custom_id.lower()] = canonical_id
            if u.legacy_mongo_id:
                pg_wallet_by_key[u.legacy_mongo_id] = w
                pg_wallet_by_key[u.legacy_mongo_id.lower()] = w
                canonical_user_id_map[u.legacy_mongo_id] = canonical_id
                canonical_user_id_map[u.legacy_mongo_id.lower()] = canonical_id

    # 4. Generate Detailed Per-Wallet Breakdown (Deduplicated by canonical user)
    canonical_mongo_balances: Dict[str, int] = {}
    for raw_key, bal in mongo_wallet_balances.items():
        canon = canonical_user_id_map.get(raw_key) or canonical_user_id_map.get(raw_key.lower(), raw_key)
        canonical_mongo_balances[canon] = canonical_mongo_balances.get(canon, 0) + bal

    distinct_users = set(canonical_mongo_balances.keys())
    for raw_key in pg_wallet_by_key.keys():
        canon = canonical_user_id_map.get(raw_key) or canonical_user_id_map.get(raw_key.lower(), raw_key)
        distinct_users.add(canon)

    per_wallet_breakdown: List[Dict[str, Any]] = []
    lagging_wallets_count = 0

    for user_id in sorted(distinct_users):
        m_bal = canonical_mongo_balances.get(user_id, 0)
        pg_wallet = pg_wallet_by_key.get(user_id) or pg_wallet_by_key.get(user_id.lower())
        p_bal = pg_wallet.balance_paise if pg_wallet else 0
        diff_paise = m_bal - p_bal

        if diff_paise == 0:
            status = "MATCHED"
            recommendation = "None. Wallet balance is in exact parity."
        elif diff_paise > 0:
            status = "PG_LAGGING"
            lagging_wallets_count += 1
            recommendation = (
                f"PostgreSQL balance is missing {diff_paise} paise. "
                f"Verify and replay unacknowledged MongoOutboxEvents for user {user_id}."
            )
        else:
            status = "MONGO_LAGGING"
            lagging_wallets_count += 1
            recommendation = (
                f"MongoDB balance is missing {abs(diff_paise)} paise. "
                f"Investigate un-synchronized PostgreSQL transactions or direct updates."
            )

        per_wallet_breakdown.append({
            "user_id": user_id,
            "wallet_id": str(pg_wallet.id) if pg_wallet else None,
            "mongo_balance_paise": m_bal,
            "mongo_balance_inr": round(m_bal / 100.0, 2),
            "pg_balance_paise": p_bal,
            "pg_balance_inr": round(p_bal / 100.0, 2),
            "difference_paise": diff_paise,
            "difference_inr": round(diff_paise / 100.0, 2),
            "status": status,
            "recommended_action": recommendation
        })

    # 5. Parity Assessment
    discrepancy_paise = abs(mongo_net_paise - pg_net_paise)
    wallet_discrepancy_paise = abs(sum(mongo_wallet_balances.values()) - pg_wallet_total_paise)
    valid_mongo_users = {u for u in mongo_wallet_balances.keys() if u}
    if not valid_mongo_users:
        reconciled = (discrepancy_paise == 0)
    else:
        reconciled = (discrepancy_paise == 0 and lagging_wallets_count == 0)

    report = {
        "dry_run": dry_run,
        "is_authoritative_modified": False,
        "mongo_credits_paise": mongo_credits_paise,
        "mongo_debits_paise": mongo_debits_paise,
        "mongo_net_paise": mongo_net_paise,
        "pg_credits_paise": pg_credits_paise,
        "pg_debits_paise": pg_debits_paise,
        "pg_net_paise": pg_net_paise,
        "pg_wallet_total_paise": pg_wallet_total_paise,
        "discrepancy_paise": discrepancy_paise,
        "discrepancy_rupees": round(discrepancy_paise / 100.0, 2),
        "wallet_discrepancy_paise": wallet_discrepancy_paise,
        "reconciled": reconciled,
        "total_audited_wallets": len(distinct_users),
        "lagging_wallets_count": lagging_wallets_count,
        "per_wallet_breakdown": per_wallet_breakdown,
        "audit_timestamp": datetime.utcnow().isoformat()
    }

    if reconciled:
        logger.info(f"✅ FINANCIAL RECONCILIATION PASSED: Net balance {pg_net_paise}p matched across {len(distinct_users)} wallets with 0p discrepancy!")
    else:
        logger.warning(
            f"⚠️ FINANCIAL RECONCILIATION DISCREPANCY: Discrepancy={discrepancy_paise}p / ₹{report['discrepancy_rupees']}. "
            f"Lagging wallets: {lagging_wallets_count}."
        )

    return report


async def main():
    """Standalone CLI runner for financial reconciliation."""
    from app.database.mongo import db as mongo_db
    async with AsyncSessionLocal() as session:
        report = await reconcile_financial_data(mongo_db, session, dry_run=True)
        import json
        print(json.dumps(report, indent=2))


if __name__ == "__main__":
    asyncio.run(main())
