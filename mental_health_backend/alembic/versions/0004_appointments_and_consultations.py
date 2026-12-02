"""0004_appointments_and_consultations

Revision ID: 0004_appointments_consultations
Revises: 0003_financial_subsystem
Create Date: 2026-11-20 14:00:00.000000 UTC

"""
from typing import Sequence, Union
from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

# revision identifiers, used by Alembic.
revision: str = "0004_appointments_consultations"
down_revision: Union[str, None] = "0003_financial_subsystem"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # 1. professional_schedules table
    op.create_table(
        "professional_schedules",
        sa.Column("id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("professional_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("day_of_week", sa.String(length=16), nullable=False),
        sa.Column("start_time", sa.String(length=16), nullable=False),
        sa.Column("end_time", sa.String(length=16), nullable=False),
        sa.Column("slot_duration_minutes", sa.Integer(), nullable=False, server_default=sa.text("45")),
        sa.Column("buffer_minutes", sa.Integer(), nullable=False, server_default=sa.text("15")),
        sa.Column("is_active", sa.Boolean(), nullable=False, server_default=sa.text("true")),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.PrimaryKeyConstraint("id"),
        sa.ForeignKeyConstraint(["professional_id"], ["professionals.id"], ondelete="CASCADE")
    )
    op.create_index("ix_professional_schedules_professional_id", "professional_schedules", ["professional_id"])
    op.create_index("idx_schedule_prof_day", "professional_schedules", ["professional_id", "day_of_week"])

    # 2. appointments table
    op.create_table(
        "appointments",
        sa.Column("id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("appointment_id", sa.String(length=64), nullable=False),
        sa.Column("patient_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("professional_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("appointment_date", sa.Date(), nullable=False),
        sa.Column("start_time", sa.String(length=16), nullable=False),
        sa.Column("end_time", sa.String(length=16), nullable=False),
        sa.Column("consultation_mode", sa.String(length=32), nullable=False, server_default=sa.text("'video'")),
        sa.Column("fee_paise", sa.BigInteger(), nullable=False, server_default=sa.text("0")),
        sa.Column("payment_status", sa.String(length=32), nullable=False, server_default=sa.text("'PENDING'")),
        sa.Column("status", sa.String(length=32), nullable=False, server_default=sa.text("'SCHEDULED'")),
        sa.Column("reason_for_visit", sa.Text(), nullable=True),
        sa.Column("cancellation_reason", sa.Text(), nullable=True),
        sa.Column("notes", sa.Text(), nullable=True),
        sa.Column("legacy_mongo_id", sa.String(length=64), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.PrimaryKeyConstraint("id"),
        sa.ForeignKeyConstraint(["patient_id"], ["users.id"], ondelete="RESTRICT"),
        sa.ForeignKeyConstraint(["professional_id"], ["professionals.id"], ondelete="RESTRICT"),
        sa.UniqueConstraint("appointment_id"),
        sa.CheckConstraint("fee_paise >= 0", name="ck_appointment_fee_paise_non_negative")
    )
    op.create_index("ix_appointments_appointment_id", "appointments", ["appointment_id"], unique=True)
    op.create_index("ix_appointments_patient_id", "appointments", ["patient_id"])
    op.create_index("ix_appointments_professional_id", "appointments", ["professional_id"])
    op.create_index("ix_appointments_appointment_date", "appointments", ["appointment_date"])
    op.create_index("ix_appointments_status", "appointments", ["status"])
    op.create_index("idx_appointments_patient_status", "appointments", ["patient_id", "status"])
    op.create_index("idx_appointments_prof_date_slot", "appointments", ["professional_id", "appointment_date", "start_time"])

    # 3. consultation_sessions table
    op.create_table(
        "consultation_sessions",
        sa.Column("id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("session_id", sa.String(length=64), nullable=False),
        sa.Column("patient_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("professional_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("mode", sa.String(length=32), nullable=False, server_default=sa.text("'video'")),
        sa.Column("status", sa.String(length=32), nullable=False, server_default=sa.text("'INITIATED'")),
        sa.Column("channel_name", sa.String(length=128), nullable=True),
        sa.Column("rate_snapshot_paise", sa.BigInteger(), nullable=False, server_default=sa.text("0")),
        sa.Column("platform_commission_percent", sa.Integer(), nullable=False, server_default=sa.text("15")),
        sa.Column("started_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("connected_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("ended_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("duration_seconds", sa.Integer(), nullable=False, server_default=sa.text("0")),
        sa.Column("billable_minutes", sa.Integer(), nullable=False, server_default=sa.text("0")),
        sa.Column("gross_amount_paise", sa.BigInteger(), nullable=False, server_default=sa.text("0")),
        sa.Column("expert_earnings_paise", sa.BigInteger(), nullable=False, server_default=sa.text("0")),
        sa.Column("platform_commission_paise", sa.BigInteger(), nullable=False, server_default=sa.text("0")),
        sa.Column("termination_reason", sa.String(length=128), nullable=True),
        sa.Column("legacy_mongo_id", sa.String(length=64), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.PrimaryKeyConstraint("id"),
        sa.ForeignKeyConstraint(["patient_id"], ["users.id"], ondelete="RESTRICT"),
        sa.ForeignKeyConstraint(["professional_id"], ["professionals.id"], ondelete="RESTRICT"),
        sa.UniqueConstraint("session_id"),
        sa.CheckConstraint("duration_seconds >= 0", name="ck_session_duration_non_negative"),
        sa.CheckConstraint("gross_amount_paise >= 0", name="ck_session_gross_paise_non_negative"),
        sa.CheckConstraint("expert_earnings_paise >= 0", name="ck_session_earnings_paise_non_negative"),
        sa.CheckConstraint("platform_commission_paise >= 0", name="ck_session_commission_paise_non_negative")
    )
    op.create_index("ix_consultation_sessions_session_id", "consultation_sessions", ["session_id"], unique=True)
    op.create_index("ix_consultation_sessions_patient_id", "consultation_sessions", ["patient_id"])
    op.create_index("ix_consultation_sessions_professional_id", "consultation_sessions", ["professional_id"])
    op.create_index("ix_consultation_sessions_status", "consultation_sessions", ["status"])
    op.create_index("idx_sessions_patient_status", "consultation_sessions", ["patient_id", "status"])
    op.create_index("idx_sessions_prof_status", "consultation_sessions", ["professional_id", "status"])

    # 4. professional_ratings table
    op.create_table(
        "professional_ratings",
        sa.Column("id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("patient_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("professional_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("appointment_id", postgresql.UUID(as_uuid=True), nullable=True),
        sa.Column("session_id", postgresql.UUID(as_uuid=True), nullable=True),
        sa.Column("rating", sa.Float(), nullable=False),
        sa.Column("review_text", sa.Text(), nullable=True),
        sa.Column("is_verified", sa.Boolean(), nullable=False, server_default=sa.text("true")),
        sa.Column("legacy_mongo_id", sa.String(length=64), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.PrimaryKeyConstraint("id"),
        sa.ForeignKeyConstraint(["patient_id"], ["users.id"], ondelete="CASCADE"),
        sa.ForeignKeyConstraint(["professional_id"], ["professionals.id"], ondelete="CASCADE"),
        sa.ForeignKeyConstraint(["appointment_id"], ["appointments.id"], ondelete="SET NULL"),
        sa.ForeignKeyConstraint(["session_id"], ["consultation_sessions.id"], ondelete="SET NULL"),
        sa.CheckConstraint("rating >= 1.0 AND rating <= 5.0", name="ck_professional_rating_range")
    )
    op.create_index("ix_professional_ratings_patient_id", "professional_ratings", ["patient_id"])
    op.create_index("ix_professional_ratings_professional_id", "professional_ratings", ["professional_id"])
    op.create_index("ix_professional_ratings_appointment_id", "professional_ratings", ["appointment_id"])
    op.create_index("ix_professional_ratings_session_id", "professional_ratings", ["session_id"])
    op.create_index("idx_ratings_prof_rating", "professional_ratings", ["professional_id", "rating"])


def downgrade() -> None:
    op.drop_table("professional_ratings")
    op.drop_table("consultation_sessions")
    op.drop_table("appointments")
    op.drop_table("professional_schedules")
