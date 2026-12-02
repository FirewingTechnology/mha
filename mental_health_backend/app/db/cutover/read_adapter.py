"""
app/db/cutover/read_adapter.py — Dual-Read Adapter with Automated Transparent Fallback
=====================================================================================
Executes dual-read routing:
- When READ_FROM_POSTGRES_PRIMARY is enabled: queries PostgreSQL first.
- If record is missing or if PostgreSQL raises an exception: seamlessly falls back to MongoDB.
- Normalizes PostgreSQL models into legacy MongoDB-compatible dictionaries so existing
  API response contracts in Flutter, React Admin, and Next.js never break.
"""

import uuid
import logging
from typing import Optional, Dict, Any, Callable, Awaitable, Tuple
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.cutover.cutover_manager import cutover_manager
from app.db.postgres.repositories.user_repository import UserRepository
from app.db.postgres.repositories.professional_repository import ProfessionalRepository
from app.db.postgres.repositories.wallet_repository import WalletRepository
from app.db.postgres.repositories.appointment_repository import AppointmentRepository
from app.db.postgres.repositories.consultation_session_repository import ConsultationSessionRepository

logger = logging.getLogger("nivara.cutover.read_adapter")


class DualReadAdapter:
    """Provides dual-read abstraction layer with transparent MongoDB fallback."""

    @staticmethod
    async def get_user_by_identifier(
        identifier: str,
        mongo_fallback_fn: Callable[[str], Awaitable[Optional[Dict[str, Any]]]],
        session: Optional[AsyncSession] = None
    ) -> Tuple[Optional[Dict[str, Any]], str]:
        """
        Reads user account by identifier (custom_id, email, phone, uuid).
        Returns: (user_dict, "postgres" | "mongo_fallback")
        """
        if cutover_manager.is_read_pg_primary and session:
            try:
                user_repo = UserRepository(session)
                user = await user_repo.resolve_user_flexible(identifier)
                if user:
                    cutover_manager.record_pg_hit()
                    dto = {
                        "_id": user.legacy_mongo_id or str(user.id),
                        "id": str(user.id),
                        "custom_id": user.custom_id,
                        "userId": user.custom_id,
                        "email": user.email,
                        "phoneNumber": user.phone_number,
                        "username": user.username,
                        "isActive": user.is_active,
                        "isVerified": user.is_verified,
                        "source": "postgres"
                    }
                    return dto, "postgres"
            except Exception as exc:
                logger.warning(f"[DualRead] PostgreSQL user read failed: {exc}, falling back to MongoDB")

        # Fallback to MongoDB
        cutover_manager.record_mongo_fallback()
        mongo_doc = await mongo_fallback_fn(identifier)
        if mongo_doc:
            mongo_doc["source"] = "mongo_fallback"
        return mongo_doc, "mongo_fallback"

    @staticmethod
    async def get_wallet_balance(
        user_identifier: str,
        mongo_fallback_fn: Callable[[str], Awaitable[Optional[float]]],
        session: Optional[AsyncSession] = None
    ) -> Tuple[float, str]:
        """
        Reads user wallet balance in INR rupees.
        Returns: (balance_rupees, "postgres" | "mongo_fallback")
        """
        if cutover_manager.is_read_pg_primary and session:
            try:
                user_repo = UserRepository(session)
                wallet_repo = WalletRepository(session)
                user = await user_repo.resolve_user_flexible(user_identifier)
                if user:
                    wallet = await wallet_repo.get_by_user_id(user.id)
                    if wallet:
                        cutover_manager.record_pg_hit()
                        return wallet.balance_inr, "postgres"
            except Exception as exc:
                logger.warning(f"[DualRead] PostgreSQL wallet read failed: {exc}, falling back to MongoDB")

        cutover_manager.record_mongo_fallback()
        fallback_bal = await mongo_fallback_fn(user_identifier)
        return float(fallback_bal or 0.0), "mongo_fallback"

    @staticmethod
    async def get_appointment(
        appointment_id: str,
        mongo_fallback_fn: Callable[[str], Awaitable[Optional[Dict[str, Any]]]],
        session: Optional[AsyncSession] = None
    ) -> Tuple[Optional[Dict[str, Any]], str]:
        """
        Reads appointment by business ID.
        Returns: (appointment_dict, "postgres" | "mongo_fallback")
        """
        if cutover_manager.is_read_pg_primary and session:
            try:
                appt_repo = AppointmentRepository(session)
                appt = await appt_repo.get_by_appointment_id(appointment_id)
                if appt:
                    cutover_manager.record_pg_hit()
                    dto = {
                        "_id": appt.legacy_mongo_id or str(appt.id),
                        "appointment_id": appt.appointment_id,
                        "date": str(appt.appointment_date),
                        "startTime": appt.start_time,
                        "endTime": appt.end_time,
                        "status": appt.status,
                        "consultationMode": appt.consultation_mode,
                        "consultationFee": appt.fee_inr,
                        "reasonForVisit": appt.reason_for_visit,
                        "source": "postgres"
                    }
                    return dto, "postgres"
            except Exception as exc:
                logger.warning(f"[DualRead] PostgreSQL appointment read failed: {exc}, falling back to MongoDB")

        cutover_manager.record_mongo_fallback()
        mongo_doc = await mongo_fallback_fn(appointment_id)
        if mongo_doc:
            mongo_doc["source"] = "mongo_fallback"
        return mongo_doc, "mongo_fallback"
