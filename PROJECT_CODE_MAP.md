# Project Code Map - File to Purpose Reference

**Purpose:** Quick reference guide mapping actual code files to their functionality  
**Generated:** June 2, 2026  
**Based On:** Actual code examination, not documentation

---

## BACKEND - Python/FastAPI

### Core Application Structure

| File | Purpose | Status | Key Components |
|------|---------|--------|-----------------|
| `app/main.py` | FastAPI app initialization, middleware setup, router registration | ✅ Phase 1 Updated | 32 route registrations, CORS config, exception handlers |
| `run.py` | Application entry point | ✅ Working | Imports and runs `app.main` |
| `app/database/mongo.py` | MongoDB connection, collection definitions | ✅ Working | 40+ collections, async Motor driver |

### Authentication & Security

| File | Purpose | Status | Key Functions |
|------|---------|--------|-----------------|
| `app/utils/jwt_tokens.py` | JWT token generation, encryption/decryption | ✅ **Phase 1 Fixed** | `create_access_token()`, `decrypt_token()`, `create_password_reset_token()` |
| `app/utils/rate_limiter.py` | Rate limiting configuration | ✅ **Phase 1 Applied** | `limiter` object, `RATE_LIMITS` dict, error handler |
| `app/utils/constants.py` | Password hashing, Cloudinary upload | ✅ Working | `hash_password()`, `verify_password()`, `upload_profile_photo()` |
| `app/utils/auth_guard.py` | Authorization decorators & middleware | ✅ Working | `@require_auth`, `get_current_user()`, role checking |
| `app/utils/encryption.py` | Data encryption/decryption | ✅ Working | `encrypt_data()`, `decrypt_data()` |

### Error Handling & Utilities

| File | Purpose | Status | Key Components |
|------|---------|--------|-----------------|
| `app/utils/error_response.py` | Standardized error responses | ✅ Working | Exception handlers, error formatting |
| `app/utils/email_utils.py` | Email sending utilities | ✅ Working | `send_login_email()`, `send_otp_email()` |
| `app/utils/id_generator.py` | Custom ID generation | ✅ Working | `generate_custom_id()` |
| `app/utils/bson_helper.py` | MongoDB ObjectId helpers | ✅ Working | ObjectId conversion utilities |
| `app/utils/socket_utils.py` | Socket.IO helper functions | ✅ Working | Socket event utilities |

### Data Models (Pydantic Schemas)

| File | Purpose | Status | Schema Count |
|------|---------|--------|------|
| `app/models/doctor_schemas.py` | Psychiatrist/Doctor data models | ✅ Working | DoctorBase, DoctorCreate, DoctorUpdate, DoctorResponse |
| `app/models/patient_schemas.py` | Patient data models | ✅ Working | PatientBase, PatientCreate, PatientUpdate, PatientResponse |
| `app/models/counselor_schemas.py` | Counselor data models | ✅ Working | CounselorBase, CounselorCreate, CounselorUpdate |
| `app/models/login_schemas.py` | Login/auth models | ✅ Working | LoginUser, ForgotPasswordRequest, ResetPasswordRequest |
| `app/models/appointment_schemas.py` | Appointment models | ✅ Working | AppointmentCreate, AppointmentUpdate, AppointmentResponse |
| `app/models/payment_schema.py` | Payment models | ✅ Working | PaymentCreate, PaymentVerify |
| `app/models/prescription_schemas.py` | Prescription models | ✅ Working | PrescriptionCreate, PrescriptionUpdate |
| `app/models/chat_schemas.py` | Chat/message models | ✅ Working | MessageCreate, MessageResponse |
| `app/models/token_schemas.py` | JWT token models | ✅ Working | TokenData, TokenResponse |
| `app/models/buddy_schema.py` | Buddy profile models | ✅ Working | BuddyBase, BuddyCreate |
| `app/models/mentor_schema.py` | Mentor profile models | ✅ Working | MentorBase, MentorCreate |
| `app/models/business_coach_schema.py` | Business coach models | ✅ Working | CoachBase, CoachCreate |
| `app/models/todo_schema.py` | TODO item models | ✅ Working | TodoCreate, TodoUpdate, TodoResponse |
| `app/models/enum.py` | Enumeration types | ✅ Working | RoleEnum, GenderEnum, AppointmentStatusEnum |

