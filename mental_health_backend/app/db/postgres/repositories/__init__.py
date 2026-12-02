"""
app/db/postgres/repositories/__init__.py — Registry of All PostgreSQL Repositories
==================================================================================
"""

from app.db.postgres.repositories.base_repository import BaseRepository
from app.db.postgres.repositories.user_repository import UserRepository
from app.db.postgres.repositories.professional_repository import ProfessionalRepository
from app.db.postgres.repositories.wallet_repository import WalletRepository
from app.db.postgres.repositories.payment_repository import PaymentRepository
from app.db.postgres.repositories.appointment_repository import AppointmentRepository
from app.db.postgres.repositories.consultation_session_repository import ConsultationSessionRepository
from app.db.postgres.repositories.schedule_rating_repository import ScheduleRatingRepository

__all__ = [
    "BaseRepository",
    "UserRepository",
    "ProfessionalRepository",
    "WalletRepository",
    "PaymentRepository",
    "AppointmentRepository",
    "ConsultationSessionRepository",
    "ScheduleRatingRepository",
]
