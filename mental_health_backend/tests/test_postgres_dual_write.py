"""
tests/test_postgres_dual_write.py — Phase DB-3 Dual-Write & Identity Verification Suite
=======================================================================================
Validates:
1. Domain B models (Professional, ProfessionalRate, ProfessionalVerification).
2. Clinical quarantine enforcement (is_approved=False by default).
3. Integer paise consultation rates and non-negative constraints.
4. Non-blocking Dual-Write synchronization (Patients and Professionals).
5. Anti-Corruption Layer (ACL) legacy contract serialization.
6. Historical ETL idempotency and parity matching.
7. Fault tolerance: PostgreSQL failure does not break primary operations.
"""

import uuid
import pytest
import pytest_asyncio
from datetime import datetime, date
from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker, AsyncSession
from sqlalchemy import select, func

from app.db.postgres.base import Base
from app.db.postgres.models.roles import Role
from app.db.postgres.models.users import User, UserRole
from app.db.postgres.models.user_profiles import UserProfile
from app.db.postgres.models.wallets import Wallet
from app.db.postgres.models.professionals import Professional
from app.db.postgres.models.professional_rates import ProfessionalRate
from app.db.postgres.models.professional_verifications import ProfessionalVerification
from app.db.postgres.repositories.user_repository import UserRepository
from app.db.postgres.repositories.professional_repository import ProfessionalRepository
from app.db.adapters.serializer import serialize_user_for_client, serialize_professional_for_client
from app.db.dual_write.sync_manager import DualWriteSyncManager
from app.db.etl.mongo_to_postgres import run_identity_etl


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


@pytest.mark.asyncio
async def test_01_professional_and_rates_model_creation(async_test_session: AsyncSession):
    """Verifies creation of Professional and ProfessionalRate with 1:1 relationship."""
    user = User(
        custom_id="MHA-D-40012",
        legacy_mongo_id="65f1a2b3c4d5e6f7a8b9c0d1",
        email="dr.sharma@example.com",
        username="dr_sharma"
    )
    async_test_session.add(user)
    await async_test_session.commit()

    prof_repo = ProfessionalRepository(async_test_session)
    prof = await prof_repo.create_professional_with_rates(
        user_id=user.id,
        professional_type="psychiatrist",
        qualification="MD Psychiatry, MBBS",
        designation="Senior Consultant",
        department="Clinical Psychiatry",
        license_number="MCI-2015-8899",
        experience_years=12,
        short_bio="Specialist in cognitive therapy and anxiety management.",
        consultation_mode="online,offline",
        languages=["English", "Hindi"],
        specializations=["Anxiety", "Depression"],
        chat_rate_paise=2000,   # ₹20.00 / min
        voice_rate_paise=3000,  # ₹30.00 / min
        video_rate_paise=4000,  # ₹40.00 / min
        slot_fee_paise=120000   # ₹1,200.00 / session
    )
    await async_test_session.commit()

    loaded = await prof_repo.get_by_id(prof.id)
    assert loaded is not None
    assert loaded.professional_type == "psychiatrist"
    assert loaded.license_number == "MCI-2015-8899"
    assert loaded.rates is not None
    assert loaded.rates.chat_rate_per_min_paise == 2000
    assert loaded.rates.chat_rate_rupees == 20.0
    assert loaded.rates.video_rate_rupees == 40.0


@pytest.mark.asyncio
async def test_02_clinical_quarantine_enforcement(async_test_session: AsyncSession):
    """Verifies that new professionals are in quarantine and excluded from discovery."""
    user = User(custom_id="MHA-D-40013", email="dr.unapproved@example.com")
    async_test_session.add(user)
    await async_test_session.commit()

    prof_repo = ProfessionalRepository(async_test_session)
    prof = await prof_repo.create_professional_with_rates(
        user_id=user.id,
        professional_type="psychiatrist",
        license_number="MCI-TEMP-1122",
        is_approved=False,
        approval_status="PENDING"
    )
    await async_test_session.commit()

    assert prof.is_approved is False
    assert prof.approval_status == "PENDING"

    # Discovery query MUST NOT return unapproved professionals
    approved_list = await prof_repo.list_approved(professional_type="psychiatrist")
    assert len(approved_list) == 0

    # Lift quarantine via administrative approval
    updated_prof = await prof_repo.update_approval_status(prof.id, status="APPROVED")
    await async_test_session.commit()

    assert updated_prof.is_approved is True
    assert updated_prof.approval_status == "APPROVED"
    assert updated_prof.approved_at is not None

    # Now discoverable
    approved_list_after = await prof_repo.list_approved(professional_type="psychiatrist")
    assert len(approved_list_after) == 1
    assert approved_list_after[0].id == prof.id