### API Routes (Service Layer)

#### Authentication & User Management

| File | Purpose | Endpoints | Status |
|------|---------|-----------|--------|
| `app/services/register_routes.py` | User registration | POST /register | ✅ Rate limited |
| `app/services/login_routes.py` | User login | POST /login | ✅ **Phase 1**: Removed debug logs, rate limited |
| `app/services/auth_routes.py` | Auth operations | Multiple auth endpoints | ✅ Working |
| `app/services/reset_password_user.py` | Password reset | POST /forgot_password, /reset | ✅ **Phase 1**: 1 hour expiry fixed |
| `app/services/doctor_routes.py` | Psychiatrist CRUD | GET /doctors, POST /create-doctor, etc. | ✅ Working (has N+1 issue) |
| `app/services/patient_route.py` | Patient CRUD | GET /patients, POST /patients | ✅ Working |
| `app/services/counselor_routes.py` | Counselor CRUD | GET /counselors, POST /counselors | ✅ Working |
| `app/services/user_routes.py` | User operations | GET /users, PUT /user/update | ✅ Working |
| `app/services/admin_update_route.py` | Admin user management | POST /admin/update | ✅ Working |

#### Appointments & Scheduling

| File | Purpose | Endpoints | Status |
|------|---------|-----------|--------|
| `app/services/appointment_routes.py` | Appointment booking/management | POST /appointments, GET /listappointments | ⚠️ N+1 query issue |
| `app/services/appointment_request_routes.py` | Appointment requests | POST /appointment_requests | ✅ Working |
| `app/services/doctor_availability_routes.py` | Doctor availability slots | POST /availability, GET /availability | ✅ **Phase 1**: Import fixed |
| `app/services/counselor_availability_routes.py` | Counselor availability | POST /availability, GET /availability | ✅ **Phase 1**: Import corrected |

#### Communication & Real-time

| File | Purpose | Type | Status |
|------|---------|------|--------|
| `app/services/chat_routes.py` | WebSocket chat implementation | WebSocket | ✅ **Phase 1**: Debug endpoints removed, logs cleaned |
| `app/services/socket_server.py` | Socket.IO server setup | WebSocket | ✅ **Phase 1**: CORS fixed |
| `app/services/call_routes.py` | Call management | API | ✅ Working |
| `app/services/call_meet_routes.py` | Google Meet integration | API | ✅ Working |
| `app/services/googlemeet_routes.py` | Google Meet routes | API | ✅ Working |

#### Medical & Prescriptions

| File | Purpose | Endpoints | Status |
|------|---------|-----------|--------|
| `app/services/prescription_routes.py` | Prescription CRUD | POST /prescriptions, GET /prescriptions | ✅ Working |
| `app/services/medicine_route.py` | Medicine management | GET /medicines, POST /medicines | ✅ Working |
| `app/services/assesment_routes.py` | Patient assessments | POST /assessments, GET /assessments | ✅ Working |

#### Financial & Payments

| File | Purpose | Endpoints | Status |
|------|---------|-----------|--------|
| `app/services/payment_routes.py` | Payment processing | POST /payments/create, /verify | ⚠️ No transaction safety |
| `app/services/wallet_routes.py` | Wallet management | GET /wallet, POST /wallet/add | ✅ Working |
| `app/services/counselor_earning.py` | Counselor earnings | GET /earnings | ✅ Working |
| `app/services/doctor_earning.py` | Doctor earnings | GET /earnings | ✅ Working |

#### Reviews & Ratings

| File | Purpose | Endpoints | Status |
|------|---------|-----------|--------|
| `app/services/review_routes.py` | Reviews & ratings | POST /reviews, GET /reviews | ✅ Working |
| `app/services/consultation_rate_routes.py` | Consultation rates | GET /rates, PUT /rates | ✅ Working |

#### Advanced Features

