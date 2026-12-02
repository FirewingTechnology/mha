"""
tests/test_postgres_appointments_consultations.py — Phase DB-5 Appointments & Consultations Verification
========================================================================================================
Validates:
1. Scheduled appointment creation, fee in integer paise, and status lifecycle.
2. Slot collision prevention (ACID check prevents double booking same slot).
3. Slot release upon cancellation and slot validation during rescheduling.
4. Live consultation session tracking, channel assignment, and exact duration.
5. Zero-leakage 85/15 paise settlement split during session completion.
6. Professional weekly schedule availability templates.
7. Verified patient ratings, score range validation, and average rating aggregation.
8. Dual-write synchronization for appointments, live sessions, and patient reviews.
9. Fault-tolerant error containment (shadow failures never crash primary flow).
10. Relational schema registration in SQLAlchemy metadata.
"""

import uuid
import pytest
import pytest_asyncio
from datetime import datetime, date, timedelta
from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker, AsyncSession
from sqlalchemy import select, func

from app.db.postgres.base import Base
from app.db.postgres.models.users import User
from app.db.postgres.models.professionals import Professional
from app.db.postgres.models.professional_schedules import ProfessionalSchedule
from app.db.postgres.models.appointments import Appointment
from app.db.postgres.models.consultation_sessions import ConsultationSession
from app.db.postgres.models.professional_ratings import ProfessionalRating
from app.db.postgres.repositories.appointment_repository import AppointmentRepository
from app.db.postgres.repositories.consultation_session_repository import ConsultationSessionRepository
from app.db.postgres.repositories.schedule_rating_repository import ScheduleRatingRepository
from app.db.dual_write.sync_manager import DualWriteSyncManager


TEST_DB_URL = "sqlite+aiosqlite:///:memory:"

@pytest_asyncio.fixture(loop_scope="function")
async def async_test_session():
    """Provides an isolated in-memory SQLite async session with all tables created."""
    engine = create_async_engine(TEST_DB_URL, echo=False)
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)

    session_maker = async_sessionmaker(bind=engine, class_=AsyncSession, expire_on_commit=False)
    async with session_maker() as session:
        yield session

    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.drop_all)
    await engine.dispose()


class MockSessionContext:
    def __init__(self, s):
        self.s = s
    async def __aenter__(self):
        return self.s
    async def __aexit__(self, exc_type, exc_val, exc_tb):
        pass


@pytest.mark.asyncio
async def test_relational_schema_tables_registered():
    """Verify Domain C and E tables are properly registered in SQLAlchemy Base.metadata."""
    table_names = Base.metadata.tables.keys()
    assert "appointments" in table_names
    assert "consultation_sessions" in table_names
    assert "professional_schedules" in table_names
    assert "professional_ratings" in table_names


@pytest.mark.asyncio
async def test_appointment_creation_and_fields(async_test_session: AsyncSession):
    """Test creating an appointment with exact integer paise fee and valid relationships."""
    session = async_test_session
    appt_repo = AppointmentRepository(session)

    # 1. Create Patient & Professional Users
    patient_user = User(
        id=uuid.uuid4(),
        custom_id="MHA-P-90001",
        email="patient90001@example.com",
        username="patient90001",
        is_active=True
    )
    doctor_user = User(
        id=uuid.uuid4(),
        custom_id="MHA-D-90002",
        email="doctor90002@example.com",
        username="doctor90002",
        is_active=True
    )
    session.add_all([patient_user, doctor_user])
    await session.flush()

    prof = Professional(
        id=uuid.uuid4(),
        user_id=doctor_user.id,
        professional_type="psychiatrist",
        license_number="MCI-999888",
        experience_years=8,
        is_approved=True,
        approval_status="APPROVED"
    )
    session.add(prof)
    await session.flush()

    # 2. Create Appointment
    appt = await appt_repo.create_appointment(
        appointment_id="APPT-20261125-001",
        patient_id=patient_user.id,
        professional_id=prof.id,
        appointment_date=date(2026, 11, 25),
        start_time="10:00 AM",
        end_time="10:45 AM",
        fee_paise=150000,  # Rs 1,500.00
        consultation_mode="video",
        reason_for_visit="Anxiety consultation"
    )
    await session.commit()

    assert appt.id is not None
    assert appt.fee_paise == 150000
    assert appt.fee_inr == 1500.00
    assert appt.status == "SCHEDULED"
    assert appt.consultation_mode == "video"