@pytest.mark.asyncio
async def test_03_integer_paise_rates_and_helper_properties(async_test_session: AsyncSession):
    """Validates integer paise storage and exact float rupee conversions."""
    user = User(custom_id="MHA-C-50001", email="counselor.rates@example.com")
    async_test_session.add(user)
    await async_test_session.commit()

    prof_repo = ProfessionalRepository(async_test_session)
    prof = await prof_repo.create_professional_with_rates(
        user_id=user.id,
        professional_type="counselor",
        chat_rate_paise=1750,   # ₹17.50 / min
        voice_rate_paise=2250,  # ₹22.50 / min
        video_rate_paise=3250,  # ₹32.50 / min
        slot_fee_paise=95000    # ₹950.00 / session
    )
    await async_test_session.commit()

    loaded_prof = await prof_repo.get_by_id(prof.id)
    assert loaded_prof is not None
    rates = loaded_prof.rates
    assert rates.chat_rate_per_min_paise == 1750
    assert rates.chat_rate_rupees == 17.50
    assert rates.voice_rate_rupees == 22.50
    assert rates.video_rate_rupees == 32.50
    assert rates.slot_appointment_fee_rupees == 950.0


class MockSessionContext:
    def __init__(self, s):
        self.s = s
    async def __aenter__(self):
        return self.s
    async def __aexit__(self, exc_type, exc_val, exc_tb):
        pass


@pytest.mark.asyncio
async def test_04_dual_write_patient_synchronization(monkeypatch, async_test_session: AsyncSession):
    """Verifies that DualWriteSyncManager successfully mirrors patient creation."""
    # Point AsyncSessionLocal to our test session maker
    from app.db.postgres import session as pg_session_mod
    monkeypatch.setattr(pg_session_mod, "AsyncSessionLocal", lambda: MockSessionContext(async_test_session))

    sync_mgr = DualWriteSyncManager()

    patient_payload = {
        "_id": "60a1b9ffccb543ac85134f24",
        "patientId": "MHA-P-99001",
        "email": "mirror.patient@example.com",
        "phoneNumber": "+919876543210",
        "username": "mirror_patient",
        "firstName": "Rohan",
        "lastName": "Mehta",
        "gender": "male",
        "dateOfBirth": "15/08/1995",
        "city": "Mumbai",
        "state": "Maharashtra",
        "country": "India"
    }

    user_id = await sync_mgr.sync_patient_creation(patient_payload, "60a1b9ffccb543ac85134f24")
    assert user_id is not None

    user_repo = UserRepository(async_test_session)
    user = await user_repo.get_by_custom_id("MHA-P-99001")
    assert user is not None
    assert user.legacy_mongo_id == "60a1b9ffccb543ac85134f24"
    assert user.profile is not None
    assert user.profile.first_name == "Rohan"
    assert user.profile.city == "Mumbai"
    assert user.wallet is not None
    assert user.wallet.balance_paise == 0


@pytest.mark.asyncio
async def test_05_dual_write_professional_synchronization(monkeypatch, async_test_session: AsyncSession):
    """Verifies that DualWriteSyncManager mirrors professionals with clinical quarantine."""
    from app.db.postgres import session as pg_session_mod
    monkeypatch.setattr(pg_session_mod, "AsyncSessionLocal", lambda: MockSessionContext(async_test_session))

    sync_mgr = DualWriteSyncManager()

    prof_payload = {
        "_id": "60a1b9ffccb543ac85134f25",
        "doctorId": "MHA-D-88001",
        "email": "dr.mirrored@example.com",
        "phoneNumber": "+919123456789",
        "username": "dr_mirrored",
        "firstName": "Sunita",
        "lastName": "Patil",
        "qualification": "MD Psychiatry",
        "licenseNumber": "KMC-99881",
        "experienceYears": 10,
        "chatRatePerMin": 25.0,  # ₹25.00
        "isApproved": False
    }

    prof_id = await sync_mgr.sync_professional_creation(
        prof_payload,
        "60a1b9ffccb543ac85134f25",
        role_type="psychiatrist"
    )
    assert prof_id is not None

    prof_repo = ProfessionalRepository(async_test_session)
    prof = await prof_repo.get_by_id(prof_id)
    assert prof is not None
    assert prof.is_approved is False
    assert prof.rates.chat_rate_per_min_paise == 2500  # ₹25.00 -> 2500 paise