| File | Purpose | Endpoints | Status |
|------|---------|-----------|--------|
| `app/services/self_talk_routes.py` | AI self-talk feature | POST /self-talk | ✅ NEW in project |
| `app/services/todo_routes.py` | TODO management | POST /todos, GET /todos | ✅ NEW in project |
| `app/services/professionals_routes.py` | Unified professionals API | GET /professionals | ✅ NEW in project |

#### Admin & Utilities

| File | Purpose | Endpoints | Status |
|------|---------|-----------|--------|
| `app/services/admin_history_routes.py` | Admin history tracking | GET /admin/history | ✅ Working |
| `app/services/doctor_history_routes.py` | Doctor history | GET /doctor/history | ✅ Working |
| `app/services/counselor_history_routes.py` | Counselor history | GET /counselor/history | ✅ Working |
| `app/services/login_history_routes.py` | Login history | GET /login-history | ✅ Working |
| `app/services/video_call_history_routes.py` | Call history | GET /call-history | ✅ Working |
| `app/services/status_route.py` | System status | GET /status | ✅ Working |
| `app/services/address.py` | Address management | GET /address | ✅ Working |
| `app/services/room_routes.py` | Chat room management | GET /rooms, POST /rooms | ✅ Working |

#### Miscellaneous Routes

| File | Purpose | Status | Notes |
|------|---------|--------|-------|
| `app/services/return_response.py` | Generic response handler | ✅ Working | Utility routes |
| `app/services/google_route.py` | Google OAuth | ✅ Working | OAuth integration |
| `app/services/wallet.py` | Wallet utilities | ✅ Working | Duplicate of wallet_routes.py |
| `app/services/drop.py` | Database operations | ⚠️ Danger | Drop/reset database |

#### Deprecated/Duplicate Files

| File | Status | Reason |
|------|--------|--------|
| `app/services/appoinment_request_routes.py` | ⚠️ Typo | Should use appointment_request_routes.py |
| `app/services/counselor_availability_route.py` | ⚠️ **Phase 1**: Fixed | Typo: should use plural |
| `app/services/doctor_availability_route.py` | ⚠️ Typo | Unused: use doctor_availability_routes.py |
| `app/services/doctor_availaibility_route.py` | ⚠️ Typo | Misspelled, not used |
| `app/services/login_routes_sqlite.py` | ⚠️ Old | SQLite version, use mongo version |
| `app/services/llm_service.py` | ⚠️ Duplicate | Use llm_services.py instead |
| `app/services/status_routes.py` | ⚠️ Duplicate | Use status_route.py instead |
| `app/services/zego_socket.py` | ⚠️ Old | Legacy ZegoCloud socket |

---

## FRONTEND - React/Vite

### Core Application

| File | Purpose | Status |
|------|---------|--------|
| `package.json` | Dependencies, build scripts | ✅ 50+ dependencies |
| `vite.config.js` | Vite build configuration | ✅ Configured for port 10000 |
| `tailwind.config.js` | Tailwind CSS configuration | ✅ Custom theme |
| `index.html` | HTML entry point | ✅ Standard React setup |

### Configuration & Services

| File | Purpose | Components |
|------|---------|-----------|
| `src/config/api.js` | Axios instance | Base URL, interceptors |
| `src/config/theme.js` | MUI theme | Color scheme, typography |
| `src/config/constants.js` | App constants | URLs, API paths, settings |
| `src/services/auth.js` | Authentication API | Login, register, logout |
| `src/services/appointments.js` | Appointment API | Booking, listing, updates |
| `src/services/users.js` | User API | Profile, updates |
| `src/services/chat.js` | Chat API | Messages, rooms |
| `src/services/payments.js` | Payment API | Create, verify, wallet |

### Components (40+ components)

| Category | Components | Status |
|----------|-----------|--------|
| Layout | Header, Sidebar, Footer, Navigation | ✅ Reusable |
| Forms | LoginForm, RegisterForm, AppointmentForm | ✅ Formik validated |
| Cards | DoctorCard, AppointmentCard, PatientCard | ✅ Reusable |
| Dialogs | BookAppointmentDialog, ChatDialog | ✅ Material-UI |
| Pages | Dashboard, Appointments, Doctors, Chat | ✅ Role-based |
| Common | Loading, Error, Empty, Notification | ✅ Standard UI |

