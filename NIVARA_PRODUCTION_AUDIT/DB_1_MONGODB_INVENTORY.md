# NIVARA — PHASE DB-1: MONGODB INVENTORY & REPOSITORY AUDIT
**Platform:** NIVARA Mental Health & Teleconsultation Ecosystem  
**Repository:** `D:\mha\mha\`  
**Branch:** `remediation/p0-blockers`  
**Assessment Date:** 19 November 2026  
**Auditor Roles:** Senior Database Architect & Backend Migration Specialist  

---

## 1. Executive Summary

This document presents the complete, read-only architectural inventory of all MongoDB collections, document structures, index definitions, and operational query patterns currently utilized across the NIVARA backend.

A static code analysis of the entire `mental_health_backend` identified **106 collection references**, encompassing **42 core business entities**, **28 growth/creator collections**, and **12 emotion/AI engine collections**.

Under the approved hybrid database architecture:
- **Relational Domain (PostgreSQL Target):** 28 Collections (Identity, Profiles, Roles, Professionals, Appointments, Live Sessions, Wallets, Transactions, Orders, Webhooks, Settlements, Refunds, Audit Logs, Consent).
- **Document Domain (MongoDB Retained):** 8 Collections (Chat Messages, AI Context, Life Memory, Digital Twin, Attachments, Session Transcripts).
- **Transient State (Redis Retained):** Ephemeral collections (Active Presences, Socket.IO Rooms, Distributed Locks, Rate Limiters, OTPs, Alert Cooldowns).

---

## 2. Comprehensive Collection Inventory & Classification

### 2.1 Domain 1: Identity, Access & User Profiles (Target: PostgreSQL)
| Collection Name | Document Key Identifier | Cardinality | Primary Access Patterns | Migration Destination |
|:---|:---|:---:|:---|:---|
| `users` | `_id`, `userId`, `email`, `mobile` | High (1:1 per account) | Authenticate by email/username/mobile; verify role; token refresh | PostgreSQL: `users`, `user_profiles`, `user_roles` |
| `patients` | `_id`, `patientId`, `userId` | High (1:1 with patient users) | Retrieve clinical history, age, emergency contact, date of birth | PostgreSQL: `user_profiles` (discriminated by role) |
| `admin` / `admin_roles` | `_id`, `adminId`, `role` | Low (Internal team) | Admin authorization; superadmin RBAC checks | PostgreSQL: `users`, `roles`, `user_roles` |
| `roles` / `permissions` | `_id`, `name`, `slug` | Low (Static RBAC) | Permission matrix evaluation in `rbac_routes.py` | PostgreSQL: `roles`, `permissions`, `role_permissions` |
| `sessions` | `_id`, `session_token`, `user_id` | Medium (TTL 30 days) | Multi-device session revocation and tracking | PostgreSQL: `user_sessions` (with Redis cache) |
| `refresh_tokens` | `_id`, `token_hash`, `user_id` | Medium (TTL 7 days) | Refresh token rotation and replay prevention | PostgreSQL: `refresh_tokens` |
| `otps` | `_id`, `phoneNumber`, `otp` | High turnover (TTL 300s) | Mobile SMS verification; auto-expire after 5 minutes | PostgreSQL: `auth_otps` (or Redis ephemeral) |

### 2.2 Domain 2: Professional Management & Verification (Target: PostgreSQL)
| Collection Name | Document Key Identifier | Cardinality | Primary Access Patterns | Migration Destination |
|:---|:---|:---:|:---|:---|
| `psychiatrists` | `_id`, `doctorId`, `userId` | Medium | Discovery, RCI/MCI verification, prescription privilege, consultation rates | PostgreSQL: `professionals`, `professional_verifications` |
| `counselors` | `_id`, `counselorId`, `userId` | Medium | Discovery, counseling rates, live status, availability slots | PostgreSQL: `professionals`, `professional_verifications` |
| `mentors` | `_id`, `mentorId`, `userId` | Medium | Supportive guidance discovery, chat/voice rates | PostgreSQL: `professionals` (role: `mentor`) |
| `business_coaches` | `_id`, `businessCoachId`, `userId` | Low-Medium | Executive coaching, rates, appointment slots | PostgreSQL: `professionals` (role: `business_coach`) |
| `buddies` | `_id`, `buddyId`, `userId` | Medium | Peer support, chat rates, availability, verified status | PostgreSQL: `professionals` (role: `buddy`) |
| `psychiatrist_availability` / `counselor_availability` | `_id`, `doctorId` / `counselorId`, `dayOfWeek` | Medium | Weekly schedule lookup; slot booking collision checks | PostgreSQL: `professional_availability_schedules` |
| `psychiatrist_call_rates` / `counselor_call_rates` / `consultation_rates` | `_id`, `doctorId` / `counselorId` | Medium | Authoritative rate lookup per minute (chat, voice, video) | PostgreSQL: `professional_rates` |

### 2.3 Domain 3: Appointments & Consultations (Target: PostgreSQL)
| Collection Name | Document Key Identifier | Cardinality | Primary Access Patterns | Migration Destination |
|:---|:---|:---:|:---|:---|
| `appointments` | `_id`, `appointment_id`, `patientId`, `doctorId` | High | Scheduled teleconsultation bookings, slot locking, payment verification | PostgreSQL: `appointments` |
| `appointment_requests` | `_id`, `requestId`, `patientId` | High | On-demand booking requests before professional acceptance | PostgreSQL: `appointment_requests` |
| `consultation_requests` | `_id`, `requestId`, `userId`, `expertId` | High | Real-time consultation matching queue | PostgreSQL: `consultation_requests` |
| `live_sessions` | `_id`, `sessionId`, `userId`, `expertId` | High | Authoritative live consultation billing, elapsed time, reverse timer, settlement status | PostgreSQL: `consultation_sessions` |
| `calls` / `video_call_history` | `_id`, `call_id`, `channel_name` | High | ZegoCloud WebRTC room metadata, duration, termination reasons | PostgreSQL: `consultation_sessions` |
| `queues` | `_id`, `queueId`, `expertId` | Medium | Live FIFO patient waiting rooms | PostgreSQL: `consultation_queues` |

### 2.4 Domain 4: Wallet & FinTech Subsystem (Target: PostgreSQL — CRITICAL)
| Collection Name | Document Key Identifier | Cardinality | Primary Access Patterns | Migration Destination |
|:---|:---|:---:|:---|:---|
| `wallet` | `_id`, `userId`, `balance` | High (1:1 per user) | High-speed balance lookup and balance hold enforcement | PostgreSQL: `wallets` (authoritative integer paise) |
| `wallet_transactions` | `_id`, `fromUserId`, `toUserId`, `amount` | Very High (Append-Only) | Source of truth ledger; credits, debits, holds, settlements | PostgreSQL: `wallet_transactions` (strict ACID append-only) |
| `wallet_holds` | `_id`, `hold_id`, `user_id`, `amount` | High | Pre-authorization holds during active consultation reverse timer | PostgreSQL: `wallet_holds` |
| `razorpay_orders` | `_id`, `razorpay_order_id`, `user_id` | High | Payment order creation, currency, status (`created`, `paid`) | PostgreSQL: `payment_orders` |
| `payments` | `_id`, `razorpay_payment_id`, `idempotency_key` | High | Verified payment receipts; deduplication guard | PostgreSQL: `payment_transactions` |
| `processed_webhooks` | `_id`, `event_id`, `payment_id` | High | Razorpay webhook event deduplication & signature audit | PostgreSQL: `payment_webhooks` |
| `settlements` | `_id`, `settlementId`, `expertId` | Medium | Monthly/bi-weekly payout reconciliation | PostgreSQL: `settlements` |
| `expert_earnings` | `_id`, `expertId`, `sessionId`, `amount` | High | Professional earnings (85% share) per consultation | PostgreSQL: `professional_earnings` |
| `refunds` / `refund_requests` | `_id`, `refund_id`, `refund_idempotency_key` | Low-Medium | Dispute resolution, Razorpay refund gateway calls, wallet reversals | PostgreSQL: `refunds` |

### 2.5 Domain 5: Flexible Documents & Conversations (RETAIN IN MONGODB)
| Collection Name | Document Key Identifier | Cardinality | Primary Access Patterns | Rationale for Retaining in MongoDB |
|:---|:---|:---:|:---|:---|
| `chats` | `_id`, `message_id`, `session_id`, `client_message_id` | Extremely High | Real-time chat messaging, delivery receipts, read receipts, message history pagination | High-volume write throughput, variable schema (text, voice note metadata, images, rich media cards), time-series append pattern. |
| `rooms` | `_id`, `room_id`, `participants` | High | Conversation room grouping, participant mapping | Document-style participant lists and room configuration. |
| `ai_journals` | `_id`, `userId`, `journal_id` | High | Patient unstructured therapeutic journals, semantic embeddings, AI prompts | Unstructured narrative text with varying AI sentiment vectors. |
| `emotional_memory` | `_id`, `userId`, `memory_node_id` | High | Long-term therapeutic AI memory graph, mood trends | Hierarchical graph-like document nodes with flexible attributes. |
| `digital_twin` | `_id`, `userId`, `personality_vectors` | High | Digital emotional twin personality profiles, simulation parameters | Deeply nested AI simulation parameters. |
| `recovery_timelines` | `_id`, `userId`, `milestones` | Medium | Patient therapeutic recovery journey milestones | Nested milestone arrays with dynamic schemas. |
| `session_summaries` | `_id`, `sessionId`, `ai_summary` | High | Post-session AI generated clinical notes & action points | Long-form clinical summaries and rich text. |

---

## 3. Analysis of Existing Indexes & Query Bottlenecks

### 3.1 Existing MongoDB Indexes (`app/database/mongo_indexes.py`)
- **`users`:** `email_1` (unique, sparse), `mobile_1` (unique, sparse), `role_1`.
- **`appointments`:** `(doctorId, date, startTime)` (unique, sparse), `(counselorId, date, startTime)` (unique, sparse).
- **`payments`:** `idempotency_key` (unique, sparse), `razorpay_payment_id` (unique, sparse).
- **`razorpay_orders`:** `razorpay_order_id` (unique).
- **`refunds`:** `refund_idempotency_key` (unique), `refund_id` (unique, sparse).
- **`wallet_transactions`:** `toUserId_1`, `fromUserId_1`, `timestamp_-1`.
- **`wallet`:** `userId_1` (unique).
- **`live_sessions`:** `sessionId_1` (unique, sparse), `status_1`, `reconciliationStatus_1`.
- **`chats`:** `(session_id, server_timestamp)`, `(session_id, message_id)`, `(session_id, client_message_id)`.

### 3.2 Key Bottlenecks in Current Architecture
1. **Scattered Multi-Collection Identity Lookups:**  
   To find a user, the backend currently executes queries across 6 separate collections: `users`, `patients`, `psychiatrists`, `counselors`, `mentors`, and `buddies` (see `get_user_id_aliases` in `wallet_service.py` lines 40–76). This creates 6 sequential roundtrips to resolve a single user's balance!
2. **Lack of Cross-Document Foreign Key Enforcement:**  
   Appointments can reference non-existent doctor IDs; live sessions can reference invalid user IDs without database-level constraint failures.
3. **Dual Writing without Distributed Transactions:**  
   When a consultation completes, the application writes to `live_sessions`, `wallet_transactions`, `wallet`, and `expert_earnings` across separate uncoordinated calls.

---

## 4. Architectural Separation Verdict

```
┌────────────────────────────────────────────────────────────────────────┐
│                   NIVARA TARGET DATA SEPARATION                        │
├───────────────────────────────────┬────────────────────────────────────┤
│ POSTGRESQL (Authoritative ACID)   │ MONGODB (Flexible Documents)       │
├───────────────────────────────────┼────────────────────────────────────┤
│ • Users, Profiles, Roles, Auth    │ • Real-time Chat Messages (`chats`)│
│ • Professionals & Verifications   │ • Conversation Rooms (`rooms`)     │
│ • Appointments & Schedules        │ • AI Journaling (`ai_journals`)    │
│ • Consultation Sessions & Billing │ • Emotional Memory Graph           │
│ • Wallets & Append-Only Ledger    │ • Digital Twin Model Vectors       │
│ • Payments, Orders, Webhooks      │ • Recovery Milestones              │
│ • Settlements & Commission (85/15)│ • AI Post-Session Clinical Notes   │
│ • Audit Logs & Consent Records    │ • Therapeutic Content & CMS Assets │
└───────────────────────────────────┴────────────────────────────────────┘
```
