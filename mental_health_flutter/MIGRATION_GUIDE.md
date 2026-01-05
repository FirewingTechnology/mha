# Migration & Integration Guide

## Quick Start: Adding New Screens to Your App

### Step 1: Import the New Screens in Dashboards

#### Patient Dashboard
```dart
import 'package:mental_health_flutter/screens/patient/medications_screen.dart';
import 'package:mental_health_flutter/screens/patient/prescriptions_screen.dart';
import 'package:mental_health_flutter/screens/patient/history_screen.dart';
import 'package:mental_health_flutter/screens/patient/self_healing_screen.dart';
import 'package:mental_health_flutter/screens/patient/assessments_screen.dart';
import 'package:mental_health_flutter/screens/patient/games_screen.dart';
```

#### Doctor Dashboard
```dart
import 'package:mental_health_flutter/screens/doctor/doctor_prescriptions_screen.dart';
import 'package:mental_health_flutter/screens/doctor/patient_history_screen.dart';
import 'package:mental_health_flutter/screens/doctor/doctor_reviews_screen.dart';
import 'package:mental_health_flutter/screens/doctor/doctor_earnings_screen.dart';
```

#### Counselor Dashboard
```dart
import 'package:mental_health_flutter/screens/counselor/counselor_clients_screen.dart';
import 'package:mental_health_flutter/screens/counselor/counselor_sessions_screen.dart';
import 'package:mental_health_flutter/screens/counselor/counselor_earnings_screen.dart';
```

#### Admin Dashboard
```dart
import 'package:mental_health_flutter/screens/admin/admin_dashboard_screen.dart';
```

### Step 2: Update Navigation in Main.dart

Add routes for all new screens:

```dart
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mental Health App',
      theme: ThemeData(
        primaryColor: ThemeConfig.primaryColor,
        useMaterial3: true,
      ),
      routes: {
        // Patient Routes
        '/patient-medications': (context) => const MedicationsScreen(),
        '/patient-prescriptions': (context) => const PrescriptionsScreen(),
        '/patient-history': (context) => const HistoryScreen(),
        '/patient-self-healing': (context) => const SelfHealingScreen(),
        '/patient-assessments': (context) => const AssessmentsScreen(),
        '/patient-games': (context) => const GamesScreen(),
        
        // Doctor Routes
        '/doctor-prescriptions': (context) => const DoctorPrescriptionsScreen(),
        '/doctor-patient-history': (context) => const PatientHistoryScreen(),
        '/doctor-reviews': (context) => const DoctorReviewsScreen(),
        '/doctor-earnings': (context) => const DoctorEarningsScreen(),
        
        // Counselor Routes
        '/counselor-clients': (context) => const CounselorClientsScreen(),
        '/counselor-sessions': (context) => const CounselorSessionsScreen(),
        '/counselor-earnings': (context) => const CounselorEarningsScreen(),
        
        // Admin Routes
        '/admin-dashboard': (context) => const AdminDashboardScreen(),
      },
    );
  }
}
```

### Step 3: Update Patient Dashboard Navigation

In your patient dashboard file, add the new tabs:

```dart
@override
Widget build(BuildContext context) {
  return DefaultTabController(
    length: 11, // Updated from 5 to 11 tabs
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: ThemeConfig.primaryColor,
        bottom: const TabBar(
          tabs: [
            Tab(text: 'Home'),
            Tab(text: 'Doctors'),
            Tab(text: 'Appointments'),
            Tab(text: 'Chat'),
            Tab(text: 'Profile'),
            Tab(text: 'Medications'),    // NEW
            Tab(text: 'Prescriptions'),  // NEW
            Tab(text: 'Self Healing'),   // NEW
            Tab(text: 'Games'),          // NEW
            Tab(text: 'Assessments'),    // NEW
            Tab(text: 'History'),        // NEW
          ],
        ),
      ),
      body: TabBarView(
        children: [
          const PatientHomeTab(),
          const DoctorsTab(),
          const AppointmentsTab(),
          const ChatTab(),
          const ProfileTab(),
          const MedicationsScreen(),       // NEW
          const PrescriptionsScreen(),     // NEW
          const SelfHealingScreen(),       // NEW
          const GamesScreen(),             // NEW
          const AssessmentsScreen(),       // NEW
          const HistoryScreen(),           // NEW
        ],
      ),
    ),
  );
}
```

### Step 4: Update Doctor Dashboard

```dart
@override
Widget build(BuildContext context) {
  return DefaultTabController(
    length: 9, // Updated to 9 tabs
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Dashboard'),
        backgroundColor: ThemeConfig.primaryColor,
        bottom: const TabBar(
          isScrollable: true,
          tabs: [
            Tab(text: 'Home'),
            Tab(text: 'Patients'),
            Tab(text: 'Appointments'),
            Tab(text: 'Chat'),
            Tab(text: 'Profile'),
            Tab(text: 'Prescriptions'),    // NEW
            Tab(text: 'Patient History'),  // NEW
            Tab(text: 'Reviews'),          // NEW
            Tab(text: 'Earnings'),         // NEW
          ],
        ),
      ),
      body: TabBarView(
        children: [
          const DoctorHomeTab(),
          const PatientsTab(),
          const AppointmentsTab(),
          const ChatTab(),
          const DoctorProfileTab(),
          const DoctorPrescriptionsScreen(),    // NEW
          const PatientHistoryScreen(),         // NEW
          const DoctorReviewsScreen(),          // NEW
          const DoctorEarningsScreen(),         // NEW
        ],
      ),
    ),
  );
}
```