### Pages (20+ pages organized by role)

| Role | Pages | Status |
|------|-------|--------|
| Patient | Dashboard, FindDoctors, BookAppointment, MyAppointments, Chat, Wallet, Reviews | ✅ All implemented |
| Doctor | Dashboard, PatientList, Appointments, Availability, Chat, Earnings, Reviews | ✅ All implemented |
| Admin | UserManagement, PaymentApproval, Statistics, Verification | ✅ All implemented |

### Context & Hooks

| File | Purpose | Provides |
|------|---------|----------|
| `src/context/AuthContext.js` | Authentication state | Login status, user data, role |
| `src/context/AppContext.js` | Global app state | Theme, notifications, settings |
| `src/context/ChatContext.js` | Chat state | Messages, room data, participants |
| `src/hooks/useAuth.js` | Auth hook | User data, auth functions |
| `src/hooks/useApi.js` | API hook | Fetch, loading, error states |
| `src/hooks/useSocket.js` | WebSocket hook | Socket events, emit functions |

### Styling

| File | Purpose |
|------|---------|
| `src/styles/globals.css` | Global styles, CSS variables |
| Tailwind classes | Utility CSS throughout components |
| Material-UI theming | Component styling via sx prop |

---

## FLUTTER - Mobile App

### Core Files

| File | Purpose | Status | Key Classes |
|------|---------|--------|------------|
| `lib/main.dart` | App entry point | ✅ Working | MyApp, MultiProvider setup |
| `lib/config/app_config.dart` | API configuration | ✅ Working | AppConfig with constants, endpoints |
| `lib/config/theme_config.dart` | Material theme | ✅ Working | ThemeConfig with light/dark themes |
| `lib/config/routes.dart` | Route definitions | ✅ Working | Navigation configuration |

### Services (Business Logic)

| File | Purpose | Status | Key Functions |
|------|---------|--------|-----------------|
| `lib/services/api_service.dart` | HTTP client | ✅ **Phase 1 Fixed** | Dio singleton, token refresh with mutex, interceptors |
| `lib/services/auth_service.dart` | Authentication logic | ✅ Working | login(), register(), googleSignIn(), logout() |
| `lib/services/socket_service.dart` | WebSocket connections | ✅ Working | connect(), emit(), listen() |
| `lib/services/local_storage.dart` | Local data persistence | ✅ Working | Save/load user data, preferences |

### State Management (Provider Pattern)

| File | Purpose | State Managed | Status |
|------|---------|---------------|--------|
| `lib/providers/auth_provider.dart` | Auth state | User, tokens, login status | ✅ Working |
| `lib/providers/appointment_provider.dart` | Appointments | Appointment list, selected appointment | ✅ Working |
| `lib/providers/chat_provider.dart` | Chat state | Messages, rooms, online status | ✅ Working |
| `lib/providers/user_provider.dart` | User data | Profile, preferences, settings | ✅ Working |

### Models (Data Classes)

| File | Models | Status |
|------|--------|--------|
| `lib/models/user_model.dart` | User, Patient, Doctor, Professional | ✅ Working |
| `lib/models/appointment_model.dart` | Appointment, AppointmentRequest | ✅ Working |
| `lib/models/chat_model.dart` | Message, ChatRoom | ✅ Working |
| `lib/models/professional_model.dart` | Professional (generic), Psychiatrist, Counselor | ✅ Working |
| `lib/models/payment_model.dart` | Payment, Wallet, Transaction | ✅ Working |

### Screens by Role

#### Authentication Screens
| Screen | File | Status |
|--------|------|--------|
| Splash | `lib/screens/auth/splash_screen.dart` | ✅ Initial navigation |
| Login | `lib/screens/auth/login_screen.dart` | ✅ Email/password auth |
| Register | `lib/screens/auth/register_screen.dart` | ✅ New user signup |
| Role Selection | `lib/screens/auth/role_selection.dart` | ✅ Choose user type |

