"""
app/db/postgres/models/professional_verifications.py — Verification Document Model
==================================================================================
Credential verification documents, license proofs, and verification audit trail.
"""

import uuid
from datetime import datetime
from typing import Optional
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy import String, Text, DateTime, ForeignKey, Index, Uuid
from app.db.postgres.base import Base, TimestampMixin

class ProfessionalVerification(Base, TimestampMixin):
    __tablename__ = "professional_verifications"

    id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4
    )
    professional_id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("professionals.id", ondelete="CASCADE"),
        nullable=False,
        index=True
    )
    document_type: Mapped[str] = mapped_column(
        String(64),
        nullable=False,
        comment="Type: medical_council_license, degree_certificate, id_proof, clinical_experience"
    )
    document_url: Mapped[str] = mapped_column(
        String(512),
        nullable=False
    )
    verification_status: Mapped[str] = mapped_column(
        String(32),
        default="PENDING",
        nullable=False,
        index=True,
        comment="PENDING, VERIFIED, REJECTED"
    )
    verified_by: Mapped[Optional[uuid.UUID]] = mapped_column(
        Uuid(as_uuid=True),
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True
    )
    verified_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime(timezone=True),
        nullable=True
    )
    rejection_reason: Mapped[Optional[str]] = mapped_column(
        Text,
        nullable=True
    )

    # Relationships
    professional: Mapped["Professional"] = relationship(
        "Professional",
        back_populates="verifications"
    )

    __table_args__ = (
        Index("idx_prof_verif_status", "professional_id", "verification_status"),
    )

    def __repr__(self) -> str:
        return (
            f"<ProfessionalVerification(id={self.id}, prof_id={self.professional_id}, "
            f"type='{self.document_type}', status='{self.verification_status}')>"
        )
