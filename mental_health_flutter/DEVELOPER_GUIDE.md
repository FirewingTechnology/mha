# Flutter App - Developer Guide

## 📋 What's Been Done

### ✅ Complete UI Implementation - All Dashboards Match Web Design

**Widgets Created (8 total):**
1. `AppHeader` - Top navigation bar with wallet balance
2. `AppSidebar` - Drawer navigation with menu items
3. `CustomCard` - Reusable card component with optional header
4. `CardWithHeader` - Blue-header styled cards (matching web)
5. `ProfileCard` - User profile display card
6. `SessionSummaryCard` - Session info with scores/medications
7. `AppointmentCard` - Appointment display with status
8. `DoctorCard` - Grid cards for doctor/counselor listings
9. `ChatBubble` - Message bubbles for chat

**Screens Created (8+ total):**
- **Patient Dashboard** - 5 tabs (Dashboard, Doctors, Appointments, Chat, Profile)
- **Doctor Dashboard** - 6 tabs (Dashboard, Patients, Appointments, Earnings, Chat, Profile)
- **Counselor Dashboard** - 6 tabs (Dashboard, Clients, Sessions, Earnings, Chat, Profile)
- **AppointmentBookingScreen** - Book appointments with date/time selection
- **ChatDetailScreen** - Real-time messaging interface
- **ProfileEditScreen** - Edit profile with image upload
- **WalletScreen** - Wallet balance and transaction history

---

## 🚀 How to Run

```bash
cd mental_health_flutter
flutter pub get
flutter run
```

---

## 🎨 Color Scheme (Web-Matching)

```dart
// Primary Brand Colors
primaryColor: #0A0A29      // Dark Navy
primaryLight: #1A1A49      // Light Navy
primaryDark: #050515       // Darker Navy

// Secondary Brand
secondaryColor: #FF8C00    // Orange
secondaryLight: #FFA540    // Light Orange

// Status Colors
successColor: #10B981      // Green
errorColor: #EF4444        // Red
warningColor: #F59E0B      // Amber
infoColor: #3B82F6         // Blue
```

---

## 🔌 Integration Checklist

### Ready to Integrate:
- [x] UI Components and Screens
- [x] Theme Configuration
- [x] Provider State Management Setup
- [x] Navigation Structure
- [ ] API Endpoints (ready in services/)
- [ ] Socket.io Real-time Chat
- [ ] Payment Integration (Razorpay)
- [ ] Video Calling (ZegoCloud)
- [ ] Push Notifications

### To Complete API Integration:

1. **Update API Calls** in:
   - `lib/services/auth_service.dart` - Login/Register
   - `lib/services/api_service.dart` - HTTP client
   - `lib/services/chat_service.dart` - Chat messages
   - `lib/services/appointment_service.dart` - Appointments

2. **Connect Providers** to fetch real data:
   ```dart
   // In auth_provider.dart
   Future<bool> login(String email, String password) async {
     try {
       final response = await _authService.login(email, password);
       if (response['success']) {
         _currentUser = response['user'];
         notifyListeners();
         return true;
       }
     } catch (e) {
       _errorMessage = e.toString();
     }
     return false;
   }
   ```

3. **Update Dashboard Tabs** to load from API:
   ```dart
   // Example: Load real appointments
   Future<void> _loadAppointments() async {
     try {
       final appointments = await _appointmentService.getAppointments();
       setState(() => _appointments = appointments);
     } catch (e) {
       print('Error loading appointments: $e');
     }
   }
   ```

---

## 📱 Screen Navigation Flow

```
SplashScreen
    ↓ (Check Auth)
    ├─→ LoginScreen / RegisterScreen
    │
    ├─→ PatientDashboard
    │   ├─ Dashboard (Home)
    │   ├─ Doctors (Browse & Book)
    │   ├─ Appointments (View & Manage)
    │   ├─ Chat (Message Providers)
    │   └─ Profile (User Settings)
    │
    ├─→ DoctorDashboard
    │   ├─ Dashboard (Stats & Appointments)
    │   ├─ Patients (Patient List)
    │   ├─ Appointments (Manage)
    │   ├─ Earnings (Income Tracking)
    │   ├─ Chat (Patient Messages)
    │   └─ Profile (Settings)
    │
    └─→ CounselorDashboard
        ├─ Dashboard (Stats & Sessions)
        ├─ Clients (Client List)
        ├─ Sessions (Schedule)
        ├─ Earnings (Income)
        ├─ Chat (Client Messages)
        └─ Profile (Settings)
```

---

## 🎯 Key Features by User Role

### 👤 Patient
- Browse doctors/counselors with filters
- Book/reschedule/cancel appointments
- View appointment history
- Real-time chat with providers
- Wallet management (add money, view balance)
- Access medications and prescriptions
- Session summaries and health tracking

### 👨‍⚕️ Doctor
- View patient list and history
- Manage appointment schedule
- Track earnings and transactions
- Create prescriptions
- Real-time chat with patients
- Patient health metrics overview