#### Patient Screens
| Screen | Purpose | Status |
|--------|---------|--------|
| Dashboard | Overview, upcoming appointments, quick actions | ✅ Working |
| Find Professional | Search doctors/counselors | ✅ Working |
| Book Appointment | Appointment scheduling form | ✅ Working |
| My Appointments | List and manage appointments | ✅ Working |
| Chat Screen | Real-time messaging | ✅ Working |
| Wallet | Balance, transaction history | ✅ Working |
| Profile | View/edit patient profile | ✅ Working |

#### Doctor/Professional Screens
| Screen | Purpose | Status |
|--------|---------|--------|
| Dashboard | Patients, appointments, earnings | ✅ Working |
| Appointments | View appointment requests | ✅ Working |
| Availability | Manage time slots | ✅ Working |
| Chat | Communicate with patients | ✅ Working |
| Earnings | View consultation earnings | ✅ Working |
| Profile | Professional profile management | ✅ Working |

#### Admin Screens
| Screen | Purpose | Status |
|--------|---------|--------|
| User Management | Manage all users | ✅ Working |
| Verification | Verify professionals | ✅ Working |
| Statistics | System statistics | ✅ Working |

#### Common Screens
| Screen | Purpose | Status |
|--------|---------|--------|
| Bottom Navigation | Tab navigation | ✅ Reusable |
| Profile Screen | User profile view/edit | ✅ Shared |
| Settings Screen | App settings | ✅ Working |

### Widgets (Reusable UI Components)

| Widget | Purpose | Status |
|--------|---------|--------|
| AppointmentCard | Display appointment info | ✅ Reusable |
| ProfessionalCard | Display doctor/counselor card | ✅ Reusable |
| ChatBubble | Message display in chat | ✅ Reusable |
| CustomButton | Styled button component | ✅ Consistent |
| CustomTextField | Styled input field | ✅ Validation-ready |
| LoadingWidget | Loading spinner | ✅ Standard |
| ErrorWidget | Error display | ✅ Standard |
| EmptyWidget | Empty state display | ✅ Standard |

### Utilities

| File | Purpose | Functions |
|------|---------|-----------|
| `lib/utils/constants.dart` | App constants | URLs, timeouts, settings |
| `lib/utils/validators.dart` | Form validation | Email, phone, password validators |
| `lib/utils/formatters.dart` | Data formatting | Date, time, currency formatters |
| `lib/utils/extensions.dart` | Dart extensions | String, DateTime helpers |
| `lib/socket/socket_events.dart` | Socket event names | Event constants |
| `lib/socket/socket_handlers.dart` | Event handling | Handler functions |
| `lib/socket/socket_emitters.dart` | Event emission | Emit functions |

### Build Targets

| Platform | Status | Notes |
|----------|--------|-------|
| Android | ✅ Supported | In `android/` directory |
| iOS | ✅ Supported | In `ios/` directory |
| Web | ✅ Supported | In `web/` directory |
| Windows | ✅ Supported | In `windows/` directory |
| macOS | ✅ Supported | In `macos/` directory |
| Linux | ✅ Supported | In `linux/` directory |

---

## DOCUMENTATION FILES

### Phase 1 Implementation

| Document | Purpose | File | Size |
|----------|---------|------|------|
| Implementation Report | Detailed technical report | PHASE_1_IMPLEMENTATION_REPORT.md | 500+ lines |
| Quick Reference | Deployment guide | PHASE_1_QUICK_REFERENCE.md | 200+ lines |
| Executive Summary | High-level overview | PHASE_1_SUMMARY.md | 200+ lines |
| Navigation Index | Doc guide | PHASE_1_INDEX.md | 300+ lines |

### Project Analysis (NEW)

| Document | Purpose | File |
|----------|---------|------|
| Complete Project Info | Full codebase analysis | PROJECT_INFORMATION_COMPLETE.md |
| Code Map (This File) | File-to-purpose reference | PROJECT_CODE_MAP.md |

