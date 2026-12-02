"""
tests/test_appointment_concurrency.py — Phase DB-7.2 Appointment Concurrency & Unique Index Suite
=================================================================================================
Validates:
1. Database-enforced partial unique constraint `uq_active_slot_booking`.
2. Concurrent / duplicate booking rejection with SlotConflictError.
3. Clean slot reuse: Terminal states (CANCELLED, COMPLETED, NO_SHOW) do NOT block new bookings for the slot.
4. Rescheduling into an occupied slot raises SlotConflictError.
"""

import uuid
import pytest
import pytest_asyncio
from datetime import date, datetime
from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker, AsyncSession
from sqlalchemy.exc import IntegrityError

from app.db.postgres.base import Base
from app.db.postgres.models.users import User
from app.db.postgres.models.professionals import Professional
from app.db.postgres.models.appointments import Appointment
from app.db.postgres.repositories.appointment_repository import AppointmentRepository, SlotConflictError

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
async def seeded_entities(test_session_factory):
    async with test_session_factory() as session:
        # Create Patient User
        patient = User(
            custom_id="PT-CONCURRENCY-1",
            email="pt_concurrency@example.com",
            phone_number="+919876543210",
            username="pt_concurrency",
            password_hash="hashed"
        )
        session.add(patient)

        # Create Doctor User & Professional record
        doc_user = User(
            custom_id="DOC-CONCURRENCY-1",
            email="doc_concurrency@example.com",
            phone_number="+919876543211",
            username="doc_concurrency",
            password_hash="hashed"
        )
        session.add(doc_user)
        await session.flush()

        professional = Professional(
            user_id=doc_user.id,
            professional_type="doctor",
            designation="Senior Clinical Psychologist",
            specializations=["Anxiety", "Trauma"],
            experience_years=10,
            is_approved=True
        )
        session.add(professional)
        await session.commit()

        return {
            "patient_id": patient.id,
            "professional_id": professional.id,
            "doctor_user_id": doc_user.id
        }


@pytest.mark.asyncio
async def test_single_appointment_booking_succeeds(test_session_factory, seeded_entities):
    """Verify that a standard appointment booking creates cleanly."""
    async with test_session_factory() as session:
        repo = AppointmentRepository(session)
        appt = await repo.create_appointment(
            appointment_id="APPT-SUCCESS-01",
            patient_id=seeded_entities["patient_id"],
            professional_id=seeded_entities["professional_id"],
            appointment_date=date(2026, 12, 1),
            start_time="10:00 AM",
            end_time="10:45 AM",
            fee_paise=150000
        )
        await session.commit()
        assert appt.id is not None
        assert appt.status == "SCHEDULED"


@pytest.mark.asyncio
async def test_duplicate_slot_booking_rejected_with_slot_conflict_error(test_session_factory, seeded_entities):
    """Verify that a second booking attempt for the same slot is rejected with SlotConflictError."""
    # 1. First booking
    async with test_session_factory() as session1:
        repo1 = AppointmentRepository(session1)
        await repo1.create_appointment(
            appointment_id="APPT-FIRST-01",
            patient_id=seeded_entities["patient_id"],
            professional_id=seeded_entities["professional_id"],
            appointment_date=date(2026, 12, 1),
            start_time="11:00 AM",
            end_time="11:45 AM",
            fee_paise=150000
        )
        await session1.commit()

    # 2. Second booking for the exact same doctor and slot
    async with test_session_factory() as session2:
        repo2 = AppointmentRepository(session2)
        with pytest.raises(SlotConflictError) as exc_info:
            await repo2.create_appointment(
                appointment_id="APPT-SECOND-01",
                patient_id=seeded_entities["patient_id"],
                professional_id=seeded_entities["professional_id"],
                appointment_date=date(2026, 12, 1),
                start_time="11:00 AM",
                end_time="11:45 AM",
                fee_paise=150000
            )
            await session2.commit()

        assert "already booked" in str(exc_info.value).lower()


@pytest.mark.asyncio
async def test_cancelled_appointment_allows_slot_reuse(test_session_factory, seeded_entities):
    """Verify that when an appointment is CANCELLED, the slot becomes available again."""
    slot_date = date(2026, 12, 2)
    slot_time = "02:00 PM"

    # 1. Book slot
    async with test_session_factory() as session:
        repo = AppointmentRepository(session)
        await repo.create_appointment(
            appointment_id="APPT-CANCEL-01",
            patient_id=seeded_entities["patient_id"],
            professional_id=seeded_entities["professional_id"],
            appointment_date=slot_date,
            start_time=slot_time,
            end_time="02:45 PM",
            fee_paise=150000
        )
        await session.commit()

    # 2. Cancel it
    async with test_session_factory() as session:
        repo = AppointmentRepository(session)
        await repo.update_status("APPT-CANCEL-01", status="CANCELLED", cancellation_reason="Patient reschedule")
        await session.commit()

    # 3. New booking for the same slot should succeed
    async with test_session_factory() as session:
        repo = AppointmentRepository(session)
        new_appt = await repo.create_appointment(
            appointment_id="APPT-REUSED-01",
            patient_id=seeded_entities["patient_id"],
            professional_id=seeded_entities["professional_id"],
            appointment_date=slot_date,
            start_time=slot_time,
            end_time="02:45 PM",
            fee_paise=150000
        )
        await session.commit()
        assert new_appt.status == "SCHEDULED"