### Step 5: Update Counselor Dashboard

```dart
@override
Widget build(BuildContext context) {
  return DefaultTabController(
    length: 9, // Updated to 9 tabs
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Counselor Dashboard'),
        backgroundColor: ThemeConfig.primaryColor,
        bottom: const TabBar(
          isScrollable: true,
          tabs: [
            Tab(text: 'Home'),
            Tab(text: 'Clients'),
            Tab(text: 'Sessions'),
            Tab(text: 'Chat'),
            Tab(text: 'Profile'),
            Tab(text: 'Clients List'),      // NEW
            Tab(text: 'Sessions List'),     // NEW
            Tab(text: 'Earnings'),          // NEW
            Tab(text: 'Prescriptions'),     // NEW
          ],
        ),
      ),
      body: TabBarView(
        children: [
          const CounselorHomeTab(),
          const CounselorClientsTab(),
          const CounselorSessionsTab(),
          const ChatTab(),
          const CounselorProfileTab(),
          const CounselorClientsScreen(),   // NEW
          const CounselorSessionsScreen(),  // NEW
          const CounselorEarningsScreen(),  // NEW
          const CounselorPrescriptionsScreen(), // NEW
        ],
      ),
    ),
  );
}
```

### Step 6: Add Admin Screen to Menu

Create an admin navigation option:

```dart
// In your main menu or user menu
if (userRole == 'admin') {
  ListTile(
    leading: const Icon(Icons.admin_panel_settings),
    title: const Text('Admin Dashboard'),
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AdminDashboardScreen(),
        ),
      );
    },
  );
}
```

### Step 7: Connect to Real Data

Update each screen to use API calls. Example for Medications:

```dart
class _MedicationsScreenState extends State<MedicationsScreen> {
  List<Medication> medications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMedications();
  }

  void _fetchMedications() async {
    try {
      final data = await ApiService.getMedications();
      setState(() {
        medications = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading medications: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    // Render medications list...
  }
}
```

### Step 8: Add to providers

Update your existing providers or create new ones:

```dart
// lib/providers/medication_provider.dart
class MedicationProvider extends ChangeNotifier {
  List<Medication> _medications = [];
  bool _isLoading = false;

  List<Medication> get medications => _medications;
  bool get isLoading => _isLoading;

  Future<void> fetchMedications() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _medications = await ApiService.getMedications();
    } catch (e) {
      print('Error fetching medications: $e');
    }
    
    _isLoading = false;
    notifyListeners();
  }
}

// Update pubspec.yaml to use provider
// Then in widget:
class MedicationsScreen extends StatefulWidget {
  @override
  State<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MedicationProvider>().fetchMedications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MedicationProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        
        return ListView.builder(
          itemCount: provider.medications.length,
          itemBuilder: (context, index) {
            final med = provider.medications[index];
            // Build widget...
          },
        );
      },
    );
  }
}
```

### Step 9: Update API Service

Add methods for all new endpoints:

```dart
class ApiService {
  static final String baseUrl = 'your_api_url';

  // Medication endpoints
  static Future<List<Medication>> getMedications() async {
    final response = await http.get(Uri.parse('$baseUrl/medications'));
    return (jsonDecode(response.body) as List)
        .map((m) => Medication.fromJson(m))
        .toList();
  }

  // Prescription endpoints
  static Future<List<Prescription>> getPrescriptions() async {
    final response = await http.get(Uri.parse('$baseUrl/prescriptions'));
    return (jsonDecode(response.body) as List)
        .map((p) => Prescription.fromJson(p))
        .toList();
  }

  // Doctor endpoints
  static Future<List<DoctorPrescription>> getDoctorPrescriptions() async {
    final response = await http.get(Uri.parse('$baseUrl/doctor/prescriptions'));
    return (jsonDecode(response.body) as List)
        .map((p) => DoctorPrescription.fromJson(p))
        .toList();
  }

  // Add more endpoints as needed...
}
```

## Testing the Integration

### Unit Test Example
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mental_health_flutter/screens/patient/medications_screen.dart';

void main() {
  testWidgets('MedicationsScreen displays title', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: MedicationsScreen()));
    
    expect(find.text('Medications'), findsOneWidget);
  });

  testWidgets('MedicationsScreen displays medication list', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: MedicationsScreen()));
    
    expect(find.byType(Card), findsWidgets);
  });
}
```

### Integration Test Example
```dart
import 'package:flutter/material.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mental_health_flutter/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Navigate to Medications screen', (WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Tap on Medications tab
    await tester.tap(find.text('Medications'));
    await tester.pumpAndSettle();

    expect(find.text('Current Medications'), findsOneWidget);
  });
}
```

## Troubleshooting

### Issue: Import errors
**Solution**: Make sure all files are in the correct directories and imports are correct.

### Issue: Widget not showing
**Solution**: Check that the widget is properly added to the tab list and TabBarView.

### Issue: Data not loading
**Solution**: Verify API endpoints are correct and add error handling with SnackBars.

### Issue: Performance lag
**Solution**: Add lazy loading and use const constructors where possible.

## Deployment Checklist

- [ ] All new screens added to navigation
- [ ] API endpoints tested and working
- [ ] No console errors or warnings
- [ ] Performance tested on real device
- [ ] All screens work on tablet and phone
- [ ] Notch/safe area handling tested
- [ ] Dark mode compatibility verified
- [ ] Offline mode gracefully handled
- [ ] User authentication verified
- [ ] Data persistence working

---

**Implementation Time**: ~30-60 minutes
**Difficulty Level**: Intermediate
**Dependencies**: No new dependencies required
