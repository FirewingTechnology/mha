"""
app/db/postgres/models/__init__.py — Registry of All PostgreSQL Models
======================================================================
"""

from app.db.postgres.base import Base, TimestampMixin, SoftDeleteMixin
from app.db.postgres.models.roles import Role
from app.db.postgres.models.users import User, UserRole
from app.db.postgres.models.user_profiles import UserProfile
from app.db.postgres.models.wallets import Wallet
from app.db.postgres.models.wallet_transactions import WalletTransaction
from app.db.postgres.models.professionals import Professional
from app.db.postgres.models.professional_rates import ProfessionalRate
from app.db.postgres.models.professional_verifications import ProfessionalVerification
from app.db.postgres.models.payment_orders import PaymentOrder
from app.db.postgres.models.payment_webhooks import PaymentWebhook
from app.db.postgres.models.settlements import Settlement
from app.db.postgres.models.professional_schedules import ProfessionalSchedule
from app.db.postgres.models.appointments import Appointment
from app.db.postgres.models.consultation_sessions import ConsultationSession
from app.db.postgres.models.professional_ratings import ProfessionalRating
from app.db.postgres.models.outbox import OutboxEvent

__all__ = [
    "Base",
    "TimestampMixin",
    "SoftDeleteMixin",
    "Role",
    "User",
    "UserRole",
    "UserProfile",
    "Wallet",
    "WalletTransaction",
    "Professional",
    "ProfessionalRate",
    "ProfessionalVerification",
    "PaymentOrder",
    "PaymentWebhook",
    "Settlement",
    "ProfessionalSchedule",
    "Appointment",
    "ConsultationSession",
    "ProfessionalRating",
    "OutboxEvent",
]
