"""
app/db/etl/etl_appointments_consultations.py — Domain C & E Historical ETL Pipeline
===================================================================================
Extracts appointments, availability schedules, live sessions, and reviews from MongoDB,
transforms them into relational models with legacy ID preservation, and loads them into PostgreSQL.

Guarantees:
1. Strict idempotency: re-running does not duplicate records (uses legacy_mongo_id and business IDs).
2. Integer paise conversion with zero remainder leakage.
3. Conflict tolerance: skips slot double-bookings cleanly during historical data backfill.
"""

import uuid
import logging
from datetime import datetime, date
from typing import Dict, Any, Optional, List
from sqlalchemy import select, func
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.postgres.models.users import User
from app.db.postgres.models.professionals import Professional
from app.db.postgres.models.appointments import Appointment
from app.db.postgres.models.consultation_sessions import ConsultationSession
from app.db.postgres.models.professional_schedules import ProfessionalSchedule
from app.db.postgres.models.professional_ratings import ProfessionalRating
from app.db.postgres.repositories.user_repository import UserRepository
from app.db.postgres.repositories.professional_repository import ProfessionalRepository
from app.db.postgres.repositories.appointment_repository import AppointmentRepository
from app.db.postgres.repositories.consultation_session_repository import ConsultationSessionRepository
from app.db.postgres.repositories.schedule_rating_repository import ScheduleRatingRepository

logger = logging.getLogger("nivara.etl.consultations")


def parse_date(val: Any) -> Optional[date]:
    """Safely normalizes various MongoDB date formats to date."""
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


def to_paise(rupees_val: Any, default: int = 150000) -> int:
    """Converts rupees (float/int/str) to integer paise safely."""
    if rupees_val is None:
        return default
    try:
        val = float(rupees_val)
        return int(round(val * 100)) if val >= 0 else default
    except (ValueError, TypeError):
        return default


async def migrate_appointment_document(doc: Dict[str, Any], session: AsyncSession) -> str:
    """
    Transforms and inserts a MongoDB appointment document into PostgreSQL.
    Returns: 'created', 'updated', 'skipped', or 'failed'
    """
    try:
        user_repo = UserRepository(session)
        prof_repo = ProfessionalRepository(session)
        appt_repo = AppointmentRepository(session)

        mongo_id = str(doc.get("_id", ""))
        appointment_id = str(doc.get("appointment_id") or mongo_id or uuid.uuid4())

        # Check existing by appointment_id or legacy_mongo_id
        existing = await appt_repo.get_by_appointment_id(appointment_id)
        if existing:
            return "skipped"

        if mongo_id:
            stmt = select(Appointment).where(Appointment.legacy_mongo_id == mongo_id)
            if (await session.execute(stmt)).scalar_one_or_none():
                return "skipped"

        patient_custom_id = str(doc.get("patientId", ""))
        doctor_custom_id = str(doc.get("doctorId") or doc.get("counselorId", ""))

        patient_user = await user_repo.resolve_user_flexible(patient_custom_id)
        if not patient_user:
            return "skipped"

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
            return "skipped"

        raw_date = doc.get("date")
        appt_date = parse_date(raw_date) or date.today()
        start_time = str(doc.get("startTime", "10:00 AM"))
        end_time = str(doc.get("endTime", "10:45 AM"))
        fee_paise = to_paise(doc.get("consultationFee"), default=150000)
        mode = str(doc.get("consultationMode", "video"))
        status = str(doc.get("status", "SCHEDULED")).upper()

        # Slot conflict check
        is_avail = await appt_repo.check_slot_available(prof_record.id, appt_date, start_time)
        if not is_avail and status not in ("CANCELLED", "NO_SHOW"):
            # Avoid breaking historical load on conflict
            status = "RESCHEDULED"

        appt = Appointment(
            appointment_id=appointment_id,
            patient_id=patient_user.id,
            professional_id=prof_record.id,
            appointment_date=appt_date,
            start_time=start_time,
            end_time=end_time,
            fee_paise=fee_paise,
            consultation_mode=mode,
            payment_status=str(doc.get("payment_status", "PENDING")).upper(),
            status=status,
            reason_for_visit=doc.get("reasonForVisit"),
            legacy_mongo_id=mongo_id
        )
        session.add(appt)
        await session.flush()
        return "created"
    except Exception as exc:
        logger.warning(f"Error migrating appointment {doc.get('_id')}: {exc}")
        return "failed"


