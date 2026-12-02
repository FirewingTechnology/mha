# NIVARA — PHASE DB-3: PRE-IMPLEMENTATION ARCHITECTURE REVIEW
**Platform:** NIVARA Mental Health & Teleconsultation Ecosystem  
**Repository Root:** `D:\mha\mha\`  
**Backend:** `mental_health_backend/`  
**Target:** Dual-Write & ETL Pipeline: Identity & Professionals  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Principal Systems Architect, Database Migration Lead, and DevSecOps Engineer  
**Status:** APPROVED FOR IMPLEMENTATION  

---

## 1. Executive Summary

Phase DB-3 advances NIVARA from the completed PostgreSQL foundation (Phase DB-2) to active **Dual-Write and ETL Synchronization** for User Identity and Clinical Professional domains.

In alignment with the DB-1 Blueprint (`DB_1_MIGRATION_ROADMAP.md` and `DB_1_FINAL_ARCHITECTURE_DECISION.md`), Phase DB-3 establishes:
1. **Domain B Relational Models**:
   - `professionals`: Provider credentials, clinical qualifications, licensing, clinical quarantine (`is_approved=False`), and live availability status.
   - `professional_rates`: Consultation rates in integer paise (`chat_rate_per_min_paise`, `voice_rate_per_min_paise`, `video_rate_per_min_paise`, `slot_appointment_fee_paise`).
   - `professional_verifications`: Provider credentials verification documents and audit trails.
2. **Alembic Schema Migration**:
   - `0002_professionals_and_clinical_governance.py` establishing Domain B tables, foreign keys, check constraints, and indexes.
3. **Dual-Write Synchronizer**:
   - Fault-tolerant, non-blocking mirror synchronizer ensuring that all user and professional registrations/updates occurring in MongoDB are shadowed into PostgreSQL without degrading user response times or breaking MongoDB transactions upon transient PostgreSQL failures.
4. **Anti-Corruption Adapter Layer (ACL)**:
   - DTO compatibility serializers guaranteeing 100% backward compatibility for existing frontend clients (Flutter Patient/Doctor apps, React Admin, Flutter Founder App, Next.js Web).
5. **Historical ETL & Parity Pipeline**:
   - Idempotent migration script extracting legacy MongoDB documents (`patient_collection`, `psychiatrist_collection`, `counselor_collection`, etc.), transforming them with UUIDs and `legacy_mongo_id` mapping, and verifying record parity.

---

## 2. Invariant Rules & Guardrails for DB-3

1. **MongoDB Remains Authoritative**:  
   During Phase DB-3, MongoDB remains the authoritative source of truth. PostgreSQL receives shadow dual-writes and historical ETL data.
2. **Graceful Fault Tolerance**:  
   A failure in PostgreSQL dual-write logging MUST NEVER cause an HTTP 500 error on user-facing endpoints. The MongoDB transaction must succeed, and the shadow failure must be logged as a warning for asynchronous reconciliation.
3. **Zero Floating-Point Financial Math**:  
   All consultation rates in `professional_rates` must be persisted strictly as integer paise (`BIGINT`), with `CHECK (rate >= 0)` constraints.
4. **Strict Clinical Quarantine**:  
   All newly provisioned professional records in PostgreSQL must default to `is_approved = FALSE` and `approval_status = 'PENDING'` until explicitly verified by an administrative action.
5. **Preservation of Existing Frontend Schemas**:  
   The ACL must emit response dictionaries with `_id`, `id`, `userId`, `doctorId`, `patientId`, `counselorId`, and camelCase fields matching the existing contracts.

---

## 3. MongoDB Collection to PostgreSQL Schema Mapping

| MongoDB Source Collection | Primary Role | PostgreSQL Target Tables | Key Mapping Strategy |
|---|---|---|---|
| `patient_collection` | `patient` / `user` | `users`, `user_profiles`, `user_roles`, `wallets` | `_id` -> `legacy_mongo_id`<br>`patientId` -> `custom_id`<br>`dob` -> `user_profiles.date_of_birth` |
| `psychiatrist_collection` | `psychiatrist` / `doctor` | `users`, `user_profiles`, `professionals`, `professional_rates` | `_id` -> `legacy_mongo_id`<br>`doctorId` -> `custom_id`<br>`chatRatePerMin` -> `chat_rate_per_min_paise` |
| `counselor_collection` | `counselor` | `users`, `user_profiles`, `professionals`, `professional_rates` | `_id` -> `legacy_mongo_id`<br>`counselorId` -> `custom_id` |
| `mentor_collection` | `mentor` | `users`, `user_profiles`, `professionals`, `professional_rates` | `_id` -> `legacy_mongo_id`<br>`mentorId` -> `custom_id` |
| `business_coach_collection` | `business_coach` | `users`, `user_profiles`, `professionals`, `professional_rates` | `_id` -> `legacy_mongo_id`<br>`coachId` -> `custom_id` |
| `buddy_collection` | `buddy` | `users`, `user_profiles`, `professionals`, `professional_rates` | `_id` -> `legacy_mongo_id`<br>`buddyId` -> `custom_id` |
| `admin_collection` | `admin` | `users`, `user_profiles`, `user_roles` | `_id` -> `legacy_mongo_id`<br>`userId` -> `custom_id` |

---

## 4. Implementation Plan

1. **Model Layer**: Implement `professionals.py`, `professional_rates.py`, and `professional_verifications.py` in `app/db/postgres/models/`.
2. **Schema Migration**: Author Alembic migration `0002_professionals_and_clinical_governance.py`.
3. **Repository Layer**: Implement `ProfessionalRepository` in `app/db/postgres/repositories/professional_repository.py`.
4. **ACL & Serializer Layer**: Implement `app/db/adapters/serializer.py` with bidirectional format adapters.
5. **Dual-Write Synchronization Engine**: Implement `app/db/dual_write/sync_manager.py`.
6. **ETL & Parity Verification Script**: Implement `app/db/etl/mongo_to_postgres.py`.
7. **Test Suite**: Author `tests/test_postgres_dual_write.py` and run full regression suites.
8. **Documentation**: Generate complete Phase DB-3 audit and verification reports in `NIVARA_PRODUCTION_AUDIT/`.
