"""
app/db/etl/mongo_to_postgres.py — Historical ETL Migration & Parity Verification
================================================================================
Extracts existing identity, patient, and professional records from MongoDB,
transforms them into PostgreSQL relational schemas with legacy ID preservation,
and executes an automated parity reconciliation check.

Execution Modes:
1. Programmatic via `run_identity_etl(mongo_db, pg_session)`
2. Standalone CLI: `python -m app.db.etl.mongo_to_postgres`
"""

import sys
import os
import asyncio
import logging
from datetime import datetime, date
from typing import Dict, Any, Tuple, Optional, List
from sqlalchemy import select, func
from sqlalchemy.ext.asyncio import AsyncSession

# NIVARA Models
from app.db.postgres.models.users import User, UserRole
from app.db.postgres.models.user_profiles import UserProfile
from app.db.postgres.models.roles import Role
from app.db.postgres.models.wallets import Wallet
from app.db.postgres.models.professionals import Professional
from app.db.postgres.models.professional_rates import ProfessionalRate
from app.db.postgres.session import AsyncSessionLocal

logger = logging.getLogger("nivara.etl")
logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")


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


def to_paise(rupees_val: Any, default: int = 1500) -> int:
    """Converts rupees to integer paise safely."""
    if rupees_val is None:
        return default
    try:
        val = float(rupees_val)
        return int(round(val * 100)) if val >= 0 else default
    except (ValueError, TypeError):
        return default


async def get_or_create_role(session: AsyncSession, role_name: str, display_name: str) -> Role:
    stmt = select(Role).where(Role.name == role_name.upper())
    result = await session.execute(stmt)
    role = result.scalar_one_or_none()
    if not role:
        role = Role(
            name=role_name.upper(),
            display_name=display_name,
            description=f"Auto-generated for {display_name}"
        )
        session.add(role)
        await session.flush()
    return role


async def migrate_patient_document(doc: Dict[str, Any], session: AsyncSession) -> str:
    """
    Transforms and inserts a single MongoDB patient document into PostgreSQL.
    Returns: 'inserted', 'updated', or 'skipped'.
    """
    mongo_id = str(doc.get("_id", ""))
    custom_id = doc.get("patientId") or doc.get("userId")
    email = doc.get("email")

    # Check for existing user
    stmt = select(User).where(
        (User.legacy_mongo_id == mongo_id) |
        (User.custom_id == custom_id) |
        (User.email == email)
    )
    res = await session.execute(stmt)
    existing_user = res.scalar_one_or_none()

    if existing_user:
        # Update legacy_mongo_id if missing
        if not existing_user.legacy_mongo_id and mongo_id:
            existing_user.legacy_mongo_id = mongo_id
            await session.flush()
        return "skipped"

    patient_role = await get_or_create_role(session, "PATIENT", "Patient")

    # Create User
    new_user = User(
        custom_id=custom_id,
        legacy_mongo_id=mongo_id,
        email=email,
        phone_number=doc.get("phoneNumber"),
        username=doc.get("username") or (custom_id.lower() if custom_id else None),
        password_hash=doc.get("password"),
        is_active=doc.get("isActive", True),
        is_verified=doc.get("isVerified", False)
    )
    session.add(new_user)
    await session.flush()

    # Assign Role
    session.add(UserRole(user_id=new_user.id, role_id=patient_role.id))

    # User Profile
    dob = parse_date(doc.get("dateOfBirth") or doc.get("dob"))
    profile = UserProfile(
        user_id=new_user.id,
        first_name=doc.get("firstName"),
        last_name=doc.get("lastName"),
        gender=doc.get("gender"),
        date_of_birth=dob,
        blood_group=doc.get("bloodGroup"),
        marital_status=doc.get("maritalStatus"),
        emergency_contact=doc.get("emergencyContact"),
        avatar_url=doc.get("profilePhoto") or doc.get("avatarUrl"),
        city=doc.get("city"),
        state=doc.get("state"),
        country=doc.get("country") or "India",
        has_used_free_trial=doc.get("hasUsedFreeTrial", False)
    )
    session.add(profile)

    # Wallet
    wallet = Wallet(
        user_id=new_user.id,
        currency="INR",
        balance_paise=to_paise(doc.get("walletBalance", 0), 0)
    )
    session.add(wallet)
    await session.flush()

    return "inserted"


