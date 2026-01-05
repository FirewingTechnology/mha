# Dynamic Data Migration Plan

## Overview
Convert the entire Mental Health Flutter app from using hardcoded/static data to loading all data dynamically from the backend database.

## Changes Made

### 1. Patient Dashboard (`patient_dashboard.dart`) - IN PROGRESS
**What Changed:**
- Removed static `_walletBalance = 1250.50`
- Removed hardcoded appointment/doctor lists
- Added data loading methods using existing services:
  - `_loadWallet()` - fetches from PaymentService.getWallet()
  - `_loadAppointments()` - fetches from AppointmentService.getAppointments()
  - `_loadDoctors()` - fetches from AppointmentService.getDoctors()
  - `_loadChatRooms()` - fetches from ChatService.getChatRooms()
  
**Services Already Available:**
- `AppointmentService.getAppointments()`
- `AppointmentService.getDoctors()`
- `AppointmentService.getCounselors()`
- `PaymentService.getWallet()`
- `ChatService.getChatRooms()`
- `ChatService.getChatMessages()`
- `CallService.getCallHistory()`

## Backend Endpoints Available

### Authentication
- `POST /api/login` - User login
- `POST /api/register` - User registration
- `POST /api/logout` - User logout
- `POST /api/refresh-token` - Refresh JWT token

### Patient Data
- `GET /api/patients` - List all patients
- `GET /api/patients/{patientId}` - Get patient profile
- `GET /api/patients/{patientId}/appointments` - Get patient appointments
- `GET /api/patients/{patientId}/prescriptions` - Get prescriptions
- `GET /api/patients/{patientId}/wallet` - Get wallet balance
- `GET /api/patients/{patientId}/history` - Get medical history

### Doctor Data
- `GET /api/doctors` - List all doctors
- `GET /api/doctors/{doctorId}` - Get doctor profile
- `GET /api/doctors/{doctorId}/availability` - Get doctor availability
- `GET /api/doctors/{doctorId}/patients` - Get doctor's patients
- `GET /api/doctors/{doctorId}/earnings` - Get doctor earnings
- `GET /api/doctors/{doctorId}/prescriptions` - Get doctor's prescriptions

### Counselor Data
- `GET /api/counselors` - List all counselors
- `GET /api/counselors/{counselorId}` - Get counselor profile
- `GET /api/counselors/{counselorId}/availability` - Get counselor availability
- `GET /api/counselors/{counselorId}/clients` - Get counselor's clients

### Chat & Communication
- `GET /api/chats` - Get chat rooms
- `GET /api/chats/{roomId}` - Get chat messages
- `POST /api/chats` - Create/start chat
- `POST /api/chats/{roomId}/messages` - Send message

### Appointments
- `GET /api/appointments` - List appointments
- `GET /api/appointments/{appointmentId}` - Get appointment details
- `POST /api/appointments` - Create appointment
- `PUT /api/appointments/{appointmentId}` - Update appointment
- `DELETE /api/appointments/{appointmentId}` - Cancel appointment

### Calls & Sessions
- `GET /api/calls` - Call history
- `GET /api/calls/{callId}` - Call details
- `POST /api/calls/initiate` - Start call
- `POST /api/calls/{callId}/end` - End call

### Prescriptions
- `GET /api/prescriptions` - Get prescriptions
- `POST /api/prescriptions` - Create prescription
- `GET /api/prescriptions/{prescriptionId}` - Get prescription details

### Wallet & Payments
- `GET /api/wallet` - Get wallet balance
- `GET /api/wallet/transactions` - Get transaction history
- `POST /api/wallet/add-money` - Add money to wallet
- `POST /api/payments` - Process payment

## Implementation Pattern

### Before (Static Data)
```dart
class _PatientDashboardState extends State<PatientDashboard> {
  double _walletBalance = 1250.50;  // HARDCODED
  List<Appointment> _appointments = [];
  List<Doctor> _doctors = [];
  
  @override
  void initState() {
    super.initState();
    // No data loading!
  }
}
```

### After (Dynamic Data)
```dart
class _PatientDashboardState extends State<PatientDashboard> {
  double _walletBalance = 0.0;
  bool _isLoadingWallet = true;
  List<Appointment> _appointments = [];
  List<Doctor> _doctors = [];
  
  final AppointmentService _appointmentService = AppointmentService();
  final PaymentService _paymentService = PaymentService();
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  Future<void> _loadData() async {
    await Future.wait([
      _loadWallet(),
      _loadAppointments(),
      _loadDoctors(),
    ]);
  }
  
  Future<void> _loadWallet() async {
    try {
      final wallet = await _paymentService.getWallet();
      if (mounted) {
        setState(() {
          _walletBalance = wallet?.balance ?? 0.0;
          _isLoadingWallet = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingWallet = false);
      }
    }
  }
  
  Future<void> _loadAppointments() async {
    try {
      final appointments = await _appointmentService.getAppointments();
      if (mounted) {
        setState(() {
          _appointments = appointments;
        });
      }
    } catch (e) {
      debugPrint('Error loading appointments: $e');
    }
  }
}
```

## Screens to Convert

### Patient Dashboard
- [x] Wallet balance
- [ ] Upcoming appointments (show real appointments from DB)
- [ ] Recommended doctors (show available doctors with real profiles)
- [ ] Active chat rooms
- [ ] Prescriptions
- [ ] Medical history
- [ ] Session summaries

### Doctor Dashboard
- [ ] Patient list (fetch from backend)
- [ ] Appointment requests (fetch from backend)
- [ ] Earnings (fetch from earnings endpoint)
- [ ] Prescriptions issued (fetch from backend)
- [ ] Call history (fetch from backend)

### Counselor Dashboard
- [ ] Client list (fetch from backend)
- [ ] Session history (fetch from backend)
- [ ] Earnings (fetch from backend)
- [ ] Availability management

### Chat Screen
- [ ] Active chat rooms (fetch from ChatService.getChatRooms())
- [ ] Message history (fetch from ChatService.getChatMessages())
- [ ] Real-time message sending

### Appointments Screen
- [ ] List all appointments (fetch from backend)
- [ ] Filter by status (pending, confirmed, completed, cancelled)
- [ ] Show actual doctor/counselor profiles
- [ ] Real booking dates and times

### Profile Screen
- [ ] Load user profile data from database
- [ ] Show real user information
- [ ] Allow profile updates

## Testing Checklist

- [ ] Patient dashboard loads real wallet balance
- [ ] Appointments display actual appointments from DB
- [ ] Doctor list shows real doctors with availability
- [ ] Chat loads actual chat rooms and messages
- [ ] All data persists after refresh
- [ ] Empty states show properly when no data exists
- [ ] Error handling works for failed API calls
- [ ] Loading spinners appear while fetching

## Expected Result

A fully functional Mental Health Application where:
1. All data comes from the MongoDB database
2. Mobile and web versions display the same information
3. No hardcoded/fake data
4. Real-time data synchronization
5. Proper role-based access (Patient, Doctor, Counselor, Admin)
