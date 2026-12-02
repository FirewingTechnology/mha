"""
app/db/dual_write/sync_manager.py — Non-Blocking Dual-Write Synchronizer
========================================================================
Orchestrates shadow dual-writes from MongoDB to PostgreSQL for User Identity,
Profiles, and Clinical Professionals.

GUARANTEES:
1. Zero HTTP 500 regressions: PostgreSQL failures NEVER fail the MongoDB primary request.
2. Idempotency: Duplicate sync calls resolve gracefully without duplicating records.
3. Integrity: Invariant constraints (Integer paise, clinical quarantine) are strictly enforced.
"""

import os
import uuid
import logging
from datetime import datetime, date
from typing import Optional, Dict, Any, List
from app.db.postgres import session as pg_session
from app.db.postgres.models.users import User, UserRole
from app.db.postgres.models.user_profiles import UserProfile
from app.db.postgres.models.roles import Role
from app.db.postgres.models.wallets import Wallet
from app.db.postgres.models.professionals import Professional
from app.db.postgres.models.professional_rates import ProfessionalRate
from app.db.postgres.models.appointments import Appointment
from app.db.postgres.models.consultation_sessions import ConsultationSession
from app.db.postgres.models.professional_ratings import ProfessionalRating
from app.db.postgres.models.professional_schedules import ProfessionalSchedule
from app.db.postgres.repositories.user_repository import UserRepository
from app.db.postgres.repositories.professional_repository import ProfessionalRepository
from app.db.postgres.repositories.wallet_repository import WalletRepository
from app.db.postgres.repositories.payment_repository import PaymentRepository
from app.db.postgres.repositories.appointment_repository import AppointmentRepository
from app.db.postgres.repositories.consultation_session_repository import ConsultationSessionRepository
from app.db.postgres.repositories.schedule_rating_repository import ScheduleRatingRepository
from sqlalchemy import select

logger = logging.getLogger("nivara.dual_write")