async def migrate_professional_document(
    doc: Dict[str, Any],
    role_type: str,
    session: AsyncSession
) -> str:
    """
    Transforms and inserts a single MongoDB professional document into PostgreSQL.
    Returns: 'inserted', 'updated', or 'skipped'.
    """
    mongo_id = str(doc.get("_id", ""))
    custom_id = (
        doc.get("doctorId") or
        doc.get("counselorId") or
        doc.get("mentorId") or
        doc.get("coachId") or
        doc.get("buddyId") or
        doc.get("userId")
    )
    email = doc.get("email")

    stmt = select(User).where(
        (User.legacy_mongo_id == mongo_id) |
        (User.custom_id == custom_id) |
        (User.email == email)
    )
    res = await session.execute(stmt)
    existing_user = res.scalar_one_or_none()

    if existing_user:
        # Check if professional record exists
        stmt_prof = select(Professional).where(Professional.user_id == existing_user.id)
        prof_res = await session.execute(stmt_prof)
        if prof_res.scalar_one_or_none():
            return "skipped"
        user_id = existing_user.id
    else:
        prof_role = await get_or_create_role(session, role_type.upper(), role_type.title())

        new_user = User(
            custom_id=custom_id,
            legacy_mongo_id=mongo_id,
            email=email,
            phone_number=doc.get("phoneNumber"),
            username=doc.get("username") or (custom_id.lower() if custom_id else None),
            password_hash=doc.get("password"),
            is_active=doc.get("isActive", True),
            is_verified=doc.get("isVerified", False)
        )
        session.add(new_user)
        await session.flush()

        session.add(UserRole(user_id=new_user.id, role_id=prof_role.id))

        dob = parse_date(doc.get("dateOfBirth") or doc.get("dob"))
        profile = UserProfile(
            user_id=new_user.id,
            first_name=doc.get("firstName"),
            last_name=doc.get("lastName"),
            gender=doc.get("gender"),
            date_of_birth=dob,
            avatar_url=doc.get("profilePhoto") or doc.get("avatarUrl"),
            city=doc.get("city"),
            state=doc.get("state"),
            country=doc.get("country") or "India"
        )
        session.add(profile)
        user_id = new_user.id

    is_approved = bool(doc.get("isApproved", False))
    approval_status = "APPROVED" if is_approved else "PENDING"

    prof = Professional(
        user_id=user_id,
        professional_type=role_type.lower(),
        qualification=doc.get("qualification"),
        designation=doc.get("designation"),
        department=doc.get("department"),
        license_number=doc.get("licenseNumber"),
        experience_years=int(doc.get("experienceYears") or 0),
        short_bio=doc.get("shortBio"),
        consultation_mode=doc.get("consultationMode"),
        languages=doc.get("language") or doc.get("languages") or [],
        specializations=doc.get("specialization") or doc.get("specializations") or [],
        is_approved=is_approved,
        approval_status=approval_status,
        live_status=doc.get("liveStatus") or "offline",
        rating=float(doc.get("rating") or 5.0),
        total_reviews=int(doc.get("totalReviews") or 0)
    )
    session.add(prof)
    await session.flush()

    rates = ProfessionalRate(
        professional_id=prof.id,
        chat_rate_per_min_paise=to_paise(doc.get("chatRatePerMin"), 1500),
        voice_rate_per_min_paise=to_paise(doc.get("voiceRatePerMin"), 2500),
        video_rate_per_min_paise=to_paise(doc.get("videoRatePerMin"), 3500),
        slot_appointment_fee_paise=to_paise(doc.get("slotAppointmentFee"), 100000),
        currency="INR"
    )
    session.add(rates)
    await session.flush()

    return "inserted"


async def run_identity_etl(mongo_db: Any, session: AsyncSession) -> Dict[str, Any]:
    """
    Executes full ETL migration for Patients, Psychiatrists, Counselors, Mentors, Coaches, Buddies.
    Returns migration and parity audit dictionary.
    """
    stats = {
        "patients": {"extracted": 0, "inserted": 0, "skipped": 0},
        "psychiatrists": {"extracted": 0, "inserted": 0, "skipped": 0},
        "counselors": {"extracted": 0, "inserted": 0, "skipped": 0},
        "mentors": {"extracted": 0, "inserted": 0, "skipped": 0},
        "coaches": {"extracted": 0, "inserted": 0, "skipped": 0},
        "buddies": {"extracted": 0, "inserted": 0, "skipped": 0},
        "parity_matched": False
    }

    # 1. Patients
    col = mongo_db["patients"] if hasattr(mongo_db, "__getitem__") else []
    if hasattr(col, "find"):
        cursor = col.find({})
        patient_docs = await cursor.to_list(None) if hasattr(cursor, "to_list") else list(cursor)
    elif isinstance(col, list):
        patient_docs = col
    else:
        patient_docs = []

    stats["patients"]["extracted"] = len(patient_docs)
    for p_doc in patient_docs:
        outcome = await migrate_patient_document(p_doc, session)
        stats["patients"][outcome] += 1

    # 2. Clinical Providers
    role_mapping = [
        ("psychiatrists", "psychiatrist"),
        ("counselors", "counselor"),
        ("mentors", "mentor"),
        ("business_coaches", "business_coach"),
        ("buddies", "buddy")
    ]

    for col_name, role_name in role_mapping:
        p_col = mongo_db[col_name] if hasattr(mongo_db, "__getitem__") else []
        if hasattr(p_col, "find"):
            cursor = p_col.find({})
            docs = await cursor.to_list(None) if hasattr(cursor, "to_list") else list(cursor)
        elif isinstance(p_col, list):
            docs = p_col
        else:
            docs = []

        key = "coaches" if col_name == "business_coaches" else col_name
        stats[key]["extracted"] = len(docs)
        for doc in docs:
            outcome = await migrate_professional_document(doc, role_name, session)
            stats[key][outcome] += 1

    await session.commit()

    # 3. Parity Validation
    user_count_stmt = select(func.count(User.id))
    pg_user_count = (await session.execute(user_count_stmt)).scalar_one()

    prof_count_stmt = select(func.count(Professional.id))
    pg_prof_count = (await session.execute(prof_count_stmt)).scalar_one()

    total_extracted_mongo = sum(s["extracted"] for k, s in stats.items() if isinstance(s, dict))
    total_pg_records = pg_user_count

    stats["pg_total_users"] = pg_user_count
    stats["pg_total_professionals"] = pg_prof_count
    stats["total_extracted_mongo"] = total_extracted_mongo
    stats["parity_matched"] = (pg_user_count >= total_extracted_mongo)

    logger.info(
        f"ETL Complete: Mongo extracted={total_extracted_mongo}, "
        f"PG users={pg_user_count}, PG professionals={pg_prof_count}, "
        f"Parity Matched={stats['parity_matched']}"
    )
    return stats


async def main():
    """Standalone CLI runner for ETL."""
    from app.database.mongo import db as mongo_db
    async with AsyncSessionLocal() as session:
        stats = await run_identity_etl(mongo_db, session)
        print("ETL Run Complete. Results:")
        import json
        print(json.dumps(stats, indent=2))


if __name__ == "__main__":
    asyncio.run(main())