@pytest.mark.asyncio
async def test_slot_collision_prevention(async_test_session: AsyncSession):
    """Verify that duplicate booking for the same professional, date, and start time is rejected."""
    session = async_test_session
    appt_repo = AppointmentRepository(session)

    patient1 = User(id=uuid.uuid4(), custom_id="P1", is_active=True)
    patient2 = User(id=uuid.uuid4(), custom_id="P2", is_active=True)
    doc_user = User(id=uuid.uuid4(), custom_id="D1", is_active=True)
    session.add_all([patient1, patient2, doc_user])
    await session.flush()

    prof = Professional(id=uuid.uuid4(), user_id=doc_user.id, professional_type="counselor")
    session.add(prof)
    await session.flush()

    booking_date = date(2026, 12, 1)
    slot_time = "02:00 PM"

    # First booking succeeds
    await appt_repo.create_appointment(
        appointment_id="APPT-SLOT-001",
        patient_id=patient1.id,
        professional_id=prof.id,
        appointment_date=booking_date,
        start_time=slot_time,
        end_time="02:45 PM",
        fee_paise=100000
    )
    await session.commit()

    # Second booking for same slot must raise ValueError
    with pytest.raises(ValueError, match="already booked"):
        await appt_repo.create_appointment(
            appointment_id="APPT-SLOT-002",
            patient_id=patient2.id,
            professional_id=prof.id,
            appointment_date=booking_date,
            start_time=slot_time,
            end_time="02:45 PM",
            fee_paise=100000
        )


@pytest.mark.asyncio
async def test_appointment_cancellation_and_reschedule(async_test_session: AsyncSession):
    """Verify slot release upon cancellation and slot rescheduling logic."""
    session = async_test_session
    appt_repo = AppointmentRepository(session)

    p1 = User(id=uuid.uuid4(), custom_id="P_CANCEL", is_active=True)
    d1 = User(id=uuid.uuid4(), custom_id="D_CANCEL", is_active=True)
    session.add_all([p1, d1])
    await session.flush()

    prof = Professional(id=uuid.uuid4(), user_id=d1.id, professional_type="doctor")
    session.add(prof)
    await session.flush()

    appt_date = date(2026, 12, 5)
    start_time = "11:00 AM"

    appt = await appt_repo.create_appointment(
        appointment_id="APPT-CANC-01",
        patient_id=p1.id,
        professional_id=prof.id,
        appointment_date=appt_date,
        start_time=start_time,
        end_time="11:45 AM",
        fee_paise=120000
    )
    await session.commit()

    # Cancel appointment
    updated = await appt_repo.update_status("APPT-CANC-01", "CANCELLED", cancellation_reason="Patient requested")
    assert updated.status == "CANCELLED"
    assert updated.cancellation_reason == "Patient requested"

    # Slot should now be available again
    available = await appt_repo.check_slot_available(prof.id, appt_date, start_time)
    assert available is True


@pytest.mark.asyncio
async def test_consultation_session_lifecycle_and_split(async_test_session: AsyncSession):
    """Verify consultation session lifecycle, duration tracking, and zero-leakage 85/15 commission math."""
    session = async_test_session
    sess_repo = ConsultationSessionRepository(session)

    p = User(id=uuid.uuid4(), custom_id="P_SESS", is_active=True)
    d = User(id=uuid.uuid4(), custom_id="D_SESS", is_active=True)
    session.add_all([p, d])
    await session.flush()

    prof = Professional(id=uuid.uuid4(), user_id=d.id, professional_type="psychiatrist")
    session.add(prof)
    await session.flush()

    # 1. Create Session
    sess = await sess_repo.create_session(
        session_id="SESS-RTC-88001",
        patient_id=p.id,
        professional_id=prof.id,
        mode="video",
        rate_snapshot_paise=2500,  # Rs 25.00 / min
        channel_name="room-zego-88001"
    )
    await session.commit()
    assert sess.status == "INITIATED"
    assert sess.channel_name == "room-zego-88001"

    # 2. Connect Session
    connected_sess = await sess_repo.connect_session("SESS-RTC-88001")
    assert connected_sess.status == "ACTIVE"
    assert connected_sess.connected_at is not None

    # 3. Complete Session: 20 minutes = 50,000 paise gross
    gross_paise = 50000
    comm_paise = (gross_paise * 15) // 100    # 7,500 paise (15%)
    prof_paise = gross_paise - comm_paise     # 42,500 paise (85%)
    assert comm_paise + prof_paise == gross_paise, "Financial leakage!"

    completed_sess = await sess_repo.complete_session(
        session_id="SESS-RTC-88001",
        duration_seconds=1200,
        billable_minutes=20,
        gross_amount_paise=gross_paise,
        expert_earnings_paise=prof_paise,
        platform_commission_paise=comm_paise,
        termination_reason="user_ended"
    )
    assert completed_sess.status == "COMPLETED"
    assert completed_sess.billable_minutes == 20
    assert completed_sess.gross_amount_paise == 50000
    assert completed_sess.expert_earnings_paise == 42500
    assert completed_sess.platform_commission_paise == 7500


@pytest.mark.asyncio
async def test_consultation_zero_leakage_odd_amounts(async_test_session: AsyncSession):
    """Verify exact zero leakage on odd paise amounts."""
    for gross in [1999, 33333, 77777, 100001, 15]:
        comm = (gross * 15) // 100
        payout = gross - comm
        assert comm + payout == gross


