# 01 — Repository Inventory & Technology Stack Assessment

**Platform**: NIVARA (Mental Health Teleconsultation, Clinical Management & Emotional Wellness Ecosystem)  
**Repository Root**: `D:\mha\mha\`  
**Auditor**: Independent Principal Systems & Security Auditor  
**Date**: November 2026  
**Audit Scope**: Read-Only Architecture, Security, Functional, Clinical & Operational Audit  

---

## 1. Executive Summary of Repositories

The NIVARA codebase is a multi-tier, multi-platform monorepo consisting of **5 distinct sub-projects** plus supporting infrastructure scripts, test harnesses, and experimental migration branches:

| Sub-Project Directory | Architecture / Framework | Primary Purpose | Primary Languages | Target Environment |
| :--- | :--- | :--- | :--- | :--- |
| `mental_health_backend/` | FastAPI 0.116.1, Uvicorn 0.35.0, Motor 3.5.1, Redis 5.x, Socket.IO 5.13 | Core REST API, real-time messaging, ZegoCloud signaling, wallet ledger & AI services | Python 3.11 | Containerized (Docker) / Render Cloud |
| `mental_health_flutter/` | Flutter 3.x, Dart 3.11.x, Riverpod 2.5.1, Zego UIKit 4.4.3 | Cross-platform mobile app for Patients and Healthcare Providers | Dart | Android, iOS, Web |
| `mental_health_admin/` | React 19.2.6, Vite 8.0.12, Tailwind CSS 3.4.19, TanStack Query 5.101 | Comprehensive operational dashboard, clinical safety center, and Founder OS | JavaScript / JSX | Single Page Web App (SPA) |
| `mental_health_founder_app/`| Flutter 3.x, Dart 3.11.x, Material 3 | Executive mobile dashboard for high-level business health & MRR tracking | Dart | Mobile (Android / iOS) |
| `nivara_web/` | Next.js 16.2.9 (App Router), React 19.2.4, Tailwind CSS v4, Three.js 0.185 | Public brand marketing portal, interactive 3D wellness zone, and self-care tools | TypeScript / TSX | Vercel / Node.js Server |

---

## 2. Sub-Project Inventory & Detailed Analysis

### 2.1. `mental_health_backend/`

* **Framework & Runtime**: Python 3.11.9, FastAPI 0.116.1, Starlette 0.47.2, Uvicorn 0.35.0.
* **Entry Point**: `app/main.py` (referenced by `run.py` and `Dockerfile`).
* **Database Driver**: `motor==3.5.1` (async MongoDB driver) connecting to MongoDB Atlas / Local MongoDB, `pymongo==4.8.0`.
* **Caching & Real-Time Coordination**: `redis==5.x` client via `app/database/redis_client.py`.
* **Real-time Protocol**: `python-socketio==5.13.0`, `python-engineio==4.12.2`, mounted at `/socket.io`.
* **WebRTC / Telehealth Audio-Video**: ZegoCloud Server Integration (`ZEGO_APP_ID=425094433`, `zego_socket.py`, `zego_utils.py`).
* **Cryptographic & Token Engine**: `authlib==1.6.1` (JWE compact serialization `A256CBC-HS512`), `python-jose==3.5.0`, `passlib[bcrypt]==1.7.4`, `cryptography==45.0.6`.
* **Rate Limiting & Protection**: `slowapi==0.1.9` (Redis-backed sliding window limiter).
* **Payment Gateway**: `razorpay` Python SDK for order creation and HMAC-SHA256 signature verification.
* **Telemetry & Error Reporting**: `sentry_sdk` (configured in `main.py`).
* **Routing Scale**: 50+ registered APIRouter instances mounted in `main.py`.

#### Dependency Manifest (`requirements.txt` summary):
```txt
fastapi==0.116.1
uvicorn==0.35.0
motor==3.5.1
pymongo==4.8.0
redis==5.x
python-socketio==5.13.0
pydantic==2.11.7
authlib==1.6.1
python-jose==3.5.0
passlib==1.7.4
bcrypt==3.2.0
slowapi==0.1.9
sentry-sdk
openai==1.101.0
httpx==0.28.1
aiohttp==3.12.15
razorpay
```

---

### 2.2. `mental_health_flutter/`

* **Framework & Runtime**: Flutter SDK >=3.0.0 <4.0.0, Dart 3.11.5.
* **Entry Point**: `lib/main.dart` with Sentry initialization and Riverpod `ProviderScope`.
* **State Management**: `flutter_riverpod: ^2.5.1` alongside legacy `provider: ^6.1.5` and `get: ^4.6.6` (architectural fragmentation noted).
* **Networking & HTTP**: `dio: ^5.4.0` with interceptors in `core/network/api_client.dart` and `http: ^1.1.2`.
* **Real-time WebSockets**: `socket_io_client: ^3.1.3` handled via `core/socket/socket_manager.dart`.
* **Calling & Video**: `zego_uikit_prebuilt_call: ^4.4.3`, `zego_uikit_signaling_plugin: ^2.6.8`.
* **FinTech & Payments**: `razorpay_flutter: ^1.4.5`.
* **Secure Storage**: `flutter_secure_storage: ^10.0.0`, `shared_preferences: ^2.2.2`.
* **UI/UX & Graphics**: `google_fonts: ^6.1.0`, `lottie: ^3.3.2`, `shimmer: ^3.0.0`, `flutter_animate: ^4.5.2`, `fl_chart: ^1.1.1`.
* **TTS & Audio**: `flutter_tts: ^4.2.5`, `audioplayers: ^6.7.1`.

---

### 2.3. `mental_health_admin/`

* **Framework & Runtime**: React 19.2.6, Vite 8.0.12, Node.js v24.14.1.
* **Entry Point**: `src/main.jsx` and `src/App.jsx`.
* **Routing**: `react-router-dom: ^7.18.0`.
* **Data Fetching & Cache**: `@tanstack/react-query: ^5.101.0`.
* **UI & Styling**: `tailwindcss: ^3.4.19`, `lucide-react: ^1.21.0`, `@heroicons/react: ^2.2.0`, `clsx`, `tailwind-merge`.
* **Data Visualization**: `echarts: ^6.1.0`, `echarts-for-react: ^3.0.6`, `recharts: ^3.8.1`.
* **Real-time Client**: `socket.io-client: ^4.8.3`.
* **Build Artifact**: Static production bundle generated in `dist/` (single monolithic JS chunk of 2,151 kB).

---

### 2.4. `mental_health_founder_app/`

* **Framework & Runtime**: Flutter 3.x, Dart 3.11.x.
* **Entry Point**: `lib/main.dart` -> `lib/screens/dashboard_screen.dart`.
* **State Management**: Local StatefulWidget state (`setState`).
* **HTTP Client**: Standard `package:http/http.dart`.
* **Purpose**: Single-screen executive dashboard fetching real-time business health score and 30-day revenue projections from `/api/admin/ai/business-health`.

---

### 2.5. `nivara_web/`

* **Framework & Runtime**: Next.js 16.2.9 (App Router), React 19.2.4, TypeScript 5.
* **Entry Point**: `src/app/layout.tsx` -> `src/app/page.tsx`.
* **Styling**: Tailwind CSS v4 (`@tailwindcss/postcss: ^4`).
* **3D Visuals & Animation**: `three: ^0.185.0`, `@react-three/fiber: ^9.6.1`, `@react-three/drei: ^10.7.7`, `gsap: ^3.15.0`, `framer-motion: ^12.42.0`, `lenis: ^1.3.25`.
* **Form & Validation**: `react-hook-form: ^7.80.0`, `zod: ^4.4.3`.
* **Data Source**: Purely client-side mock data located in `src/lib/data.ts`.

---

## 3. Root-Level Supporting Files & Test Inventory

1. `test_groq.py`: Standalone script testing the Groq API endpoint (`https://api.groq.com/openai/v1/chat/completions`) using model `llama-3.3-70b-versatile`.
2. `mental_health_backend/tests/test_payment_hardening.py`: Pytest suite verifying payment signature rejection, amount mismatch, duplicate callbacks, duplicate refunds, and transaction rollbacks.
3. `mental_health_backend/test_chat_canonical_flow.py`: Standalone verification suite for canonical chat message serialization, timestamp enforcement, and delivery/read receipts.
4. `mental_health_backend/test_wallet_reverse_timer.py`: Standalone script validating Astrotalk-style per-minute reverse billing timer calculations.
5. `mental_health_backend/MIGRATION_COMPLETE_SUMMARY.txt`: Artifact detailing an experimental/stalled migration from MongoDB to SQLite using SQLAlchemy.
6. `mental_health_backend/Dockerfile` & `docker-compose.yml`: Container definitions for backend and local Redis.
7. `mental_health_backend/render.yaml`: Infrastructure-as-code definition for Render Cloud deployment.
