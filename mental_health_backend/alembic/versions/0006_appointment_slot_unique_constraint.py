"""0006_appointment_slot_unique_constraint

Revision ID: 0006_appointment_slot_unique_constraint
Revises: 0005_transactional_outbox
Create Date: 2026-11-23 18:30:00.000000 UTC

"""
from typing import Sequence, Union
from alembic import op
import sqlalchemy as sa

# revision identifiers, used by Alembic.
revision: str = "0006_slot_unique_constraint"
down_revision: Union[str, None] = "0005_transactional_outbox"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # Partial unique index ensuring no double-booking for the same professional on the same date and time slot
    # Terminal statuses ('CANCELLED', 'NO_SHOW', 'COMPLETED', 'REJECTED') do not block subsequent bookings.
    op.create_index(
        "uq_active_slot_booking",
        "appointments",
        ["professional_id", "appointment_date", "start_time"],
        unique=True,
        postgresql_where=sa.text("status NOT IN ('CANCELLED', 'NO_SHOW', 'COMPLETED', 'REJECTED')"),
        sqlite_where=sa.text("status NOT IN ('CANCELLED', 'NO_SHOW', 'COMPLETED', 'REJECTED')")
    )


def downgrade() -> None:
    op.drop_index("uq_active_slot_booking", table_name="appointments")