@pytest.mark.asyncio
async def test_06_acl_serializer_preserves_legacy_contracts(async_test_session: AsyncSession):
    """Verifies that Anti-Corruption Layer output exactly matches legacy client contracts."""
    user = User(
        custom_id="MHA-P-12345",
        legacy_mongo_id="60a1b9ffccb543ac85134f99",
        email="acl.patient@example.com",
        phone_number="+919876543200",
        username="acl_patient"
    )
    async_test_session.add(user)
    await async_test_session.flush()

    profile = UserProfile(
        user_id=user.id,
        first_name="Priya",
        last_name="Nair",
        gender="female",
        date_of_birth=date(1998, 5, 20),
        city="Bengaluru"
    )
    async_test_session.add(profile)
    await async_test_session.commit()

    # 1. User serialization
    user_json = serialize_user_for_client(user, profile, role="user")
    assert user_json["_id"] == "60a1b9ffccb543ac85134f99"
    assert user_json["userId"] == "MHA-P-12345"
    assert user_json["patientId"] == "MHA-P-12345"
    assert user_json["firstName"] == "Priya"
    assert user_json["dateOfBirth"] == "20/05/1998"
    assert user_json["city"] == "Bengaluru"

    # 2. Professional serialization
    prof_repo = ProfessionalRepository(async_test_session)
    prof = await prof_repo.create_professional_with_rates(
        user_id=user.id,
        professional_type="psychiatrist",
        qualification="MD",
        chat_rate_paise=3000,
        is_approved=True
    )
    await async_test_session.commit()

    loaded_prof = await prof_repo.get_by_id(prof.id)
    assert loaded_prof is not None
    prof_json = serialize_professional_for_client(loaded_prof, user, profile, loaded_prof.rates)
    assert prof_json["_id"] == "60a1b9ffccb543ac85134f99"
    assert prof_json["doctorId"] == "MHA-P-12345"
    assert prof_json["name"] == "Priya Nair"
    assert prof_json["chatRatePerMin"] == 30.0  # Converted from 3000 paise to ₹30.00
    assert prof_json["isApproved"] is True


@pytest.mark.asyncio
async def test_07_etl_pipeline_idempotency_and_parity(async_test_session: AsyncSession):
    """Verifies ETL migration extracts MongoDB documents, transforms them, and runs idempotently."""
    mock_mongo_db = {
        "patients": [
            {
                "_id": "60a1b9ffccb543ac85134f01",
                "patientId": "MHA-P-70001",
                "email": "etl.p1@example.com",
                "firstName": "Aarav",
                "lastName": "Kumar",
                "walletBalance": 100.0
            },
            {
                "_id": "60a1b9ffccb543ac85134f02",
                "patientId": "MHA-P-70002",
                "email": "etl.p2@example.com",
                "firstName": "Ananya",
                "lastName": "Iyer",
                "walletBalance": 250.0
            }
        ],
        "psychiatrists": [
            {
                "_id": "60a1b9ffccb543ac85134f03",
                "doctorId": "MHA-D-70003",
                "email": "etl.doc@example.com",
                "firstName": "Dr. Vikram",
                "lastName": "Seth",
                "qualification": "MD Psychiatry",
                "chatRatePerMin": 20.0,
                "isApproved": True
            }
        ],
        "counselors": [],
        "mentors": [],
        "business_coaches": [],
        "buddies": []
    }

    # Run ETL first time
    stats_run_1 = await run_identity_etl(mock_mongo_db, async_test_session)
    assert stats_run_1["patients"]["extracted"] == 2
    assert stats_run_1["patients"]["inserted"] == 2
    assert stats_run_1["psychiatrists"]["extracted"] == 1
    assert stats_run_1["psychiatrists"]["inserted"] == 1
    assert stats_run_1["parity_matched"] is True

    # Run ETL second time -> Must be 100% idempotent (0 newly inserted)
    stats_run_2 = await run_identity_etl(mock_mongo_db, async_test_session)
    assert stats_run_2["patients"]["inserted"] == 0
    assert stats_run_2["patients"]["skipped"] == 2
    assert stats_run_2["psychiatrists"]["inserted"] == 0
    assert stats_run_2["psychiatrists"]["skipped"] == 1


@pytest.mark.asyncio
async def test_08_dual_write_fault_tolerance(monkeypatch):
    """Verifies that an error in PostgreSQL dual-write does NOT crash or raise an unhandled exception."""
    from app.db.postgres import session as pg_session_mod

    # Simulate broken database connection
    def mock_broken_session():
        raise ConnectionError("Simulated PostgreSQL connection failure")

    monkeypatch.setattr(pg_session_mod, "AsyncSessionLocal", mock_broken_session)

    sync_mgr = DualWriteSyncManager()

    # Must return None cleanly without raising ConnectionError
    result = await sync_mgr.sync_patient_creation(
        {"email": "fail.test@example.com", "patientId": "MHA-P-FAIL"},
        "60a1b9ffccb543ac85134f99"
    )
    assert result is None


def test_09_table_metadata_includes_domain_b():
    """Verifies that Domain B tables are included in Base.metadata."""
    table_names = list(Base.metadata.tables.keys())
    assert "roles" in table_names
    assert "users" in table_names
    assert "user_profiles" in table_names
    assert "wallets" in table_names
    assert "wallet_transactions" in table_names
    assert "professionals" in table_names
    assert "professional_rates" in table_names
    assert "professional_verifications" in table_names
