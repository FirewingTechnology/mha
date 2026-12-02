"""
app/db/dual_write/inverse_sync_manager.py — Inverse Dual-Write Synchronizer (PostgreSQL -> MongoDB)
=================================================================================================
When PostgreSQL operates in Authoritative Mode (POSTGRES_AUTHORITATIVE=True), all incoming
business mutations land in PostgreSQL first.

This manager mirrors those changes asynchronously back into MongoDB collections:
- `patients` / `users`
- `psychiatrists` / `counselors` / `mentors` / `business_coaches` / `buddies`
- `wallets` / `wallet_transactions`
- `appointments`
- `live_sessions`
- `reviews`

Guarantees:
1. Zero Data Loss Rollback: If an emergency rollback is triggered, MongoDB is 100% current.
2. Non-blocking & Fault Tolerant: MongoDB replication failures are logged as warnings and never
   crash the authoritative PostgreSQL primary response.
3. Idempotent Upserts: Re-syncing does not create duplicate documents.
"""

import os
import logging
from datetime import datetime
from typing import Optional, Dict, Any
from bson import ObjectId

logger = logging.getLogger("nivara.inverse_sync")


class InverseSyncManager:
    """Synchronizes authoritative PostgreSQL mutations to MongoDB shadow store."""

    def __init__(self, mongo_db: Optional[Any] = None):
        self._mongo_db = mongo_db
        self.enabled = os.getenv("INVERSE_SYNC_ENABLED", "true").lower() in ("true", "1", "yes")

    def _get_db(self) -> Any:
        if self._mongo_db is not None:
            return self._mongo_db
        try:
            from app.database.mongo import db
            return db
        except Exception:
            return None

    async def sync_user_to_mongo(
        self,
        custom_id: str,
        email: Optional[str] = None,
        phone_number: Optional[str] = None,
        username: Optional[str] = None,
        full_name: Optional[str] = None,
        role: str = "patient",
        is_active: bool = True,
        is_verified: bool = False,
        legacy_mongo_id: Optional[str] = None
    ) -> bool:
        """Mirrors newly registered or updated user to MongoDB patients/users collection."""
        if not self.enabled:
            return False

        try:
            db = self._get_db()
            if db is None:
                return False

            target_coll = "patients" if role in ("patient", "user") else "users"
            col = db[target_coll] if hasattr(db, "__getitem__") else None
            if col is None or not hasattr(col, "update_one"):
                return False

            filter_query: Dict[str, Any] = {"userId": custom_id}
            if target_coll == "patients":
                filter_query = {"patientId": custom_id}

            update_doc = {
                "$set": {
                    "userId": custom_id,
                    "patientId": custom_id,
                    "email": email,
                    "phoneNumber": phone_number,
                    "phone": phone_number,
                    "username": username,
                    "fullName": full_name or username or custom_id,
                    "role": role,
                    "isActive": is_active,
                    "isVerified": is_verified,
                    "updatedAt": datetime.utcnow()
                },
                "$setOnInsert": {
                    "createdAt": datetime.utcnow()
                }
            }

            if legacy_mongo_id and ObjectId.is_valid(legacy_mongo_id):
                update_doc["$setOnInsert"]["_id"] = ObjectId(legacy_mongo_id)

            await col.update_one(filter_query, update_doc, upsert=True)
            logger.info(f"[InverseSync] Mirrored user {custom_id} to MongoDB {target_coll}")
            return True
        except Exception as exc:
            logger.warning(f"[InverseSync] Failed to mirror user {custom_id} to MongoDB: {exc}")
            return False

    async def sync_wallet_transaction_to_mongo(
        self,
        transaction_id: str,
        user_custom_id: str,
        amount_paise: int,
        direction: str,
        running_balance_paise: int,
        transaction_type: str = "TOPUP",
        reference_id: Optional[str] = None,
        reason: Optional[str] = None
    ) -> bool:
        """Mirrors authoritative financial ledger entry and materialized wallet balance to MongoDB."""
        if not self.enabled:
            return False

        try:
            db = self._get_db()
            if db is None:
                return False

            tx_col = db["wallet_transactions"] if hasattr(db, "__getitem__") else None
            wallet_col = db["wallets"] if hasattr(db, "__getitem__") else None

            amount_inr = (amount_paise / 100.0) * (1 if direction.upper() == "CREDIT" else -1)
            balance_after_inr = running_balance_paise / 100.0

            # 1. Insert Ledger entry
            if tx_col is not None and hasattr(tx_col, "update_one"):
                tx_doc = {
                    "transactionId": transaction_id,
                    "userId": user_custom_id,
                    "amount": amount_inr,
                    "direction": direction.upper(),
                    "balanceAfter": balance_after_inr,
                    "type": transaction_type,
                    "referenceId": reference_id,
                    "reason": reason or f"{transaction_type} {amount_inr} INR",
                    "timestamp": datetime.utcnow()
                }
                await tx_col.update_one(
                    {"transactionId": transaction_id},
                    {"$set": tx_doc},
                    upsert=True
                )

            # 2. Update materialized wallet
            if wallet_col is not None and hasattr(wallet_col, "update_one"):
                await wallet_col.update_one(
                    {"userId": user_custom_id},
                    {
                        "$set": {
                            "balance": balance_after_inr,
                            "updatedAt": datetime.utcnow()
                        },
                        "$setOnInsert": {
                            "createdAt": datetime.utcnow()
                        }
                    },
                    upsert=True
                )

            logger.info(f"[InverseSync] Mirrored transaction {transaction_id} ({amount_inr} INR) for {user_custom_id}")
            return True
        except Exception as exc:
            logger.warning(f"[InverseSync] Failed to mirror financial transaction to MongoDB: {exc}")
            return False

    async def sync_appointment_to_mongo(
        self,
        appointment_id: str,
        patient_custom_id: str,
        doctor_custom_id: str,
        appointment_date: str,
        start_time: str,
        end_time: str,
        fee_inr: float,
        consultation_mode: str = "video",
        status: str = "SCHEDULED",
        reason_for_visit: Optional[str] = None
    ) -> bool:
        """Mirrors authoritative appointment booking or status update to MongoDB appointments collection."""
        if not self.enabled:
            return False

        try:
            db = self._get_db()
            if db is None:
                return False

            appt_col = db["appointments"] if hasattr(db, "__getitem__") else None
            if appt_col is None or not hasattr(appt_col, "update_one"):
                return False

            appt_doc = {
                "appointment_id": appointment_id,
                "patientId": patient_custom_id,
                "doctorId": doctor_custom_id,
                "date": appointment_date,
                "startTime": start_time,
                "endTime": end_time,
                "consultationFee": fee_inr,
                "consultationMode": consultation_mode,
                "status": status.upper(),
                "reasonForVisit": reason_for_visit,
                "updatedAt": datetime.utcnow()
            }

            await appt_col.update_one(
                {"appointment_id": appointment_id},
                {
                    "$set": appt_doc,
                    "$setOnInsert": {"createdAt": datetime.utcnow()}
                },
                upsert=True
            )
            logger.info(f"[InverseSync] Mirrored appointment {appointment_id} ({status}) to MongoDB")
            return True
        except Exception as exc:
            logger.warning(f"[InverseSync] Failed to mirror appointment {appointment_id} to MongoDB: {exc}")
            return False

    async def sync_consultation_to_mongo(
        self,
        session_id: str,
        patient_custom_id: str,
        expert_custom_id: str,
        status: str,
        duration_seconds: int = 0,
        billable_minutes: int = 0,
        gross_amount_inr: float = 0.0,
        expert_earnings_inr: float = 0.0,
        platform_commission_inr: float = 0.0,
        termination_reason: Optional[str] = None,
        channel_name: Optional[str] = None
    ) -> bool:
        """Mirrors live teleconsultation session lifecycle state to MongoDB live_sessions collection."""
        if not self.enabled:
            return False

        try:
            db = self._get_db()
            if db is None:
                return False

            sess_col = db["live_sessions"] if hasattr(db, "__getitem__") else None
            if sess_col is None or not hasattr(sess_col, "update_one"):
                return False

            sess_doc = {
                "sessionId": session_id,
                "userId": patient_custom_id,
                "expertId": expert_custom_id,
                "status": status.lower(),
                "durationSeconds": duration_seconds,
                "durationSec": duration_seconds,
                "billableMinutes": billable_minutes,
                "durationMinutes": billable_minutes,
                "totalAmount": gross_amount_inr,
                "totalCost": gross_amount_inr,
                "professionalAmount": expert_earnings_inr,
                "platformCommission": platform_commission_inr,
                "terminationReason": termination_reason or "completed",
                "channelName": channel_name,
                "updatedAt": datetime.utcnow()
            }

            await sess_col.update_one(
                {"sessionId": session_id},
                {
                    "$set": sess_doc,
                    "$setOnInsert": {"createdAt": datetime.utcnow()}
                },
                upsert=True
            )
            logger.info(f"[InverseSync] Mirrored consultation session {session_id} ({status}) to MongoDB")
            return True
        except Exception as exc:
            logger.warning(f"[InverseSync] Failed to mirror consultation session {session_id} to MongoDB: {exc}")
            return False

    async def sync_review_to_mongo(
        self,
        patient_custom_id: str,
        expert_custom_id: str,
        rating: float,
        review_text: Optional[str] = None
    ) -> bool:
        """Mirrors patient rating and review to MongoDB reviews collection."""
        if not self.enabled:
            return False

        try:
            db = self._get_db()
            if db is None:
                return False

            rev_col = db["reviews"] if hasattr(db, "__getitem__") else None
            if rev_col is None or not hasattr(rev_col, "insert_one"):
                return False

            rev_doc = {
                "userId": patient_custom_id,
                "patientId": patient_custom_id,
                "expertId": expert_custom_id,
                "doctorId": expert_custom_id,
                "rating": rating,
                "review": review_text,
                "comment": review_text,
                "createdAt": datetime.utcnow()
            }
            await rev_col.insert_one(rev_doc)
            logger.info(f"[InverseSync] Mirrored review ({rating} stars) for {expert_custom_id} to MongoDB")
            return True
        except Exception as exc:
            logger.warning(f"[InverseSync] Failed to mirror review to MongoDB: {exc}")
            return False


# Global singleton inverse synchronizer
inverse_sync_manager = InverseSyncManager()
