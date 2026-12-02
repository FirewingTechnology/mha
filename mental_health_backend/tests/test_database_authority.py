"""
tests/test_database_authority.py — DB-7.2 Database Authority Resolution Suite
=============================================================================
Validates:
1. Default authority is MONGODB_PRIMARY (active production runtime default).
2. Fail-closed behavior: ambiguous, rollback, or invalid configs resolve to MONGODB_PRIMARY.
3. Production cutover guard: POSTGRES_AUTHORITATIVE in production is BLOCKED without explicit override.
4. Test environment allows isolated POSTGRES_PRIMARY testing.
"""

import os
import pytest
from app.db.cutover.cutover_manager import CutoverManager, CutoverMode, DatabaseAuthority


def test_default_authority_is_mongodb():
    """Verify that a fresh CutoverManager defaults strictly to MONGODB_PRIMARY."""
    manager = CutoverManager()
    assert manager.get_database_authority() == DatabaseAuthority.MONGODB_PRIMARY
    assert manager.is_mongodb_primary is True
    assert manager.is_postgres_authoritative is False


def test_emergency_rollback_forces_mongodb_primary():
    """Verify that triggering emergency rollback immediately reverts authority to MONGODB_PRIMARY."""
    manager = CutoverManager()
    manager._postgres_authoritative = True
    assert manager.get_database_authority() == DatabaseAuthority.POSTGRES_PRIMARY

    manager.trigger_emergency_rollback(reason="Test drill")
    assert manager.get_database_authority() == DatabaseAuthority.MONGODB_PRIMARY
    assert manager.is_postgres_authoritative is False
    assert manager.is_mongodb_primary is True


def test_production_guard_blocks_postgres_cutover_without_override(monkeypatch):
    """Verify that in production, POSTGRES_AUTHORITATIVE fails closed to MONGODB_PRIMARY without explicit override."""
    monkeypatch.setenv("ENVIRONMENT", "production")
    monkeypatch.delenv("ALLOW_PRODUCTION_POSTGRES_CUTOVER", raising=False)

    manager = CutoverManager()
    manager._postgres_authoritative = True

    # Fails closed because override flag is missing
    assert manager.get_database_authority() == DatabaseAuthority.MONGODB_PRIMARY
    assert manager.is_postgres_authoritative is False


def test_production_guard_allows_postgres_with_explicit_authorization(monkeypatch):
    """Verify that in production, POSTGRES_AUTHORITATIVE is only allowed with exact 'authorized' token."""
    monkeypatch.setenv("ENVIRONMENT", "production")
    monkeypatch.setenv("ALLOW_PRODUCTION_POSTGRES_CUTOVER", "authorized")

    manager = CutoverManager()
    manager._postgres_authoritative = True

    assert manager.get_database_authority() == DatabaseAuthority.POSTGRES_PRIMARY
    assert manager.is_postgres_authoritative is True


def test_dev_environment_permits_isolated_postgres_testing(monkeypatch):
    """Verify that dev/test environments allow testing PostgreSQL-authoritative mode in isolation."""
    monkeypatch.setenv("ENVIRONMENT", "test")

    manager = CutoverManager()
    manager._postgres_authoritative = True

    assert manager.get_database_authority() == DatabaseAuthority.POSTGRES_PRIMARY
    assert manager.is_postgres_authoritative is True
