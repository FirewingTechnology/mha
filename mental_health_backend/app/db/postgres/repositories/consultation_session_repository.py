"""
app/db/postgres/repositories/consultation_session_repository.py — Consultation Session Repository
==============================================================================================
ACID lifecycle management for live teleconsultation sessions, reverse timer sync, and 85/15 settlement.
"""

import uuid
from datetime import datetime
from typing import Optional, List, Dict, Any
from sqlalchemy import select, update, desc
from sqlalchemy.ext.asyncio import AsyncSession
from app.db.postgres.models.consultation_sessions import ConsultationSession

class ConsultationSessionRepository:
    def __init__(self, session: AsyncSession):
        self.session = session

    async def create_session(
        self,
        session_id: str,
        patient_id: uuid.UUID,
        professional_id: uuid.UUID,
        mode: str = "video",
        rate_snapshot_paise: int = 0,
        channel_name: Optional[str] = None,
        legacy_mongo_id: Optional[str] = None
    ) -> ConsultationSession:
        """Initializes a new consultation session record."""
        session_obj = ConsultationSession(
            session_id=session_id,
            patient_id=patient_id,
            professional_id=professional_id,
            mode=mode,
            status="INITIATED",
            channel_name=channel_name,
            rate_snapshot_paise=rate_snapshot_paise,
            started_at=datetime.utcnow(),
            legacy_mongo_id=legacy_mongo_id
        )
        self.session.add(session_obj)
        await self.session.flush()
        return session_obj

    async def get_by_session_id(self, session_id: str) -> Optional[ConsultationSession]:
        """Fetch session by business session ID."""
        stmt = select(ConsultationSession).where(ConsultationSession.session_id == session_id)
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    async def update_status(self, session_id: str, status: str) -> Optional[ConsultationSession]:
        """Update session status."""
        stmt = (
            update(ConsultationSession)
            .where(ConsultationSession.session_id == session_id)
            .values(status=status.upper(), updated_at=datetime.utcnow())
            .returning(ConsultationSession)
        )
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    async def connect_session(self, session_id: str, connected_at: Optional[datetime] = None) -> Optional[ConsultationSession]:
        """Marks session as active when expert and patient connect."""
        ts = connected_at or datetime.utcnow()
        stmt = (
            update(ConsultationSession)
            .where(ConsultationSession.session_id == session_id)
            .values(status="ACTIVE", connected_at=ts, updated_at=datetime.utcnow())
            .returning(ConsultationSession)
        )
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    async def complete_session(
        self,
        session_id: str,
        duration_seconds: int,
        billable_minutes: int,
        gross_amount_paise: int,
        expert_earnings_paise: int,
        platform_commission_paise: int,
        termination_reason: Optional[str] = None,
        ended_at: Optional[datetime] = None
    ) -> Optional[ConsultationSession]:
        """
        Completes session with exact duration and 85/15 paise settlement split.
        Verifies zero leakage: gross_amount_paise == expert_earnings_paise + platform_commission_paise.
        """
        assert gross_amount_paise == expert_earnings_paise + platform_commission_paise, "Financial leakage in consultation settlement!"
        ts = ended_at or datetime.utcnow()

        stmt = (
            update(ConsultationSession)
            .where(ConsultationSession.session_id == session_id)
            .values(
                status="COMPLETED",
                duration_seconds=duration_seconds,
                billable_minutes=billable_minutes,
                gross_amount_paise=gross_amount_paise,
                expert_earnings_paise=expert_earnings_paise,
                platform_commission_paise=platform_commission_paise,
                termination_reason=termination_reason or "completed_normally",
                ended_at=ts,
                updated_at=datetime.utcnow()
            )
            .returning(ConsultationSession)
        )
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()

    async def list_patient_sessions(
        self,
        patient_id: uuid.UUID,
        limit: int = 50
    ) -> List[ConsultationSession]:
        """Fetch past consultation sessions for a patient."""
        stmt = (
            select(ConsultationSession)
            .where(ConsultationSession.patient_id == patient_id)
            .order_by(desc(ConsultationSession.created_at))
            .limit(limit)
        )
        result = await self.session.execute(stmt)
        return list(result.scalars().all())

    async def list_professional_sessions(
        self,
        professional_id: uuid.UUID,
        limit: int = 50
    ) -> List[ConsultationSession]:
        """Fetch past consultation sessions for a professional."""
        stmt = (
            select(ConsultationSession)
            .where(ConsultationSession.professional_id == professional_id)
            .order_by(desc(ConsultationSession.created_at))
            .limit(limit)
        )
        result = await self.session.execute(stmt)
        return list(result.scalars().all())