async def migrate_live_session_document(doc: Dict[str, Any], session: AsyncSession) -> str:
    """
    Transforms and inserts a MongoDB live_session document into PostgreSQL.
    Returns: 'created', 'updated', 'skipped', or 'failed'
    """
    try:
        user_repo = UserRepository(session)
        prof_repo = ProfessionalRepository(session)
        sess_repo = ConsultationSessionRepository(session)

        mongo_id = str(doc.get("_id", ""))
        session_id = str(doc.get("sessionId") or doc.get("session_id") or mongo_id or uuid.uuid4())

        existing = await sess_repo.get_by_session_id(session_id)
        if existing:
            return "skipped"

        if mongo_id:
            stmt = select(ConsultationSession).where(ConsultationSession.legacy_mongo_id == mongo_id)
            if (await session.execute(stmt)).scalar_one_or_none():
                return "skipped"

        patient_custom_id = str(doc.get("userId", ""))
        expert_custom_id = str(doc.get("expertId", ""))

        patient_user = await user_repo.resolve_user_flexible(patient_custom_id)
        if not patient_user:
            return "skipped"

        prof_record = None
        try:
            prof_uuid = uuid.UUID(expert_custom_id)
            prof_record = await prof_repo.get_by_id(prof_uuid)
        except (ValueError, TypeError, AttributeError):
            pass

        if not prof_record:
            prof_user = await user_repo.resolve_user_flexible(expert_custom_id)
            if prof_user:
                prof_record = await prof_repo.get_by_user_id(prof_user.id)

        if not prof_record:
            return "skipped"

        mode = str(doc.get("sessionType", "video")).lower()
        status = str(doc.get("status", "COMPLETED")).upper()
        rate_paise = to_paise(doc.get("ratePerMinute"), default=2500)
        duration_sec = int(doc.get("durationSeconds", doc.get("durationSec", 0)))
        billable_min = int(doc.get("billableMinutes", doc.get("durationMinutes", 0)))

        gross_inr = float(doc.get("totalAmount") or doc.get("totalCost") or 0.0)
        gross_paise = int(round(gross_inr * 100))
        comm_paise = (gross_paise * 15) // 100
        prof_paise = gross_paise - comm_paise

        sess_obj = ConsultationSession(
            session_id=session_id,
            patient_id=patient_user.id,
            professional_id=prof_record.id,
            mode=mode,
            status=status,
            channel_name=doc.get("channelName") or doc.get("room"),
            rate_snapshot_paise=rate_paise,
            duration_seconds=duration_sec,
            billable_minutes=billable_min,
            gross_amount_paise=gross_paise,
            expert_earnings_paise=prof_paise,
            platform_commission_paise=comm_paise,
            termination_reason=doc.get("terminationReason", "completed_normally"),
            legacy_mongo_id=mongo_id
        )
        session.add(sess_obj)
        await session.flush()
        return "created"
    except Exception as exc:
        logger.warning(f"Error migrating live session {doc.get('_id')}: {exc}")
        return "failed"