class DualWriteSyncManager:
    """Coordinates shadow synchronization between MongoDB primary and PostgreSQL."""

    def __init__(self):
        self.enabled = os.getenv("DUAL_WRITE_ENABLED", "true").lower() in ("true", "1", "yes")
        self.is_authoritative_pg = os.getenv("POSTGRES_AUTHORITATIVE", "false").lower() in ("true", "1", "yes")

    def _parse_dob(self, val: Any) -> Optional[date]:
        """Safely parses string, date, or datetime into datetime.date."""
        if not val:
            return None
        if isinstance(val, date) and not isinstance(val, datetime):
            return val
        if isinstance(val, datetime):
            return val.date()
        if isinstance(val, str):
            for fmt in ("%d/%m/%Y", "%Y-%m-%d", "%Y-%m-%dT%H:%M:%S", "%Y-%m-%dT%H:%M:%S.%f"):
                try:
                    return datetime.strptime(val, fmt).date()
                except ValueError:
                    continue
        return None

    def _safe_paise(self, rupees_val: Any, default_paise: int = 1500) -> int:
        """Converts rupees (float/int/str) to integer paise strictly."""
        if rupees_val is None:
            return default_paise
        try:
            val_float = float(rupees_val)
            if val_float < 0:
                return default_paise
            return int(round(val_float * 100))
        except (ValueError, TypeError):
            return default_paise

    async def sync_patient_creation(
        self,
        patient_dict: Dict[str, Any],
        mongo_id: Optional[str] = None
    ) -> Optional[uuid.UUID]:
        """
        Shadow-synchronizes a newly registered patient from MongoDB to PostgreSQL.
        Fault-tolerant: Catches all exceptions and logs without failing caller.
        """
        if not self.enabled:
            return None

        try:
            async with pg_session.AsyncSessionLocal() as session:
                user_repo = UserRepository(session)
                
                email = patient_dict.get("email")
                phone = patient_dict.get("phoneNumber")
                custom_id = patient_dict.get("patientId") or patient_dict.get("userId")
                legacy_id = str(mongo_id or patient_dict.get("_id") or "")

                # Idempotency check: see if already synced
                existing_user = await user_repo.resolve_user_flexible(
                    email or custom_id or legacy_id
                )
                if existing_user:
                    logger.info(f"[DualWrite] Patient already mirrored in PG: {existing_user.id}")
                    return existing_user.id

                # Resolve or provision default PATIENT role
                stmt_role = select(Role).where(Role.name == "PATIENT")
                role_res = await session.execute(stmt_role)
                patient_role = role_res.scalar_one_or_none()
                if not patient_role:
                    patient_role = Role(
                        name="PATIENT",
                        display_name="Patient",
                        description="Patient / User requesting care"
                    )
                    session.add(patient_role)
                    await session.flush()

                # Provision User
                new_user = User(
                    custom_id=custom_id,
                    legacy_mongo_id=legacy_id or None,
                    email=email,
                    phone_number=phone,
                    username=patient_dict.get("username") or (custom_id.lower() if custom_id else None),
                    password_hash=patient_dict.get("password"),
                    is_active=patient_dict.get("isActive", True),
                    is_verified=patient_dict.get("isVerified", False)
                )
                session.add(new_user)
                await session.flush()

                # Assign Role
                user_role_entry = UserRole(user_id=new_user.id, role_id=patient_role.id)
                session.add(user_role_entry)

                # Provision UserProfile
                dob = self._parse_dob(patient_dict.get("dateOfBirth") or patient_dict.get("dob"))
                user_profile = UserProfile(
                    user_id=new_user.id,
                    first_name=patient_dict.get("firstName"),
                    last_name=patient_dict.get("lastName"),
                    gender=patient_dict.get("gender"),
                    date_of_birth=dob,
                    blood_group=patient_dict.get("bloodGroup"),
                    marital_status=patient_dict.get("maritalStatus"),
                    emergency_contact=patient_dict.get("emergencyContact"),
                    avatar_url=patient_dict.get("profilePhoto") or patient_dict.get("avatarUrl"),
                    city=patient_dict.get("city"),
                    state=patient_dict.get("state"),
                    country=patient_dict.get("country") or "India",
                    has_used_free_trial=patient_dict.get("hasUsedFreeTrial", False)
                )
                session.add(user_profile)

                # Provision Wallet (0 initial balance if not provided)
                wallet = Wallet(
                    user_id=new_user.id,
                    currency="INR",
                    balance_paise=0
                )
                session.add(wallet)

                await session.commit()
                logger.info(f"[DualWrite] Successfully mirrored patient {custom_id} to PG user {new_user.id}")
                return new_user.id

        except Exception as exc:
            logger.warning(f"[DualWrite] Failed to mirror patient creation to PostgreSQL: {exc}", exc_info=True)
            return None

    async def sync_professional_creation(
        self,
        prof_dict: Dict[str, Any],
        mongo_id: Optional[str] = None,
        role_type: str = "psychiatrist"
    ) -> Optional[uuid.UUID]:
        """
        Shadow-synchronizes a newly registered clinical professional from MongoDB to PostgreSQL.
        Enforces clinical quarantine (is_approved=False by default) and integer paise rates.
        """
        if not self.enabled:
            return None

        try:
            async with pg_session.AsyncSessionLocal() as session:
                user_repo = UserRepository(session)
                prof_repo = ProfessionalRepository(session)

                email = prof_dict.get("email")
                phone = prof_dict.get("phoneNumber")
                custom_id = (
                    prof_dict.get("doctorId") or
                    prof_dict.get("counselorId") or
                    prof_dict.get("mentorId") or
                    prof_dict.get("userId")
                )
                legacy_id = str(mongo_id or prof_dict.get("_id") or "")

                # Idempotency check
                existing_user = await user_repo.resolve_user_flexible(
                    email or custom_id or legacy_id
                )
                if existing_user:
                    # Check if professional record exists
                    existing_prof = await prof_repo.get_by_user_id(existing_user.id)
                    if existing_prof:
                        logger.info(f"[DualWrite] Professional already mirrored: {existing_prof.id}")
                        return existing_prof.id
                    user_id = existing_user.id
                else:
                    # Provision Role
                    role_name = role_type.upper()
                    stmt_role = select(Role).where(Role.name == role_name)
                    role_res = await session.execute(stmt_role)
                    prof_role = role_res.scalar_one_or_none()
                    if not prof_role:
                        prof_role = Role(
                            name=role_name,
                            display_name=role_type.title(),
                            description=f"Professional: {role_type.title()}"
                        )
                        session.add(prof_role)
                        await session.flush()

                    # Provision User
                    new_user = User(
                        custom_id=custom_id,
                        legacy_mongo_id=legacy_id or None,
                        email=email,
                        phone_number=phone,
                        username=prof_dict.get("username") or (custom_id.lower() if custom_id else None),
                        password_hash=prof_dict.get("password"),
                        is_active=prof_dict.get("isActive", True),
                        is_verified=prof_dict.get("isVerified", False)
                    )
                    session.add(new_user)
                    await session.flush()

                    session.add(UserRole(user_id=new_user.id, role_id=prof_role.id))

                    # Provision UserProfile
                    dob = self._parse_dob(prof_dict.get("dateOfBirth") or prof_dict.get("dob"))
                    user_profile = UserProfile(
                        user_id=new_user.id,
                        first_name=prof_dict.get("firstName"),
                        last_name=prof_dict.get("lastName"),
                        gender=prof_dict.get("gender"),
                        date_of_birth=dob,
                        avatar_url=prof_dict.get("profilePhoto") or prof_dict.get("avatarUrl"),
                        city=prof_dict.get("city"),
                        state=prof_dict.get("state"),
                        country=prof_dict.get("country") or "India"
                    )
                    session.add(user_profile)
                    user_id = new_user.id

                # Consultation Rates Conversion (Rupees to Integer Paise)
                chat_paise = self._safe_paise(prof_dict.get("chatRatePerMin"), 1500)
                voice_paise = self._safe_paise(prof_dict.get("voiceRatePerMin"), 2500)
                video_paise = self._safe_paise(prof_dict.get("videoRatePerMin"), 3500)
                slot_paise = self._safe_paise(prof_dict.get("slotAppointmentFee"), 100000)

                # Provision Professional with Clinical Quarantine
                is_approved = bool(prof_dict.get("isApproved", False))
                approval_status = "APPROVED" if is_approved else "PENDING"

                prof = await prof_repo.create_professional_with_rates(
                    user_id=user_id,
                    professional_type=role_type.lower(),
                    qualification=prof_dict.get("qualification"),
                    designation=prof_dict.get("designation"),
                    department=prof_dict.get("department"),
                    license_number=prof_dict.get("licenseNumber"),
                    experience_years=int(prof_dict.get("experienceYears") or 0),
                    short_bio=prof_dict.get("shortBio"),
                    consultation_mode=prof_dict.get("consultationMode"),
                    languages=prof_dict.get("language") or prof_dict.get("languages") or [],
                    specializations=prof_dict.get("specialization") or prof_dict.get("specializations") or [],
                    chat_rate_paise=chat_paise,
                    voice_rate_paise=voice_paise,
                    video_rate_paise=video_paise,
                    slot_fee_paise=slot_paise,
                    is_approved=is_approved,
                    approval_status=approval_status
                )

                await session.commit()
                logger.info(f"[DualWrite] Successfully mirrored professional {custom_id} to PG {prof.id}")
                return prof.id

        except Exception as exc:
            logger.warning(f"[DualWrite] Failed to mirror professional to PostgreSQL: {exc}", exc_info=True)
            return None

    async def sync_professional_approval(
        self,
        custom_id: str,
        is_approved: bool,
        status: str = "APPROVED",
        admin_custom_id: Optional[str] = None
    ) -> bool:
        """Synchronizes clinical quarantine approval status to PostgreSQL."""
        if not self.enabled:
            return False

        try:
            async with pg_session.AsyncSessionLocal() as session:
                user_repo = UserRepository(session)
                prof_repo = ProfessionalRepository(session)

                user = await user_repo.get_by_custom_id(custom_id)
                if not user:
                    return False

                prof = await prof_repo.get_by_user_id(user.id)
                if not prof:
                    return False

                admin_uuid = None
                if admin_custom_id:
                    admin_user = await user_repo.get_by_custom_id(admin_custom_id)
                    if admin_user:
                        admin_uuid = admin_user.id

                updated = await prof_repo.update_approval_status(
                    prof.id,
                    status="APPROVED" if is_approved else status,
                    approved_by=admin_uuid
                )
                await session.commit()
                return updated is not None
        except Exception as exc:
            logger.warning(f"[DualWrite] Failed to sync approval status: {exc}")
            return False

    async def sync_professional_live_status(
        self,
        custom_id: str,
        live_status: str
    ) -> bool:
        """Synchronizes realtime provider status (online, offline, busy) to PostgreSQL."""
        if not self.enabled:
            return False

        try:
            async with pg_session.AsyncSessionLocal() as session:
                user_repo = UserRepository(session)
                prof_repo = ProfessionalRepository(session)

                user = await user_repo.get_by_custom_id(custom_id)
                if not user:
                    return False

                prof = await prof_repo.get_by_user_id(user.id)
                if not prof:
                    return False

                updated = await prof_repo.update_live_status(prof.id, live_status)
                await session.commit()
                return updated is not None
        except Exception as exc:
            logger.warning(f"[DualWrite] Failed to sync live status: {exc}")
            return False

    async def sync_payment_order(
        self,
        user_custom_id: str,
        razorpay_order_id: str,
        amount_rupees_or_paise: Any,
        order_type: str = "WALLET_TOPUP"
    ) -> bool:
        """Shadow-synchronizes a created Razorpay order to PostgreSQL."""
        if not self.enabled:
            return False

        try:
            async with pg_session.AsyncSessionLocal() as session:
                user_repo = UserRepository(session)
                payment_repo = PaymentRepository(session)

                user = await user_repo.resolve_user_flexible(user_custom_id)
                if not user:
                    logger.warning(f"[DualWrite] User {user_custom_id} not found for payment order sync")
                    return False

                # Deduce paise
                paise_val = self._safe_paise(amount_rupees_or_paise, 10000)
                await payment_repo.create_order(
                    user_id=user.id,
                    razorpay_order_id=razorpay_order_id,
                    amount_paise=paise_val,
                    order_type=order_type
                )
                await session.commit()
                logger.info(f"[DualWrite] Mirrored payment order {razorpay_order_id} ({paise_val}p)")
                return True
        except Exception as exc:
            logger.warning(f"[DualWrite] Failed to mirror payment order: {exc}")
            return False

    async def sync_webhook_event(
        self,
        event_id: str,
        event_type: str,
        payment_id: Optional[str] = None,
        order_id: Optional[str] = None,
        payload: Optional[Dict[str, Any]] = None
    ) -> bool:
        """Shadow-synchronizes a validated Razorpay webhook event for idempotency and audits."""
        if not self.enabled:
            return False

        try:
            async with pg_session.AsyncSessionLocal() as session:
                payment_repo = PaymentRepository(session)

                if await payment_repo.is_webhook_processed(event_id):
                    logger.info(f"[DualWrite] Webhook event {event_id} already recorded in PG")
                    return True

                await payment_repo.record_webhook_event(
                    event_id=event_id,
                    event_type=event_type,
                    payment_id=payment_id,
                    order_id=order_id,
                    payload=payload or {}
                )

                if order_id and event_type in ("payment.captured", "order.paid"):
                    await payment_repo.update_order_status(order_id, "PAID")

                await session.commit()
                logger.info(f"[DualWrite] Recorded webhook event {event_id}")
                return True
        except Exception as exc:
            logger.warning(f"[DualWrite] Failed to mirror webhook event: {exc}")
            return False

    async def sync_wallet_credit(
        self,
        user_custom_id: str,
        amount_paise: int,
        reference_id: str,
        reason: str = "TOPUP"
    ) -> bool:
        """Shadow-synchronizes a wallet topup credit to PostgreSQL with ledger logging."""
        if not self.enabled:
            return False

        try:
            async with pg_session.AsyncSessionLocal() as session:
                user_repo = UserRepository(session)
                wallet_repo = WalletRepository(session)

                user = await user_repo.resolve_user_flexible(user_custom_id)
                if not user:
                    return False

                await wallet_repo.credit_wallet_atomic(
                    user_id=user.id,
                    amount_paise=amount_paise,
                    reference_id=reference_id,
                    transaction_type="TOPUP",
                    reason=reason
                )
                await session.commit()
                logger.info(f"[DualWrite] Mirrored wallet credit {amount_paise}p for {user_custom_id}")
                return True
        except Exception as exc:
            logger.warning(f"[DualWrite] Failed to mirror wallet credit: {exc}")
            return False

    async def sync_consultation_settlement(
        self,
        session_id: str,
        patient_custom_id: str,
        prof_custom_id: str,
        gross_paise: int,
        duration_seconds: int = 0
    ) -> bool:
        """
        Executes atomic dual-write settlement for a completed teleconsultation:
        1. Debits patient wallet for gross_paise
        2. Calculates exact 85% provider payout and 15% platform commission
        3. Credits provider wallet for net 85% payout
        4. Logs both ledger entries with zero remainder leakage
        """
        if not self.enabled:
            return False

        try:
            async with pg_session.AsyncSessionLocal() as session:
                user_repo = UserRepository(session)
                wallet_repo = WalletRepository(session)

                patient_user = await user_repo.resolve_user_flexible(patient_custom_id)
                prof_user = await user_repo.resolve_user_flexible(prof_custom_id)

                if not patient_user or not prof_user:
                    logger.warning("[DualWrite] Patient or Professional user not found for settlement")
                    return False

                # 85:15 exact integer paise split
                comm_paise = (gross_paise * 15) // 100
                prof_payout_paise = gross_paise - comm_paise
                assert comm_paise + prof_payout_paise == gross_paise, "Commission math leakage!"

                # 1. Debit patient
                await wallet_repo.debit_wallet_atomic(
                    user_id=patient_user.id,
                    amount_paise=gross_paise,
                    reference_id=session_id,
                    transaction_type="CONSULTATION_DEBIT",
                    reason=f"Consultation {session_id} with {prof_custom_id}"
                )

                # 2. Credit professional with 85% net payout
                await wallet_repo.credit_wallet_atomic(
                    user_id=prof_user.id,
                    amount_paise=prof_payout_paise,
                    reference_id=session_id,
                    transaction_type="CONSULTATION_EARNING",
                    reason=f"Consultation {session_id} earnings (Gross {gross_paise}p, Comm {comm_paise}p)"
                )

                await session.commit()
                logger.info(
                    f"[DualWrite] Settled consultation {session_id}: Gross {gross_paise}p -> "
                    f"Prof {prof_payout_paise}p, Comm {comm_paise}p"
                )
                return True
        except Exception as exc:
            logger.warning(f"[DualWrite] Failed to mirror consultation settlement: {exc}")
            return False

    async def sync_appointment_created(
        self,
        appointment_dict: Dict[str, Any],
        mongo_id: Optional[str] = None
    ) -> Optional[uuid.UUID]:
        """
        Shadow-synchronizes a newly created appointment from MongoDB to PostgreSQL.
        Guarantees non-blocking fault tolerance: never raises or breaks primary MongoDB flow.
        """
        if not self.enabled:
            return None

        try:
            async with pg_session.AsyncSessionLocal() as session:
                user_repo = UserRepository(session)
                prof_repo = ProfessionalRepository(session)
                appt_repo = AppointmentRepository(session)

                appointment_id = str(appointment_dict.get("appointment_id") or appointment_dict.get("_id") or uuid.uuid4())
                existing = await appt_repo.get_by_appointment_id(appointment_id)
                if existing:
                    return existing.id

                patient_custom_id = str(appointment_dict.get("patientId", ""))
                doctor_custom_id = str(appointment_dict.get("doctorId", ""))

                patient_user = await user_repo.resolve_user_flexible(patient_custom_id)
                if not patient_user:
                    logger.warning(f"[DualWrite] Patient {patient_custom_id} not found for appointment {appointment_id}")
                    return None

                prof_record = None
                try:
                    prof_uuid = uuid.UUID(doctor_custom_id)
                    prof_record = await prof_repo.get_by_id(prof_uuid)
                except (ValueError, TypeError, AttributeError):
                    pass

                if not prof_record:
                    prof_user = await user_repo.resolve_user_flexible(doctor_custom_id)
                    if prof_user:
                        prof_record = await prof_repo.get_by_user_id(prof_user.id)

                if not prof_record:
                    logger.warning(f"[DualWrite] Professional {doctor_custom_id} not found for appointment {appointment_id}")
                    return None

                # Parse appointment date
                raw_date = appointment_dict.get("date")
                appt_date = self._parse_dob(raw_date) or date.today()

                start_time = str(appointment_dict.get("startTime", "10:00 AM"))
                end_time = str(appointment_dict.get("endTime", "10:45 AM"))
                mode = str(appointment_dict.get("consultationMode", "video"))
                fee_paise = self._safe_paise(appointment_dict.get("consultationFee"), default_paise=150000)
                status = str(appointment_dict.get("status", "SCHEDULED")).upper()
                reason = appointment_dict.get("reasonForVisit")

                appt = Appointment(
                    appointment_id=appointment_id,
                    patient_id=patient_user.id,
                    professional_id=prof_record.id,
                    appointment_date=appt_date,
                    start_time=start_time,
                    end_time=end_time,
                    consultation_mode=mode,
                    fee_paise=fee_paise,
                    payment_status=str(appointment_dict.get("payment_status", "PENDING")).upper(),
                    status=status,
                    reason_for_visit=reason,
                    legacy_mongo_id=mongo_id or str(appointment_dict.get("_id", ""))
                )
                session.add(appt)
                await session.commit()
                logger.info(f"[DualWrite] Synchronized appointment {appointment_id} for {patient_custom_id} with {doctor_custom_id}")
                return appt.id
        except Exception as exc:
            logger.warning(f"[DualWrite] Failed to mirror appointment creation: {exc}")
            return None

    async def sync_appointment_status(
        self,
        appointment_id: str,
        status: str,
        cancellation_reason: Optional[str] = None
    ) -> bool:
        """Updates appointment status in PostgreSQL shadow database."""
        if not self.enabled:
            return False

        try:
            async with pg_session.AsyncSessionLocal() as session:
                appt_repo = AppointmentRepository(session)
                updated = await appt_repo.update_status(appointment_id, status, cancellation_reason)
                if updated:
                    await session.commit()
                    logger.info(f"[DualWrite] Updated appointment {appointment_id} status to {status}")
                    return True
                return False
        except Exception as exc:
            logger.warning(f"[DualWrite] Failed to mirror appointment status update: {exc}")
            return False

    async def sync_live_session_started(
        self,
        session_dict: Dict[str, Any],
        mongo_id: Optional[str] = None
    ) -> Optional[uuid.UUID]:
        """Shadow-synchronizes a started live consultation session."""
        if not self.enabled:
            return None

        try:
            async with pg_session.AsyncSessionLocal() as session:
                user_repo = UserRepository(session)
                prof_repo = ProfessionalRepository(session)
                sess_repo = ConsultationSessionRepository(session)

                session_id = str(session_dict.get("sessionId") or session_dict.get("session_id") or session_dict.get("_id") or uuid.uuid4())
                existing = await sess_repo.get_by_session_id(session_id)
                if existing:
                    return existing.id

                user_id_val = str(session_dict.get("userId", ""))
                expert_id_val = str(session_dict.get("expertId", ""))

                patient_user = await user_repo.resolve_user_flexible(user_id_val)
                if not patient_user:
                    logger.warning(f"[DualWrite] Patient {user_id_val} not found for live session {session_id}")
                    return None

                prof_record = None
                try:
                    prof_uuid = uuid.UUID(expert_id_val)
                    prof_record = await prof_repo.get_by_id(prof_uuid)
                except (ValueError, TypeError, AttributeError):
                    pass

                if not prof_record:
                    prof_user = await user_repo.resolve_user_flexible(expert_id_val)
                    if prof_user:
                        prof_record = await prof_repo.get_by_user_id(prof_user.id)

                if not prof_record:
                    logger.warning(f"[DualWrite] Professional {expert_id_val} not found for live session {session_id}")
                    return None

                mode = str(session_dict.get("sessionType", "video")).lower()
                rate_paise = self._safe_paise(session_dict.get("ratePerMinute"), default_paise=2500)
                channel_name = session_dict.get("channelName") or session_dict.get("room")

                session_obj = await sess_repo.create_session(
                    session_id=session_id,
                    patient_id=patient_user.id,
                    professional_id=prof_record.id,
                    mode=mode,
                    rate_snapshot_paise=rate_paise,
                    channel_name=channel_name,
                    legacy_mongo_id=mongo_id or str(session_dict.get("_id", ""))
                )
                await session.commit()
                logger.info(f"[DualWrite] Synchronized live session initiation {session_id}")
                return session_obj.id
        except Exception as exc:
            logger.warning(f"[DualWrite] Failed to mirror live session initiation: {exc}")
            return None

    async def sync_live_session_completed(
        self,
        session_dict: Dict[str, Any]
    ) -> bool:
        """Shadow-synchronizes consultation session completion with exact 85/15 paise settlement split."""
        if not self.enabled:
            return False

        try:
            async with pg_session.AsyncSessionLocal() as session:
                sess_repo = ConsultationSessionRepository(session)
                session_id = str(session_dict.get("sessionId") or session_dict.get("session_id", ""))
                if not session_id:
                    return False

                duration_sec = int(session_dict.get("durationSeconds", 0))
                billable_min = int(session_dict.get("billableMinutes", 0))

                gross_paise = self._safe_paise(session_dict.get("grossAmount"), default_paise=0)
                comm_paise = (gross_paise * 15) // 100
                prof_paise = gross_paise - comm_paise
                reason = session_dict.get("terminationReason", "completed_normally")

                updated = await sess_repo.complete_session(
                    session_id=session_id,
                    duration_seconds=duration_sec,
                    billable_minutes=billable_min,
                    gross_amount_paise=gross_paise,
                    expert_earnings_paise=prof_paise,
                    platform_commission_paise=comm_paise,
                    termination_reason=reason
                )
                if updated:
                    await session.commit()
                    logger.info(f"[DualWrite] Completed live session {session_id} in PostgreSQL: Gross {gross_paise}p")
                    return True
                return False
        except Exception as exc:
            logger.warning(f"[DualWrite] Failed to mirror live session completion: {exc}")
            return False

    async def sync_review_created(
        self,
        review_dict: Dict[str, Any],
        mongo_id: Optional[str] = None
    ) -> bool:
        """Shadow-synchronizes a patient review/rating into PostgreSQL."""
        if not self.enabled:
            return False

        try:
            async with pg_session.AsyncSessionLocal() as session:
                user_repo = UserRepository(session)
                prof_repo = ProfessionalRepository(session)
                rating_repo = ScheduleRatingRepository(session)

                user_id_val = str(review_dict.get("userId") or review_dict.get("patientId", ""))
                expert_id_val = str(review_dict.get("expertId") or review_dict.get("doctorId") or review_dict.get("professionalId", ""))

                patient_user = await user_repo.resolve_user_flexible(user_id_val)
                if not patient_user:
                    logger.warning(f"[DualWrite] Patient {user_id_val} not found for review")
                    return False

                prof_record = None
                try:
                    prof_uuid = uuid.UUID(expert_id_val)
                    prof_record = await prof_repo.get_by_id(prof_uuid)
                except (ValueError, TypeError, AttributeError):
                    pass

                if not prof_record:
                    prof_user = await user_repo.resolve_user_flexible(expert_id_val)
                    if prof_user:
                        prof_record = await prof_repo.get_by_user_id(prof_user.id)

                if not prof_record:
                    logger.warning(f"[DualWrite] Professional {expert_id_val} not found for review")
                    return False

                rating_score = float(review_dict.get("rating", 5.0))
                review_text = review_dict.get("review") or review_dict.get("comment") or review_dict.get("review_text")

                await rating_repo.create_rating(
                    patient_id=patient_user.id,
                    professional_id=prof_record.id,
                    rating=min(5.0, max(1.0, rating_score)),
                    review_text=review_text,
                    legacy_mongo_id=mongo_id or str(review_dict.get("_id", ""))
                )
                await session.commit()
                logger.info(f"[DualWrite] Recorded verified review for professional {prof_record.id}")
                return True
        except Exception as exc:
            logger.warning(f"[DualWrite] Failed to mirror review: {exc}")
            return False


# Global singleton synchronizer instance
dual_write_manager = DualWriteSyncManager()
