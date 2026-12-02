"""0002_professionals_and_clinical_governance

Revision ID: 0002_professionals
Revises: 0001_foundation
Create Date: 2026-11-19 19:30:00.000000 UTC

"""
from typing import Sequence, Union
from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

# revision identifiers, used by Alembic.
revision: str = "0002_professionals"
down_revision: Union[str, None] = "0001_foundation"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # 1. professionals table
    op.create_table(
        "professionals",
        sa.Column("id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("user_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("professional_type", sa.String(length=32), nullable=False),
        sa.Column("qualification", sa.String(length=255), nullable=True),
        sa.Column("designation", sa.String(length=128), nullable=True),
        sa.Column("department", sa.String(length=128), nullable=True),
        sa.Column("license_number", sa.String(length=128), nullable=True),
        sa.Column("experience_years", sa.Integer(), nullable=False, server_default=sa.text("0")),
        sa.Column("short_bio", sa.Text(), nullable=True),
        sa.Column("consultation_mode", sa.String(length=64), nullable=True),
        sa.Column("languages", sa.JSON(), nullable=True),
        sa.Column("specializations", sa.JSON(), nullable=True),
        sa.Column("is_approved", sa.Boolean(), nullable=False, server_default=sa.text("false")),
        sa.Column("approval_status", sa.String(length=32), nullable=False, server_default=sa.text("'PENDING'")),
        sa.Column("approved_by", postgresql.UUID(as_uuid=True), nullable=True),
        sa.Column("approved_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("live_status", sa.String(length=32), nullable=False, server_default=sa.text("'offline'")),
        sa.Column("rating", sa.Float(), nullable=False, server_default=sa.text("5.0")),
        sa.Column("total_reviews", sa.Integer(), nullable=False, server_default=sa.text("0")),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.PrimaryKeyConstraint("id"),
        sa.ForeignKeyConstraint(["user_id"], ["users.id"], ondelete="CASCADE"),
        sa.ForeignKeyConstraint(["approved_by"], ["users.id"], ondelete="SET NULL"),
        sa.UniqueConstraint("user_id")
    )
    op.create_index("ix_professionals_user_id", "professionals", ["user_id"], unique=True)
    op.create_index("ix_professionals_type", "professionals", ["professional_type"])
    op.create_index("ix_professionals_license", "professionals", ["license_number"])
    op.create_index("ix_professionals_approved", "professionals", ["is_approved"])
    op.create_index("ix_professionals_approval_status", "professionals", ["approval_status"])
    op.create_index("ix_professionals_live_status", "professionals", ["live_status"])
    op.create_index("idx_prof_type_approved", "professionals", ["professional_type", "is_approved"])

    # 2. professional_rates table
    op.create_table(
        "professional_rates",
        sa.Column("id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("professional_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("chat_rate_per_min_paise", sa.BigInteger(), nullable=False, server_default=sa.text("1500")),
        sa.Column("voice_rate_per_min_paise", sa.BigInteger(), nullable=False, server_default=sa.text("2500")),
        sa.Column("video_rate_per_min_paise", sa.BigInteger(), nullable=False, server_default=sa.text("3500")),
        sa.Column("slot_appointment_fee_paise", sa.BigInteger(), nullable=False, server_default=sa.text("100000")),
        sa.Column("currency", sa.String(length=8), nullable=False, server_default=sa.text("'INR'")),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.PrimaryKeyConstraint("id"),
        sa.ForeignKeyConstraint(["professional_id"], ["professionals.id"], ondelete="CASCADE"),
        sa.UniqueConstraint("professional_id"),
        sa.CheckConstraint("chat_rate_per_min_paise >= 0", name="ck_prof_chat_rate_non_negative"),
        sa.CheckConstraint("voice_rate_per_min_paise >= 0", name="ck_prof_voice_rate_non_negative"),
        sa.CheckConstraint("video_rate_per_min_paise >= 0", name="ck_prof_video_rate_non_negative"),
        sa.CheckConstraint("slot_appointment_fee_paise >= 0", name="ck_prof_slot_fee_non_negative")
    )
    op.create_index("ix_professional_rates_professional_id", "professional_rates", ["professional_id"], unique=True)

    # 3. professional_verifications table
    op.create_table(
        "professional_verifications",
        sa.Column("id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("professional_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("document_type", sa.String(length=64), nullable=False),
        sa.Column("document_url", sa.String(length=512), nullable=False),
        sa.Column("verification_status", sa.String(length=32), nullable=False, server_default=sa.text("'PENDING'")),
        sa.Column("verified_by", postgresql.UUID(as_uuid=True), nullable=True),
        sa.Column("verified_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("rejection_reason", sa.Text(), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.PrimaryKeyConstraint("id"),
        sa.ForeignKeyConstraint(["professional_id"], ["professionals.id"], ondelete="CASCADE"),
        sa.ForeignKeyConstraint(["verified_by"], ["users.id"], ondelete="SET NULL")
    )
    op.create_index("ix_professional_verifications_professional_id", "professional_verifications", ["professional_id"])
    op.create_index("idx_prof_verif_status", "professional_verifications", ["professional_id", "verification_status"])


def downgrade() -> None:
    op.drop_table("professional_verifications")
    op.drop_table("professional_rates")
    op.drop_table("professionals")