### Audit Reports (Previous)

| Document | Purpose | File | Size |
|----------|---------|------|------|
| Comprehensive Audit | Full 14-phase analysis | COMPREHENSIVE_CODE_AUDIT_REPORT.txt | 1800+ lines |
| Executive Audit | Non-technical summary | EXECUTIVE_SUMMARY_AUDIT.txt | 500+ lines |
| Critical Fixes | Code examples | CRITICAL_FIXES_WITH_CODE.txt | 800+ lines |

### Project Documentation

| Document | Purpose | File |
|----------|---------|------|
| Duplicate Routes Analysis | Route consolidation plan | mental_health_backend/DUPLICATE_ROUTES_ANALYSIS.md |

---

## FILE STATISTICS

### Backend
```
Total Python files:     ~80
  - Route handlers:     50+
  - Models/schemas:     30+
  - Utilities:          12
  - Config files:       5+

Total lines of code:    ~15,000+
Collections:            40+
Endpoints:              100+
```

### Frontend
```
Total React files:      ~200+
  - Components:         50+
  - Pages:              30+
  - Services:           8
  - Contexts:           4
  - Hooks:              8
  - Utils:              15+

Total lines of code:    ~8,000+
```

### Flutter
```
Total Dart files:       ~100+
  - Screens:            25+
  - Widgets:            20+
  - Services:           4
  - Providers:          4
  - Models:             6
  - Utils:              10+

Total lines of code:    ~7,000+
```

### Documentation
```
Total markdown files:   10+
Total documentation:    3,000+ lines
Lines after Phase 1:    1,500+ new lines
```

---

## KEY MEASUREMENTS

### Code Organization
- ✅ Consistent naming conventions (mostly)
- ✅ Separated concerns (models, services, routes)
- ⚠️ Some duplicate files with typos
- ⚠️ Some deprecated/unused files

### Architecture
- ✅ Clear layered architecture
- ✅ Async/await patterns for concurrency
- ⚠️ Some N+1 query problems
- ⚠️ Missing database indexes

### Security (After Phase 1)
- ✅ No hardcoded secrets
- ✅ CORS properly restricted
- ✅ No debug endpoints exposed
- ✅ No sensitive logging
- ⚠️ Missing input validation on some endpoints
- ⚠️ No encryption at rest

### Testing
- ⚠️ Limited test coverage
- ⚠️ No end-to-end tests found
- ⚠️ No unit test files identified

---

## FILE ACCESS REFERENCE

### Backend Files by Purpose

**To find authentication code:**
→ `app/utils/jwt_tokens.py` + `app/services/login_routes.py`

**To find API endpoints:**
→ `app/services/*_routes.py` files

**To find database models:**
→ `app/database/mongo.py` (collections) + `app/models/*_schemas.py` (pydantic models)

**To find real-time features:**
→ `app/services/chat_routes.py` + `app/services/socket_server.py`

**To find payment logic:**
→ `app/services/payment_routes.py` + `app/services/wallet_routes.py`

### Frontend Files by Feature

**To find authentication:**
→ `src/services/auth.js` + `src/context/AuthContext.js`

**To find API calls:**
→ `src/services/` directory

**To find UI components:**
→ `src/components/` directory

**To find pages by role:**
→ `src/pages/` organized by role

### Flutter Files by Feature

**To find HTTP client:**
→ `lib/services/api_service.dart` (✅ Phase 1 fixed with mutex)

**To find authentication:**
→ `lib/services/auth_service.dart` + `lib/providers/auth_provider.dart`

**To find screens by role:**
→ `lib/screens/` organized by user type

**To find real-time communication:**
→ `lib/services/socket_service.dart` + `lib/socket/` directory

---

**Total Project Files: 400+**  
**Total Code Lines: 30,000+**  
**Technologies Used: 50+**  
**API Endpoints: 100+**  
**Database Collections: 40+**

---

**Document Generated:** June 2, 2026  
**Accuracy:** Based on actual code examination, not documentation  
**Last Updated:** After Phase 1 fixes applied  

