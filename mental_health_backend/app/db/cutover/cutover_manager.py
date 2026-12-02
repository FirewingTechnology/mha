"""
app/db/cutover/cutover_manager.py — Cutover State Machine & Emergency Rollback Manager
=====================================================================================
Governs safe runtime migration transitions across four operational modes:
1. SHADOW_DUAL_WRITE (Phase DB-3 – DB-5): MongoDB Primary, PG Shadow Sync.
2. DRY_RUN_READ_POSTGRES (Phase DB-6): PG Read-Primary with Instant MongoDB Fallback.
3. POSTGRES_AUTHORITATIVE (Phase DB-7): Full PostgreSQL Primary with MongoDB Immutable Archive.
4. EMERGENCY_ROLLBACK: Immediate reversion to MongoDB Primary with zero data loss.
"""

import os
import logging
from enum import Enum
from typing import Dict, Any

logger = logging.getLogger("nivara.cutover.manager")


class CutoverMode(str, Enum):
    SHADOW_DUAL_WRITE = "SHADOW_DUAL_WRITE"
    DRY_RUN_READ_POSTGRES = "DRY_RUN_READ_POSTGRES"
    POSTGRES_AUTHORITATIVE = "POSTGRES_AUTHORITATIVE"
    EMERGENCY_ROLLBACK = "EMERGENCY_ROLLBACK"


class DatabaseAuthority(str, Enum):
    MONGODB_PRIMARY = "MONGODB_PRIMARY"
    POSTGRES_PRIMARY = "POSTGRES_PRIMARY"


class CutoverManager:
    """Singleton runtime controller for cutover flags and rollback procedures."""

    def __init__(self):
        self._mode = CutoverMode.SHADOW_DUAL_WRITE
        self._read_pg_primary = os.getenv("READ_FROM_POSTGRES_PRIMARY", "false").lower() in ("true", "1", "yes")
        self._postgres_authoritative = os.getenv("POSTGRES_AUTHORITATIVE", "false").lower() in ("true", "1", "yes")
        self._dual_write_enabled = os.getenv("DUAL_WRITE_ENABLED", "true").lower() in ("true", "1", "yes")

        # Telemetry counters
        self.reads_postgres_hits = 0
        self.reads_mongo_fallbacks = 0
        self.rollback_events = 0

    def get_database_authority(self) -> DatabaseAuthority:
        """
        Explicitly resolves database authority with fail-closed safety semantics.
        
        Guarantees:
        1. Default is MONGODB_PRIMARY (active production runtime default).
        2. Production environment strictly rejects POSTGRES_PRIMARY unless
           ALLOW_PRODUCTION_POSTGRES_CUTOVER == 'authorized'.
        3. In dev/test, POSTGRES_PRIMARY is respected only if explicitly enabled
           and not in EMERGENCY_ROLLBACK mode.
        4. Any ambiguous or invalid configuration fails closed to MONGODB_PRIMARY.
        """
        if self._mode == CutoverMode.EMERGENCY_ROLLBACK:
            return DatabaseAuthority.MONGODB_PRIMARY

        env = os.getenv("ENVIRONMENT", os.getenv("ENV", "development")).lower()
        is_production = env in ("production", "prod", "live")

        if self._postgres_authoritative:
            if is_production:
                prod_override = os.getenv("ALLOW_PRODUCTION_POSTGRES_CUTOVER", "").strip()
                if prod_override != "authorized":
                    logger.critical(
                        "[CutoverManager] BLOCKED: POSTGRES_AUTHORITATIVE is enabled in production without "
                        "ALLOW_PRODUCTION_POSTGRES_CUTOVER='authorized'. Failing closed to MONGODB_PRIMARY."
                    )
                    return DatabaseAuthority.MONGODB_PRIMARY
            return DatabaseAuthority.POSTGRES_PRIMARY

        return DatabaseAuthority.MONGODB_PRIMARY

    @property
    def current_mode(self) -> CutoverMode:
        return self._mode

    @property
    def is_read_pg_primary(self) -> bool:
        return self._read_pg_primary

    @property
    def is_postgres_authoritative(self) -> bool:
        return self.get_database_authority() == DatabaseAuthority.POSTGRES_PRIMARY

    @property
    def is_mongodb_primary(self) -> bool:
        return self.get_database_authority() == DatabaseAuthority.MONGODB_PRIMARY

    @property
    def is_dual_write_enabled(self) -> bool:
        return self._dual_write_enabled

    def enable_dry_run_cutover(self) -> Dict[str, Any]:
        """
        Activates DRY_RUN_READ_POSTGRES:
        - Reads attempt PostgreSQL first.
        - Unmatched or failed queries instantly fallback to MongoDB.
        - Writes continue dual-writing to both databases.
        """
        self._mode = CutoverMode.DRY_RUN_READ_POSTGRES
        self._read_pg_primary = True
        logger.info("[CutoverManager] State changed to DRY_RUN_READ_POSTGRES. Dual-read active.")
        return self.get_status()

    def enable_full_cutover(self) -> Dict[str, Any]:
        """
        Promotes PostgreSQL to authoritative primary datastore.
        Requires prior verified reconciliation with zero discrepancies.
        """
        self._mode = CutoverMode.POSTGRES_AUTHORITATIVE
        self._read_pg_primary = True
        self._postgres_authoritative = True
        logger.info("[CutoverManager] State changed to POSTGRES_AUTHORITATIVE. PostgreSQL is primary.")
        return self.get_status()

    def trigger_emergency_rollback(self, reason: str = "Unspecified") -> Dict[str, Any]:
        """
        Instantaneous kill switch:
        - Reverts all read/write routing to MongoDB primary immediately.
        - Disables PostgreSQL authoritative status.
        - Preserves all MongoDB data with zero loss.
        """
        self._mode = CutoverMode.EMERGENCY_ROLLBACK
        self._read_pg_primary = False
        self._postgres_authoritative = False
        self.rollback_events += 1
        logger.critical(f"[CutoverManager] EMERGENCY ROLLBACK TRIGGERED: {reason}. All traffic returned to MongoDB.")
        return self.get_status()

    def record_pg_hit(self):
        self.reads_postgres_hits += 1

    def record_mongo_fallback(self):
        self.reads_mongo_fallbacks += 1

    def get_status(self) -> Dict[str, Any]:
        return {
            "mode": self._mode.value,
            "read_from_postgres_primary": self._read_pg_primary,
            "postgres_authoritative": self._postgres_authoritative,
            "dual_write_enabled": self._dual_write_enabled,
            "telemetry": {
                "reads_postgres_hits": self.reads_postgres_hits,
                "reads_mongo_fallbacks": self.reads_mongo_fallbacks,
                "rollback_events": self.rollback_events
            }
        }


# Global singleton controller
cutover_manager = CutoverManager()
