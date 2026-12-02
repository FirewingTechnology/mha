# 07 — Security, Cryptography & Privacy Regulatory Audit

**Ecosystem**: NIVARA Platform  
**Auditor**: Independent Principal Systems & Security Auditor  
**Date**: November 2026  

---

## 1. Threat Model & Healthcare Data Classification

As a teleconsultation and emotional health platform operating in India and globally, NIVARA processes highly sensitive data tiers:

| Data Classification Tier | Artifacts & Fields | Applicable Regulations |
| :--- | :--- | :--- |
| **Protected Health Information (PHI)** | Clinical session notes, psychiatric diagnoses, digital prescriptions, self-harm crisis logs, depression assessment scores. | HIPAA (US), Telemedicine Practice Guidelines 2020 (India), DISHA. |
| **Personally Identifiable Information (PII)**| Full legal names, dates of birth, mobile numbers, email addresses, government medical registration licenses. | Digital Personal Data Protection Act (DPDP Act 2023, India), GDPR (EU). |
| **Financial & Transaction Data** | Bank account aliases, wallet transaction history, Razorpay payment and refund IDs. | RBI Payment Aggregator Guidelines, PCI-DSS compliance. |

---

## 2. Secrets Management & Environment Security

### 2.1. Predictable Encryption Keys in Committed Configuration
- **Location**: `mental_health_backend/.env`, lines 8–11.
- **Finding**:
  `JWE_SECRET_KEY` and `FERNET_SECRET` are base64-encoded strings that decode directly to predictable, repetitive sequences:
  - `JWE_SECRET_KEY` decodes to: `0123456789012345678901234567890123456789012345678901234567890123` (64 bytes).
  - `FERNET_SECRET` decodes to: `01234567890123456789012345678901` (32 bytes).
  - `SECRET_KEY`: `nivara-jwt-production-auth-secret-key-2026`.
  - `SESSION_SECRET`: `nivara-session-secret-key-2026-production-hardened`.
- **Severity**: **CRITICAL (CVSS 9.8)**.
- **Impact**: Any attacker with read access to the repository or possessing knowledge of these demo defaults can decrypt JWE access tokens, forge arbitrary authenticated patient or administrator tokens, and hijack any clinical or administrative account without credentials.

### 2.2. Committed Third-Party API Key
- **Location**: `test_groq.py`, line 15 and `mental_health_backend/.env`, line 20.
- **Finding**: Active Groq API key (`gsk_...`) is hardcoded in plaintext in a root test script and in the backend `.env`.
- **Severity**: **HIGH (CVSS 7.5)**.
- **Impact**: Unauthorized consumption of LLM credits, potential quota exhaustion leading to denial of service for the AI Companion and Self-Talk features.

---

## 3. Cryptographic Controls & Token Lifecycle

- **Encryption Standard**: JWE with `dir` algorithm and `A256CBC-HS512` encryption (`authlib`). This provides authenticated encryption with associated data (AEAD), ensuring both confidentiality and ciphertext integrity.
- **Token Expiry**:
  - Access Token: 15 minutes (Good security posture; minimizes exposure window).
  - Refresh Token: 30 days, verified against database `refreshToken` field for revocation.
- **Password Storage**: Passlib Bcrypt with cost factor 12. Password inputs are truncated to 72 bytes to prevent resource-exhaustion DoS attacks against bcrypt.

---

## 4. Network Security, CORS & Rate Limiting

- **CORS Configuration**: [app/main.py](file:///d:/mha/mha/mental_health_backend/app/main.py) reads `ALLOWED_ORIGINS` from environment. In production mode, wildcard origins (`*`) are disallowed; credentials are explicitly allowed only for designated frontend origins.
- **Rate Limiting**: Configured using SlowAPI backed by Redis:
  - Login endpoint (`/api/login`): 10 requests / minute.
  - Registration endpoint (`/api/register`): 5 requests / minute.
  - Self-Talk AI endpoint (`/api/self-talk`): 10 requests / minute.
- **Security Headers**: Basic CORS headers are emitted, but strict production response headers (`Strict-Transport-Security`, `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Content-Security-Policy`) are not explicitly configured in a custom security middleware.

---

## 5. Input Validation & Injection Risks

- **NoSQL Injection**:
  FastAPI and Pydantic v2 validate request payloads before they reach MongoDB queries. In route handlers, user-supplied IDs (e.g., `userId`, `expertId`) are wrapped in `ObjectId.is_valid()` checks and explicit dictionary queries, avoiding raw unescaped JSON injection into Motor queries.
- **File Upload Security**:
  Profile photo uploads in `app/services/register_routes.py` and `app/utils/constants.py` stream directly to Cloudinary. However, strict MIME-type and magic-byte header validation is missing on the backend prior to passing the buffer to the uploader.

---

## 6. Privacy & Healthcare Regulatory Compliance

### 6.1. Telemedicine Practice Guidelines (India 2020)
- **Mandatory Patient Identification**: The system captures name, age, gender, contact number, and confirms consent prior to consultation.
- **Registered Medical Practitioner (RMP) Verification**:
  - Psychiatrists must record a valid State Medical Council / National Medical Commission (NMC) registration number (`licenseNumber`).
  - Prescriptions generated via `app/services/prescription_routes.py` include doctor details, patient name, and prescription date.
  - *Gap*: Digital signature verification (Class 3 PKI or Aadhaar e-Sign) on PDF prescriptions is not yet implemented.

### 6.2. Digital Personal Data Protection Act (DPDP 2023, India)
- **Consent Architecture**: The registration form captures `termsAccepted: bool`. However, explicit granular consent mechanisms for health data processing and automated AI emotional analysis are absent.
- **Right to Erasure / Deletion**: An account deletion route exists in `app/services/user_routes.py`, but data cascading across historical consultation transcripts, billing ledgers, and audit logs must be formally bounded to comply with statutory medical record retention rules (minimum 3 years under Indian medical council regulations).

---

## 7. Security Vulnerability Register

| ID | Vulnerability | Severity | Location | Realistic Threat Scenario | Remediation |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **SEC-01** | Predictable JWE and Fernet Secrets | **CRITICAL** | `backend/.env:8-11` | Attacker generates valid JWE tokens and bypasses all auth. | Generate cryptographically random 64-byte tokens (`openssl rand -base64 64`). Remove `.env` from repo. |
| **SEC-02** | Hardcoded Plaintext Groq API Key | **HIGH** | `test_groq.py:15` | Third-party extracts key, exhausts API quota. | Revoke key immediately in Groq console; load solely via environment variables. |
| **SEC-03** | Broken Alerting Engine (`alert_manager.py`) | **HIGH** | `app/utils/alert_manager.py:36-47` | Critical security alerts (payment fraud, login brute force) drop silently. | Add missing `await` keywords to all async Redis method calls. |
| **SEC-04** | Missing File MIME Validation | **MEDIUM** | `register_routes.py:57` | Malicious non-image files uploaded to storage. | Add `python-magic` buffer inspection to verify image byte signatures. |
| **SEC-05** | Missing Strict Security Headers | **MEDIUM** | `app/main.py:127` | Clickjacking or MIME-sniffing attacks. | Mount Starlette security middleware adding HSTS, CSP, and X-Frame-Options. |