### 🤝 Counselor
- Manage client list
- Schedule counseling sessions
- Track earnings from sessions
- Real-time chat with clients
- Session notes and progress tracking

---

## 📁 Project Structure

```
lib/
├── main.dart                          # App entry point
├── config/
│   ├── app_config.dart              # API endpoints & constants
│   └── theme_config.dart            # Theme colors & styles
├── models/
│   ├── user_model.dart
│   ├── appointment_model.dart
│   ├── chat_model.dart
│   └── payment_model.dart
├── providers/                         # State Management
│   ├── auth_provider.dart
│   ├── appointment_provider.dart
│   └── chat_provider.dart
├── services/                          # API Services
│   ├── api_service.dart
│   ├── auth_service.dart
│   ├── appointment_service.dart
│   ├── chat_service.dart
│   ├── call_service.dart
│   ├── payment_service.dart
│   └── review_service.dart
├── screens/
│   ├── auth/
│   │   ├── splash_screen.dart
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── patient/
│   │   ├── patient_dashboard.dart
│   │   ├── appointment_booking_screen.dart
│   │   ├── chat_detail_screen.dart
│   │   ├── profile_edit_screen.dart
│   │   └── wallet_screen.dart
│   ├── doctor/
│   │   └── doctor_dashboard.dart
│   └── counselor/
│       └── counselor_dashboard.dart
├── widgets/                           # Reusable UI Components
│   ├── app_header.dart
│   ├── app_sidebar.dart
│   ├── custom_card.dart
│   ├── profile_card.dart
│   ├── session_card.dart
│   ├── appointment_card.dart
│   ├── doctor_card.dart
│   ├── chat_bubble.dart
│   └── index.dart
└── utils/
    └── logger.dart
```

---

## 🔐 Authentication Flow

```
1. User opens app
   ↓
2. SplashScreen checks auth status
   ↓
3. If logged in → Redirect to Dashboard
   If not → Redirect to LoginScreen
   ↓
4. User logs in / registers
   ↓
5. AuthProvider stores tokens & user data
   ↓
6. Navigate to appropriate dashboard based on role
```

---

## 💾 State Management (Provider)

All dashboards use Provider for state management:

```dart
// Reading state
final authProvider = Provider.of<AuthProvider>(context);

// Listening to changes
Consumer<AuthProvider>(
  builder: (context, authProvider, child) {
    return Text(authProvider.currentUser?.fullName ?? 'Guest');
  },
)
```

---

## 🎬 Animations & Transitions

Ready to add:
- Page transitions when navigating between screens
- Loading animations for async operations
- Skeleton screens for data loading
- Smooth scrolling with scroll physics
- Card elevation animations

---

## 🧪 Testing Guide

### Unit Tests:
```dart
// Test auth provider
test('Login sets current user', () async {
  final provider = AuthProvider();
  await provider.login('test@email.com', 'password');
  expect(provider.currentUser, isNotNull);
});
```

### Widget Tests:
```dart
// Test dashboard rendering
testWidgets('Patient dashboard renders all tabs', (tester) async {
  await tester.pumpWidget(const MyApp());
  expect(find.text('Dashboard'), findsWidgets);
});
```

---

## 🐛 Common Issues & Solutions

### Issue: Widgets not updating
**Solution**: Make sure to use `Consumer` or `watch` for reactive updates

### Issue: Network errors
**Solution**: Check API_URL in `lib/config/app_config.dart`

### Issue: Image not loading
**Solution**: Ensure network images have proper URL and HTTPS configured

---

## 📚 Dependencies Used

```yaml
provider: ^6.1.1              # State Management
dio: ^5.4.0                   # HTTP Client
socket_io_client: ^3.1.3      # Real-time Chat
image_picker: ^1.0.7          # Image Selection
table_calendar: ^3.0.9        # Calendar Widget
razorpay_flutter: ^1.3.6      # Payment Gateway
google_sign_in: ^7.2.0        # Google Auth
cached_network_image: ^3.3.0  # Image Caching
```

---

## 🎓 Learning Resources

- Flutter Docs: https://flutter.dev/docs
- Provider Docs: https://pub.dev/packages/provider
- Material Design: https://material.io/design

---

## 📞 Support & Documentation

For more details, refer to:
- `README.md` - Project overview
- `IMPLEMENTATION_SUMMARY.md` - Feature checklist
- Individual widget files have inline comments

---

## ✨ Next Steps

1. **Immediate**:
   - Test all screens and flows
   - Connect to backend API
   - Test authentication

2. **Short-term**:
   - Implement real-time chat
   - Add payment integration
   - Set up push notifications

3. **Medium-term**:
   - Video calling integration
   - Advanced features (prescription generation, etc.)
   - Performance optimization

4. **Long-term**:
   - Analytics integration
   - Advanced features
   - Scale to production

---

**Created**: January 2025
**Status**: Production-Ready UI
**Next Phase**: Backend Integration