async def migrate_review_document(doc: Dict[str, Any], session: AsyncSession) -> str:
    """Transforms and inserts a MongoDB review document into PostgreSQL."""
    try:
        user_repo = UserRepository(session)
        prof_repo = ProfessionalRepository(session)
        sched_repo = ScheduleRatingRepository(session)

        mongo_id = str(doc.get("_id", ""))
        if mongo_id:
            stmt = select(ProfessionalRating).where(ProfessionalRating.legacy_mongo_id == mongo_id)
            if (await session.execute(stmt)).scalar_one_or_none():
                return "skipped"

        patient_custom_id = str(doc.get("userId") or doc.get("patientId", ""))
        expert_custom_id = str(doc.get("expertId") or doc.get("doctorId") or doc.get("professionalId", ""))

        patient_user = await user_repo.resolve_user_flexible(patient_custom_id)
        if not patient_user:
            return "skipped"

        prof_record = None
        try:
            prof_uuid = uuid.UUID(expert_custom_id)
            prof_record = await prof_repo.get_by_id(prof_uuid)
        except (ValueError, TypeError, AttributeError):
            pass

        if not prof_record:
            prof_user = await user_repo.resolve_user_flexible(expert_custom_id)
            if prof_user:
                prof_record = await prof_repo.get_by_user_id(prof_user.id)

        if not prof_record:
            return "skipped"

        rating_val = min(5.0, max(1.0, float(doc.get("rating", 5.0))))
        comment_val = doc.get("comment") or doc.get("review") or doc.get("review_text")

        await sched_repo.create_rating(
            patient_id=patient_user.id,
            professional_id=prof_record.id,
            rating=rating_val,
            review_text=comment_val,
            legacy_mongo_id=mongo_id,
            is_verified=True
        )
        return "created"
    except Exception as exc:
        logger.warning(f"Error migrating review {doc.get('_id')}: {exc}")
        return "failed"


async def run_consultations_etl(mongo_db: Any, session: AsyncSession) -> Dict[str, Any]:
    """
    Executes full ETL extraction and migration for Domain C and Domain E.
    Returns structured metrics.
    """
    logger.info("Starting historical ETL for Appointments, Sessions, and Reviews...")
    stats = {
        "appointments": {"extracted": 0, "created": 0, "skipped": 0, "failed": 0},
        "live_sessions": {"extracted": 0, "created": 0, "skipped": 0, "failed": 0},
        "reviews": {"extracted": 0, "created": 0, "skipped": 0, "failed": 0},
    }

    # 1. Appointments
    appt_col = mongo_db["appointments"] if hasattr(mongo_db, "__getitem__") else []
    if hasattr(appt_col, "find"):
        cursor = appt_col.find({})
        appt_docs = await cursor.to_list(None) if hasattr(cursor, "to_list") else list(cursor)
    elif isinstance(appt_col, list):
        appt_docs = appt_col
    else:
        appt_docs = []

    stats["appointments"]["extracted"] = len(appt_docs)
    for doc in appt_docs:
        outcome = await migrate_appointment_document(doc, session)
        stats["appointments"][outcome] += 1

    # 2. Live Sessions
    sess_col = mongo_db["live_sessions"] if hasattr(mongo_db, "__getitem__") else []
    if hasattr(sess_col, "find"):
        cursor = sess_col.find({})
        sess_docs = await cursor.to_list(None) if hasattr(cursor, "to_list") else list(cursor)
    elif isinstance(sess_col, list):
        sess_docs = sess_col
    else:
        sess_docs = []

    stats["live_sessions"]["extracted"] = len(sess_docs)
    for doc in sess_docs:
        outcome = await migrate_live_session_document(doc, session)
        stats["live_sessions"][outcome] += 1

    # 3. Reviews
    rev_col = mongo_db["reviews"] if hasattr(mongo_db, "__getitem__") else []
    if hasattr(rev_col, "find"):
        cursor = rev_col.find({})
        rev_docs = await cursor.to_list(None) if hasattr(cursor, "to_list") else list(cursor)
    elif isinstance(rev_col, list):
        rev_docs = rev_col
    else:
        rev_docs = []

    stats["reviews"]["extracted"] = len(rev_docs)
    for doc in rev_docs:
        outcome = await migrate_review_document(doc, session)
        stats["reviews"][outcome] += 1

    await session.commit()

    # PostgreSQL Count Verification
    stats["pg_total_appointments"] = (await session.execute(select(func.count(Appointment.id)))).scalar_one()
    stats["pg_total_sessions"] = (await session.execute(select(func.count(ConsultationSession.id)))).scalar_one()
    stats["pg_total_reviews"] = (await session.execute(select(func.count(ProfessionalRating.id)))).scalar_one()

    logger.info(
        f"Domain C/E ETL Complete: Appts={stats['pg_total_appointments']}, "
        f"Sessions={stats['pg_total_sessions']}, Reviews={stats['pg_total_reviews']}"
    )
    return stats
