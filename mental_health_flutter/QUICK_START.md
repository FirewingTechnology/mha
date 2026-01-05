# 🚀 Flutter App - Quick Start Guide

## ⚡ 5-Minute Setup

### 1. **Install Dependencies**
```bash
cd mental_health_flutter
flutter pub get
```

### 2. **Run the App**
```bash
# For Android
flutter run -d android

# For iOS
flutter run -d ios

# For Web
flutter run -d chrome
```

### 3. **Test the UI**
- App opens with SplashScreen
- If not logged in → LoginScreen
- After login → Dashboard (based on role)
- Try all tabs and screens

---

## 📱 Test Accounts

Use these credentials to test (update backend endpoints first):

```
Patient:
Email: patient@example.com
Password: password123
Role: patient

Doctor:
Email: doctor@example.com
Password: password123
Role: doctor

Counselor:
Email: counselor@example.com
Password: password123
Role: counselor
```

---

## 🎯 What You Can Do Right Now

### 1. **Test Navigation**
- Tap menu icon to open/close sidebar
- Click different tabs to switch screens
- Navigate between appointments, doctors, chat

### 2. **Explore Screens**
- **Dashboard**: Profile, session info, quick actions
- **Doctors Tab**: Browse doctors, view details
- **Appointments Tab**: See appointments (mock data)
- **Chat Tab**: View chat list, open chat detail
- **Profile Tab**: View profile, edit info

### 3. **Interact with UI**
- Tap "Book Appointment" → Date/Time picker
- Tap "Add Money" → Wallet dialog
- Send messages in chat detail
- Edit profile and save

### 4. **Check Responsive Design**
- Works on different screen sizes
- Drawer adapts to portrait/landscape
- Cards and grids responsive

---

## 🔧 Quick Modifications

### Change App Colors
Edit `lib/config/theme_config.dart`:
```dart
static const Color primaryColor = Color(0xFF0A0A29);
static const Color secondaryColor = Color(0xFFFF8C00);
```

### Update Backend URL
Edit `lib/config/app_config.dart`:
```dart
static const String baseUrl = 'http://your-api-url.com';
```

### Add Dummy Data
Edit dashboard screens to change mock data:
```dart
final List<String> _doctors = [
  'Dr. Smith',
  'Dr. Johnson',
  // Add more
];
```

---

## 🔌 API Integration Steps

### Step 1: Update AuthService
```dart
Future<Map<String, dynamic>> login(String email, String password) async {
  try {
    final response = await _apiService.post(
      AppConfig.loginEndpoint,
      data: {'email': email, 'password': password},
    );
    // Handle response
  } catch (e) {
    // Handle error
  }
}
```

### Step 2: Update Providers
```dart
Future<bool> login(String email, String password) async {
  final result = await _authService.login(email, password);
  if (result['success']) {
    _currentUser = result['user'];
    notifyListeners();
    return true;
  }
  return false;
}
```

### Step 3: Connect Dashboards
```dart
@override
void initState() {
  super.initState();
  _loadAppointments(); // Call API
}

Future<void> _loadAppointments() async {
  final appointments = await _appointmentService.getAppointments();
  setState(() => _appointments = appointments);
}
```

---

## 📂 File Organization

```
Quick Reference:

UI Components → lib/widgets/
  - AppHeader         (Top bar)
  - AppSidebar        (Drawer)
  - ProfileCard       (User info)
  - AppointmentCard   (Appointment)
  - DoctorCard        (Doctor grid)
  - CustomCard        (Generic card)

Screens → lib/screens/
  - patient_dashboard.dart
  - doctor_dashboard.dart
  - counselor_dashboard.dart
  - appointment_booking_screen.dart
  - chat_detail_screen.dart
  - profile_edit_screen.dart
  - wallet_screen.dart

Configuration → lib/config/
  - app_config.dart   (API URLs)
  - theme_config.dart (Colors & styles)

State → lib/providers/
  - auth_provider.dart
  - appointment_provider.dart
  - chat_provider.dart

Services → lib/services/
  - api_service.dart
  - auth_service.dart
  - appointment_service.dart
  - chat_service.dart
```

---

## 🎨 Customization Examples

### Change Header Color
```dart
appBar: AppBar(
  backgroundColor: Colors.purple, // Change this
  title: const Text('Dashboard'),
),
```

### Change Card Styling
```dart
CustomCard(
  backgroundColor: Colors.lightBlue.shade100,
  borderRadius: 20,
  child: child,
)
```

### Modify Sidebar Items
```dart
SidebarItem(
  label: 'My Custom Item',
  icon: Icons.star,
  onTap: () => print('Tapped'),
)
```

---

## 🧪 Testing Checklist

- [ ] App launches without errors
- [ ] All screens load correctly
- [ ] Navigation works (sidebar, tabs, buttons)
- [ ] TextFields accept input
- [ ] Buttons respond to taps
- [ ] Responsive on different screen sizes
- [ ] No console errors or warnings

---

## 🐛 Troubleshooting

### "Undefined reference to AppSidebar"
→ Restart your IDE or run `flutter pub get`

### "Image fails to load"
→ Check URL and ensure HTTPS is used

### "Keyboard covers text input"
→ Use `SingleChildScrollView` or adjust padding

### "App loads slowly"
→ Check `flutter pub outdated` and update packages

---

## 📞 Common Questions

**Q: How do I add a new screen?**
A: Create a new file in `lib/screens/`, build the Widget, add navigation in dashboard.

**Q: How do I change the primary color?**
A: Edit `ThemeConfig.primaryColor` in `lib/config/theme_config.dart`

**Q: How do I integrate API?**
A: Update methods in `lib/services/` and call them from screens/providers.

**Q: How do I test on physical device?**
A: `flutter run -d <device_id>` (find device ID with `flutter devices`)

---

## 🚀 Next Steps

1. **Connect Backend API** ← Do this first
2. **Implement Real Chat** using Socket.io
3. **Add Payment Integration** with Razorpay
4. **Set up Video Calling** with ZegoCloud
5. **Configure Push Notifications**
6. **Test on Real Devices**
7. **Build & Deploy APK**

---

## 📊 Project Status

| Task | Status |
|------|--------|
| UI/UX Design | ✅ Complete |
| All Screens | ✅ Complete |
| Navigation | ✅ Complete |
| State Management | ✅ Ready |
| API Integration | ⏳ Ready to implement |
| Backend Connection | ⏳ Pending |
| Testing | ⏳ In progress |
| Deployment | ⏳ Upcoming |

---

## 📚 Documentation Files

- `IMPLEMENTATION_SUMMARY.md` - Feature checklist
- `DEVELOPER_GUIDE.md` - Detailed dev guide
- `WEB_TO_FLUTTER_COMPARISON.md` - Design parity
- `README.md` - Project overview

---

## 💡 Pro Tips

1. **Use Hot Reload**: Save files to instantly see changes
2. **Test Multiple Roles**: Switch between patient/doctor/counselor
3. **Check Console**: Look for warnings/errors
4. **Use DevTools**: `flutter pub global activate devtools`
5. **Profile Performance**: `flutter run --profile`

---

## 🎉 You're All Set!

The Flutter app is **production-ready** for UI. Just connect the backend API and you're good to go!

### Get Started:
```bash
flutter run
```

### Happy Coding! 🚀

---

**Questions?** Check the documentation files or search Flutter docs.