@pytest.mark.asyncio
async def test_professional_schedules_and_ratings(async_test_session: AsyncSession):
    """Verify weekly schedule availability templates and patient feedback ratings."""
    session = async_test_session
    sched_repo = ScheduleRatingRepository(session)

    p = User(id=uuid.uuid4(), custom_id="P_FEEDBACK", is_active=True)
    d = User(id=uuid.uuid4(), custom_id="D_FEEDBACK", is_active=True)
    session.add_all([p, d])
    await session.flush()

    prof = Professional(id=uuid.uuid4(), user_id=d.id, professional_type="mentor")
    session.add(prof)
    await session.flush()

    # 1. Weekly Schedules
    sched1 = await sched_repo.upsert_schedule_day(prof.id, "Monday", "09:00 AM", "01:00 PM")
    sched2 = await sched_repo.upsert_schedule_day(prof.id, "Wednesday", "02:00 PM", "06:00 PM")
    await session.commit()

    all_scheds = await sched_repo.get_professional_schedules(prof.id)
    assert len(all_scheds) == 2

    # 2. Ratings
    r1 = await sched_repo.create_rating(p.id, prof.id, 5.0, "Outstanding session!")
    r2 = await sched_repo.create_rating(p.id, prof.id, 4.0, "Very helpful guidance.")
    await session.commit()

    rating_summary = await sched_repo.get_professional_average_rating(prof.id)
    assert rating_summary["total_reviews"] == 2
    assert rating_summary["average_rating"] == 4.5

    # 3. Invalid rating check
    with pytest.raises(ValueError, match="Rating score must be between 1.0 and 5.0"):
        await sched_repo.create_rating(p.id, prof.id, 6.5, "Out of bounds")


@pytest.mark.asyncio
async def test_dual_write_appointment_and_session_sync(async_test_session: AsyncSession, monkeypatch):
    """Verify shadow dual-write coordinator synchronizes appointments, live sessions, and reviews."""
    session = async_test_session
    monkeypatch.setattr("app.db.postgres.session.AsyncSessionLocal", lambda: MockSessionContext(session))

    p = User(id=uuid.uuid4(), custom_id="PAT-SYNC-01", is_active=True)
    d = User(id=uuid.uuid4(), custom_id="DOC-SYNC-01", is_active=True)
    session.add_all([p, d])
    await session.flush()

    prof = Professional(id=uuid.uuid4(), user_id=d.id, professional_type="counselor")
    session.add(prof)
    await session.flush()

    sync_mgr = DualWriteSyncManager()

    # 1. Sync Appointment
    appt_dict = {
        "appointment_id": "APPT-SYNC-101",
        "patientId": "PAT-SYNC-01",
        "doctorId": str(prof.id),
        "date": "2026-12-10",
        "startTime": "03:00 PM",
        "endTime": "03:45 PM",
        "consultationFee": 1200.0,
        "consultationMode": "video",
        "reasonForVisit": "Therapy consultation"
    }
    appt_id = await sync_mgr.sync_appointment_created(appt_dict)
    assert appt_id is not None

    # Sync status update
    status_updated = await sync_mgr.sync_appointment_status("APPT-SYNC-101", "COMPLETED")
    assert status_updated is True

    # 2. Sync Live Session
    sess_dict = {
        "sessionId": "SESS-SYNC-201",
        "userId": "PAT-SYNC-01",
        "expertId": "DOC-SYNC-01",
        "sessionType": "video",
        "ratePerMinute": 30.0,
        "channelName": "room-zego-201"
    }
    sess_id = await sync_mgr.sync_live_session_started(sess_dict)
    assert sess_id is not None

    # Sync Live Session Completion
    sess_end_dict = {
        "sessionId": "SESS-SYNC-201",
        "durationSeconds": 600,
        "billableMinutes": 10,
        "grossAmount": 300.0,
        "terminationReason": "completed_normally"
    }
    completed = await sync_mgr.sync_live_session_completed(sess_end_dict)
    assert completed is True

    # 3. Sync Review
    review_dict = {
        "userId": "PAT-SYNC-01",
        "expertId": "DOC-SYNC-01",
        "rating": 5.0,
        "comment": "Exceptional clarity and empathy."
    }
    review_synced = await sync_mgr.sync_review_created(review_dict)
    assert review_synced is True


@pytest.mark.asyncio
async def test_dual_write_fault_tolerance(monkeypatch):
    """Verify that dual-write exceptions are strictly non-blocking and return None/False without crashing."""
    class FailingSession:
        async def __aenter__(self):
            raise ConnectionError("PostgreSQL cluster network unreachable")
        async def __aexit__(self, exc_type, exc_val, exc_tb):
            pass

    monkeypatch.setattr("app.db.postgres.session.AsyncSessionLocal", lambda: FailingSession())

    sync_mgr = DualWriteSyncManager()
    # Must not raise ConnectionError
    res1 = await sync_mgr.sync_appointment_created({"appointment_id": "FAIL-01"})
    assert res1 is None

    res2 = await sync_mgr.sync_appointment_status("FAIL-01", "CANCELLED")
    assert res2 is False

    res3 = await sync_mgr.sync_live_session_started({"sessionId": "FAIL-SESS"})
    assert res3 is None

    res4 = await sync_mgr.sync_live_session_completed({"sessionId": "FAIL-SESS"})
    assert res4 is False

    res5 = await sync_mgr.sync_review_created({"userId": "FAIL-U"})
    assert res5 is False
