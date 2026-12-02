"""0003_financial_subsystem_orders_webhooks

Revision ID: 0003_financial_subsystem
Revises: 0002_professionals
Create Date: 2026-11-19 21:00:00.000000 UTC

"""
from typing import Sequence, Union
from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

# revision identifiers, used by Alembic.
revision: str = "0003_financial_subsystem"
down_revision: Union[str, None] = "0002_professionals"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # 1. payment_orders table
    op.create_table(
        "payment_orders",
        sa.Column("id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("razorpay_order_id", sa.String(length=64), nullable=False),
        sa.Column("user_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("amount_paise", sa.BigInteger(), nullable=False),
        sa.Column("currency", sa.String(length=8), nullable=False, server_default=sa.text("'INR'")),
        sa.Column("order_type", sa.String(length=32), nullable=False, server_default=sa.text("'WALLET_TOPUP'")),
        sa.Column("status", sa.String(length=32), nullable=False, server_default=sa.text("'CREATED'")),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.PrimaryKeyConstraint("id"),
        sa.ForeignKeyConstraint(["user_id"], ["users.id"], ondelete="RESTRICT"),
        sa.UniqueConstraint("razorpay_order_id"),
        sa.CheckConstraint("amount_paise > 0", name="ck_payment_order_amount_positive")
    )
    op.create_index("ix_payment_orders_razorpay_order_id", "payment_orders", ["razorpay_order_id"], unique=True)
    op.create_index("ix_payment_orders_user_id", "payment_orders", ["user_id"])
    op.create_index("ix_payment_orders_status", "payment_orders", ["status"])
    op.create_index("idx_payment_orders_user_status", "payment_orders", ["user_id", "status"])

    # 2. payment_webhooks table
    op.create_table(
        "payment_webhooks",
        sa.Column("id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("event_id", sa.String(length=64), nullable=False),
        sa.Column("event_type", sa.String(length=64), nullable=False),
        sa.Column("payment_id", sa.String(length=64), nullable=True),
        sa.Column("order_id", sa.String(length=64), nullable=True),
        sa.Column("payload", sa.JSON(), nullable=False),
        sa.Column("processed_status", sa.String(length=32), nullable=False, server_default=sa.text("'PROCESSED'")),
        sa.Column("processed_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.PrimaryKeyConstraint("id"),
        sa.UniqueConstraint("event_id")
    )
    op.create_index("ix_payment_webhooks_event_id", "payment_webhooks", ["event_id"], unique=True)
    op.create_index("ix_payment_webhooks_event_type", "payment_webhooks", ["event_type"])
    op.create_index("ix_payment_webhooks_payment_id", "payment_webhooks", ["payment_id"])
    op.create_index("ix_payment_webhooks_order_id", "payment_webhooks", ["order_id"])
    op.create_index("idx_payment_webhooks_pay_order", "payment_webhooks", ["payment_id", "order_id"])

    # 3. settlements table
    op.create_table(
        "settlements",
        sa.Column("id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("settlement_id", sa.String(length=64), nullable=False),
        sa.Column("professional_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("period_start", sa.Date(), nullable=False),
        sa.Column("period_end", sa.Date(), nullable=False),
        sa.Column("total_gross_paise", sa.BigInteger(), nullable=False),
        sa.Column("platform_commission_paise", sa.BigInteger(), nullable=False),
        sa.Column("net_payable_paise", sa.BigInteger(), nullable=False),
        sa.Column("status", sa.String(length=32), nullable=False, server_default=sa.text("'PENDING'")),
        sa.Column("bank_reference", sa.String(length=128), nullable=True),
        sa.Column("processed_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.PrimaryKeyConstraint("id"),
        sa.ForeignKeyConstraint(["professional_id"], ["professionals.id"], ondelete="RESTRICT"),
        sa.UniqueConstraint("settlement_id"),
        sa.CheckConstraint("total_gross_paise >= 0", name="ck_settlement_gross_non_negative"),
        sa.CheckConstraint("platform_commission_paise >= 0", name="ck_settlement_comm_non_negative"),
        sa.CheckConstraint("net_payable_paise >= 0", name="ck_settlement_net_non_negative")
    )
    op.create_index("ix_settlements_settlement_id", "settlements", ["settlement_id"], unique=True)
    op.create_index("ix_settlements_professional_id", "settlements", ["professional_id"])
    op.create_index("ix_settlements_status", "settlements", ["status"])
    op.create_index("idx_settlements_prof_period", "settlements", ["professional_id", "period_start", "period_end"])


def downgrade() -> None:
    op.drop_table("settlements")
    op.drop_table("payment_webhooks")
    op.drop_table("payment_orders")
